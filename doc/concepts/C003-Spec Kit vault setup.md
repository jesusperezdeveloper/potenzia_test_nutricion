# Spec Kit Vault · Setup Instructions for Claude

> **Para Claude:** este documento es una especificación ejecutable. Léelo entero antes de empezar y luego ejecuta los pasos en orden. Asume que estás corriendo en macOS y que el usuario quiere crear este sistema desde cero en una ruta nueva.
>
> **Para el usuario humano:** cuando abras Claude Code o Claude Desktop, pásale este archivo y di: *"Implementa este spec en mi Mac. La ruta del vault será `~/Documents/spec-kit-vault`."* (o la ruta que prefieras).

---

## Contexto

El **Spec Kit Vault** es un vault de Obsidian que aplica las 8 dimensiones de producción a cualquier proyecto que el usuario emprenda, de forma horizontal y persistente.

Las 8 dimensiones (de la masterclass *De MVP a Producción, paso a paso*):

1. **Identidad** — Auth, roles, recuperación, sesiones
2. **Datos** — Modelo, migraciones, integridad
3. **Pantallas** — Patrones de estado, realtime
4. **Lógica** — Centralización, testeable, reutilizable
5. **Permisos** — RLS, secretos en backend, auditoría
6. **Comunicación** — APIs externas, retries, caché, costes
7. **Archivos** — Buckets privados, URLs firmadas, CDN
8. **Despliegue** — Entornos, CI/CD, rollback, SLAs

Cada proyecto del usuario tiene su carpeta con `app_prd.md` (el QUÉ — producto y negocio) y `app_spec.md` (el CÓMO — arquitectura técnica). Una **Base de Obsidian** muestra el estado de las 8 dimensiones para todos los proyectos en una sola vista horizontal.

---

## Variables configurables

Antes de empezar, identifica con el usuario estos valores. Si no los menciona, usa los defaults:

| Variable | Default | Notas |
|---|---|---|
| `VAULT_PATH` | `~/Documents/spec-kit-vault` | Ruta absoluta del nuevo vault |
| `INSTALL_METHOD` | `manual` (copia local) | Alternativas: `marketplace`, `npx` |
| `INCLUDE_EXAMPLE` | `true` | Crear proyecto de ejemplo "nutricion" para validar el sistema |

---

## Pre-flight checks

Antes de crear nada, verifica estas condiciones en macOS:

```bash
# 1. Obsidian instalado
ls /Applications/Obsidian.app && echo "✓ Obsidian instalado" || echo "✗ Instala Obsidian desde https://obsidian.md"

# 2. Versión mínima recomendada: 1.9 (Bases es core plugin desde 1.9, estable desde 1.10)
# El usuario puede verificar: Obsidian → Configuración → Acerca de

# 3. La ruta destino no existe (evitar pisar trabajo previo)
test ! -e "${VAULT_PATH/#\~/$HOME}" && echo "✓ Ruta libre" || echo "✗ La ruta ya existe. Confirma con el usuario antes de continuar."

# 4. Node.js opcional para método npx
node --version 2>/dev/null && echo "✓ Node disponible" || echo "ℹ Node no instalado (solo necesario para método 'npx')"

# 5. git para método manual con clone
git --version && echo "✓ git disponible" || echo "✗ Instala git: xcode-select --install"
```

Si Obsidian no está instalado, detén la ejecución y pide al usuario que lo instale. Si la ruta destino ya existe, pide confirmación antes de continuar.

---

## Estructura objetivo

Al terminar, el vault debe verse así:

```
~/Documents/spec-kit-vault/
├── .obsidian/                       ← Configuración de Obsidian (se crea al abrir)
├── .claude/                         ← Skills de Kepano (Claude Code)
│   └── skills/
│       ├── obsidian-markdown/
│       ├── obsidian-bases/
│       ├── obsidian-cli/
│       ├── json-canvas/
│       └── defuddle/
├── plantillas/
│   ├── app_prd.template.md
│   └── app_spec.template.md
├── proyectos/
│   ├── README.md
│   └── nutricion/                   ← Solo si INCLUDE_EXAMPLE=true
│       ├── app_prd.md
│       └── app_spec.md
├── dimensiones-master.base          ← La vista horizontal de las 8 dimensiones
├── CLAUDE.md                        ← Instrucciones para Claude al trabajar en el vault
└── README.md
```

---

## Paso 1 · Crear estructura de carpetas

```bash
VAULT_PATH="${HOME}/Documents/spec-kit-vault"

mkdir -p "${VAULT_PATH}"/{plantillas,proyectos,.claude}
echo "✓ Estructura base creada en ${VAULT_PATH}"
```

---

## Paso 2 · Crear la plantilla `app_prd.template.md`

Crea el archivo `${VAULT_PATH}/plantillas/app_prd.template.md` con este contenido exacto:

```markdown
---
proyecto: "[Nombre del Proyecto]"
estado: "draft"
fecha-inicio: 2026-05-14
tipo: "PRD"
tags:
  - spec-kit
  - prd
---

# Product Requirements Document · [Nombre del Proyecto]

> **El QUÉ.** Producto, usuarios, objetivos de negocio, SLAs. Es lo que el cliente firma. Lo que la IA lee antes de implementar.

## 1. Visión

En una frase: ¿qué problema resuelve esta app y para quién?

> Ejemplo: "App móvil para que pacientes de clínicas de fisioterapia gestionen citas, vean historial de sesiones y reciban recordatorios automáticos."

## 2. Perfiles de usuario

| Perfil | Permisos | Acciones clave |
|---|---|---|
| [Paciente] | Ver lo propio | Reservar cita, ver historial |
| [Fisio] | Ver pacientes asignados | Editar sesiones, dar de alta pacientes |
| [Recepción] | Vista global | Crear/cancelar/reasignar citas |

## 3. Funcionalidades clave

- [ ] Funcionalidad 1
- [ ] Funcionalidad 2
- [ ] Funcionalidad 3

## 4. Modelo de negocio

> No es solo features. ¿Cómo se monetiza? ¿A quién se cobra? ¿Cuánto?

- **Tipo:** [suscripción / pago único / freemium / marketplace / publicidad]
- **Precio:** [importes y planes]
- **Quien paga:** [cliente final vs intermediario]
- **Costes variables:** [APIs, hosting, storage por usuario]
- **Unit economics:** [margen bruto por usuario]

## 5. SLAs y objetivos

| Métrica | Objetivo | Cómo medimos |
|---|---|---|
| Uptime | 99.5% | Monitorización externa |
| Tiempo de respuesta P95 | <500ms | APM (Sentry/DataDog) |
| Tiempo de soporte | <24h | Sistema de tickets |

## 6. Restricciones de negocio

> Cosas que NO se pueden hacer aunque técnicamente sea posible.

- [Cumplimiento RGPD/LOPD]
- [Sin tracking de menores de 16 años]
- [Datos médicos: cifrado en reposo obligatorio]

## 7. Vinculaciones

- Specs técnicas: [[app_spec]]
- Base de dimensiones: [[dimensiones-master]]
```

---

## Paso 3 · Crear la plantilla `app_spec.template.md`

> **CRÍTICO:** las propiedades `identidad`, `datos`, etc. en el frontmatter son lo que la Base lee para construir la vista horizontal. NO cambies sus nombres ni valores aceptados (✅ / 🟡 / ⬜).

Crea `${VAULT_PATH}/plantillas/app_spec.template.md`:

```markdown
---
proyecto: "[Nombre del Proyecto]"
estado: "draft"
fecha-inicio: 2026-05-14
tipo: "SPEC"
tags:
  - spec-kit
  - spec
  - arquitectura
identidad: "⬜"
datos: "⬜"
pantallas: "⬜"
logica: "⬜"
permisos: "⬜"
comunicacion: "⬜"
archivos: "⬜"
despliegue: "⬜"
---

# Technical Specification · [Nombre del Proyecto]

> **El CÓMO.** Stack, modelo de datos, políticas, patrones, pipeline. Lo que la IA lee antes de construir.
>
> Las propiedades del frontmatter (`identidad`, `datos`, etc.) son las que lee `dimensiones-master.base` para mostrar el estado horizontal. Valores aceptados: `✅` (documentada y cubierta), `🟡` (parcial), `⬜` (pendiente).

## Stack

- **Frontend:** [React + Next.js / Flutter / SwiftUI]
- **Backend:** [Supabase / Firebase / Custom Node]
- **Hosting:** [Vercel / Netlify / Cloudflare]
- **CI/CD:** [GitHub Actions / GitLab CI]

---

## Dimensión 1 · Identidad

Proveedor de auth, perfiles, recuperación, sesiones.

- **Proveedor:** [Supabase Auth / Auth0 / Clerk / Firebase Auth]
- **Métodos:** [email+password / magic link / SSO / OAuth]
- **Recuperación:** [link por email con expiración 1h]
- **Sesiones:** [JWT con refresh, 7 días, multi-dispositivo]
- **Roles:** ver `app_prd.md` sección 2

---

## Dimensión 2 · Datos

Modelo de datos, relaciones, migraciones.

- **DB:** [PostgreSQL via Supabase / Firestore / MongoDB / Neon]
- **Modelo:** ver `erd.canvas`
- **Migraciones:** versionadas en `supabase/migrations/`
- **Backups:** diarios, retención 30 días
- **Integridad:** foreign keys + checks en columnas críticas

---

## Dimensión 3 · Pantallas y navegación

Patrones de estado, sincronización, qué pantallas usan realtime.

- **Estado global:** [Zustand / Redux / Riverpod / TanStack Query]
- **Realtime:** [pantallas X, Y, Z usan subscripciones]
- **Caché:** [TanStack Query, stale-time 5min]
- **Refresco manual:** pull-to-refresh en listas

---

## Dimensión 4 · Lógica de negocio

Dónde vive cada regla, qué es testeable.

- **Ubicación:** [Edge Functions / capa de servicio cliente]
- **Tests:** Vitest, cobertura mínima 80% en lógica crítica
- **Reglas críticas:** ver `app_prd.md` sección 3

---

## Dimensión 5 · Permisos

RLS, secretos, auditabilidad.

- **RLS:** todas las tablas con política `auth.uid() = user_id` o equivalente
- **Secretos:** API keys solo en backend, nunca en frontend
- **Auditoría:** tabla `audit_log` con triggers en tablas críticas

---

## Dimensión 6 · Comunicación externa

APIs externas, retries, caché, costes.

- **APIs externas:** [Stripe / PayPal / Twilio / SendGrid / OpenAI]
- **Cola:** [n8n para tareas asíncronas]
- **Retries:** exponential backoff, max 3 intentos
- **Caché:** Redis para respuestas comunes, TTL 24h
- **Monitorización de coste:** alerta si >X€/día

---

## Dimensión 7 · Archivos

Storage, URLs firmadas, compresión, CDN.

- **Storage:** [Supabase Storage / S3 / Cloudflare R2]
- **Buckets:** privados con RLS
- **URLs:** firmadas con expiración 1h
- **Compresión:** en cliente antes de subir (max 1MB por imagen)
- **CDN:** Cloudflare delante

---

## Dimensión 8 · Despliegue y entornos

Entornos, CI/CD, rollback, SLAs.

- **Entornos:** `dev` → `staging` → `prod`
- **Pipeline:** [Vercel / Netlify / Cloudflare / Railway] + GitHub Actions
- **Rollback:** revertir commit + redeploy automático (<5min)
- **Monitorización:** [Sentry para errores, Plausible para uso]

---

## Acceptance Criteria por feature

Ver carpeta `acceptance/` dentro de este proyecto.

## Vinculaciones

- Product Requirements: [[app_prd]]
- Base de dimensiones: [[dimensiones-master]]
```

---

## Paso 4 · Crear la Base de las 8 dimensiones

> **CRÍTICO:** la sintaxis de Bases es YAML estricto. Las cadenas con caracteres especiales (`:`, `·`, etc.) deben ir entre comillas. Las fórmulas van con `'comilla simple por fuera y "comilla doble por dentro"'`.

Crea `${VAULT_PATH}/dimensiones-master.base` con este contenido EXACTO (no cambies indentación):

```yaml
filters:
  and:
    - 'tipo == "SPEC"'

formulas:
  total_done: 'if(identidad == "✅", 1, 0) + if(datos == "✅", 1, 0) + if(pantallas == "✅", 1, 0) + if(logica == "✅", 1, 0) + if(permisos == "✅", 1, 0) + if(comunicacion == "✅", 1, 0) + if(archivos == "✅", 1, 0) + if(despliegue == "✅", 1, 0)'
  total_partial: 'if(identidad == "🟡", 1, 0) + if(datos == "🟡", 1, 0) + if(pantallas == "🟡", 1, 0) + if(logica == "🟡", 1, 0) + if(permisos == "🟡", 1, 0) + if(comunicacion == "🟡", 1, 0) + if(archivos == "🟡", 1, 0) + if(despliegue == "🟡", 1, 0)'
  production_ready: 'if(formula.total_done == 8, "✓ Producción", "⚠ Pendiente")'

properties:
  file.name:
    displayName: "Proyecto"
  identidad:
    displayName: "1·Identidad"
  datos:
    displayName: "2·Datos"
  pantallas:
    displayName: "3·Pantallas"
  logica:
    displayName: "4·Lógica"
  permisos:
    displayName: "5·Permisos"
  comunicacion:
    displayName: "6·Comunicación"
  archivos:
    displayName: "7·Archivos"
  despliegue:
    displayName: "8·Despliegue"
  formula.total_done:
    displayName: "✅"
  formula.total_partial:
    displayName: "🟡"
  formula.production_ready:
    displayName: "Estado"

views:
  - type: table
    name: "Estado horizontal · 8 dimensiones"
    order:
      - file.name
      - identidad
      - datos
      - pantallas
      - logica
      - permisos
      - comunicacion
      - archivos
      - despliegue
      - formula.total_done
      - formula.production_ready
    sort:
      - column: formula.total_done
        direction: DESC
      - column: file.name
        direction: ASC

  - type: cards
    name: "Por estado de producción"
    order:
      - file.name
      - formula.total_done
      - formula.total_partial
    groupBy: formula.production_ready
```

> Si la versión de Obsidian del usuario es <1.9, la Base no se renderiza. Pide al usuario que actualice Obsidian antes de continuar.

---

## Paso 5 · Crear `proyectos/README.md`

```markdown
# Proyectos

Cada subcarpeta de aquí es un proyecto independiente.

Estructura recomendada:

```
proyectos/mi-app/
├── app_prd.md        ← Copia de plantillas/app_prd.template.md
├── app_spec.md       ← Copia de plantillas/app_spec.template.md
└── acceptance/       ← Acceptance Criteria por feature (opcional)
    ├── feature-1.md
    └── feature-2.md
```

Cuando creas un `app_spec.md` con `tipo: "SPEC"` y las 8 propiedades de dimensión en su frontmatter, aparece automáticamente como fila en `dimensiones-master.base`.
```

---

## Paso 6 · Crear `CLAUDE.md` del vault

Este archivo se queda en la raíz del vault y le dice a Claude (cuando trabajes con el vault más adelante) cómo funciona el sistema.

Crea `${VAULT_PATH}/CLAUDE.md`:

```markdown
# Instructions for Claude · Spec Kit Vault

You are working in an Obsidian vault that implements the Spec Driven Development methodology with 8 production dimensions.

## Vault structure

- `plantillas/` — templates for new projects (DO NOT edit these unless asked)
- `proyectos/` — one folder per project, each with `app_prd.md` and `app_spec.md`
- `dimensiones-master.base` — Obsidian Base showing horizontal state of all projects

## The 8 dimensions

Every project's `app_spec.md` has these properties in frontmatter:

```
identidad: ✅ | 🟡 | ⬜
datos: ✅ | 🟡 | ⬜
pantallas: ✅ | 🟡 | ⬜
logica: ✅ | 🟡 | ⬜
permisos: ✅ | 🟡 | ⬜
comunicacion: ✅ | 🟡 | ⬜
archivos: ✅ | 🟡 | ⬜
despliegue: ✅ | 🟡 | ⬜
```

Values: `✅` documented & covered, `🟡` partial, `⬜` pending.

## When the user asks you to audit a project

1. Read the project's `app_prd.md` and `app_spec.md`.
2. If there is a source code repo linked, analyze it (look for tests, RLS migrations, env vars, deploy config, etc.).
3. For each of the 8 dimensions, decide the state and explain why in 1 sentence.
4. Update the 8 properties in the frontmatter of `app_spec.md`.
5. The Base will refresh automatically.

## When the user asks you to create a new project

1. Ask for: project name, one-line vision, target user.
2. Create `proyectos/<slug>/` folder.
3. Copy `plantillas/app_prd.template.md` → `proyectos/<slug>/app_prd.md` and fill in the user's answers.
4. Copy `plantillas/app_spec.template.md` → `proyectos/<slug>/app_spec.md` (leave all dimensions as ⬜).
5. Tell the user: "Listo. El proyecto aparece como nueva fila en `dimensiones-master.base`. Iteramos cuando quieras."

## When the user asks "rellena las dimensiones pendientes"

For each dimension currently at ⬜:
1. Propose the most reasonable concrete decision for the project context.
2. Write it as a section in `app_spec.md`.
3. Update the property in frontmatter (typically to 🟡 if it's a proposal, or ✅ if it's already implemented in code).

## Style

- Use Obsidian-flavored Markdown: wikilinks `[[note]]`, properties in YAML frontmatter.
- Keep specs concise. Each dimension section should fit on one screen.
- Reference proven options when relevant (Supabase, Stripe, Vercel, etc.) but stay technology-agnostic in the methodology.
```

---

## Paso 7 · Crear `README.md` del vault

```markdown
# Spec Kit Vault

> Obsidian vault que aplica las 8 dimensiones de producción a todos tus proyectos. Inspirado en la metodología Spec Driven Development.

## Estructura

```
spec-kit-vault/
├── .claude/                  ← Skills de Kepano para Claude Code
├── plantillas/               ← Templates para nuevos proyectos
│   ├── app_prd.template.md
│   └── app_spec.template.md
├── proyectos/                ← Tus proyectos
│   └── mi-app/
│       ├── app_prd.md        ← El QUÉ (producto + negocio)
│       └── app_spec.md       ← El CÓMO (8 dimensiones)
└── dimensiones-master.base   ← Vista horizontal de todos los proyectos
```

## Cómo crear un proyecto nuevo

Abre Claude Code o Claude Desktop con este vault como working directory y di:

> "Crea un proyecto nuevo llamado X. Usuario: Y. Vision: Z."

Claude leerá `CLAUDE.md` y montará la estructura.

## Cómo auditar un proyecto existente

> "Audita el proyecto X analizando el código en /ruta/al/repo."

Claude lee el código, deduce el estado de las 8 dimensiones, y actualiza el frontmatter del `app_spec.md`. La Base se refresca sola.

## Las 8 dimensiones

| # | Dimensión | Qué cubre |
|---|---|---|
| 1 | Identidad | Auth, roles, recuperación, sesiones |
| 2 | Datos | Modelo, migraciones, integridad |
| 3 | Pantallas | Patrones de estado, realtime, caché |
| 4 | Lógica | Centralización, testeable, reutilizable |
| 5 | Permisos | RLS, secretos en backend, auditoría |
| 6 | Comunicación | APIs externas, retries, caché, costes |
| 7 | Archivos | Buckets privados, URLs firmadas, CDN |
| 8 | Despliegue | Entornos, CI/CD, rollback, SLAs |

## Créditos

- **Skills de Obsidian** — [@kepano](https://github.com/kepano/obsidian-skills) (Steph Ango, CEO de Obsidian)
- **Metodología SDD** — masterclass *De MVP a Producción, paso a paso* (PotenzIA)
```

---

## Paso 8 · Instalar las Skills de Kepano

> **Para Claude:** elige UNO de los 3 métodos abajo según el contexto. Recomendación: **método manual** porque es el más explícito y reproducible.

### Método A · Marketplace de Claude Code (más limpio si tienes Claude Code)

Desde dentro de Claude Code:

```
/plugin marketplace add kepano/obsidian-skills
/plugin install obsidian@obsidian-skills
```

### Método B · npx skills (requiere Node)

```bash
cd "${VAULT_PATH}"
npx skills add https://github.com/kepano/obsidian-skills
```

### Método C · Manual con git clone (más reproducible — RECOMENDADO)

```bash
cd "${VAULT_PATH}/.claude"
git clone https://github.com/kepano/obsidian-skills.git tmp-skills
mv tmp-skills/skills ./
rm -rf tmp-skills
ls skills/   # Debe mostrar: obsidian-markdown obsidian-bases obsidian-cli json-canvas defuddle
```

Tras este paso, la estructura `.claude/skills/` queda lista para Claude Code.

### Para Claude Desktop

Claude Desktop usa skills via **MCP**. Para que las skills de Kepano funcionen en Desktop, instala el MCP de filesystem y apúntalo a la ruta del vault. Si el usuario no tiene MCP de filesystem configurado, dale estos comandos:

```bash
# Comprobar si Claude Desktop tiene MCP filesystem
cat ~/Library/Application\ Support/Claude/claude_desktop_config.json 2>/dev/null
```

Si no existe el archivo o no tiene filesystem MCP, crea/edita ese archivo añadiendo:

```json
{
  "mcpServers": {
    "spec-kit-vault": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/Users/<TU_USUARIO>/Documents/spec-kit-vault"
      ]
    }
  }
}
```

Sustituye `<TU_USUARIO>` por el username real del Mac. Luego reinicia Claude Desktop.

---

## Paso 9 · Crear proyecto de ejemplo (si `INCLUDE_EXAMPLE=true`)

Crea `${VAULT_PATH}/proyectos/nutricion/app_prd.md`:

```markdown
---
proyecto: "App de Nutrición"
estado: "MVP"
fecha-inicio: 2026-05-01
tipo: "PRD"
tags:
  - spec-kit
  - prd
---

# Product Requirements Document · App de Nutrición

## 1. Visión

App móvil para registrar comidas diarias y ver macros calóricos en tiempo real. MVP construido en la masterclass de PotenzIA.

## 2. Perfiles de usuario

| Perfil | Permisos | Acciones clave |
|---|---|---|
| Usuario | Ver y editar lo propio | Registrar comida, ver historial, ver macros |

## 3. Funcionalidades clave

- [x] Registrar comida (foto + descripción + macros)
- [x] Lista cronológica de comidas
- [x] Dashboard de macros del día
- [ ] Favoritos
- [ ] Notificaciones de recordatorio

## 4. Modelo de negocio

- **Tipo:** Freemium
- **Precio:** Gratuito hasta 10 comidas/mes; Premium 4.99€/mes ilimitado
- **Costes variables:** Llamadas a API de visión IA (~0.01€ por comida fotografiada)

## 5. SLAs y objetivos

| Métrica | Objetivo |
|---|---|
| Uptime | 99% |
| Tiempo respuesta P95 | <800ms |

## 7. Vinculaciones

- Specs técnicas: [[app_spec]]
- Base de dimensiones: [[dimensiones-master]]
```

Crea `${VAULT_PATH}/proyectos/nutricion/app_spec.md`:

```markdown
---
proyecto: "App de Nutrición"
estado: "MVP"
fecha-inicio: 2026-05-01
tipo: "SPEC"
tags:
  - spec-kit
  - spec
identidad: "🟡"
datos: "✅"
pantallas: "⬜"
logica: "🟡"
permisos: "⬜"
comunicacion: "⬜"
archivos: "🟡"
despliegue: "⬜"
---

# Technical Specification · App de Nutrición

## Stack

- **Frontend:** React + Next.js
- **Backend:** Supabase
- **Hosting:** Vercel
- **CI/CD:** GitHub Actions (pendiente)

## Dimensión 1 · Identidad 🟡

Supabase Auth con email+password. Falta recuperación de contraseña y sesiones multi-dispositivo.

## Dimensión 2 · Datos ✅

Tabla `meals` en Postgres via Supabase con columnas: id, user_id, descripcion, calorias, proteinas, carbos, grasas, foto_url, created_at. Migraciones en `supabase/migrations/`.

## Dimensión 3 · Pantallas y navegación ⬜

Estado local con `useState`. No hay realtime. Si abro la app en dos dispositivos, no se sincronizan.

## Dimensión 4 · Lógica de negocio 🟡

Cálculo de macros del día embebido en el componente del dashboard. Sin tests.

## Dimensión 5 · Permisos ⬜

Sin políticas RLS. API key de la IA de visión está en frontend. ⚠️ Crítico.

## Dimensión 6 · Comunicación externa ⬜

Llamada directa a OpenAI Vision desde frontend, sin retries, sin caché. Si falla, falla.

## Dimensión 7 · Archivos 🟡

Supabase Storage para fotos, bucket público. URLs públicas. Sin compresión cliente, sin CDN.

## Dimensión 8 · Despliegue y entornos ⬜

`vercel --prod` desde local. Sin staging. Sin rollback automatizado.

## Vinculaciones

- Product Requirements: [[app_prd]]
- Base de dimensiones: [[dimensiones-master]]
```

Este ejemplo es **intencionalmente imperfecto** — refleja un MVP típico: 2 dimensiones ✅, 3 🟡, 3 ⬜. Si el usuario abre `dimensiones-master.base` después de crearlo, verá una fila "nutricion" con el estado real, lo que demuestra que el sistema funciona.

---

## Paso 10 · Abrir el vault en Obsidian

```bash
# macOS — abre Obsidian con el vault
open -a Obsidian "${VAULT_PATH}"
```

Si Obsidian pide confirmar abrir el folder como vault, dile al usuario que acepte. Luego:

1. Obsidian preguntará si quiere confiar en el vault — `Trust author and enable plugins`.
2. Va a `Configuración → Plugins core → Bases` y verifica que está activado (debería estarlo por defecto desde 1.9).
3. Abre `dimensiones-master.base` desde el explorador de archivos. Debe verse una tabla con la fila `nutricion` (si creaste el ejemplo) y las 8 columnas de estado.

---

## Verificación · ¿Está todo funcionando?

Ejecuta estos checks finales y reporta al usuario el resultado:

```bash
VAULT_PATH="${HOME}/Documents/spec-kit-vault"

echo "=== Verificación Spec Kit Vault ==="

# 1. Estructura básica
test -d "${VAULT_PATH}/plantillas" && echo "✓ plantillas/" || echo "✗ FALTA plantillas/"
test -d "${VAULT_PATH}/proyectos" && echo "✓ proyectos/" || echo "✗ FALTA proyectos/"
test -d "${VAULT_PATH}/.claude" && echo "✓ .claude/" || echo "✗ FALTA .claude/"

# 2. Templates
test -f "${VAULT_PATH}/plantillas/app_prd.template.md" && echo "✓ app_prd.template.md" || echo "✗ FALTA app_prd.template.md"
test -f "${VAULT_PATH}/plantillas/app_spec.template.md" && echo "✓ app_spec.template.md" || echo "✗ FALTA app_spec.template.md"

# 3. Base
test -f "${VAULT_PATH}/dimensiones-master.base" && echo "✓ dimensiones-master.base" || echo "✗ FALTA dimensiones-master.base"

# 4. CLAUDE.md
test -f "${VAULT_PATH}/CLAUDE.md" && echo "✓ CLAUDE.md" || echo "✗ FALTA CLAUDE.md"

# 5. Skills de Kepano
test -d "${VAULT_PATH}/.claude/skills/obsidian-bases" && echo "✓ skills/obsidian-bases" || echo "✗ FALTA skills de Kepano"
test -d "${VAULT_PATH}/.claude/skills/obsidian-markdown" && echo "✓ skills/obsidian-markdown" || echo "✗ FALTA skills de Kepano"

# 6. Proyecto de ejemplo (si aplica)
test -f "${VAULT_PATH}/proyectos/nutricion/app_spec.md" && echo "✓ Proyecto ejemplo: nutricion" || echo "ℹ Sin proyecto de ejemplo"

echo "=== Fin verificación ==="
```

Esperado: todas las líneas en ✓. Si alguna sale en ✗, vuelve al paso correspondiente.

---

## Workflow diario · Cómo usar el sistema

Cuando el usuario quiera usar el sistema en el día a día, estos son los flujos:

### Crear un proyecto nuevo

En Claude Code o Claude Desktop, con el vault abierto como working directory:

```
Crea un proyecto nuevo en mi Spec Kit Vault llamado "<nombre>".
- Visión: <una frase>
- Usuario tipo: <quién lo usa>
- Modelo de negocio inicial: <cómo se monetiza>
```

Claude leerá `CLAUDE.md` del vault y montará la estructura del proyecto siguiendo las instrucciones.

### Auditar un proyecto existente

```
Audita el proyecto <nombre> de mi Spec Kit Vault.
El código fuente está en: <ruta_local_o_github>

Analiza el repo y deduce el estado real de las 8 dimensiones. Actualiza el frontmatter del app_spec.md y, donde tengas datos suficientes, escribe la sección correspondiente.
```

### Rellenar dimensiones pendientes

```
En el proyecto <nombre>, para cada dimensión actualmente en ⬜, propón la decisión más razonable según el contexto del proyecto y déjalo escrito en app_spec.md. Marca las nuevas como 🟡 (propuesta) y mantén ⬜ solo donde necesites más información del usuario.
```

### Ver el estado horizontal

Abre Obsidian y haz clic en `dimensiones-master.base`. Tienes dos vistas:
- **Tabla**: filas = proyectos, columnas = 8 dimensiones + total de ✅ + estado producción.
- **Cards**: agrupados por "Producción / Pendiente".

---

## Troubleshooting

| Síntoma | Causa probable | Solución |
|---|---|---|
| `dimensiones-master.base` no se abre o muestra YAML raw | Versión de Obsidian <1.9 | Actualizar Obsidian: `Configuración → Acerca de → Buscar actualizaciones` |
| Base abierta pero vacía (0 filas) | Ningún proyecto tiene `tipo: "SPEC"` en frontmatter | Verifica que los `app_spec.md` tienen ese campo |
| Error YAML en la Base | Indentación incorrecta o comillas mal cerradas | Re-genera `dimensiones-master.base` desde el Paso 4. Usa indentación de 2 espacios estricta. |
| Las fórmulas muestran "—" o vacío | Algún proyecto tiene un valor distinto a ✅/🟡/⬜ | Revisa el frontmatter de los `app_spec.md`. Solo se aceptan los 3 emojis exactos. |
| Skills de Kepano no aparecen en Claude Code | Carpeta `.claude/skills/` mal estructurada | Re-ejecuta el método manual del Paso 8. La estructura debe ser `.claude/skills/<nombre-skill>/SKILL.md` |
| Claude Desktop no ve el vault | MCP filesystem no configurado o mal ruta | Verifica `~/Library/Application Support/Claude/claude_desktop_config.json` y reinicia Claude Desktop |
| Obsidian no abre el vault | Permisos de macOS | `System Preferences → Privacy → Files and Folders → Obsidian → Documents` |

---

## Notas finales para Claude

1. **Si encuentras un error en cualquier paso, detén la ejecución y reporta al usuario qué falló y en qué paso.**
2. **No modifiques estos templates a menos que el usuario lo pida explícitamente.** Si el usuario quiere variaciones (idioma, secciones extra, etc.), pregúntale antes de tocar las plantillas.
3. **Cuando termines la implementación, recuerda al usuario los 3 prompts más usados:**
   - "Crea un proyecto nuevo llamado X."
   - "Audita el proyecto X analizando el código de /ruta."
   - "Rellena las dimensiones pendientes del proyecto X."
4. **Si el usuario menciona la masterclass de PotenzIA o el Spec Driven Development, sabe de qué hablan.** El vault es una implementación de esa metodología.

---

## Referencias

- [Obsidian Bases syntax](https://help.obsidian.md/bases/syntax)
- [Kepano obsidian-skills](https://github.com/kepano/obsidian-skills)
- [Agent Skills specification](https://agentskills.io/specification)
- Masterclass *De MVP a Producción, paso a paso* (PotenzIA, mayo 2026)
