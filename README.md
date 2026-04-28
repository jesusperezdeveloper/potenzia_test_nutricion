# Nutrición MVP — Menús Semanales Mediterráneos

App móvil multiplataforma (Android + iOS, Flutter) que genera al usuario un **menú semanal de dieta mediterránea con realismo español**, ajustado a su objetivo calórico diario y a un reparto de macronutrientes (CHO/PRO/GRA) variable según objetivo (perder peso, mantener, ganar). El target calórico se calcula con la fórmula **Harris-Benedict revisada (Roza-Shizgal 1984)** ajustada por nivel de actividad.

La selección de recetas se realiza desde un **catálogo curado interno**. La app **no inventa recetas**: solo combina elementos del catálogo respetando restricciones nutricionales y reglas de frecuencia. Los macros de cada receta se calculan **únicamente sobre la tabla CIQUAL 2025** (ANSES, Francia — licencia Etalab/CC-BY).

---

## Estado del MVP

**Funcional, instalable y validado en simulador iOS (iPhone 17 Pro, iOS 26.4).**

- ✅ 6 pantallas implementadas: Splash → Disclaimer → Onboarding (6 steps) → Menú semanal → Detalle de receta.
- ✅ Motor de planificación: cubre 35 huecos (7 días × 5 ingestas) respetando reglas mediterráneas.
- ✅ Tests: **10/10 verdes** (TDEE calculator + plan generator).
- ✅ `flutter analyze`: 0 errores.
- ✅ Catálogo: **54 recetas** placeholder con macros calculados desde un subset de 47 alimentos CIQUAL embebidos.
- ⏳ Pendiente: catálogo editorial real revisado por nutricionista (PRD §13, riesgo crítico).

---

## Documentación de producto

Toda la lógica del MVP está derivada de dos documentos:

- 📄 [doc/planning/app_prd.md](doc/planning/app_prd.md) — Product Requirements Document (PRD) completo: usuario objetivo, alcance, US/UC/AC, NFRs, riesgos, modelo de datos, motor.
- 📄 [doc/planning/app_spec.md](doc/planning/app_spec.md) — Spec técnico mínimo: stack, estructura de carpetas, esquema DB, constantes, flujo, motor, tests.

**Antes de cambiar nada de funcionalidad, leer ambos documentos.** Las decisiones están justificadas allí.

---

## Stack

| Capa | Elección |
|------|----------|
| Framework | Flutter (canal stable, Dart 3.11) |
| Estado | `flutter_riverpod` |
| Navegación | `go_router` |
| Persistencia | `shared_preferences` (perfil + plan) — ver nota abajo |
| Assets | JSON embebido (recetas + CIQUAL subset) |
| Tests | `flutter_test` + `mocktail` |

### Desviación documentada vs spec

El [spec](doc/planning/app_spec.md) recomendaba `drift` (SQLite tipado). En el MVP se usa `shared_preferences` + JSON serializado en su lugar. **Razón**: evitar `build_runner` / codegen para mantener el primer arranque lean. Cumple igualmente todos los AC funcionales (sobrevive a kill+reabrir). Si en el futuro se necesitan queries complejas o catálogo dinámico, migrar a drift queda localizado a los repositorios en `lib/data/repositories/`.

---

## Estructura del proyecto

```
lib/
├── main.dart
├── app.dart                            # MaterialApp + router
├── core/
│   ├── constants.dart                  # HB revisada, factores actividad, splits macros, reglas frecuencia
│   ├── theme.dart                      # Light theme único
│   ├── result.dart                     # Result<T, E> sealed
│   └── providers.dart                  # Providers Riverpod (repositorios + futures)
├── data/repositories/
│   ├── disclaimer_repository.dart
│   ├── profile_repository.dart
│   ├── plan_repository.dart
│   └── recipe_repository.dart          # Carga de assets/recipes.json + assets/ciqual.json
├── domain/
│   ├── enums.dart                      # Sexo, Actividad, Objetivo, Hueco, DiaSemana (+ extensions)
│   ├── models/
│   │   ├── user_profile.dart
│   │   ├── recipe.dart
│   │   └── weekly_plan.dart
│   └── services/
│       ├── tdee_calculator.dart        # Harris-Benedict revisada + targets por objetivo
│       └── plan_generator.dart         # Motor con backtracking + swap pass + validación
├── ui/
│   ├── disclaimer/disclaimer_page.dart
│   ├── onboarding/
│   │   ├── onboarding_controller.dart  # StateNotifier de los 6 datos
│   │   └── onboarding_page.dart        # PageView 6 steps
│   ├── menu/
│   │   ├── menu_page.dart              # Lista 7 cards + regenerar
│   │   └── widgets/day_card.dart
│   └── recipe/recipe_detail_page.dart
└── routing/router.dart                 # GoRouter + Splash decisor

assets/
├── recipes.json                        # 54 recetas curadas
└── ciqual.json                         # Subset CIQUAL 2025 (47 alimentos)

scripts/
└── build_recipes.py                    # Regenera recipes.json calculando macros desde ciqual.json

test/
├── tdee_calculator_test.dart           # 6 tests
└── plan_generator_test.dart            # 4 tests (AC-17, AC-26, AC-27..30)

doc/planning/
├── app_prd.md
└── app_spec.md
```

---

## Cómo arrancar

### Requisitos
- Flutter SDK ≥ 3.11 (canal stable)
- Xcode (para iOS) y/o Android Studio (para Android)
- CocoaPods (para iOS)

### Setup
```bash
flutter pub get
cd ios && pod install && cd ..
```

### Lanzar en simulador
```bash
# Listar dispositivos disponibles
flutter devices

# Lanzar en el simulador o dispositivo activo
flutter run
```

### Tests
```bash
flutter test
```

### Análisis estático
```bash
flutter analyze
```

### Regenerar el catálogo de recetas
Si tocas `scripts/build_recipes.py` (añades recetas o cambias ingredientes), regenera `assets/recipes.json` con macros recalculados:

```bash
python3 scripts/build_recipes.py
```

---

## Reglas de negocio implementadas

### Cálculo de targets nutricionales (`tdee_calculator.dart`)

- **TMB**: Harris-Benedict revisada (Roza-Shizgal 1984), diferenciada por sexo.
- **TDEE**: TMB × factor de actividad (5 niveles: 1.2 / 1.375 / 1.55 / 1.725 / 1.9).
- **Ajuste calórico por objetivo**: perder −500 kcal · mantener 0 · ganar +300 kcal.
- **Splits de macros**:
  - Perder: 40 % CHO / 30 % PRO / 30 % GRA
  - Mantener: 50 / 20 / 30
  - Ganar: 50 / 25 / 25

> Constantes centralizadas en [lib/core/constants.dart](lib/core/constants.dart). Marcadas para verificación bibliográfica formal.

### Motor de planificación (`plan_generator.dart`)

Algoritmo:
1. Para cada día (lunes → domingo), para cada hueco (desayuno → cena): coge candidatas compatibles, descarta las que romperían el `max` de alguna regla de frecuencia, ordena por menor uso semanal y elige top-K aleatorio.
2. Entre las top-K elige la que minimiza desviación de kcal/macros vs target proporcional al avance del día.
3. **Swap pass** para cumplir mínimos semanales (`pescado ≥3`, `legumbre ≥2`).
4. Validación final: si algún mínimo falla o algún día no tiene verdura en comida o cena → reintenta hasta 25 veces.
5. Si tras 25 intentos no hay solución → `ErrorMotor.sinSolucion`.

### Reglas de frecuencia semanal

| Categoría | Mínimo | Máximo |
|-----------|--------|--------|
| `pasta_no_integral` | 0 | 1 |
| `embutido_magro` | 0 | 2 |
| `pescado` (azul + blanco) | 3 | 7 |
| `legumbre` | 2 | 7 |
| `verdura` | 1 ingesta/día (en comida o cena) | — |

Editables como constantes en `lib/core/constants.dart` (AC-32).

---

## Catálogo de recetas

- **54 recetas** distribuidas:
  - 10 desayunos
  - 10 medias mañanas
  - 13 comidas
  - 10 meriendas
  - 12 cenas
- Cada receta tiene: id, nombre, huecos compatibles, categorías de frecuencia, ingredientes con cantidades en gramos, pasos numerados, y macros calculados (kcal/CHO/PRO/GRA).
- **Macros**: calculados consistentemente sumando `(cantidad_g × valor_per_100g / 100)` para cada ingrediente del subset CIQUAL.
- **Origen**: catálogo placeholder etiquetado como `"CIQUAL 2025 (subset placeholder)"`. **No es contenido editorial revisado por nutricionista** — el catálogo final es trabajo paralelo bloqueante para producción ([PRD §13](doc/planning/app_prd.md), riesgo "Inversión editorial subestimada").

---

## Regla dura del Product Owner

> **"NO TE INVENTES NADA"**

Aplica a recetas, ingredientes, macros, fórmulas, fuentes y datos. Toda receta debe tener trazabilidad a fuente verificable; todo macro debe venir de CIQUAL 2025. Si falta un dato, se omite o se documenta — **nunca** se rellena con generación de IA.

Ver [PRD §16](doc/planning/app_prd.md) para detalle.

---

## Privacidad y offline

- Cero datos del usuario salen del dispositivo.
- Sin SDKs de analítica de terceros.
- Sin red en MVP: la app es 100 % offline por construcción.
- Persistencia local: si el usuario desinstala la app, pierde todo (asumido en MVP).

---

## Limitaciones conocidas (asumidas en MVP)

- Sin filtros de alergenos / intolerancias / dietas vegetarianas.
- Sin edición de perfil ni recálculo: TDEE y macros se calculan **una sola vez** al finalizar onboarding.
- Sin lista de la compra.
- Sin "marcar como hecha" ni gamificación.
- Sin sincronización ni cuentas.
- Sin distribución en stores aún.

Ver [PRD §5.2](doc/planning/app_prd.md) para el Out-of-scope completo.

---

## Próximos pasos (no incluidos en este MVP)

1. Catálogo editorial real revisado por nutricionista, con CIQUAL 2025 verificado para cada ingrediente.
2. Cita bibliográfica formal de las constantes Harris-Benedict y factores de actividad en código.
3. Edición de perfil + recálculo de TDEE/macros.
4. Lista de la compra agregada por semana.
5. Filtros de alergenos / intolerancias.
6. Distribución en App Store / Play Store.

---

## Disclaimer

Esta app **no sustituye el consejo de un profesional sanitario**. No es apta para personas con alergias, intolerancias, condiciones médicas (diabetes, hipertensión severa, ERC, etc.), embarazadas, lactantes ni menores. Ver pantalla de disclaimer obligatoria en el primer arranque.
