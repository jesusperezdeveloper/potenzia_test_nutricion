# App Spec — Nutrición (Flutter + Supabase)

> Compañero técnico de [app_prd.md](app_prd.md).
> El MVP del repo fue local-first. Esta versión migra a **producción sobre Supabase**, manteniendo offline-first con sync.
> Las secciones marcadas con `[v-prod]` se han reescrito para Supabase. Las marcadas `[v-mvp]` siguen reflejando el MVP local original — se irán migrando dimensión a dimensión.

---

## 1. Stack

### 1.1 Cliente Flutter `[v-prod]`

- **Flutter** (canal stable, SDK Dart 3.x).
- **Estado**: `flutter_riverpod` ^2.5.
- **Navegación**: `go_router` ^14.
- **Persistencia local**: `shared_preferences` (preferencias) + `sqflite` o `drift` (cola sync + caché de plan/recetas — a confirmar en Dimensión 2).
- **Cliente Supabase**: `supabase_flutter` (auth + Postgres + Realtime + Storage).
- **Tests**: `flutter_test` + `mocktail`.

### 1.2 Backend Supabase `[v-prod]`

- **Auth**: Supabase Auth (email + password).
- **DB**: Postgres con RLS por `user_id`.
- **Storage**: bucket privado con URLs firmadas (Dimensión 7).
- **Edge Functions** (Deno): para integraciones externas si las hay (Dimensión 6).
- **Entornos**: `dev` y `prod` (dos proyectos Supabase independientes; sin staging, sin branches-only).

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

---

## 11. Dimensión 1 · Identidad `[v-prod]`

> Reemplaza el modelo local-anónimo del MVP. La app pasa a requerir cuenta Supabase para acceder a su menú.

### 11.1 Proveedor y métodos

- **Proveedor**: Supabase Auth.
- **Métodos habilitados**: email + password únicamente.
- **Verificación de email**: obligatoria antes de dar acceso al menú. Hasta que el usuario haga clic en el link de confirmación, la app solo permite ver una pantalla de "verifica tu email" y reenviar.
- **Roles**: un único rol `user`. No hay admin/nutricionista en MVP de producción (puede añadirse después con `auth.users.app_metadata` o tabla `user_roles`).

### 11.2 Sesiones

- **Multi-dispositivo**: ilimitado (default de Supabase, refresh tokens en paralelo).
- **JWT**: lifetime 1 h, refresh token 7 días (default).
- **Persistencia local**: token guardado por `supabase_flutter` en almacenamiento seguro del dispositivo. App arranca en sesión si el token es válido o refrescable; cae a `/login` si no.
- **Offline**: si no hay red al arrancar, intentamos refresh con backoff. Si el token cacheado aún no expiró, la app sigue funcionando con la sesión local hasta que vuelva la red.

### 11.3 Recuperación de contraseña

- Flow estándar de Supabase: usuario pide reset → recibe email con magic link → link expira en **1 hora** → al pulsarlo abre la app (deep link) en pantalla de "nueva contraseña".

### 11.4 Migración del usuario MVP local existente

Cualquier usuario que ya tiene perfil/plan guardados en `SharedPreferences` (versión MVP) debe:

1. Al actualizar a la versión con auth, se le presenta pantalla de "crea tu cuenta para guardar tu progreso".
2. Tras signup + verificación de email, se ejecuta migración local→remoto: el perfil y el plan vigente del dispositivo se suben al backend asociados a su nuevo `user_id`.
3. Tras éxito de la migración, los datos locales se conservan también (offline-first), no se borran.
4. Si la migración falla, los datos locales se mantienen y la app reintenta en el siguiente arranque con red.

### 11.5 Cierre de cuenta (delete account)

- Botón "Eliminar cuenta" en sección Perfil.
- Hard delete: borra registro de `auth.users` (cascada a tablas con `ON DELETE CASCADE`). Sin retención. Cumple requisito de App Store / Google Play.
- Requiere reautenticación con password en el momento (defensa contra dispositivo robado).

### 11.6 User Stories y Use Cases

#### US-ID-01 · Crear cuenta y verificar email

> Como **usuario nuevo**, quiero **registrarme con email y contraseña**, para **tener una cuenta donde se guarde mi perfil y mi plan**.

**UC-ID-001 · Signup con email + password**
- **AC-ID-01**: La pantalla de signup pide email + password (mínimo 8 caracteres, al menos una letra y un número).
- **AC-ID-02**: Al enviar, se llama a `supabase.auth.signUp`. Si el email ya existe, se muestra error específico "Este email ya tiene cuenta. Inicia sesión.".
- **AC-ID-03**: Tras signup exitoso, la app navega a pantalla "Verifica tu email". Hasta verificar, no se puede acceder a `/menu`.
- **AC-ID-04**: La pantalla de verificación incluye botón "Reenviar email" con cooldown de 60 s para evitar abuso.
- **AC-ID-05**: Cuando Supabase confirma la verificación, la app detecta el cambio (listener de auth) y permite avanzar al onboarding.

**UC-ID-002 · Login con email + password**
- **AC-ID-06**: La pantalla de login pide email + password. Errores: credenciales inválidas / cuenta no verificada / sin red.
- **AC-ID-07**: Tras login exitoso, si el perfil del usuario no existe en backend → onboarding; si existe → menu.
- **AC-ID-08**: La sesión persiste entre cierres de la app (token guardado en almacenamiento seguro).

#### US-ID-02 · Recuperar acceso si olvidé la contraseña

> Como **usuario que olvidó su contraseña**, quiero **recibir un link por email para resetearla**, para **no perder acceso a mi cuenta**.

**UC-ID-003 · Solicitar reset de contraseña**
- **AC-ID-09**: Desde login, link "Olvidé mi contraseña" abre pantalla con campo email + botón "Enviar".
- **AC-ID-10**: La app llama a `supabase.auth.resetPasswordForEmail` con `redirectTo` apuntando al deep link de la app.
- **AC-ID-11**: Por seguridad, la pantalla muestra siempre "Si existe una cuenta con ese email, recibirás un enlace" — no revela si el email está registrado o no.

**UC-ID-004 · Establecer nueva contraseña vía deep link**
- **AC-ID-12**: El email contiene un enlace que, al pulsarlo en móvil, abre la app en `/auth/reset` con el token de Supabase.
- **AC-ID-13**: La pantalla pide nueva contraseña (mismas reglas que signup) + confirmación.
- **AC-ID-14**: El enlace expira en 1 hora. Si está caducado, mostrar mensaje y permitir solicitar uno nuevo.

#### US-ID-03 · Migrar mi perfil local a la nube al crear cuenta

> Como **usuario del MVP local que se actualiza a la nueva versión**, quiero **conservar mi perfil y plan al crear cuenta**, para **no perder lo que ya configuré**.

**UC-ID-005 · Detectar datos locales pre-auth y proponer migración**
- **AC-ID-15**: Al arrancar la nueva versión sin sesión, si `ProfileRepository.get()` devuelve un perfil local, mostrar pantalla "Crea tu cuenta para guardar tu progreso" (en vez del login normal).
- **AC-ID-16**: La pantalla deja explícito qué se va a migrar (perfil, plan vigente).

**UC-ID-006 · Subir perfil + plan local tras signup**
- **AC-ID-17**: Tras verificación de email, la app llama a una función de migración que `INSERT` el perfil local en `profiles` y el plan vigente en `weekly_plans`, todos asociados al nuevo `auth.uid()`.
- **AC-ID-18**: Si la migración falla por red, los datos locales se conservan y se reintenta en el siguiente arranque con red. La app no bloquea acceso al menú: la sincronización es asíncrona.
- **AC-ID-19**: Tras éxito de la migración, se marca en `SharedPreferences` `migration_done=true` para no reintentar.

#### US-ID-04 · Eliminar mi cuenta y todos mis datos

> Como **usuario que ya no quiere usar la app**, quiero **eliminar mi cuenta y todos mis datos**, para **cumplir mi derecho al olvido (RGPD)**.

**UC-ID-007 · Eliminar cuenta desde Perfil**
- **AC-ID-20**: Pantalla Perfil incluye botón "Eliminar cuenta" en sección destacada (no oculta).
- **AC-ID-21**: Al pulsarlo, se pide reautenticación con la contraseña actual.
- **AC-ID-22**: Tras confirmar password, se muestra diálogo final: "Esta acción es irreversible. Se borrarán tu perfil, tu plan y tu cuenta. ¿Continuar?" con botones "Cancelar" / "Eliminar".
- **AC-ID-23**: Al confirmar, la app llama a una Edge Function `delete_account` (security-definer) que borra el usuario en `auth.users`; las tablas `profiles` y `weekly_plans` cascadean por FK `ON DELETE CASCADE`.
- **AC-ID-24**: Tras éxito, la app limpia `SharedPreferences`, cierra sesión y navega a `/login` con mensaje "Tu cuenta ha sido eliminada".

### 11.7 Modelo de tablas afectadas (preview — detallado en Dimensión 2)

```sql
-- auth.users — gestionado por Supabase
-- profiles
create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  sexo text not null,
  edad int not null,
  peso_kg numeric(4,1) not null,
  altura_cm int not null,
  actividad text not null,
  objetivo text not null,
  tdee_kcal int not null,
  target_kcal_dia int not null,
  target_g_cho int not null,
  target_g_pro int not null,
  target_g_gra int not null,
  disclaimer_aceptado_en timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
```

### 11.8 Pendientes para implementación

- Configurar redirect URLs de Supabase Auth para deep links iOS (universal links) y Android (app links).
- Decidir esquema del deep link (ej. `nutricion://auth/reset` vs `https://nutricion.app/auth/reset`).
- Plantillas de email (verificación, reset) en español.
- Política de contraseñas — confirmar reglas mínimas exactas en Supabase Dashboard.

---

*Sección Dimensión 1 añadida el 2026-05-14 como parte de la migración Spec Kit a producción Supabase.*

---

## 12. Dimensión 2 · Datos `[v-prod]`

> Migración del modelo "JSON en SharedPreferences" a Postgres con RLS, manteniendo cache local offline-first.

### 12.1 Topología de datos

| Dato | Backend | Cliente | Notas |
|---|---|---|---|
| `auth.users` | Supabase (gestionado) | token en almacenamiento seguro | Cubierto en Dimensión 1. |
| `profiles` | Postgres (`public.profiles`) | cache local (drift/sqflite) | 1:1 con `auth.users`. |
| `recipes` + relaciones | Postgres (`public.recipes`, `public.recipe_ingredients`, `public.recipe_huecos`, `public.recipe_categorias`) | cache local con timestamp de última sync | Catálogo curado, mutable desde admin. |
| `ciqual_foods` (subset usado) | embebido en `assets/ciqual.json` | siempre disponible | Garantiza offline para macros por ingrediente del catálogo MVP. |
| `ciqual_foods` (completo) | Postgres (`public.ciqual_foods`) | no cacheado | Para futuras ampliaciones de catálogo. |
| `weekly_plans` | Postgres (`public.weekly_plans`) | cache del vigente | Historial completo retenido en servidor (sin retención automática en MVP). |

### 12.2 Esquema Postgres

```sql
-- Perfil del usuario (1:1 con auth.users)
create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  sexo text not null check (sexo in ('hombre', 'mujer')),
  edad int not null check (edad between 18 and 99),
  peso_kg numeric(4,1) not null check (peso_kg between 30.0 and 250.0),
  altura_cm int not null check (altura_cm between 120 and 220),
  actividad text not null check (actividad in ('sedentario','ligero','moderado','activo','muy_activo')),
  objetivo text not null check (objetivo in ('perder','mantener','ganar')),
  tdee_kcal int not null,
  target_kcal_dia int not null,
  target_g_cho int not null,
  target_g_pro int not null,
  target_g_gra int not null,
  disclaimer_aceptado_en timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Catálogo de recetas (compartido entre usuarios, read-only desde cliente)
create table public.recipes (
  id text primary key,
  nombre text not null,
  kcal numeric not null,
  g_cho numeric not null,
  g_pro numeric not null,
  g_gra numeric not null,
  pasos jsonb not null,                 -- array de strings
  fuente_macros text not null default 'CIQUAL 2025',
  activo boolean not null default true, -- soft delete para retirar receta
  version int not null default 1,        -- incrementa en cada edit, para sync
  updated_at timestamptz not null default now()
);

create table public.recipe_huecos (
  recipe_id text references public.recipes(id) on delete cascade,
  hueco text not null check (hueco in ('desayuno','media_manana','comida','merienda','cena')),
  primary key (recipe_id, hueco)
);

create table public.recipe_categorias (
  recipe_id text references public.recipes(id) on delete cascade,
  categoria text not null,
  primary key (recipe_id, categoria)
);

create table public.recipe_ingredients (
  id bigserial primary key,
  recipe_id text not null references public.recipes(id) on delete cascade,
  ciqual_id text not null references public.ciqual_foods(ciqual_id),
  cantidad_g numeric not null,
  label text not null
);

-- CIQUAL — tabla nutricional (read-only desde cliente)
create table public.ciqual_foods (
  ciqual_id text primary key,
  nombre_es text not null,
  kcal_100g numeric not null,
  cho_100g numeric not null,
  pro_100g numeric not null,
  gra_100g numeric not null
);

-- Planes semanales — historial completo
create table public.weekly_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  generado_en timestamptz not null default now(),
  vigente boolean not null default true,
  target_kcal_dia int not null,
  target_g_cho int not null,
  target_g_pro int not null,
  target_g_gra int not null,
  dias jsonb not null,  -- [{dia, ingestas:{hueco:recipe_id}, kcal_totales, g_cho_totales, ...}, ...]
  created_at timestamptz not null default now()
);

-- Solo un plan vigente por usuario
create unique index ix_weekly_plans_vigente
  on public.weekly_plans (user_id)
  where vigente = true;
```

> **RLS, secretos y auditoría se detallan en Dimensión 5.** Aquí solo se define el shape.

### 12.3 Cache local + cola de sincronización

- **Driver local**: `drift` o `sqflite` (a confirmar al implementar; recomendación tentativa `drift` por tipado y migraciones).
- **Tablas locales**:
  - Espejo de `profiles` (single row), `recipes` + relaciones, `weekly_plans` (solo el vigente).
  - Tabla `sync_queue (id, op, payload_json, created_at, retries, last_error)` con operaciones pendientes (`upsert_profile`, `upsert_weekly_plan`, `delete_account`).
- **Política de sincronización**:
  - Catálogo (`recipes`): sync **pull** al arrancar si han pasado >24 h desde la última sync exitosa o si el usuario hace pull-to-refresh. Por `recipes.updated_at > last_sync_at`.
  - Perfil y plan vigente: sync **push** desde la cola al recuperar red; **pull** al login y tras inactividad >1 h.
  - Estrategia: **last-write-wins por `updated_at`**. Cliente envía `If-Match: updated_at`; si el servidor tiene un `updated_at` posterior, el cliente actualiza local con la versión del servidor y descarta su cambio (el usuario verá su edición revertida — aceptado como tradeoff).

### 12.4 Migraciones y versionado de schema

- **Backend**: migraciones SQL versionadas en `supabase/migrations/`. CI las aplica en orden contra `dev` y manualmente contra `prod`.
- **Cliente**: `schema_version` local registrado en `shared_preferences` (la constante ya existe en código pero no se usa; aquí se cablea). Si al arrancar la versión local < requerida, se ejecuta migración local (drift schema_version mechanism o reseed).
- **Backups**: diarios automáticos de Supabase (retención 7 días en plan free, 30 días en plan Pro). Confirmar plan en Dimensión 8.

### 12.5 User Stories y Use Cases

#### US-DATA-01 · Tener un catálogo de recetas actualizable sin nueva versión de app

> Como **product owner**, quiero **poder añadir o corregir recetas en backend sin publicar nueva versión de la app**, para **iterar el catálogo rápidamente tras feedback**.

**UC-DATA-001 · Sync incremental del catálogo**
- **AC-DA-01**: Al primer arranque tras login, la app descarga el catálogo completo desde `public.recipes` y sus relaciones, lo persiste en cache local y registra `recipes_last_sync_at`.
- **AC-DA-02**: En arranques posteriores, si han pasado >24 h desde `recipes_last_sync_at` o si el usuario hace pull-to-refresh, la app pide solo `recipes` con `updated_at > recipes_last_sync_at` y actualiza el cache.
- **AC-DA-03**: Si el sync falla (sin red, error servidor), la app sigue funcionando con el cache previo. No bloquea acceso al menú.
- **AC-DA-04**: Recetas con `activo = false` se eliminan del cache local en el siguiente sync.

#### US-DATA-02 · Que mi perfil esté en la nube y sobreviva a reinstalar

> Como **usuario que reinstala la app o cambia de dispositivo**, quiero **recuperar mi perfil al hacer login**, para **no rellenar el onboarding otra vez**.

**UC-DATA-002 · Persistir perfil en backend tras onboarding**
- **AC-DA-05**: Al finalizar onboarding (AC-08 del PRD), el perfil se guarda **primero** en cache local; luego se encola operación `upsert_profile` en `sync_queue`.
- **AC-DA-06**: La cola se procesa cada vez que la app detecta red disponible. El `INSERT/UPDATE` en `public.profiles` usa `ON CONFLICT (user_id) DO UPDATE` con check de `updated_at`.
- **AC-DA-07**: Si el servidor tiene un perfil con `updated_at` posterior, el cliente actualiza local con la versión servidor (last-write-wins) y la operación local se descarta. Se registra warning en log.

**UC-DATA-003 · Recuperar perfil al login en nuevo dispositivo**
- **AC-DA-08**: Tras login exitoso (AC-ID-07), si la cache local no tiene perfil, la app consulta `public.profiles` por `user_id = auth.uid()`.
- **AC-DA-09**: Si encuentra perfil → cache local + navega a `/menu`. Si no → navega a `/onboarding`.

#### US-DATA-03 · Conservar el historial de mis planes generados

> Como **usuario que regenera la semana varias veces**, quiero **que el sistema conserve mis planes anteriores**, para **poder consultarlos más tarde** (US a desarrollar UI en Dimensión 3).

**UC-DATA-004 · Insertar nuevo plan en historial y marcar vigente**
- **AC-DA-10**: Cuando el usuario regenera (AC-24 del PRD), la app:
  1. `UPDATE public.weekly_plans SET vigente = false WHERE user_id = auth.uid() AND vigente = true`
  2. `INSERT INTO public.weekly_plans (..., vigente = true)` con el nuevo plan.
- **AC-DA-11**: El índice único parcial `ix_weekly_plans_vigente` garantiza un único plan vigente por usuario.
- **AC-DA-12**: Sin retención automática en MVP — todos los planes se conservan en backend hasta que el usuario borre su cuenta.

#### US-DATA-04 · Mis cambios offline llegan al servidor cuando recupero conexión

> Como **usuario que regenera el plan o edita su perfil sin red**, quiero **que mis cambios se suban automáticamente al recuperar conexión**, para **no perder datos**.

**UC-DATA-005 · Cola de sincronización persistente**
- **AC-DA-13**: Toda mutación de `profile` o `weekly_plan` genera una entrada en `sync_queue` local antes de intentar enviar.
- **AC-DA-14**: La cola se procesa al detectar conexión (listener de connectivity_plus o equivalente) y al arrancar la app.
- **AC-DA-15**: Operaciones que fallan reintentan con backoff exponencial (1m, 5m, 30m, 2h, 24h). Tras 5 fallos consecutivos, la operación se marca como `failed` y se loggea sin bloquear nuevas operaciones.
- **AC-DA-16**: Si la app se cierra/crashea mientras procesa la cola, las operaciones pendientes sobreviven (SQLite persistente).

### 12.6 Pendientes para implementación

- Decidir entre `drift` y `sqflite` para cache local (recomendación: `drift` por tipado).
- Confirmar plan de Supabase (free vs Pro) para retención de backups en Dimensión 8.
- Diseñar el formato exacto del payload en `sync_queue` (versionado para tolerar cambios futuros).
- Migración manual del cliente MVP: las constantes `currentSchemaVersion` y `prefsSchemaVersion` que ya existían sin uso se cablean aquí — versión 1 = MVP local, versión 2 = formato post-Supabase.

---

*Sección Dimensión 2 añadida el 2026-05-14.*

---

## 13. Dimensión 3 · Pantallas y navegación `[v-prod]`

> Añade pantallas de auth, perfil con delete account, browsing del catálogo (tab Recetas) e historial de planes (dentro de Perfil). Mantiene patrón Riverpod + go_router.

### 13.1 Mapa de pantallas

```
/splash                         decide ruta inicial (sesión + perfil + plan)
/auth/login                     email + password + link a signup/reset
/auth/signup                    email + password + check disclaimer
/auth/verify-email              wait + reenviar (cooldown 60s)
/auth/reset-request             pedir email para reset
/auth/reset-confirm             nueva password (vía deep link)
/disclaimer                     se sigue mostrando si no fue aceptado pre-auth
/onboarding                     6 pasos (igual que MVP)
/menu                           tab principal — semana actual
/recipes                        tab — browse del catálogo cacheado
/recipes/:id                    detalle (compartido entre /menu y /recipes)
/profile                        tab — datos + historial + delete
/profile/history                lista de planes anteriores
/profile/history/:planId        detalle de plan pasado (read-only)
```

### 13.2 Bottom navigation

3 tabs: **Menú** · **Recetas** · **Perfil**. Las 3 implementadas en MVP prod.

### 13.3 Estado de sincronización (UI)

- Si `sync_queue` tiene operaciones pendientes con red activa, **no se muestra nada** (procesando rápido).
- Si pasa >10 s con la cola sin vaciarse o sin red, **banner discreto** en la parte superior: `"Cambios pendientes de sincronizar"`.
- Tap en el banner → bottom sheet con detalle (cuántas operaciones, último error, botón "Reintentar ahora").

### 13.4 User Stories y Use Cases

#### US-UI-01 · Navegar entre Menú, Recetas y Perfil

> Como **usuario autenticado**, quiero **moverme entre las secciones principales con un bottom nav**, para **acceder rápidamente a lo que necesito**.

**UC-UI-001 · Bottom navigation operativo en las 3 tabs**
- **AC-UI-01**: Las 3 tabs (Menú, Recetas, Perfil) están operativas. Tap en cualquier tab navega sin perder el stack de las demás.
- **AC-UI-02**: La tab activa se resalta con `AppColors.primary`. Las inactivas con `AppColors.textMuted`.
- **AC-UI-03**: Deep links externos (ej. desde notificaciones futuras) respetan la tab destino y mantienen el bottom nav visible.

#### US-UI-02 · Ver y buscar en el catálogo de recetas

> Como **usuario**, quiero **explorar el catálogo completo de recetas**, para **descubrir qué hay disponible más allá de mi plan actual**.

**UC-UI-002 · Tab Recetas con lista y búsqueda**
- **AC-UI-04**: La tab Recetas muestra una lista vertical scrollable de todas las recetas del cache local, ordenadas alfabéticamente.
- **AC-UI-05**: Cada item muestra: nombre, kcal, chips de huecos compatibles. Tap → `/recipes/:id`.
- **AC-UI-06**: Header con campo de búsqueda que filtra por substring case-insensitive sobre `nombre`.
- **AC-UI-07**: Si el cache está vacío (primer arranque sin red), mostrar empty state "Conéctate para descargar el catálogo".

#### US-UI-03 · Gestionar mi perfil y mi cuenta

> Como **usuario autenticado**, quiero **ver mis datos y poder eliminar mi cuenta**, para **tener control sobre mi información**.

**UC-UI-003 · Pantalla Perfil con datos calculados**
- **AC-UI-08**: La pantalla muestra: email, sexo, edad, peso, altura, actividad, objetivo, TDEE, target kcal/día, targets g CHO/PRO/GRA.
- **AC-UI-09**: Los datos antropométricos son read-only en MVP prod (igual que MVP local).
- **AC-UI-10**: Sección "Mi cuenta" con botones "Cerrar sesión" y "Eliminar cuenta" (este último ejecuta UC-ID-007 / AC-ID-20…24).

**UC-UI-004 · Historial de planes dentro de Perfil**
- **AC-UI-11**: Dentro de Perfil, sección "Mis planes anteriores" lista los `weekly_plans` del usuario ordenados por `generado_en DESC`, máximo 20 ítems con paginación.
- **AC-UI-12**: Cada item muestra: fecha de generación, badge "Vigente" si lo es, totales semana (kcal promedio/día).
- **AC-UI-13**: Tap abre `/profile/history/:planId` con la vista read-only del plan (mismo layout que `/menu` pero sin botón "Regenerar").

#### US-UI-04 · Saber si mis cambios están sincronizados

> Como **usuario en zona con mala red**, quiero **saber si mis cambios se han subido o están pendientes**, para **no temer haber perdido información**.

**UC-UI-005 · Banner de sincronización pendiente**
- **AC-UI-14**: Si `sync_queue` tiene operaciones pendientes durante >10 s, aparece banner persistente en parte superior de cualquier pantalla con texto `"Cambios pendientes de sincronizar"` y color `AppColors.warning` (a definir en tema).
- **AC-UI-15**: El banner desaparece automáticamente cuando la cola se vacía.
- **AC-UI-16**: Tap en el banner abre bottom sheet con: número de operaciones pendientes, timestamp de la más antigua, último error si lo hay, botón "Reintentar ahora".

#### US-UI-05 · Acceder a mi cuenta tras login y antes del menú

> Como **usuario sin sesión activa**, quiero **una pantalla de login clara y caminos a signup/reset**, para **entrar a la app rápidamente**.

**UC-UI-006 · Pantallas de auth completas**
- **AC-UI-17**: `/auth/login` muestra campos email + password, botón "Entrar", links "Crear cuenta" → `/auth/signup` y "Olvidé contraseña" → `/auth/reset-request`.
- **AC-UI-18**: `/auth/signup` muestra email + password + confirmar password + checkbox "He leído el [disclaimer](enlace inline al disclaimer)" + botón "Crear cuenta". Estados de error: email ya existe, password débil, sin red, disclaimer no marcado.
- **AC-UI-19**: `/auth/verify-email` muestra el email registrado, instrucción "Revisa tu bandeja", botón "Reenviar email" con cooldown visible de 60 s.
- **AC-UI-20**: Tras verificación detectada (listener), si no hay perfil → `/onboarding`; si hay perfil cacheado o en backend → `/menu`.

### 13.5 Comportamiento offline (resumen UI-level)

| Pantalla | Comportamiento sin red |
|---|---|
| `/menu` | Plan vigente cacheado + selector de día funcional. Regenerar muestra "Sin conexión, intenta de nuevo cuando vuelvas a estar online." |
| `/recipes` | Lista del cache. Si la app nunca tuvo red, empty state explicativo. |
| `/recipes/:id` | Datos del cache. Macros desglosados por ingrediente: si la receta usa solo ingredientes del subset embebido (caso normal MVP), todo offline; si requiere CIQUAL fuera del subset, esa sección se oculta con nota "Sin conexión — totales arriba". |
| `/profile` | Datos del cache. Historial muestra los planes que ya estaban cacheados (en MVP prod cacheamos solo el vigente; el resto requiere red). |
| `/auth/*` | Login/signup/reset requieren red. Mostrar mensaje claro. |

### 13.6 Pendientes para implementación

- Mockups Stitch de las 7 pantallas nuevas (`/auth/*`, `/recipes`, `/profile`, `/profile/history`).
- Definir `AppColors.warning` en `core/theme.dart`.
- Estrategia de paginación del historial (cursor-based vs offset; tentativa: cursor por `generado_en`).
- Listener de conectividad — librería `connectivity_plus` (recomendación).

---

*Sección Dimensión 3 añadida el 2026-05-14.*

---

## 14. Dimensión 4 · Lógica de negocio `[v-prod]`

> Migra TDEE y motor de planificación a **Edge Functions de Supabase**. Decisión consciente: onboarding y regenerar requieren red. AC-18 del PRD ("100% offline") se relaja para esos dos flujos; las pantallas de consulta siguen offline (cache local).

### 14.1 Reparto cliente vs backend

| Lógica | Dónde | Justificación |
|---|---|---|
| Validaciones de onboarding (rangos edad/peso/altura) | cliente | UX inmediata, no requiere red. |
| Cálculo TDEE + macros (Harris-Benedict + factores + ajustes) | **Edge Function `calculate-targets`** | Centralizado, actualizable sin nueva versión de app. |
| Motor de planificación semanal | **Edge Function `generate-plan`** | Misma justificación + permite mejorar heurística sin nueva versión. |
| Visualización del plan | cliente | Lee del cache local, totalmente offline. |
| Persistencia (cache local + cola) | cliente | Detallado en Dimensión 2. |
| Constantes (factores actividad, ajustes objetivo, reglas frecuencia) | tabla `app_config` en Postgres | Cargadas por la Edge Function al ejecutar. |

### 14.2 Edge Function `calculate-targets`

**Endpoint**: `POST /functions/v1/calculate-targets`
**Auth**: JWT del usuario (`Authorization: Bearer <jwt>`).
**Request**:
```json
{
  "sexo": "hombre",
  "edad": 30,
  "peso_kg": 75.0,
  "altura_cm": 178,
  "actividad": "moderado",
  "objetivo": "mantener"
}
```
**Response**:
```json
{
  "tdee_kcal": 2700,
  "target_kcal_dia": 2700,
  "target_g_cho": 338,
  "target_g_pro": 135,
  "target_g_gra": 90,
  "algo_version": "tdee-1.0"
}
```
**Validaciones**: idénticas a las del PRD (edad 18–99, peso 30–250, altura 120–220).
**Errores**: 400 (validación), 401 (sin JWT), 500 (cálculo falla).

### 14.3 Edge Function `generate-plan`

**Endpoint**: `POST /functions/v1/generate-plan`
**Request**:
```json
{
  "force_seed": null
}
```
Backend lee `profiles` del usuario, lee `recipes` + relaciones, corre la heurística y devuelve el plan completo.
**Response**: el JSON del `WeeklyPlan` con `algo_version` y `generado_en`.
**Errores**: 401 (sin auth), 404 (perfil incompleto), 409 (catálogo insuficiente), 422 (sin solución tras N intentos), 500.

El backend persiste el plan en `weekly_plans` antes de devolverlo (con `vigente = true`, marcando los anteriores como `false`).

### 14.4 Versionado del algoritmo

- Cada Edge Function expone `algo_version` (string semver). Se incluye en la respuesta y se persiste en `weekly_plans.algo_version` (columna nueva — añadir a la migración SQL de Dimensión 2).
- Si en el futuro cambias el algoritmo, los planes viejos conservan su `algo_version` original. Permite debug retroactivo.
- **No auto-regen**: la app no fuerza regeneración aunque la `algo_version` haya cambiado. El usuario decide cuándo regenerar.

### 14.5 Testing

- **Tests unitarios de las Edge Functions (Deno + Vitest)**:
  - `calculate-targets`: 6 casos del MVP actual (hombre/mujer × actividad × objetivo).
  - `generate-plan` con catálogo de fixtures: AC-17 (±10 % diario en todos los 7 días), AC-27 (pasta ≤1), AC-28 (embutido ≤2), AC-29 (pescado ≥3), AC-30 (legumbre ≥2), AC-31 (verdura ≥1 comida o cena).
  - **AC-17 HARD**: el test falla si cualquier día queda fuera del ±10 %. Si el catálogo MVP no lo permite, se amplía catálogo antes de release.
  - **AC-29, AC-30 HARD**: aserciones `>= 3` y `>= 2`, no `>= 0`.
- **Tests cliente**:
  - Mocks de las Edge Functions con `mocktail`. El cliente solo orquesta llamadas.
  - El código `lib/domain/services/tdee_calculator.dart` y `plan_generator.dart` se **elimina** del cliente (se conserva en historial git para referencia).

### 14.6 User Stories y Use Cases

#### US-LOG-01 · Calcular mis targets nutricionales con la última versión del algoritmo

> Como **usuario completando onboarding**, quiero **que el sistema calcule TDEE y macros con la fórmula vigente**, para **tener un plan basado en la mejor heurística posible**.

**UC-LOG-001 · Cliente llama a `calculate-targets` y persiste resultado**
- **AC-LO-01**: Al pulsar "Finalizar" en onboarding (AC-08 PRD), el cliente envía los 6 datos a la Edge Function `calculate-targets`.
- **AC-LO-02**: Tras respuesta exitosa, el cliente persiste el perfil completo (datos + targets + `algo_version`) en backend y cache local, navega a `/menu`.
- **AC-LO-03**: Si no hay red, mostrar mensaje "Conecta a internet para crear tu plan" y mantener al usuario en el último paso de onboarding hasta recuperar red. Datos antropométricos introducidos se conservan en memoria.
- **AC-LO-04**: Si la función devuelve 400 (validación), mostrar mensaje específico al campo afectado. Si 500, mensaje "No pudimos calcular tu plan, intenta de nuevo en un momento".

#### US-LOG-02 · Generar mi plan semanal usando la última versión del motor

> Como **usuario autenticado con perfil completo**, quiero **que el motor genere mi plan respetando las reglas mediterráneas**, para **tener un menú correcto sin pensarlo**.

**UC-LOG-002 · Cliente llama a `generate-plan` y refresca cache**
- **AC-LO-05**: Tras finalizar onboarding (AC-LO-02), el cliente llama a `generate-plan` automáticamente.
- **AC-LO-06**: Al pulsar "Regenerar semana" (AC-22/AC-24 PRD), el cliente llama a `generate-plan` y reemplaza el plan vigente en cache local con la respuesta.
- **AC-LO-07**: Si no hay red al regenerar, mostrar mensaje "Sin conexión — el plan actual se mantiene. Vuelve a intentar cuando recuperes red." (no romper plan vigente).
- **AC-LO-08**: Si la función devuelve 422 (sin solución) o 409 (catálogo insuficiente), mostrar mensaje informativo y mantener plan anterior (AC-26 PRD).
- **AC-LO-09**: El cliente registra el `algo_version` del plan recibido en la cache local.

#### US-LOG-03 · Garantizar que los planes generados respetan las reglas duras del PRD

> Como **product owner**, quiero **tests automáticos que fallen si el motor genera planes incorrectos**, para **detectar regresiones antes de release**.

**UC-LOG-003 · Tests duros sobre el motor**
- **AC-LO-10**: Test `generate-plan_test.ts` ejecuta el motor con el catálogo MVP completo y 100 seeds distintas. Para cada plan generado:
  - Cada día tiene 5 ingestas (AC-14).
  - Desviación `|kcal_día − target| / target` ≤ 0.10 para **todos los días** de **todos los planes** (AC-17, HARD).
  - `count(pasta_no_integral)` ≤ 1 por plan (AC-27).
  - `count(embutido_magro)` ≤ 2 por plan (AC-28).
  - `count(pescado)` ≥ 3 por plan (AC-29, HARD).
  - `count(legumbre)` ≥ 2 por plan (AC-30, HARD).
  - Cada día tiene ≥1 receta con categoría `verdura` en `comida` o `cena` (AC-31).
- **AC-LO-11**: Test `generate-plan_test.ts` ejecuta el motor con catálogos sintéticos degenerados:
  - Catálogo sin recetas para algún hueco → devuelve 409 (AC-26 alineado).
  - Catálogo sin recetas de pescado → devuelve 422 (no puede cumplir AC-29).
- **AC-LO-12**: CI bloquea merge si cualquiera de los tests duros falla. Cobertura mínima en `supabase/functions/`: 80 % lines.

#### US-LOG-04 · Conservar la versión del algoritmo en cada plan generado

> Como **mantenedor**, quiero **saber qué versión del algoritmo generó cada plan persistido**, para **debug y análisis retroactivo**.

**UC-LOG-004 · Persistir `algo_version` en `weekly_plans`**
- **AC-LO-13**: La tabla `weekly_plans` incluye columna `algo_version text not null` (añadir a migración Dimensión 2).
- **AC-LO-14**: Cada `INSERT` desde `generate-plan` rellena `algo_version` con el valor expuesto por la función al momento del cálculo.
- **AC-LO-15**: La pantalla `/profile/history/:planId` muestra `algo_version` en el footer como dato técnico discreto.

### 14.7 Limpieza del código MVP

Al implementar esta dimensión:
- Eliminar `lib/domain/services/tdee_calculator.dart` y `lib/domain/services/plan_generator.dart` del cliente.
- Eliminar tests obsoletos `test/tdee_calculator_test.dart` y `test/plan_generator_test.dart`.
- Mover constantes (`factoresActividad`, `ajusteObjetivoKcal`, `splitsMacros`, `reglasFrecuencia`, `desviacionMaxKcal`, `desviacionMaxMacro`) a la tabla `app_config` o al código de las Edge Functions.
- Mantener en `core/constants.dart` solo: validaciones onboarding (rangos), `prefsDisclaimerAceptado`. Borrar `currentSchemaVersion`/`prefsSchemaVersion` (se cablean en Dimensión 2 con otra estrategia).

### 14.8 Pendientes para implementación

- Decidir runtime exacto de Edge Functions: Deno nativo vs Supabase Edge Runtime (Deno-based, recomendación).
- Estrategia de logging en Edge Functions: `console.log` + Supabase Logs vs Sentry para Edge Functions.
- Esquema de la tabla `app_config` (clave-valor JSON con versionado).

---

*Sección Dimensión 4 añadida el 2026-05-14.*

---

## 15. Dimensión 5 · Permisos `[v-prod]`

> RLS por `user_id` en datos personales, lectura del catálogo restringida a usuarios autenticados, secretos solo en backend, auditoría de eventos críticos.

### 15.1 RLS policies

```sql
-- profiles: usuario solo ve/edita su perfil
alter table public.profiles enable row level security;

create policy "Users read own profile"
  on public.profiles for select
  using (user_id = auth.uid());

create policy "Users upsert own profile"
  on public.profiles for insert with check (user_id = auth.uid());

create policy "Users update own profile"
  on public.profiles for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- weekly_plans: idem
alter table public.weekly_plans enable row level security;

create policy "Users read own plans"
  on public.weekly_plans for select
  using (user_id = auth.uid());

-- INSERT/UPDATE en weekly_plans solo desde Edge Function con service role
-- (la Edge Function `generate-plan` corre con service role; cliente nunca escribe directo)

-- recipes / recipe_huecos / recipe_categorias / recipe_ingredients / ciqual_foods
-- read-only para autenticados, ningún write desde cliente
alter table public.recipes enable row level security;
alter table public.recipe_huecos enable row level security;
alter table public.recipe_categorias enable row level security;
alter table public.recipe_ingredients enable row level security;
alter table public.ciqual_foods enable row level security;

create policy "Authenticated read recipes"
  on public.recipes for select
  using (auth.role() = 'authenticated' and activo = true);

create policy "Authenticated read recipe_huecos"
  on public.recipe_huecos for select
  using (auth.role() = 'authenticated');

create policy "Authenticated read recipe_categorias"
  on public.recipe_categorias for select
  using (auth.role() = 'authenticated');

create policy "Authenticated read recipe_ingredients"
  on public.recipe_ingredients for select
  using (auth.role() = 'authenticated');

create policy "Authenticated read ciqual_foods"
  on public.ciqual_foods for select
  using (auth.role() = 'authenticated');

-- app_config (constantes del motor): solo Edge Functions lo leen vía service role.
-- No exponer al cliente.
```

### 15.2 Secretos

| Secreto | Ubicación | Quién lo usa |
|---|---|---|
| Supabase **anon key** | `.env.dart-define` del cliente, embebido en bundle | Cliente Flutter |
| Supabase **service role key** | Variable de entorno de Edge Functions + GitHub Actions Secrets | Edge Functions, CI/CD |
| JWT secret (firmado por Supabase) | gestionado por Supabase | Backend |
| OAuth secrets (futuro Google/Apple) | Supabase Dashboard | Backend |

**Reglas duras**:
- ⛔ **Nunca** commitear `service_role_key` al repo.
- ⛔ **Nunca** usar `service_role_key` en cliente Flutter.
- ✅ `anon_key` puede estar en bundle (es pública por diseño; las RLS protegen los datos).
- ✅ Pre-commit hook con `gitleaks` o equivalente para detectar leaks.

### 15.3 Auditoría

Tabla `audit_log` con triggers solo en eventos críticos (no en todas las mutaciones):

```sql
create table public.audit_log (
  id bigserial primary key,
  user_id uuid references auth.users(id) on delete set null,
  evento text not null,           -- 'signup', 'login', 'delete_account', 'plan_regenerated'
  metadata jsonb,
  created_at timestamptz not null default now()
);

alter table public.audit_log enable row level security;
-- nadie lee desde cliente; solo service role.
```

Eventos registrados:
- **signup**: tras verificación de email (Edge Function de migración tras signup, o trigger en `auth.users`).
- **delete_account**: dentro de la Edge Function `delete_account` antes del DROP.
- **plan_regenerated**: dentro de la Edge Function `generate-plan` tras éxito.

**RGPD**: cuando un usuario borra su cuenta, los `audit_log` con su `user_id` se conservan (anonimización vía `ON DELETE SET NULL` en la FK) — guardamos el hecho sin identidad.

### 15.4 User Stories y Use Cases

#### US-PER-01 · Acceder solo a mis datos personales

> Como **usuario autenticado**, quiero **estar seguro de que nadie más puede ver mi perfil o mis planes**, para **proteger mi información**.

**UC-PER-001 · RLS en tablas personales**
- **AC-PER-01**: Sin JWT válido, ninguna query a `profiles` o `weekly_plans` devuelve datos (retorna 0 filas).
- **AC-PER-02**: Con JWT del usuario A, las queries a `profiles` y `weekly_plans` filtran automáticamente por `user_id = auth.uid()`. Test: intentar `SELECT * FROM profiles` desde el cliente A devuelve solo el perfil de A.
- **AC-PER-03**: Intento de `INSERT` o `UPDATE` con `user_id` distinto al del JWT falla con error de RLS.

#### US-PER-02 · Que el catálogo solo sea legible por usuarios registrados

> Como **product owner**, quiero **que solo usuarios con cuenta puedan ver el catálogo de recetas**, para **proteger el trabajo editorial**.

**UC-PER-002 · RLS de lectura sobre catálogo y CIQUAL**
- **AC-PER-04**: Anonymous request (sin JWT) a `recipes`, `recipe_*`, `ciqual_foods` devuelve 0 filas (no error 401 — RLS los oculta).
- **AC-PER-05**: Usuario autenticado lee todas las recetas con `activo = true`.
- **AC-PER-06**: Ningún cliente puede escribir en `recipes`. Solo el equipo (via SQL Editor de Supabase o migraciones) modifica el catálogo.

#### US-PER-03 · Que los secretos del backend nunca lleguen al cliente

> Como **mantenedor**, quiero **garantías técnicas de que `service_role_key` y otros secretos no se filtren al bundle del cliente**, para **evitar bypass de RLS**.

**UC-PER-003 · CI valida que no hay secretos en el cliente**
- **AC-PER-07**: CI ejecuta `gitleaks` (o similar) en cada PR. Falla si detecta `service_role_key`, OAuth secrets, etc. en el repo.
- **AC-PER-08**: El cliente Flutter solo accede a `SUPABASE_URL` y `SUPABASE_ANON_KEY`. Estos están en `--dart-define` (build time), no en archivos `.env` commiteados.
- **AC-PER-09**: Tests de integración del cliente usan un proyecto Supabase de test con anon key efímera; nunca service role.

#### US-PER-04 · Tener trazabilidad de eventos críticos

> Como **mantenedor**, quiero **una bitácora mínima de signups, deletes y regeneraciones de plan**, para **soporte y debug sin invadir privacidad**.

**UC-PER-004 · Audit log con eventos críticos**
- **AC-PER-10**: Cada signup verificado escribe una fila en `audit_log` con `evento='signup'` y `user_id`.
- **AC-PER-11**: Cada delete_account escribe una fila con `evento='delete_account'` **antes** de borrar el usuario. Tras el borrado, la FK queda en `NULL` (anonimización).
- **AC-PER-12**: Cada `generate-plan` exitoso escribe `evento='plan_regenerated'` con metadata `{algo_version}`.
- **AC-PER-13**: Ningún endpoint del cliente expone `audit_log`. Solo accesible vía Supabase Dashboard con service role.

### 15.5 Pendientes para implementación

- Configurar `gitleaks` en CI (Dimensión 8 cubre el workflow completo).
- Definir política RGPD detallada (qué hacer con `audit_log` de cuentas borradas a 90 días, por ejemplo). De momento: anonimización por FK.
- Confirmar que Supabase Dashboard tiene 2FA habilitado para todos los miembros del proyecto.

---

*Sección Dimensión 5 añadida el 2026-05-14.*

---

## 16. Dimensión 6 · Comunicación externa `[v-prod]`

> APIs externas mínimas: emails de Supabase Auth + Sentry para crash. **Sin analytics** (privacy-first, alineado con PRD). Push notifications planificadas como US futura (recordatorios de comida) con modelo definido pero implementación diferida.

### 16.1 Inventario

| Integración | Propósito | Alcance MVP-prod | Coste |
|---|---|---|---|
| Supabase Auth (SMTP) | Emails verificación + reset | ✅ defaults Supabase | $0 (plan free) |
| Sentry | Crash reporting cliente + Edge Functions | ✅ habilitado | $0 (free tier 5K events/mes) |
| Analytics (PostHog/Plausible) | Métricas de uso | ❌ no en MVP-prod | n/a |
| FCM + APNs (push) | Recordatorios de comida | 🕓 US futura (modelo listo, no se implementa) | $0 |

### 16.2 Emails (Supabase Auth)

- **Plantillas**: defaults de Supabase, **idioma inglés**. ⚠️ Detalle a tratar: la app es 100 % español (target es-ES); recibir email en inglés rompe coherencia. Documentado como **pendiente accionable** — no bloquea el MVP-prod pero conviene migrar a plantillas custom en español antes de campaña de adquisición.
- **SMTP**: el de Supabase (200 emails/h en plan free, suficiente para MVP). Si crece, migrar a SendGrid o Resend.
- **Configuración**: redirect URLs configuradas en Supabase Dashboard apuntando a los deep links de la app (Dimensión 1 §11.8).

### 16.3 Sentry

- **Cliente Flutter**: `sentry_flutter` ^8.x. Inicializado en `main.dart` con DSN del proyecto (dev y prod separados).
- **Edge Functions**: `sentry_sdk` para Deno o similar. DSN distinto.
- **Datos personales**: scrubbing de PII por defecto (no enviar email, datos antropométricos en breadcrumbs).
- **Sampling**: traces 10 %, errors 100 %.
- **Source maps**: subir `app-release.symbols` al build de release para stack traces legibles.

### 16.4 Push notifications (US futura — modelo preparado)

Aunque no se implementa en MVP-prod, dejamos el modelo:

```sql
-- Preferencias de notificación por usuario
create table public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  recordatorios_activos boolean not null default false,
  hora_desayuno time,
  hora_comida time,
  hora_cena time,
  zona_horaria text not null default 'Europe/Madrid'
);

-- Tokens de dispositivo
create table public.device_tokens (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  token text not null,
  platform text not null check (platform in ('ios','android')),
  created_at timestamptz not null default now(),
  unique (user_id, token)
);
```

Implementación diferida implica: integrar `firebase_messaging`, configurar FCM (Android) y APNs (iOS), tabla `device_tokens` actualizada en cada login, Edge Function `send-meal-reminder` corriendo en `pg_cron` con la hora del usuario, fallback offline (notificación local programada vía `flutter_local_notifications`).

### 16.5 User Stories y Use Cases

#### US-COM-01 · Recibir email de verificación al crear cuenta

> Como **usuario nuevo**, quiero **recibir un email de verificación**, para **confirmar que mi dirección es válida y completar el signup**.

**UC-COM-001 · Email verificación funcional con defaults Supabase**
- **AC-COM-01**: Tras signup (AC-ID-02), Supabase envía email automáticamente al `email` registrado.
- **AC-COM-02**: El email contiene un enlace que abre la app vía deep link y marca el email como verificado en `auth.users`.
- **AC-COM-03**: Si el usuario no recibe el email tras 60 s, puede reenviar (AC-ID-04). El reenvío hace una nueva llamada a `supabase.auth.resend`.
- **AC-COM-04**: SMTP rate limit (200/h plan free) es suficiente para MVP-prod. Si se acerca al límite, alerta en Supabase Dashboard.

#### US-COM-02 · Recibir email para resetear contraseña

> Como **usuario que olvidó su contraseña**, quiero **recibir un email con link de reset**, para **recuperar acceso**.

**UC-COM-002 · Email reset funcional**
- **AC-COM-05**: Tras `auth.resetPasswordForEmail` (AC-ID-10), Supabase envía email con link válido 1 h (Dimensión 1 §11.3).
- **AC-COM-06**: El link incluye token de Supabase y abre `/auth/reset-confirm` vía deep link.

#### US-COM-03 · Capturar crashes y errores en producción para arreglarlos

> Como **mantenedor**, quiero **ver en Sentry los crashes y excepciones no manejadas**, para **detectar problemas antes de que los reporten usuarios**.

**UC-COM-003 · Sentry en cliente Flutter**
- **AC-COM-07**: `main.dart` inicializa Sentry con DSN según entorno (dev o prod, leído de `--dart-define`). En debug builds, Sentry está deshabilitado para no enviar errores de desarrollo.
- **AC-COM-08**: Errores no manejados (`FlutterError.onError`, `PlatformDispatcher.instance.onError`) se reportan a Sentry con stack trace.
- **AC-COM-09**: PII (email, datos antropométricos) **no** se envían: scrubbing configurado en `beforeSend`.
- **AC-COM-10**: Traces sample rate 10 %, error sample rate 100 %.

**UC-COM-004 · Sentry en Edge Functions**
- **AC-COM-11**: Cada Edge Function envuelve su handler en try/catch que reporta a Sentry con contexto (user_id, función, request_id).
- **AC-COM-12**: Errores 5xx de Edge Functions aparecen en Sentry. 4xx (validación) no se reportan (no son bugs).

### 16.6 Pendientes accionables

- **Migrar plantillas de email a español**: editar en Supabase Dashboard (Auth > Email Templates) antes de campaña de adquisición. No bloquea release técnico.
- **DSNs de Sentry**: crear proyectos `nutricion-flutter-dev`, `nutricion-flutter-prod`, `nutricion-edge-dev`, `nutricion-edge-prod` en sentry.io.
- **Política privacy en App Store / Google Play**: declarar Sentry como SDK que recolecta datos de crash (no PII).
- **Push notifications**: planificar implementación tras MVP-prod estable. Empezar con `firebase_messaging` + `flutter_local_notifications` como fallback offline.

---

*Sección Dimensión 6 añadida el 2026-05-14.*

---

## 17. Dimensión 7 · Archivos `[v-prod]`

> Solo fotos de recetas (catálogo). Sin avatar de usuario, sin fotos de comida del usuario. Bucket público, cache local con descarga lazy.

### 17.1 Buckets

| Bucket | Visibilidad | Contenido | RLS |
|---|---|---|---|
| `recipe-images` | público read | Una foto por receta (jpg/webp, max 500 KB) | sin RLS (público); writes solo con service role |

### 17.2 Modelo

```sql
-- Añadir a la migración de `recipes`:
alter table public.recipes
  add column imagen_url text;
```

Estructura del path en el bucket: `recipe-images/{recipe_id}.webp`.
La URL pública se construye en el cliente: `${SUPABASE_URL}/storage/v1/object/public/recipe-images/${recipe_id}.webp`.
Si la receta no tiene foto, `imagen_url` es `null` y el cliente muestra el placeholder con el icono del hueco.

### 17.3 Cache local

- **Librería**: `cached_network_image` ^3.x.
- **TTL**: 30 días (las fotos del catálogo cambian raramente).
- **Tamaño máximo**: 100 MB (configurable). Si excede, LRU eviction.
- **Comportamiento offline**: si la imagen está en cache → mostrarla. Si no → placeholder con icono del hueco hasta que recupere red.

### 17.4 Pipeline de subida (manual / admin)

Las fotos las subimos nosotros (no el usuario). Tres opciones operativas:

1. **Manual desde Supabase Dashboard**: Storage > recipe-images > upload. Suficiente para MVP.
2. **Script `scripts/upload_recipe_images.dart`**: lee `assets/recipe_images/` y sube con service role. Útil para batch inicial.
3. **CI step**: en Dimensión 8 (futuro), workflow que sube imágenes modificadas a Supabase.

Para MVP-prod usamos opción 1 + opción 2 según volumen.

### 17.5 Compresión y formato

- **Formato**: `webp` (mejor compresión que JPG, soportado en iOS 14+ y Android 4.4+).
- **Resolución**: max 1024 × 1024 px.
- **Tamaño objetivo**: ≤ 200 KB por imagen (lo que da ~10 MB total para 50 recetas).
- **Sin alfa**: webp lossy, calidad 80.

### 17.6 User Stories y Use Cases

#### US-FIL-01 · Ver foto de cada receta para reconocerla visualmente

> Como **usuario**, quiero **ver una foto de cada receta**, para **decidir más rápido qué cocinar y sentir más atractiva la app**.

**UC-FIL-001 · Mostrar foto en lista de recetas y detalle**
- **AC-FIL-01**: La tab Recetas muestra la foto de cada receta como thumbnail (64×64) usando `cached_network_image`. Si la receta no tiene `imagen_url` o falla la descarga, fallback al icono del hueco.
- **AC-FIL-02**: La pantalla `/recipes/:id` muestra la foto en cabecera (16:9 o similar, full width). Si no hay foto, header con color sólido + icono del hueco.
- **AC-FIL-03**: Las meal cards en `/menu` muestran la foto como thumbnail (64×64). Mismo fallback.

**UC-FIL-002 · Cache local de fotos**
- **AC-FIL-04**: La primera vez que una foto se carga, se persiste en el cache de `cached_network_image` (disco). Visitas posteriores no la descargan.
- **AC-FIL-05**: Sin red, las fotos en cache se muestran. Las que no estén en cache muestran placeholder.
- **AC-FIL-06**: Cache límite 100 MB; LRU eviction al exceder.

### 17.7 Pendientes para implementación

- Crear bucket `recipe-images` en proyectos dev y prod.
- Producir las 50 fotos (proceso editorial paralelo al spec del catálogo).
- Script `scripts/upload_recipe_images.dart` para batch upload con service role.
- Verificar política CORS del bucket público (debe permitir GET desde el origen de la app).

---

*Sección Dimensión 7 añadida el 2026-05-14.*

---

## 18. Dimensión 8 · Despliegue y entornos `[v-prod]`

> Distribución triple: Google Play, App Store y Web PWA (Vercel). CI/CD con GitHub Actions. SemVer + tags. Backend Supabase con dev y prod separados.

### 18.1 Entornos

| Entorno | Supabase | Cliente Android | Cliente iOS | Cliente Web |
|---|---|---|---|---|
| `dev` | proyecto `nutricion-dev` | flavor `dev`, build debug/profile | flavor `dev` | `dev.nutricion.app` (placeholder, dominio por decidir) |
| `prod` | proyecto `nutricion-prod` | flavor `prod`, build release firmada | flavor `prod`, release firmada | `nutricion.app` (placeholder) |

Sin staging — los preview builds usan `dev`. Sin Supabase branches.

### 18.2 Plataformas de distribución

1. **Google Play Console**: cuenta de desarrollador ($25 one-time). Internal testing → closed beta → production track.
2. **Apple App Store**: cuenta de desarrollador ($99/año). TestFlight → App Store Review → production.
3. **Vercel** (web): deploys automáticos desde GitHub. Preview por PR (`*.vercel.app`), prod en dominio cuando se compre.

### 18.3 Pipeline GitHub Actions

**Workflows propuestos** en `.github/workflows/`:

- `ci.yml` (PRs y push a main): `flutter analyze`, `flutter test`, lint Deno de Edge Functions, `deno test`, `gitleaks scan`.
- `migrations-dev.yml` (push a main): aplica migraciones SQL a Supabase dev vía Supabase CLI.
- `edge-functions-dev.yml` (push a main): redeploy de Edge Functions a Supabase dev.
- `web-preview.yml` (PRs): build Flutter Web + deploy preview Vercel.
- `release.yml` (tag `v*`): paralelo en 4 jobs:
  - Job Android: `flutter build appbundle --release --flavor prod --dart-define=...`, firma con keystore desde Secrets, upload a Play internal track.
  - Job iOS: `flutter build ipa --release --flavor prod`, firma con cert desde Secrets, upload a TestFlight.
  - Job Web: build + deploy Vercel a prod.
  - Job Backend: aplicar migraciones a Supabase prod (con confirmación manual gate), redeploy Edge Functions.

### 18.4 Versionado

- **SemVer**: `MAJOR.MINOR.PATCH` en `pubspec.yaml` (`version: 1.0.0+1` donde `+1` es build number incremental).
- Tags git `v*` disparan `release.yml`.
- `CHANGELOG.md` mantenido a mano o con `release-please` (futuro).

### 18.5 Rollback

| Componente | Estrategia |
|---|---|
| Cliente Android | Publicar nueva versión patch con el fix. Play Store no permite "downgrade" forzado; mientras tanto, usuarios afectados pueden permanecer en la versión anterior si no han actualizado. |
| Cliente iOS | Mismo. App Store sí permite restaurar build anterior desde App Store Connect (rollback build) si la nueva no se ha distribuido masivamente. |
| Cliente Web | Vercel: `vercel rollback` al deployment anterior. Instantáneo. |
| Migraciones SQL | `supabase db reset --linked --version <previa>` o migración inversa (`down`) si está definida. Documentar runbook por migración. |
| Edge Functions | Redeploy de la versión anterior desde un git commit anterior. |

**Runbook obligatorio** en `doc/runbooks/rollback.md` antes de release pública.

### 18.6 Monitoring + SLA

- **Uptime backend**: medido por Supabase (SLA del provider, 99.9 % plan Pro).
- **Crash rate cliente**: Sentry. Alerta si >1 % de sesiones en 1 h.
- **P95 latencia Edge Functions**: Sentry traces. Alerta si >2 s.
- **Tamaño binario**: medido en CI; alerta si >60 MB Android / >80 MB iOS (NFR del PRD §9).

### 18.7 Backups y disaster recovery

- **Backups DB**: automáticos diarios de Supabase. Retención 7 días en free, 30 días en Pro. **Confirmar plan Pro para prod** antes de release pública.
- **Restore**: vía Supabase Dashboard (PITR si plan Pro).
- **Storage**: bucket `recipe-images` es regenerable desde `scripts/upload_recipe_images.dart`. No backup separado.
- **DR test**: ejercicio anual de restore en proyecto dev.

### 18.8 User Stories y Use Cases

#### US-DEP-01 · Distribuir builds automáticamente cuando se etiqueta una versión

> Como **mantenedor**, quiero **que un tag `v*` publique builds a Play, App Store y Web sin intervención manual**, para **reducir errores humanos en release**.

**UC-DEP-001 · Workflow release.yml triggered por tag**
- **AC-DEP-01**: Push de un tag `v1.0.0` dispara `release.yml`.
- **AC-DEP-02**: El workflow corre 4 jobs en paralelo: Android, iOS, Web, Backend.
- **AC-DEP-03**: Cada job sube el artefacto correspondiente a su plataforma. Android → Play Internal, iOS → TestFlight, Web → Vercel prod, Backend → migraciones + Edge Functions a Supabase prod (con job de confirmación manual).
- **AC-DEP-04**: Si cualquier job falla, los demás continúan pero el workflow se marca como failed y se notifica por Slack/email.

#### US-DEP-02 · Tener entornos dev y prod aislados

> Como **mantenedor**, quiero **que dev y prod tengan datos y deploys independientes**, para **probar cambios sin tocar producción**.

**UC-DEP-002 · Aislamiento total dev ↔ prod**
- **AC-DEP-05**: Cada entorno tiene su propio proyecto Supabase con anon key y service role distintos.
- **AC-DEP-06**: Builds del cliente flavored: `dev` apunta a Supabase dev, `prod` a prod. Las URLs se inyectan vía `--dart-define`.
- **AC-DEP-07**: No es posible que un build prod conecte a Supabase dev (validación en CI).
- **AC-DEP-08**: Vercel: preview deploys (PRs) usan Supabase dev. Prod deploy (main branch via tag) usa Supabase prod.

#### US-DEP-03 · Tener pipeline CI que bloquee merges con fallos

> Como **mantenedor**, quiero **que tests, lint y security scans corran en cada PR**, para **no merger código roto o con secretos filtrados**.

**UC-DEP-003 · ci.yml en PRs**
- **AC-DEP-09**: PR contra `main` dispara `ci.yml` con: `flutter analyze`, `flutter test`, `deno lint`, `deno test`, `gitleaks scan`.
- **AC-DEP-10**: Cualquier paso failed marca el PR como blocking. Branch protection en GitHub requiere todos los checks verdes para mergear.
- **AC-DEP-11**: Tiempo total del CI: ≤ 10 min en hardware Actions estándar.

#### US-DEP-04 · Recuperar de una release rota

> Como **mantenedor**, quiero **un runbook claro para revertir cambios cuando una release rompe algo**, para **minimizar downtime**.

**UC-DEP-004 · Runbook de rollback documentado**
- **AC-DEP-12**: `doc/runbooks/rollback.md` existe y documenta procedimiento para cada componente: Android (publicar fix), iOS (rollback build en App Store Connect), Web (`vercel rollback`), SQL migration (down migration), Edge Function (redeploy commit anterior).
- **AC-DEP-13**: Cada migración SQL nueva incluye su contrapartida `down` salvo justificación documentada.
- **AC-DEP-14**: Runbook probado al menos 1 vez en dev antes de la primera release pública.

#### US-DEP-05 · Ver crashes y latencias en tiempo real

> Como **mantenedor**, quiero **un dashboard de Sentry con crash rate y latencia P95**, para **detectar regresiones en horas, no en días**.

**UC-DEP-005 · Alertas configuradas en Sentry**
- **AC-DEP-15**: Alerta en Sentry si crash rate cliente >1 % en 1 h.
- **AC-DEP-16**: Alerta si P95 latencia de cualquier Edge Function >2 s en 5 min.
- **AC-DEP-17**: Alertas se entregan a canal Slack o email del equipo.

### 18.9 Pendientes para implementación

- **Comprar cuenta dev Google Play** ($25) y **cuenta dev Apple** ($99/año).
- **Crear proyectos Supabase** `nutricion-dev` y `nutricion-prod` (decisión transversal: diferido).
- **Configurar GitHub Secrets**:
  - `SUPABASE_ACCESS_TOKEN`, `SUPABASE_DB_PASSWORD_DEV`, `SUPABASE_DB_PASSWORD_PROD`.
  - `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`.
  - `IOS_DIST_CERT_BASE64`, `IOS_PROVISIONING_PROFILE_BASE64`, `APPLE_API_KEY_ID`, `APPLE_API_ISSUER_ID`, `APPLE_API_PRIVATE_KEY`.
  - `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.
  - `SENTRY_AUTH_TOKEN`.
- **Comprar dominio** (`nutricion.app` o equivalente) antes de release pública. Mientras tanto, subdominio Vercel.
- **Configurar Supabase plan Pro** para `nutricion-prod` (backups 30d, PITR).
- **Documentar `doc/runbooks/rollback.md`** antes de v1.0.0.

---

*Sección Dimensión 8 añadida el 2026-05-14.*
