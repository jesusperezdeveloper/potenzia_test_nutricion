# PRD: App de Nutrición — Menús Semanales Mediterráneos

> **Tipo**: PRD Feature (freeform, MVP)
> **Plataforma**: Flutter (Android + iOS)
> **Generado**: 2026-04-28
> **Idioma del producto y del documento**: español

---

## 1. Resumen

Aplicación móvil multiplataforma (Android + iOS, Flutter) que genera al usuario un **menú semanal de dieta mediterránea con realismo español**, ajustado a su **objetivo calórico diario** y a un **reparto de macronutrientes (CHO/PRO/GRA) variable según objetivo** (perder peso, mantener, ganar). El target calórico se calcula con la fórmula **Harris-Benedict revisada (Roza-Shizgal 1984)** ajustada por nivel de actividad.

La selección de recetas se realiza desde un **catálogo curado interno** redactado como contenido editorial propio. La IA **no inventa recetas**: solo combina elementos del catálogo respetando restricciones nutricionales y reglas de frecuencia. Los macros de cada receta se calculan **únicamente sobre la tabla CIQUAL 2025** (ANSES, Francia — licencia Etalab/CC-BY).

El MVP es deliberadamente austero: sin backend, sin cuentas, sin sincronización, sin filtros de alergenos, sin lista de la compra ni edición de perfil. El objetivo de esta primera versión es **montar rápido en ambas plataformas** y validar el núcleo del producto: generar y mostrar un menú semanal correcto.

---

## 2. Problema

Las apps de nutrición existentes adolecen de uno o varios de estos problemas:

- **Recetas inventadas o sin trazabilidad nutricional fiable** (LLMs generando contenido plausible pero no verificado).
- **Catálogos genéricos no adaptados al usuario español real** (proponen smoothies y bowls que nadie come en España).
- **Excesiva complejidad de onboarding** (decenas de campos antes de ver valor).
- **Doctrina mediterránea pura** sin cabida para hábitos reales (café con tostada, comer fuera, bocadillos).

La app aborda el problema entregando menús **fiables (CIQUAL), realistas (estilo español) y minimalistas (6 campos para empezar)**, dentro del marco de la dieta mediterránea reconocida (Fundación Dieta Mediterránea, SENC 2025/26, UNESCO).

---

## 3. Objetivo

Entregar un MVP que, con 6 datos del usuario, genere un menú semanal mediterráneo realista, calórica y macronutricionalmente adecuado a su objetivo, basado en un catálogo curado de ≥50 recetas con macros verificados.

---

## 4. Usuario Objetivo

**Adulto residente en España** que quiere mejorar su alimentación diaria sin convertirla en un proyecto. Conocimientos nutricionales básicos o nulos. Busca un menú **listo, equilibrado y que pueda cocinar** sin transformar su vida.

**Fuera del usuario objetivo del MVP**: personas con alergias, intolerancias, condiciones médicas (diabetes, hipertensión severa, ERC, etc.), embarazadas, lactantes, menores, deportistas de alto rendimiento, dietas vegetarianas / veganas / pescetarianas. Estos perfiles requieren funcionalidades fuera de alcance MVP.

---

## 5. Alcance

### 5.1 Incluye (MVP)

- Onboarding mínimo de 6 campos (sexo, edad, peso, altura, actividad, objetivo).
- Cálculo automático de TDEE (Harris-Benedict revisada) y split de macros por objetivo.
- Generación automática del menú semanal (7 días × 5 ingestas = 35 huecos) al finalizar onboarding.
- Visualización del menú semanal y detalle de cada receta (ingredientes con cantidades, pasos, kcal, macros).
- Botón único para regenerar la semana entera con confirmación simple.
- Disclaimer legal/médico mostrado durante el onboarding.
- Catálogo curado interno de ≥50 recetas mediterráneas con realismo español.
- Tabla nutricional CIQUAL 2025 embebida para cálculos.
- Persistencia local en el dispositivo del plan vigente y datos del usuario.

### 5.2 No incluye (Out of scope MVP)

- Backend, cuentas, login, autenticación.
- Sincronización entre dispositivos.
- Export / import de datos del usuario.
- Recuperación de datos (borrar la app implica perder todo, asumido).
- Filtros de alergenos, intolerancias o preferencias dietéticas (vegetariano, vegano, pescetariano).
- Regenerar un solo plato (solo se regenera la semana entera).
- Lista de la compra semanal.
- Marcar comida como hecha, registro de ingestas, analítica de uso.
- Edición de perfil / antropometría / objetivo desde ajustes.
- **Gestión de cambios**: TDEE y macros se calculan UNA SOLA VEZ al finalizar el onboarding y NO se actualizan dentro del MVP. Si el usuario cambia, debe desinstalar y reinstalar la app (perdiendo todo).
- Distribución en App Store / Play Store (a tratar después).
- Notificaciones, recordatorios, gamificación.
- Modo offline explícito (la app es 100 % offline por construcción del MVP, pero no se diseña experiencia "sin conexión" diferenciada).

---

## 6. User Stories y Use Cases

### US-01: Configurar mi perfil para recibir un plan a medida

> Como **adulto interesado en mejorar mi alimentación**, quiero **introducir mis datos antropométricos y mi objetivo**, para **que la app calcule mis necesidades energéticas y de macronutrientes**.

**Pantallas**: Onboarding (multistep), Disclaimer, Resumen del perfil calculado.
**Horas estimadas**: a verificar al implementar (estimación tentativa: 12–16 h).

#### UC-001: Aceptar disclaimer legal/médico
- **Actor**: usuario nuevo
- **Pantallas**: Disclaimer
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-01**: La primera vez que el usuario abre la app se muestra una pantalla con un disclaimer que indica explícitamente que la app **no es apta** para personas con alergias, intolerancias o condiciones médicas, que no sustituye el consejo de un profesional sanitario, y que los datos se almacenan únicamente en el dispositivo.
- [ ] **AC-02**: El disclaimer no se puede saltar: el botón "Continuar" solo se habilita tras marcar una checkbox "He leído y entiendo".
- [ ] **AC-03**: Una vez aceptado, el disclaimer no vuelve a mostrarse mientras la app esté instalada (se persiste en almacenamiento local).

#### UC-002: Introducir datos antropométricos y objetivo
- **Actor**: usuario nuevo
- **Pantallas**: Onboarding (multistep)
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-04**: El onboarding solicita exactamente 6 datos en este orden: sexo (hombre / mujer), edad (años), peso (kg, decimales permitidos con 1 decimal), altura (cm, entero), nivel de actividad (5 opciones excluyentes: sedentario / ligero / moderado / activo / muy activo), objetivo (3 opciones excluyentes: perder peso / mantener / ganar).
- [ ] **AC-05**: Los rangos válidos son: edad 18–99, peso 30,0–250,0 kg, altura 120–220 cm. Fuera de rango: el campo muestra error inline rojo y el botón "Siguiente" se deshabilita.
- [ ] **AC-06**: Las unidades son **únicamente métricas** (kg, cm). No se ofrece sistema imperial.
- [ ] **AC-07**: El usuario puede retroceder a pasos anteriores sin perder los datos ya introducidos.
- [ ] **AC-08**: Al pulsar "Finalizar" se persisten los 6 datos en almacenamiento local y se navega automáticamente a la pantalla de menú semanal con un plan ya generado.

#### UC-003: Calcular TDEE y reparto de macros
- **Actor**: sistema (motor de cálculo, sin UI propia)
- **Pantallas**: ninguna (cálculo en background al cerrar onboarding)
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-09**: El sistema calcula el TMB con la fórmula Harris-Benedict **revisada (Roza-Shizgal 1984)** diferenciada por sexo. Las constantes exactas están documentadas en código y citadas en comentarios con referencia a la publicación.
- [ ] **AC-10**: El TDEE se obtiene multiplicando el TMB por el factor de actividad correspondiente al nivel seleccionado: sedentario 1,2 / ligero 1,375 / moderado 1,55 / activo 1,725 / muy activo 1,9 (a verificar contra fuente bibliográfica al implementar).
- [ ] **AC-11**: El target calórico diario aplicado al plan se ajusta al objetivo: pérdida = TDEE − 500 kcal, mantenimiento = TDEE, ganancia = TDEE + 300 kcal (rangos a verificar al implementar; documentar fuente).
- [ ] **AC-12**: El split de macros por objetivo es: pérdida 40 % CHO / 30 % PRO / 30 % GRA · mantenimiento 50/20/30 · ganancia 50/25/25. Los gramos diarios objetivo se derivan del target calórico y se persisten junto al perfil.
- [ ] **AC-13**: Los valores calculados (kcal/día, g CHO, g PRO, g GRA) son consultables desde la pantalla del menú (al menos en una sección "Mi objetivo").

---

### US-02: Ver mi menú semanal generado

> Como **usuario con perfil calculado**, quiero **ver un menú semanal completo de 7 días**, para **saber qué comer cada día sin tener que pensarlo**.

**Pantallas**: Menú semanal (vista 7 días × 5 ingestas), Detalle de receta.
**Horas estimadas**: a verificar al implementar (estimación tentativa: 24–32 h).

#### UC-004: Visualizar el menú semanal
- **Actor**: usuario con perfil completo
- **Pantallas**: Menú semanal
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-14**: La pantalla muestra los 7 días de la semana (lunes a domingo) y, para cada día, las 5 ingestas en este orden: desayuno, media mañana, comida, merienda, cena.
- [ ] **AC-15**: Cada ingesta muestra al menos: nombre de la receta y kcal de la receta. Detalle completo se ve al pulsar.
- [ ] **AC-16**: Se muestra el **total kcal del día** y los **gramos totales de CHO/PRO/GRA del día** sumando las 5 ingestas, con desviación respecto al objetivo en porcentaje (ej. "1.987 kcal · −1,3 % vs objetivo").
- [ ] **AC-17**: El plan generado cumple, para cada día, una desviación absoluta menor o igual al **±10 %** respecto al target calórico y respecto a cada macro objetivo en gramos. Si el motor no encuentra combinación, prioriza target calórico y desvía macros, registrando un warning interno (a verificar al implementar la estrategia exacta de relajación).
- [ ] **AC-18**: La pantalla es navegable sin conexión a internet en cualquier momento.

#### UC-005: Ver detalle de una receta
- **Actor**: usuario
- **Pantallas**: Detalle de receta
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-19**: Al pulsar una ingesta del menú se navega a una pantalla de detalle que muestra: nombre, hueco asignado, lista de ingredientes con cantidades en gramos o unidades, pasos de preparación numerados, kcal totales y macros totales (g CHO / g PRO / g GRA) de la receta.
- [ ] **AC-20**: La pantalla incluye una referencia textual a la fuente del cálculo nutricional ("Macros calculados sobre CIQUAL 2025 — ANSES").
- [ ] **AC-21**: La pantalla tiene un botón "Volver" que regresa al menú semanal sin perder posición de scroll.

#### UC-006: Regenerar la semana entera
- **Actor**: usuario
- **Pantallas**: Menú semanal (con diálogo de confirmación)
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-22**: La pantalla del menú semanal incluye un botón visible "Regenerar semana".
- [ ] **AC-23**: Al pulsarlo aparece un diálogo de confirmación con texto explícito: "Se sustituirá tu plan actual por uno nuevo. ¿Continuar?". Botones "Cancelar" y "Regenerar".
- [ ] **AC-24**: Si el usuario confirma, el motor genera un nuevo plan respetando target kcal, split de macros y reglas de frecuencia, lo persiste en local sustituyendo al anterior, y refresca la pantalla.
- [ ] **AC-25**: No hay cooldown entre regeneraciones: el usuario puede regenerar tantas veces como quiera.
- [ ] **AC-26**: Si el motor no logra generar un plan que cumpla las restricciones (caso degenerado del catálogo), muestra un mensaje informativo y mantiene el plan anterior.

---

### US-03: Que el plan respete reglas dietéticas mediterráneas

> Como **usuario que confía en la app**, quiero **que el plan semanal cumpla pautas mediterráneas reconocidas**, para **no comer pasta cinco veces por semana ni saltarme el pescado**.

**Pantallas**: ninguna nueva (es un requisito que afecta al motor; se observa en US-02).
**Horas estimadas**: a verificar al implementar (parte del motor de US-02).

#### UC-007: Aplicar reglas de frecuencia semanal
- **Actor**: sistema (motor de planificación)
- **Pantallas**: ninguna
- **Estado**: backlog

**Acceptance Criteria**:
- [ ] **AC-27**: En cualquier plan semanal generado, **pasta no integral** aparece como máximo **1 vez** en los 35 huecos de la semana.
- [ ] **AC-28**: En cualquier plan semanal generado, recetas con **embutido magro** aparecen como máximo **2 veces** en la semana.
- [ ] **AC-29**: En cualquier plan semanal generado, recetas con **pescado (azul + blanco)** aparecen como mínimo **3 veces** en la semana.
- [ ] **AC-30**: En cualquier plan semanal generado, recetas con **legumbre** aparecen como mínimo **2 veces** en la semana.
- [ ] **AC-31**: En cualquier plan semanal generado, **al menos una ingesta de cada día (típicamente comida o cena)** contiene verdura u hortaliza. La regla no aplica a desayuno (a verificar al implementar el alcance exacto del hueco objetivo).
- [ ] **AC-32**: Las reglas de frecuencia son configurables en código (constantes nombradas), no hard-codeadas en la lógica del motor, para poder ajustarlas tras testing real sin reescribir el algoritmo.

---

## 7. Interacciones UI

### 7.1 Visualización de datos

| Dato | Volumen | Atributos visibles | Acciones por item |
|------|---------|-------------------|-------------------|
| Días de la semana | 7 | día, totales kcal/macros del día, 5 ingestas | tap día (scroll) |
| Ingestas (en menú) | 35 (5×7) | hueco, nombre receta, kcal | tap → detalle |
| Receta (en detalle) | 1 | nombre, ingredientes con cantidades, pasos numerados, kcal, macros, fuente | volver |
| Perfil del usuario | 1 | sexo, edad, peso, altura, actividad, objetivo, kcal/día, g CHO/PRO/GRA/día | (solo lectura, sin edición en MVP) |

### 7.2 Acciones del usuario

| Acción | UC asociado | Frecuencia | Criticidad | Requiere confirmación |
|--------|-------------|------------|------------|------------------------|
| Aceptar disclaimer | UC-001 | Una vez | Alta (legal) | Sí (checkbox) |
| Completar onboarding | UC-002 | Una vez | Alta (genera plan) | No |
| Ver menú semanal | UC-004 | Diaria/ocasional | Baja | No |
| Ver detalle de receta | UC-005 | Ocasional | Baja | No |
| Regenerar la semana | UC-006 | Ocasional | Media (sustituye plan) | Sí (diálogo) |

### 7.3 Selecciones / filtros

| Filtro | Opciones | Selección | Frecuencia |
|--------|----------|-----------|------------|
| Sexo (onboarding) | 2 | Única | Una vez |
| Nivel de actividad | 5 | Única | Una vez |
| Objetivo | 3 | Única | Una vez |

### 7.4 Formularios

| Formulario | UC asociado | Campos | Contexto |
|------------|-------------|--------|----------|
| Onboarding | UC-002 | 6 | Multistep dedicado, primera apertura |

---

## 8. Audiencia

> Sección incluida para alimentar VEG en `/plan` (Modo 1 o 2 según se decida).

### 8.1 Targets de la aplicación

App dirigida a adultos españoles que quieren comer mejor sin complicarse: ni dietas estrictas, ni nutricionistas en consulta, ni complicaciones de tracking diario. Quieren un menú listo, equilibrado y compatible con su rutina real.

### Target 1: Profesional urbano de 28–45 años

- **Perfil**: trabaja jornada completa, vive en ciudad, cocina algunos días entre semana y come fuera otros, nivel tecnológico medio-alto.
- **Contexto de uso**: domingo por la noche planificando la semana; lunes por la mañana revisando qué comer.
- **JTBD Racional**: tener un plan equilibrado sin perder tiempo decidiendo cada día.
- **JTBD Emocional**: dejar de sentir que "come mal" sin obsesionarse con la comida.
- **Referentes**: apps tipo Yuka, Lifesum, Mealime; webs estilo recetariodelvegano (sin ser vegano), Cookpad.
- **Expectativa visual**: limpia, calmada, tipografía legible, no estridente, **light mode**.

### Target 2: Adulto 45–60 con preocupación por salud

- **Perfil**: motivado por revisión médica reciente o por mejorar su forma física; menor afinidad tecnológica que Target 1; valora claridad sobre estética.
- **Contexto de uso**: en casa, con tiempo, semanalmente.
- **JTBD Racional**: comer mediterráneo "como dicen los médicos" sin tener que estudiarlo.
- **JTBD Emocional**: tranquilidad de "estar haciendo lo correcto" con respaldo nutricional.
- **Referentes**: webs institucionales (Fundación Dieta Mediterránea, SENC); apps no demasiado gamificadas.
- **Expectativa visual**: sobria, profesional, contraste alto, controles grandes.

### 8.2 ICPs para Landings

No aplica en MVP (no se contempla landing ni campaña de adquisición).

---

## 9. Requisitos No Funcionales (NFRs)

| NFR | Criterio | Medición |
|-----|----------|----------|
| Rendimiento — generación del plan | Generar un plan semanal completo en **≤ 2 s** en gama media (Android Pixel 5 / iPhone 11 o equivalente). | Cronometraje en código + test de integración. |
| Rendimiento — render del menú | Pantalla del menú semanal interactiva en **≤ 500 ms** desde tap. | Profiling Flutter DevTools. |
| Tamaño del binario | App + assets (catálogo + CIQUAL) **≤ 60 MB** en Android (APK split por arquitectura) y ≤ 80 MB en iOS. | Build size report. |
| Offline | 100 % funcional sin conexión a internet (no hay backend). | Test en modo avión. |
| Persistencia | Plan vigente + perfil sobreviven a cierres y reinicios del dispositivo. | Test de integración con kill + reabrir. |
| Privacidad | Cero datos del usuario salen del dispositivo. Sin SDKs de analítica de terceros en MVP. | Audit de dependencias. |
| Disclaimer legal | Disclaimer mostrado y registrado como aceptado antes de cualquier cálculo. | Test manual + AC-01/02/03. |
| Accesibilidad básica | Tamaños de tipografía respetan ajuste del sistema; contraste WCAG AA en textos principales. | Inspección manual + chequeo con herramientas Flutter. |
| Idioma | Toda la UI en español (es-ES). Sin opción de cambio de idioma en MVP. | Inspección manual. |

---

## 10. Arquitectura de alto nivel

> Decisiones cerradas. Detalles finos (paquete de DB local, gestión de estado, etc.) se deciden en `/plan`.

### 10.1 Capas

```
┌─────────────────────────────────────────┐
│  UI (Flutter)                           │
│   - Onboarding · Menú · Detalle receta  │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  Lógica de aplicación / motor           │
│   - Cálculo TDEE + macros               │
│   - Motor de planificación semanal      │
│   - Reglas de frecuencia                │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  Persistencia local                     │
│   - Perfil · Plan vigente · Estado UI   │
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│  Assets embebidos (read-only)           │
│   - Catálogo de recetas                 │
│   - Tabla CIQUAL 2025                   │
└─────────────────────────────────────────┘
```

### 10.2 Decisiones técnicas

- **Frontend**: Flutter, una sola base de código para Android e iOS.
- **DB local**: a decidir en `/plan` entre SQLite (sqflite/drift) o solución NoSQL embebida (Isar/Hive). Recomendación tentativa: drift por encajar bien con el modelo relacional recetas-ingredientes.
- **Gestión de estado**: a decidir en `/plan`. Sin preferencia explícita del PO.
- **Sin red**: la app no realiza peticiones HTTP en MVP.
- **Sin SDKs de terceros que recojan datos** (Firebase Analytics, Crashlytics, etc.) en MVP.

---

## 11. Modelo de datos local

> Esquema lógico. Mapeo a SQL/NoSQL se decide en `/plan`.

### 11.1 Entidades

**`UserProfile`** (registro único)
- `sexo`: enum {hombre, mujer}
- `edad_anios`: int
- `peso_kg`: decimal(4,1)
- `altura_cm`: int
- `nivel_actividad`: enum {sedentario, ligero, moderado, activo, muy_activo}
- `objetivo`: enum {perder, mantener, ganar}
- `tdee_kcal`: int (calculado)
- `target_kcal_dia`: int (calculado, ajustado por objetivo)
- `target_g_cho_dia` / `target_g_pro_dia` / `target_g_gra_dia`: int
- `disclaimer_aceptado_en`: timestamp

**`Recipe`** (catálogo, read-only desde assets, ≥50 registros)
- `id`: string
- `nombre`: string
- `huecos_compatibles`: set<{desayuno, media_manana, comida, merienda, cena}>
- `kcal`, `g_cho`, `g_pro`, `g_gra`: numeric (calculados sobre CIQUAL)
- `categorias_frecuencia`: set<string> (p. ej. `pasta_no_integral`, `embutido_magro`, `pescado_azul`, `pescado_blanco`, `legumbre`, `verdura`)
- `pasos`: list<string> (instrucciones numeradas)
- `fuente_macros`: string (referencia CIQUAL 2025)

**`RecipeIngredient`** (relación M:N receta ↔ ingrediente)
- `recipe_id`: FK → Recipe
- `ciqual_food_id`: FK → CiqualFood
- `cantidad_g`: decimal (puede expresarse en unidades en UI con metadata)
- `cantidad_label`: string (display: "1 cda", "1 unidad", etc.)

**`CiqualFood`** (tabla nutricional embebida, read-only desde assets)
- `ciqual_id`: string (id oficial CIQUAL)
- `nombre_es`: string (traducido / mapeado)
- `kcal_100g`, `cho_g_100g`, `pro_g_100g`, `gra_g_100g`: numeric
- Otros nutrientes opcionales (a definir alcance al construir asset).

**`WeeklyPlan`** (registro único, plan vigente)
- `generado_en`: timestamp
- `target_kcal_dia` / `targets_macros`: snapshot del momento de generación
- `dias`: list<DayPlan> de tamaño 7

**`DayPlan`**
- `dia_semana`: enum {lunes…domingo}
- `ingestas`: map<hueco, recipe_id> (5 entradas)
- `kcal_totales` / `cho_g_totales` / `pro_g_totales` / `gra_g_totales`: numeric (cacheado)

### 11.2 Datos read-only embebidos

- **Catálogo de recetas (`Recipe` + `RecipeIngredient`)**: empaquetados como asset (JSON o SQLite precompilado) y cargados al primer arranque.
- **Tabla CIQUAL (`CiqualFood`)**: subset de CIQUAL 2025 con los ingredientes utilizados en el catálogo MVP. No se incluye CIQUAL completo para minimizar tamaño del binario.

---

## 12. Motor de planificación

### 12.1 Inputs

- `target_kcal_dia` y `targets_macros_g_dia` del `UserProfile`.
- Catálogo `Recipe` filtrado por hueco y categoría.
- Reglas de frecuencia (constantes nombradas en código).

### 12.2 Restricciones

**Duras (no relajables)**:
- Cada hueco diario debe estar cubierto.
- Ninguna receta del plan está fuera del catálogo.
- Reglas de frecuencia semanales (AC-27 a AC-31).

**Blandas (objetivo de optimización)**:
- Desviación de kcal del día ≤ ±10 % vs target.
- Desviación de cada macro (g) del día ≤ ±10 % vs target.
- Variedad: minimizar repetición de la misma receta dentro de la semana; evitar repetir el mismo hueco el día inmediatamente siguiente cuando sea posible.

### 12.3 Algoritmo (alto nivel — detalle en `/plan`)

Estrategia tentativa, a verificar/elegir al implementar:

1. **Filtrado por hueco**: para cada uno de los 35 huecos, identificar candidatos de `Recipe` cuyo `huecos_compatibles` contenga el hueco.
2. **Búsqueda con backtracking + heurística greedy**: ir colocando recetas hueco a hueco, descartando las que violarían reglas de frecuencia ya parcialmente acumuladas, y eligiendo la candidata que minimiza desviación de macros del día parcial.
3. **Verificación de cuotas mínimas semanales** (pescado ≥3, legumbres ≥2): si al llegar al final de la semana no se cumplen, hacer pasada de reemplazo intentando intercambiar recetas en huecos compatibles.
4. **Si falla**: relajar la restricción de variedad antes que las de frecuencia mediterránea (AC-26 cubre el peor caso).

### 12.4 Determinismo y aleatoriedad

- Cada llamada a "Regenerar semana" debe producir un plan **distinto** del anterior con probabilidad alta (a verificar al implementar la fuente de aleatoriedad y la diversidad).
- El plan se persiste; cerrar y reabrir la app no regenera.

### 12.5 Cálculo de macros por receta

- Se calcula al **construir el asset del catálogo** (no en runtime), sumando para cada `RecipeIngredient`: `cantidad_g × valor_per_100g / 100` para kcal/CHO/PRO/GRA.
- Los valores por 100 g vienen exclusivamente de **CIQUAL 2025** (ANSES). Quedan **excluidas** USDA FoodData Central, BEDCA, Open Food Facts y cualquier otra fuente.
- Cada ingrediente del catálogo tiene su `ciqual_id` documentado para trazabilidad.

---

## 13. Catálogo de recetas

### 13.1 Tamaño y distribución

- **Mínimo MVP**: 50 recetas totales.
- **Distribución mínima por hueco**:
  - ≥10 desayunos
  - ≥10 medias mañanas
  - ≥10 comidas
  - ≥10 meriendas
  - ≥10 cenas
- Una receta puede ser compatible con varios huecos (ej. ensalada de garbanzos sirve comida y cena).

### 13.2 Origen del contenido

- **Redacción editorial propia**, idealmente revisada por nutricionista colaborador.
- **No se utilizan**: APIs externas (Edamam, Spoonacular, Nutritionix) ni datasets de terceros (RecipeNLG, Recipe1M+) — sus términos lo prohíben o son no comerciales.
- **Marco doctrinal a citar** (sin extraer datos): Fundación Dieta Mediterránea, SENC Guías Alimentarias 2025/26, UNESCO Mediterranean Diet (2013).

### 13.3 Guía editorial "realismo español"

**Permitido (núcleo)**:
- Café + tostada con AOVE y tomate.
- Yogur natural + fruta.
- Bocadillos integrales con proteína magra.
- Comer fuera con plato del día equilibrado (ensalada + pescado o pollo a la plancha).

**Permitido con frecuencia limitada** (ver AC-27 y AC-28):
- Embutidos magros.
- Pasta no integral.
- Postres caseros mediterráneos (yogur con miel, fruta).

**Excluido del catálogo**:
- Bollería industrial.
- Ultraprocesados.
- Fritos no tradicionales.
- Refrescos azucarados.

### 13.4 Estructura de cada receta

- `id`, `nombre` (en español).
- `huecos_compatibles` (uno o varios).
- `categorias_frecuencia` (etiquetado para reglas: `pasta_no_integral`, `embutido_magro`, `pescado_azul`, `pescado_blanco`, `legumbre`, `verdura`, etc.).
- Ingredientes con cantidades (gramos y/o unidades) referenciando CIQUAL.
- Pasos numerados (3–8 pasos típico).
- Macros calculados (kcal, CHO g, PRO g, GRA g).
- Referencia a `CIQUAL 2025` como fuente de macros.

---

## 14. Riesgos

| Riesgo | Probabilidad | Impacto | Mitigación |
|--------|-------------|---------|------------|
| **Sin filtros de alergenos** → la app no es apta para celíacos / intolerantes / alérgicos. | Alta | Alto (legal y de salud) | Disclaimer obligatorio en onboarding (UC-001), texto explícito en metadata y store description cuando se publique. |
| **Plan estático** → si el usuario cambia de peso/objetivo/edad, el plan no se ajusta dentro del MVP. | Media | Medio (UX) | Aceptado por el PO. Documentar en disclaimer/ayuda; abordar en versiones posteriores (edición de perfil + recálculo). |
| **Catálogo embebido** → actualizar recetas requerirá nueva versión cuando se aborde el despliegue. | Alta | Bajo en MVP, medio en producción | Aceptado en MVP. Diseñar la carga del catálogo desde asset de forma que un futuro modo "catálogo dinámico" sea un reemplazo localizado. |
| **CIQUAL único** → ingredientes muy ibéricos (jamón ibérico, gulas, etc.) podrían no estar en CIQUAL. | Media | Medio (cobertura del catálogo) | Resolver con equivalencias documentadas (ej. lomo ibérico ≈ "porc filet, cuit"). Si el desfase es relevante, omitir la receta en MVP. |
| **Retención baja en MVP** → al ser uso ocasional, la frecuencia de uso será baja. | Alta | Medio (negocio) | Tradeoff aceptado conscientemente por el PO. Métrica de retención no se mide en MVP (no hay analítica). |
| **Dificultad de generar 7 días sin repetir con solo 50 recetas** | Media | Medio (calidad percibida) | Distribución mínima ≥10 por hueco mitiga el problema. Si se observa repetición evidente en QA, ampliar catálogo antes de release. |
| **Inversión editorial subestimada** → 50 recetas con macros calculados es trabajo no trivial. | Alta | Alto (cronograma) | Reconocido en el PRD: el catálogo es **trabajo editorial humano**, no un asset gratis. Planificar tiempo y recurso (nutricionista colaborador) en `/plan`. |
| **Determinismo del motor** → "regenerar" podría devolver planes muy parecidos si el catálogo es pequeño. | Media | Bajo | Diseñar la heurística con seed aleatoria + diversidad explícita al regenerar. A verificar al implementar. |
| **Tamaño del binario** → CIQUAL completo es grande (~3.500 alimentos). | Baja | Bajo | Embeber solo el subset usado por el catálogo MVP, no la tabla completa. |

---

## 15. Dependencias y supuestos

### 15.1 Dependencias

- **Tabla CIQUAL 2025** descargada de fuente oficial (ANSES, licencia Etalab/CC-BY) y transformada a formato consumible.
- **Catálogo editorial propio** (≥50 recetas) listo antes de release del MVP. Esfuerzo editorial = bloqueante.
- **Flutter SDK** compatible con Android e iOS (versión a fijar en `/plan`).
- Disponibilidad de un nutricionista colaborador para revisar el catálogo (recomendado, no obligatorio para el MVP técnico, pero crítico para la fiabilidad nutricional).

### 15.2 Supuestos

- El usuario tiene un dispositivo Android o iOS reciente (≤ 5 años).
- El usuario está dispuesto a introducir 6 datos iniciales antes de ver valor.
- El usuario sabe leer una receta básica y cocinar a nivel principiante.
- El usuario acepta no tener login ni recuperación de datos en esta versión.
- La fuente CIQUAL es y seguirá siendo accesible bajo licencia Etalab/CC-BY durante el ciclo del MVP.

### 15.3 A verificar al implementar

- Constantes exactas de Harris-Benedict revisada (Roza-Shizgal 1984) — citar publicación en código.
- Factores de actividad (1,2 / 1,375 / 1,55 / 1,725 / 1,9) — verificar contra fuente bibliográfica reconocida.
- Ajuste calórico por objetivo (−500 / 0 / +300 kcal sugeridos) — verificar y documentar fuente.
- Regla de "verdura ≥1 ingesta/día": qué huecos cuentan (probable: comida o cena).
- Estrategia exacta de relajación de restricciones cuando el motor no encuentra solución.
- Paquete de DB local (drift vs Isar vs Hive).
- Estrategia de aleatoriedad / diversidad al regenerar.

---

## 16. Regla dura del Product Owner

> **"NO TE INVENTES NADA"**

Aplica a recetas, ingredientes, macros, fórmulas, fuentes y datos. Toda receta debe tener trazabilidad a fuente verificable; todo macro debe venir de CIQUAL 2025. Si falta un dato, se omite o se documenta — **nunca** se rellena con generación de IA.

Esta regla:

- Excluye usar LLMs para sintetizar recetas o estimar macros.
- Excluye datos "plausibles" no verificados.
- Obliga a citar fuente en código cuando se introducen constantes científicas.
- Obliga a marcar como "a verificar al implementar" cualquier valor que no esté firmado por una fuente.

---

## 17. Criterios de Aceptación (consolidado)

### 17.1 Funcionales

- [ ] **AC-01**: Disclaimer mostrado en primer arranque, contenido explícito sobre no-aptitud para alergias/intolerancias/condiciones médicas.
- [ ] **AC-02**: Disclaimer no se puede saltar; checkbox obligatorio.
- [ ] **AC-03**: Disclaimer no reaparece tras aceptarse.
- [ ] **AC-04**: Onboarding solicita los 6 datos en el orden especificado.
- [ ] **AC-05**: Validaciones de rango (edad 18–99, peso 30,0–250,0 kg, altura 120–220 cm) con error inline rojo.
- [ ] **AC-06**: Solo sistema métrico.
- [ ] **AC-07**: Navegación atrás del onboarding sin pérdida de datos.
- [ ] **AC-08**: Persistencia de los 6 datos al finalizar y navegación al menú.
- [ ] **AC-09**: TMB calculado con Harris-Benedict revisada por sexo, constantes documentadas y citadas.
- [ ] **AC-10**: TDEE = TMB × factor de actividad (5 niveles: 1,2/1,375/1,55/1,725/1,9).
- [ ] **AC-11**: Target kcal/día ajustado por objetivo (perder −500 / mantener 0 / ganar +300, a verificar).
- [ ] **AC-12**: Splits de macros por objetivo (40/30/30 · 50/20/30 · 50/25/25 CHO/PRO/GRA), gramos derivados y persistidos.
- [ ] **AC-13**: Valores calculados consultables desde una sección "Mi objetivo" en el menú.
- [ ] **AC-14**: Pantalla del menú muestra 7 días × 5 ingestas en orden definido.
- [ ] **AC-15**: Cada ingesta muestra al menos nombre y kcal.
- [ ] **AC-16**: Totales kcal y macros por día con desviación porcentual respecto al objetivo.
- [ ] **AC-17**: Plan respeta desviación absoluta ≤ ±10 % en kcal y cada macro por día.
- [ ] **AC-18**: Pantalla 100 % offline.
- [ ] **AC-19**: Detalle de receta con ingredientes/cantidades, pasos numerados, kcal y macros.
- [ ] **AC-20**: Referencia textual a CIQUAL 2025 como fuente.
- [ ] **AC-21**: Botón "Volver" mantiene posición de scroll.
- [ ] **AC-22**: Botón "Regenerar semana" visible en el menú.
- [ ] **AC-23**: Diálogo de confirmación con texto y botones especificados.
- [ ] **AC-24**: Regeneración crea nuevo plan, persiste y refresca.
- [ ] **AC-25**: Sin cooldown entre regeneraciones.
- [ ] **AC-26**: Si motor falla, mensaje informativo y plan anterior intacto.
- [ ] **AC-27**: Pasta no integral ≤ 1 vez/semana.
- [ ] **AC-28**: Embutidos magros ≤ 2 veces/semana.
- [ ] **AC-29**: Pescado (azul + blanco) ≥ 3 veces/semana.
- [ ] **AC-30**: Legumbres ≥ 2 veces/semana.
- [ ] **AC-31**: Verdura/hortaliza en al menos 1 ingesta de cada día (alcance de hueco a verificar).
- [ ] **AC-32**: Reglas de frecuencia configurables como constantes nombradas, no hard-coded.

### 17.2 Técnicos (no validados por gate funcional)

- [ ] Proyecto compila sin errores en Android e iOS.
- [ ] Tests unitarios para motor de cálculo (TDEE, macros) con casos representativos.
- [ ] Tests del motor de planificación verificando AC-17 y AC-27 a AC-31 sobre conjuntos de catálogos sintéticos.
- [ ] Cobertura de tests ≥ 70 % en lógica de cálculo y motor (objetivo MVP; el 85 % estándar puede no ser realista en un MVP que es 60 % UI).

---

## 18. Definition Quality Gate (autoevaluación)

| AC-XX | UC | Especificidad | Medibilidad | Testabilidad | Veredicto |
|-------|------|---------------|-------------|--------------|-----------|
| AC-01 | UC-001 | 2 | 2 | 2 | OK |
| AC-02 | UC-001 | 2 | 2 | 2 | OK |
| AC-03 | UC-001 | 2 | 2 | 2 | OK |
| AC-04 | UC-002 | 2 | 2 | 2 | OK |
| AC-05 | UC-002 | 2 | 2 | 2 | OK |
| AC-06 | UC-002 | 2 | 2 | 2 | OK |
| AC-07 | UC-002 | 2 | 1 | 2 | OK |
| AC-08 | UC-002 | 2 | 2 | 2 | OK |
| AC-09 | UC-003 | 2 | 1 | 2 | OK (pendiente verificar constantes en `/plan`) |
| AC-10 | UC-003 | 2 | 2 | 2 | OK |
| AC-11 | UC-003 | 1 | 2 | 2 | OK (a verificar fuente) |
| AC-12 | UC-003 | 2 | 2 | 2 | OK |
| AC-13 | UC-003 | 2 | 2 | 2 | OK |
| AC-14 | UC-004 | 2 | 2 | 2 | OK |
| AC-15 | UC-004 | 2 | 2 | 2 | OK |
| AC-16 | UC-004 | 2 | 2 | 2 | OK |
| AC-17 | UC-004 | 2 | 2 | 2 | OK |
| AC-18 | UC-004 | 2 | 2 | 2 | OK |
| AC-19 | UC-005 | 2 | 2 | 2 | OK |
| AC-20 | UC-005 | 2 | 2 | 2 | OK |
| AC-21 | UC-005 | 2 | 1 | 2 | OK |
| AC-22 | UC-006 | 2 | 2 | 2 | OK |
| AC-23 | UC-006 | 2 | 2 | 2 | OK |
| AC-24 | UC-006 | 2 | 2 | 2 | OK |
| AC-25 | UC-006 | 2 | 2 | 2 | OK |
| AC-26 | UC-006 | 2 | 1 | 2 | OK |
| AC-27 | UC-007 | 2 | 2 | 2 | OK |
| AC-28 | UC-007 | 2 | 2 | 2 | OK |
| AC-29 | UC-007 | 2 | 2 | 2 | OK |
| AC-30 | UC-007 | 2 | 2 | 2 | OK |
| AC-31 | UC-007 | 1 | 2 | 1 | OK con observación (alcance de hueco a fijar al implementar) |
| AC-32 | UC-007 | 2 | 1 | 2 | OK |

**Cobertura UC**: 7 UC / 32 AC = 4,57 AC por UC. Todos los UC tienen ≥1 AC.

**Promedio aproximado**: 1,9 / 2,0 → **APROBADO**.

**VEG Readiness**: ENABLED (Modo 2 — 2 targets definidos sin ICPs detallados).

---

## 19. Estado del documento

- **Prioridad**: high
- **Complejidad**: Media (MVP acotado, pero el catálogo editorial y el motor con restricciones añaden complejidad real).
- **Origen**: sesión interactiva del 2026-04-28 con el Product Owner. Decisiones consolidadas en memoria del proyecto.
- **Siguiente paso recomendado**: `/plan` para producir plan técnico, mapping a agentes, decisión de paquete de DB local y diseños Stitch (si se opta por VEG).

---

*Documento generado el 2026-04-28.*
