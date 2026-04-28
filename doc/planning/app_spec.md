# App Spec — MVP Nutrición (Flutter)

> Compañero técnico de [app_prd.md](app_prd.md). Mínimo viable para arrancar a programar.
> Stack y alcance ya cerrados en el PRD. Aquí solo decisiones de "cómo".

---

## 1. Stack

- **Flutter** (canal stable, SDK Dart 3.x).
- **DB local**: `drift` (SQLite tipado, encaja con modelo relacional recetas-ingredientes).
- **Estado**: `flutter_riverpod` (simple, suficiente para el alcance).
- **Navegación**: `go_router`.
- **Persistencia clave-valor** (flag de disclaimer): `shared_preferences`.
- **Assets embebidos**: JSON inicial → drift en primer arranque.
- **Tests**: `flutter_test` + `mocktail`.

Sin Firebase, sin analítica, sin backend.

---

## 2. Estructura de carpetas

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + router
├── core/
│   ├── constants.dart                # factores actividad, splits macros, reglas frecuencia
│   ├── theme.dart                    # light theme único
│   └── result.dart                   # Result<T, E> para motor
├── data/
│   ├── db/
│   │   ├── database.dart             # drift database
│   │   ├── tables.dart               # schemas
│   │   └── seed.dart                 # carga inicial desde assets
│   └── repositories/
│       ├── profile_repository.dart
│       ├── recipe_repository.dart
│       └── plan_repository.dart
├── domain/
│   ├── models/                       # UserProfile, Recipe, Ingredient, WeeklyPlan, DayPlan
│   ├── enums.dart                    # Sexo, Actividad, Objetivo, Hueco, CategoriaFrecuencia
│   └── services/
│       ├── tdee_calculator.dart      # Harris-Benedict revisada + factores actividad
│       └── plan_generator.dart       # motor (ver §6)
├── ui/
│   ├── disclaimer/disclaimer_page.dart
│   ├── onboarding/                   # 6 steps
│   │   ├── onboarding_controller.dart
│   │   └── steps/                    # sexo, edad, peso, altura, actividad, objetivo
│   ├── menu/
│   │   ├── menu_page.dart            # 7 días × 5 ingestas + totales
│   │   └── widgets/day_card.dart
│   └── recipe/recipe_detail_page.dart
└── routing/router.dart

assets/
├── recipes.json                      # ≥50 recetas curadas
└── ciqual.json                       # subset CIQUAL 2025 (solo ingredientes usados)

test/
├── tdee_calculator_test.dart
├── plan_generator_test.dart          # AC-17, AC-27..AC-31
└── repositories_test.dart
```

---

## 3. Esquema DB (drift)

```dart
// tablas (resumen)

UserProfiles:               // singleton row (id=1)
  id INT PK, sexo TEXT, edad INT, pesoKg REAL, alturaCm INT,
  actividad TEXT, objetivo TEXT,
  tdeeKcal INT, targetKcalDia INT,
  targetGCho INT, targetGPro INT, targetGGra INT,
  disclaimerAceptadoEn DATETIME

Recipes:
  id TEXT PK, nombre TEXT, kcal REAL, gCho REAL, gPro REAL, gGra REAL,
  pasos TEXT (JSON list), fuenteMacros TEXT

RecipeHuecos:               // M:N receta-hueco
  recipeId TEXT FK, hueco TEXT
  PRIMARY KEY (recipeId, hueco)

RecipeCategorias:           // M:N receta-categoría frecuencia
  recipeId TEXT FK, categoria TEXT
  PRIMARY KEY (recipeId, categoria)

RecipeIngredients:
  id INT PK AUTOINC, recipeId TEXT FK, ciqualId TEXT,
  cantidadG REAL, cantidadLabel TEXT

CiqualFoods:
  ciqualId TEXT PK, nombreEs TEXT,
  kcal100g REAL, cho100g REAL, pro100g REAL, gra100g REAL

WeeklyPlans:                // singleton row (id=1)
  id INT PK, generadoEn DATETIME,
  targetKcalDia INT, targetGCho INT, targetGPro INT, targetGGra INT,
  diasJson TEXT             // [{dia: lunes, ingestas: {desayuno: recipeId, ...}, totales: {...}}, ...]
```

> Plan semanal se guarda como JSON en una sola fila por simplicidad (set único, sustituible). Recetas e ingredientes sí relacionales para queries del motor.

---

## 4. Constantes (`core/constants.dart`)

```dart
// Harris-Benedict revisada (Roza-Shizgal 1984) — verificar al implementar
double tmbHombre(double pesoKg, int alturaCm, int edad) =>
    88.362 + 13.397 * pesoKg + 4.799 * alturaCm - 5.677 * edad;
double tmbMujer(double pesoKg, int alturaCm, int edad) =>
    447.593 + 9.247 * pesoKg + 3.098 * alturaCm - 4.330 * edad;

const factoresActividad = {
  Actividad.sedentario: 1.2,
  Actividad.ligero: 1.375,
  Actividad.moderado: 1.55,
  Actividad.activo: 1.725,
  Actividad.muyActivo: 1.9,
};

const ajusteObjetivoKcal = {
  Objetivo.perder: -500,
  Objetivo.mantener: 0,
  Objetivo.ganar: 300,
};

const splitsMacros = {
  // (cho %, pro %, gra %)
  Objetivo.perder:    (0.40, 0.30, 0.30),
  Objetivo.mantener:  (0.50, 0.20, 0.30),
  Objetivo.ganar:     (0.50, 0.25, 0.25),
};

const reglasFrecuencia = {
  'pasta_no_integral': (max: 1, min: 0),
  'embutido_magro':    (max: 2, min: 0),
  'pescado':           (max: 7, min: 3),  // azul + blanco
  'legumbre':          (max: 7, min: 2),
};

const desviacionMaxKcal = 0.10;
const desviacionMaxMacro = 0.10;
```

> Factores y constantes marcados a verificar bibliográficamente en primera iteración. Citar fuente en comentario al confirmar.

---

## 5. Flujo de la app

```
Splash (decide ruta)
  ├── disclaimer no aceptado → /disclaimer → /onboarding → /menu
  ├── perfil incompleto       → /onboarding → /menu
  └── plan existente          → /menu
```

Pantallas:
- **/disclaimer** — texto + checkbox + botón continuar.
- **/onboarding** — `PageView` de 6 steps con barra de progreso. Atrás conserva datos.
- **/menu** — lista vertical de 7 cards (días). Cada card: 5 filas (ingestas) + footer con totales y desviación. Botón flotante "Regenerar semana".
- **/recipe/:id** — ingredientes (cantidades), pasos numerados, kcal/macros, footer "Macros calculados sobre CIQUAL 2025 — ANSES".

---

## 6. Motor de planificación (`plan_generator.dart`)

```
input:  UserProfile (targets), List<Recipe>, Random seed
output: WeeklyPlan o ErrorMotor

algoritmo:
  1. agrupar recetas por hueco
  2. para cada día (lun..dom):
       para cada hueco (desayuno, media, comida, merienda, cena):
         candidatas = recetas del hueco
                      filtradas por reglas de frecuencia ya acumuladas
         elegir candidata que minimice |kcal_día_parcial + kcal_candidata - target_día|
                                       (ponderado con desviación de macros)
         si no hay candidata → backtrack al hueco anterior
  3. validar cuotas mínimas semanales (pescado ≥3, legumbres ≥2)
       si no se cumplen → swap pass: intercambiar recetas en huecos compatibles
  4. validar desviaciones por día ≤ ±10 %
       si falla → relajar variedad antes que reglas mediterráneas
  5. si tras N intentos no hay solución → ErrorMotor.sinSolucion
```

Aleatoriedad: `Random` con seed = `DateTime.now().millisecondsSinceEpoch ^ planAnteriorHash` para que regenerar dé plan distinto.

Performance objetivo: ≤2 s en gama media. Con ~50 recetas y 35 huecos es trivial; el cuello será el backtracking si las restricciones se vuelven tight.

---

## 7. Carga inicial del catálogo

`SeedService` (en `data/db/seed.dart`):

1. Al primer arranque, si `Recipes` está vacía:
   - Leer `assets/ciqual.json` → insertar `CiqualFoods`.
   - Leer `assets/recipes.json` → insertar `Recipes`, `RecipeHuecos`, `RecipeCategorias`, `RecipeIngredients`.
2. Versionado: campo `schema_version` en `shared_preferences`. Si futura release sube versión → reseed.

Formato `recipes.json` (ejemplo):
```json
{
  "id": "r-001",
  "nombre": "Tostada con AOVE y tomate",
  "huecos": ["desayuno"],
  "categorias": [],
  "kcal": 320, "g_cho": 38, "g_pro": 8, "g_gra": 14,
  "ingredientes": [
    {"ciqual_id": "9410", "cantidad_g": 60, "label": "1 rebanada pan integral"},
    {"ciqual_id": "17270", "cantidad_g": 10, "label": "1 cda AOVE"},
    {"ciqual_id": "20047", "cantidad_g": 50, "label": "1/2 tomate maduro"}
  ],
  "pasos": ["Tostar el pan.", "Frotar tomate.", "Aliñar con AOVE."],
  "fuente_macros": "CIQUAL 2025"
}
```

---

## 8. Tests mínimos (lo que valida AC funcionales)

- `tdee_calculator_test.dart`:
  - 4 casos hombre/mujer × dos actividades → TMB y TDEE esperados.
  - Splits macros: dado kcal y objetivo, gramos correctos.
- `plan_generator_test.dart`:
  - AC-17: con catálogo sintético amplio, plan generado dentro ±10 %.
  - AC-27..AC-30: contar recetas por categoría sobre N planes generados.
  - AC-26: catálogo degenerado → devuelve `ErrorMotor.sinSolucion`.
- `repositories_test.dart`:
  - persistencia de perfil y plan (insert + read).

Cobertura objetivo: ≥70 % en `domain/services` y `core`. UI sin tests en MVP.

---

## 9. Roadmap de implementación (orden propuesto)

1. **Setup** — `flutter create`, dependencias, estructura de carpetas, theme light.
2. **DB + seed** — drift schema, JSON assets dummy (5 recetas para empezar).
3. **TDEE + macros** — `tdee_calculator` con tests verdes.
4. **Onboarding + disclaimer** — 6 steps, persistencia perfil.
5. **Motor de planificación** — backtracking básico, tests AC-17/AC-27..30.
6. **Pantalla menú** — render 7×5 + totales + regenerar.
7. **Detalle receta** — render ingredientes/pasos.
8. **Catálogo real** — sustituir JSON dummy por las ≥50 recetas curadas (trabajo editorial paralelo).
9. **QA pasada** — verificar AC del PRD uno a uno.

Con esto un dev arranca y entrega vertical-slice (disclaimer → onboarding → menú) en pocos días, dejando el catálogo y afinado del motor para iterar.

---

## 10. Pendientes a resolver durante la implementación

Lista corta, derivada del PRD §15.3:

- Confirmar constantes Harris-Benedict revisada (cita en código).
- Confirmar factores de actividad contra fuente.
- Decidir si "verdura ≥1/día" aplica a comida-o-cena (probable) o cualquier hueco.
- Estrategia de relajación cuando el motor falla (primero variedad, luego macros, nunca reglas mediterráneas).
- Tamaño real de `ciqual.json` tras filtrar al subset usado (target <2 MB).

---

*Spec mínima generada el 2026-04-28 a partir del PRD para arrancar implementación inmediata.*
