---
proyecto: "nutricion_mvp (Potenzia — Menús Semanales Mediterráneos)"
fecha-auditoria: 2026-05-14
tipo: "COVERAGE"
identidad: ⬜
datos: 🟡
pantallas: 🟡
logica: ✅
permisos: 🟡
comunicacion: ⬜
archivos: ⬜
despliegue: ⬜
---

# Cobertura de Producción · nutricion_mvp

> Auditoría automática del estado actual del proyecto contra las 8 dimensiones de Spec Driven Development.
>
> **Nota previa imprescindible:** el MVP está diseñado deliberadamente como una app **100 % offline, sin cuentas, sin red, sin SDKs de terceros** ([README.md:206-211](../../README.md#L206-L211), [README.md:215-222](../../README.md#L215-L222)). Varias dimensiones (Identidad, Comunicación externa, Archivos, Despliegue) se evalúan por tanto contra criterios que el proyecto **no se ha propuesto cubrir**. Esto no es un descuido — es una decisión de scope del PRD. La auditoría reporta el estado *real* y lo cruza con esa intención.

## Resumen ejecutivo

- ✅ Cubiertas: 1/8 (Lógica de negocio)
- 🟡 Parciales: 3/8 (Datos, Pantallas, Permisos)
- ⬜ Pendientes: 4/8 (Identidad, Comunicación externa, Archivos, Despliegue)

**Veredicto:** **Prototipo / MVP avanzado.** Funcionalmente completo y testeado para su scope offline-only, pero a años-luz de "producción" en el sentido SaaS: no hay backend, no hay cuentas, no hay CI, no hay distribución, no hay observabilidad. Listo para demostrar el motor; no listo para usuarios reales fuera del simulador.

**Top 3 prioridades para llegar a producción:**
1. **Despliegue** — montar CI/CD (`flutter test` + `flutter analyze` + `flutter build`) y firmar para TestFlight / Internal Testing antes de cualquier piloto.
2. **Datos** — versionar migraciones del esquema persistido en `SharedPreferences` (la constante `currentSchemaVersion` ya existe pero **no se lee ni se aplica** en ningún sitio; bug latente en cuanto se publique una v2).
3. **Identidad / Datos sincronizados** — decidir si producción significa "app local" (entonces basta con cifrar/respaldar el JSON local + edición de perfil) o "app con cuenta" (entonces hace falta auth + backend + RLS desde cero). Sin esa decisión, todo lo demás es prematuro.

---

## 1 · Identidad ⬜

### Estado actual
No existe ningún sistema de identidad. La app no tiene login, registro, recuperación de contraseña, sesiones ni concepto de "usuario" más allá de un `UserProfile` local serializado en `SharedPreferences` ([lib/data/repositories/profile_repository.dart:33-50](../../lib/data/repositories/profile_repository.dart#L33-L50)).

El único "estado de usuario" se decide en el splash leyendo dos flags locales ([lib/routing/router.dart:43-56](../../lib/routing/router.dart#L43-L56)):
- `disclaimer_aceptado` (bool en `SharedPreferences`)
- existencia o no de `user_profile` (JSON en `SharedPreferences`)

No hay roles, no hay sesiones, no hay multi-dispositivo. Si el usuario desinstala la app **pierde todo** — está documentado como asumido en [README.md:211](../../README.md#L211).

### Qué falta para producción
- Auth (email/password, Apple, Google) si se quiere que el perfil sobreviva a un cambio de dispositivo.
- Recuperación de cuenta.
- Sesiones con expiración.
- Cierre de sesión / borrado de cuenta (requisito de App Store).
- Decisión explícita de scope: ¿la app sigue siendo local-only o pasa a tener cuentas?

### Evidencia
- `lib/data/repositories/profile_repository.dart:8-56` — el "perfil" es un blob JSON en `SharedPreferences` sin ID de usuario.
- `lib/routing/router.dart:43-56` — el splash decide rutas sin ningún concepto de sesión.
- `pubspec.yaml:9-17` — **cero dependencias de auth** (no hay `supabase_flutter`, `firebase_auth`, `google_sign_in`, etc.).
- `README.md:208-211` — "Cero datos del usuario salen del dispositivo. Sin cuentas".

---

## 2 · Datos 🟡

### Estado actual
- **Modelo de datos**: definido en código Dart, no en SQL. Tres entidades: `UserProfile`, `Recipe`, `WeeklyPlan` ([lib/domain/models/](../../lib/domain/models/)).
- **Persistencia**: `SharedPreferences` con dos claves (`user_profile`, `weekly_plan`) + un bool de disclaimer. JSON serializado a mano.
- **Catálogo**: JSON estático embebido como asset (`assets/recipes.json`, `assets/ciqual.json`) — **54 recetas + 47 alimentos CIQUAL** ([README.md:184-192](../../README.md#L184-L192)).
- **Regenerable** desde un script Python que recalcula macros desde CIQUAL ([scripts/build_recipes.py](../../scripts/build_recipes.py)) — buena práctica.
- **Versionado de esquema**: la constante existe (`currentSchemaVersion = 1` y `prefsSchemaVersion = 'schema_version'` en [lib/core/constants.dart:62-64](../../lib/core/constants.dart#L62-L64)) pero **no se escribe ni se lee en ninguna parte del código** (grep confirma 0 referencias fuera de la declaración). Bug latente: cuando se cambie el shape de `UserProfile` o `WeeklyPlan`, el `jsonDecode` en `ProfileRepository.get()` ([lib/data/repositories/profile_repository.dart:14-30](../../lib/data/repositories/profile_repository.dart#L14-L30)) lanzará excepción no controlada en dispositivos con la versión anterior instalada.
- **Sin migraciones versionadas** (no aplica SQL, pero tampoco hay handler de migración de JSON local).
- **Sin backups** — el README lo dice explícitamente: "si el usuario desinstala la app, pierde todo".
- **Integridad referencial**: el plan referencia recetas por `id`; el `RecipeRepository` valida que existan al cargar pero no hay constraint formal.

### Qué falta para producción
- Implementar el handler de migración: leer `prefsSchemaVersion`, comparar con `currentSchemaVersion`, migrar el JSON antiguo o resetearlo con aviso al usuario.
- Política de backup explícita: ¿iCloud / Google Drive backup automático del bundle de `SharedPreferences`? Hoy depende del default del SO.
- Si en algún momento se mete catálogo dinámico, migrar a `drift` como el spec original recomendaba (documentado en [README.md:44-46](../../README.md#L44-L46)).

### Evidencia
- `lib/core/constants.dart:62-64` — versión y clave declaradas.
- `grep -r "prefsSchemaVersion\|currentSchemaVersion" lib/` — solo aparece en la declaración, nunca se usa.
- `lib/data/repositories/profile_repository.dart:11-31` — `get()` hace `jsonDecode` y casts directos sin try/catch ni check de versión.
- `assets/recipes.json` + `assets/ciqual.json` — catálogo versionado en repo, regenerable vía `scripts/build_recipes.py`.

---

## 3 · Pantallas y navegación 🟡

### Estado actual
- **6 pantallas** implementadas: Splash → Disclaimer → Onboarding (6 steps en PageView) → Menú semanal → Detalle de receta ([README.md:13](../../README.md#L13), [lib/routing/router.dart:14-27](../../lib/routing/router.dart#L14-L27)).
- **Patrón de estado**: Riverpod con `FutureProvider` para cargas async ([lib/core/providers.dart:18-32](../../lib/core/providers.dart#L18-L32)) y `StateNotifier` para el flow de onboarding ([lib/ui/onboarding/onboarding_controller.dart](../../lib/ui/onboarding/onboarding_controller.dart)). Consistente, idiomático Flutter.
- **Navegación**: `go_router` declarativo, sin guards reactivos — el splash decide por su cuenta tras leer prefs ([lib/routing/router.dart:43-56](../../lib/routing/router.dart#L43-L56)).
- **Realtime**: no aplica (offline-only).
- **Caché**: `RecipeRepository` cachea el catálogo en memoria tras la primera carga ([lib/data/repositories/recipe_repository.dart:9-25](../../lib/data/repositories/recipe_repository.dart#L9-L25)).
- **Sincronización entre dispositivos**: ⬜ no existe. No es un bug — es scope del MVP.

### Qué falta para producción
- **Edición de perfil**: el README lo lista como limitación conocida ([README.md:218](../../README.md#L218)). El `TDEE` se calcula **una sola vez**. Si el usuario engorda 10 kg, no puede recalcular sin desinstalar.
- **Estados de error**: no hay pantalla genérica de error; las `FutureProvider` lanzarían y se mostrarían como burbuja roja de Flutter en debug.
- **Empty states**: el `MenuPage` asume que siempre hay plan (lo genera en `initState` si no existe). Caso `ErrorMotor.sinSolucion` ([README.md:166](../../README.md#L166)) debería revisarse en producción para confirmar UX.
- **Accesibilidad / i18n**: no hay evidencia de `Semantics` widgets ni `intl` en `pubspec.yaml`.

### Evidencia
- `lib/routing/router.dart:14-27` — 5 rutas declaradas + splash.
- `lib/core/providers.dart` — 5 providers Riverpod con repos + 4 FutureProviders.
- `pubspec.yaml:13-17` — `flutter_riverpod`, `go_router`, `shared_preferences` (sin `intl`).

---

## 4 · Lógica de negocio ✅

### Estado actual
Esta es la dimensión más sólida del proyecto, y por mucho.

- **Centralización**: toda la lógica nutricional vive en `lib/domain/services/`:
  - [tdee_calculator.dart](../../lib/domain/services/tdee_calculator.dart) — 71 líneas, fórmulas Harris-Benedict + splits de macros.
  - [plan_generator.dart](../../lib/domain/services/plan_generator.dart) — 291 líneas, motor con backtracking + swap pass + validación.
- **Constantes**: todos los números mágicos centralizados en [lib/core/constants.dart](../../lib/core/constants.dart) — factores de actividad, ajustes calóricos, splits de macros, reglas de frecuencia, validaciones de onboarding.
- **Testeabilidad**: ambos servicios son funciones puras / clases sin estado, sin dependencias de Flutter ni de `SharedPreferences`. Test cobertura:
  - `test/tdee_calculator_test.dart` — 6 tests (80 líneas).
  - `test/plan_generator_test.dart` — 4 tests (125 líneas), cubre AC-17, AC-26, AC-27..30.
  - **10/10 verdes** según [README.md:15](../../README.md#L15).
- **Reutilización**: la lógica es Dart puro — si en el futuro hay backend, el motor podría portarse a Dart server-side o reescribirse (las constantes están en un solo archivo).
- **Trazabilidad PO**: la regla dura "NO TE INVENTES NADA" del Product Owner ([README.md:196-202](../../README.md#L196-L202)) está implementada por construcción — la app combina items del catálogo, no genera nada.

### Qué falta para producción
- **Citas bibliográficas formales**: el código tiene el comentario `Harris-Benedict revisada (Roza-Shizgal 1984) — a verificar bibliográficamente` ([lib/core/constants.dart:3](../../lib/core/constants.dart#L3)). El propio README lo lista como pendiente ([README.md:232](../../README.md#L232)).
- **Catálogo editorial real** revisado por nutricionista — bloqueante para producción según [README.md:18](../../README.md#L18) y PRD §13.

### Evidencia
- `lib/domain/services/plan_generator.dart` (291 líneas, sin imports de Flutter ni SharedPreferences).
- `lib/domain/services/tdee_calculator.dart` (71 líneas).
- `lib/core/constants.dart:1-65` — toda la configuración numérica en un único archivo.
- `test/` — 2 archivos de test, 205 líneas, sin mocks de UI.

---

## 5 · Permisos 🟡

### Estado actual
- **RLS / autorización servidor**: no aplica — no hay servidor.
- **Secretos en código de cliente**: **no hay**. `grep` exhaustivo en `lib/`, `assets/` y `scripts/` por `supabase|firebase|apikey|api_key|secret|http\.|dio\.|fetch\(|axios|openai` devuelve **0 hits**. No hay API keys hardcodeadas porque no hay APIs.
- **Auditoría**: no aplica al no haber acciones del lado servidor.
- **Permisos del SO**: no hay request de permisos sensibles (cámara, ubicación, contactos). La app solo usa almacenamiento privado de la app.
- **Riesgo restante**: el JSON local en `SharedPreferences` queda accesible si el dispositivo está rooteado / jailbreak. Para un MVP de menús semanales sin PII clínica es aceptable, pero conviene declararlo.

### Qué falta para producción
- Si se añade backend → RLS desde el día 1, jamás llaves de servicio en el cliente.
- Cifrado at-rest de `SharedPreferences` si en algún momento se almacena algo más sensible que peso/altura (por ejemplo, condiciones médicas declaradas).
- Declarar en privacy policy qué se almacena localmente y qué no sale del dispositivo (ya parcialmente cubierto en [README.md:207-211](../../README.md#L207-L211)).

### Evidencia
- `grep -rEi "supabase|firebase|apikey|api_key|secret|http\.|dio\.|fetch\(|axios|openai" lib/ assets/ scripts/` → 0 resultados.
- `pubspec.yaml:9-17` — solo paquetes oficiales de Flutter y locales (`flutter_riverpod`, `go_router`, `shared_preferences`, `path_provider`, `path`).
- `lib/data/repositories/*.dart` — los 4 repositorios solo tocan `SharedPreferences` o `rootBundle.loadString`, ni un `HttpClient` ni un `Dio` en todo el árbol.

---

## 6 · Comunicación externa ⬜

### Estado actual
**No hay comunicación externa.** No hay llamadas HTTP, no hay SDKs de terceros, no hay analítica, no hay crash reporter, no hay APIs.

- 0 paquetes de red en `pubspec.yaml` (`http`, `dio`, `chopper`, `retrofit`, `graphql_flutter`, etc. — ninguno).
- 0 referencias a `HttpClient` / `http.get` / `Client()` en `lib/`.
- `README.md:210` confirma: "Sin red en MVP: la app es 100 % offline por construcción".

Esto es **deliberado y documentado**, pero contra el criterio de producción genérico la dimensión queda ⬜ porque no existen los controles asociados (retries, caché HTTP, monitorización de costes) — sencillamente porque no hay nada que monitorizar.

### Qué falta para producción
Depende del scope futuro:
- Si la app sigue offline → nada que hacer, basta con dejarlo dicho en privacy policy.
- Si se añade backend (catálogo dinámico, sync de perfil, telemetría):
  - Cliente HTTP con timeouts y reintentos exponenciales.
  - Caché local con invalidación.
  - Observabilidad de errores (Sentry / Crashlytics).
  - Monitorización de costes si se mete IA (OpenAI / Anthropic).

### Evidencia
- `pubspec.yaml:9-17` — sin dependencias de red ni de telemetría.
- `grep -r "HttpClient\|http\.\|Dio\|fetch" lib/` → 0 resultados.

---

## 7 · Archivos ⬜

### Estado actual
**No hay sistema de archivos del usuario.** La app no sube ni baja ficheros. No hay buckets, no hay URLs firmadas, no hay CDN, no hay subida de fotos de comida.

- `path_provider` aparece en `pubspec.yaml:16` pero **no se importa en ninguna parte de `lib/`** (grep confirma 0 imports). Es dependencia transitiva inerte.
- Los únicos "archivos" son los dos assets JSON cargados desde el bundle de la app (`assets/recipes.json`, `assets/ciqual.json`) — distribuidos dentro del binario, no archivos de usuario.

### Qué falta para producción
Aplicable solo si se añade alguna feature que requiera archivos (fotos del plato, exportar PDF de la lista de la compra, etc.). Hoy no es el caso.

Si en el futuro se añade:
- Buckets privados con políticas (Supabase Storage / S3 + IAM).
- URLs firmadas con TTL corto.
- Compresión cliente antes de subir (resize a ≤1024 px para fotos de comida).
- CDN delante.

### Evidencia
- `pubspec.yaml:16` — `path_provider` declarado.
- `grep -r "path_provider\|getApplicationDocumentsDirectory" lib/` → 0 resultados.
- `pubspec.yaml:27-29` — solo dos assets, ambos JSON estático embebido.

---

## 8 · Despliegue y entornos ⬜

### Estado actual
- **Entornos**: no hay separación dev/staging/prod. No hay `flutter_dotenv`, no hay flavors de build, no hay `--dart-define` documentado en scripts.
- **CI/CD**: **no existe**. No hay `.github/workflows/`, no hay `.gitlab-ci.yml`, no hay `bitrise.yml`, no hay `codemagic.yaml`, no hay `fastlane/`. La única automatización del repo es `scripts/build_recipes.py` para regenerar el catálogo localmente.
- **Distribución**: la app **no está en App Store ni en Play Store** — el README lo lista explícitamente como out-of-scope ([README.md:222](../../README.md#L222) y [README.md:235](../../README.md#L235)).
- **Firma de release**: no hay evidencia de keystore Android configurado ni perfiles de provisioning de iOS preparados (Pods y workspace están, pero no hay configuración de release firmada).
- **Rollback**: no aplica al no haber distribución.
- **Monitorización en prod**: no hay Crashlytics, Sentry, Bugsnag, Datadog ni telemetría custom. Cero observabilidad fuera del simulador.
- **Validación local**: `flutter test` y `flutter analyze` documentados en [README.md:126-134](../../README.md#L126-L134) pero **no automatizados**.

### Qué falta para producción
1. **CI mínimo**: GitHub Actions que corra `flutter analyze` + `flutter test` en cada PR.
2. **Build firmado**: keystore Android + signing iOS, gestionado por fastlane o por CI con secrets.
3. **Distribución interna**: TestFlight (iOS) + Internal Testing (Play Store) antes de público.
4. **Observabilidad**: como mínimo un crash reporter (Crashlytics o Sentry).
5. **Flavors de build**: si va a haber backend → al menos dev/prod con `--dart-define` o `flutter_flavorizr`.
6. **Versionado**: el `pubspec.yaml:4` está en `1.0.0+1` — definir política de bump.

### Evidencia
- `find . -maxdepth 2 -name "*.yml" -o -name "*.yaml"` → solo `pubspec.yaml`, `devtools_options.yaml`, `analysis_options.yaml`. **Cero workflows de CI**.
- `ls .github` → no existe.
- `pubspec.yaml:1-30` — sin `flutter_dotenv`, sin `firebase_crashlytics`, sin `sentry_flutter`.
- `README.md:222` — "Sin distribución en stores aún".

---

## Roadmap recomendado

| Prioridad | Dimensión | Acción concreta | Estimación |
|---|---|---|---|
| 🔴 1 | Despliegue | Añadir workflow `.github/workflows/ci.yml` con `flutter analyze` + `flutter test` en cada PR | 2 h |
| 🔴 2 | Datos | Implementar el handler de `currentSchemaVersion` en `ProfileRepository.get()` y `PlanRepository.get()` (try/catch + migración o reset) | 4 h |
| 🔴 3 | Lógica | Cerrar el TODO bibliográfico de Harris-Benedict en `lib/core/constants.dart:3` (citar Roza-Shizgal 1984 con referencia formal) y validar splits de macros con nutricionista | 1 día + revisión externa |
| 🟠 4 | Despliegue | Configurar firma Android (keystore) + provisioning iOS y subir build a TestFlight / Internal Testing | 1 día |
| 🟠 5 | Pantallas | Implementar edición de perfil + recálculo de TDEE (limitación conocida del README:218) | 1 día |
| 🟠 6 | Pantallas | Pantalla de error genérica y manejo de `ErrorMotor.sinSolucion` con CTA "Reintentar" | 4 h |
| 🟠 7 | Datos | Catálogo editorial real revisado por nutricionista (PRD §13 — bloqueante real para producción) | semanas, trabajo paralelo |
| 🟡 8 | Despliegue | Crash reporter (Sentry o Crashlytics) — necesario antes de cualquier piloto con usuarios reales | 4 h |
| 🟡 9 | Identidad | **Decisión de producto**: ¿la v2 mantiene offline-only o introduce cuentas? Bloquea todo el resto de roadmap de identidad / sync | reunión, no código |
| 🟡 10 | Permisos | Privacy policy explícita + entrada en App Store privacy nutrition labels | 4 h |
| ⚪ 11 | Despliegue | Limpieza: quitar `path_provider` de `pubspec.yaml` si sigue sin usarse | 5 min |

---

## Notas para Claude en futuras iteraciones

- **Stack detectado**:
  - Framework: Flutter (Dart 3.11, canal stable, FVM con `.fvmrc`).
  - Estado: `flutter_riverpod` 2.5.
  - Navegación: `go_router` 14.2.
  - Persistencia: `shared_preferences` (no `drift`, desviación documentada vs spec en [README.md:44-46](../../README.md#L44-L46)).
  - Tests: `flutter_test` + `mocktail`.
  - **Sin backend, sin red, sin SDKs de terceros.**
- **Convenciones del proyecto**:
  - Capas: `lib/core/` (constantes, theme, result, providers) · `lib/data/repositories/` · `lib/domain/{models,services}/` · `lib/ui/{feature}/` · `lib/routing/`.
  - Nombres en español para enums (`Sexo`, `Actividad`, `Objetivo`, `Hueco`, `DiaSemana`) y modelos (`UserProfile`, `WeeklyPlan`, `Recipe`).
  - Constantes mágicas centralizadas en [lib/core/constants.dart](../../lib/core/constants.dart) — **no inventar números ni splits de macros en otros archivos**.
  - `Result<T, E>` sellado en [lib/core/result.dart](../../lib/core/result.dart) — usar para errores recuperables del motor en vez de excepciones.
- **Restricciones conocidas**:
  - 🛑 **Regla dura del Product Owner: "NO TE INVENTES NADA"** ([README.md:196-202](../../README.md#L196-L202)). Aplica a recetas, ingredientes, macros, fórmulas y datos. Toda receta tiene trazabilidad a CIQUAL 2025. **Nunca rellenar huecos con generación de IA.**
  - 📚 Macros calculados únicamente desde CIQUAL 2025 (ANSES, Francia — licencia Etalab/CC-BY).
  - 🩺 La app no sustituye consejo sanitario — disclaimer obligatorio en primer arranque, **no quitar**.
  - 📴 Privacidad fuerte por diseño: cero datos del usuario salen del dispositivo. Cualquier cambio que añada red rompe el contrato implícito con el usuario y debe pasar por decisión de producto explícita.
  - 🔁 Limitaciones MVP asumidas (no son bugs): sin edición de perfil, sin alergenos/intolerancias, sin lista de la compra, sin cuentas, sin sync — ver [README.md:215-225](../../README.md#L215-L225).
