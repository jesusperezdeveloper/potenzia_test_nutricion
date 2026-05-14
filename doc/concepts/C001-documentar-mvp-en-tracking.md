# Guía — Documentar el MVP desarrollado en `doc/tracking/`

> **Cómo invocar esta guía en clase**
> En el chat de Claude, decir algo como:
> *"Documenta lo desarrollado en el MVP usando como guía `@doc/concepts/documentar-mvp-en-tracking.md`"*
>
> Claude ejecutará los pasos de abajo en orden, parándose en los puntos marcados como **🛑 PARADA — confirmación humana** para esperar tu visto bueno antes de seguir.

---

## Objetivo

Aplicar **Spec-Driven Development retroactivo** sobre el MVP de Potenzia: tomar lo que ya está implementado en `lib/`, contrastarlo con lo que el PRD canónico (`doc/planning/app_prd.md`) declara como intención, y dejarlo registrado de forma trazable en `doc/tracking/` siguiendo las convenciones definidas en `doc/tracking/README.md`.

**Resultado esperado al terminar:**

- 3 archivos en `doc/tracking/us/` (una US por archivo).
- 7 archivos en `doc/tracking/uc/` (un UC por archivo, con sus AC dentro).
- `doc/tracking/index.json` actualizado con el mapa US ↔ UC ↔ AC ↔ estado.
- Índices de US y UC en `doc/tracking/README.md` rellenos.
- Una decisión consciente sobre cada AC que el código **no cumple totalmente** (ajustar AC al código real, o anotar deuda técnica para cerrar el AC).

---

## Principios que no se deben romper

1. **El PRD manda.** `doc/planning/app_prd.md` es la fuente canónica de US/UC/AC. No se renumera, no se inventa, no se descarta sin confirmación humana.
2. **No te inventes nada** (regla dura del PO en el propio PRD, §16). Si un AC no se puede verificar contra código o contra el PRD, se marca como pendiente y se pregunta — no se rellena con suposiciones.
3. **No escribir archivos antes de la confirmación** del Paso 4. Todo el análisis previo va al chat como borrador visual.
4. **Cada AC debe tener trazabilidad** a:
   - Su origen en el PRD (línea del documento canónico).
   - Su evidencia en código (`archivo.dart:línea-línea`) si está implementado.
   - Su estado real (✅ / 🟡 / ⬜ / ❌) honesto, no aspiracional.
5. **Usar las plantillas existentes** en `doc/tracking/_templates/`. No reinventar la estructura del frontmatter.

---

## Convención de IDs (recordatorio)

Definida en `doc/tracking/README.md`:

- **US-NN** — `US-01`, `US-02`, … (numeración global, 2 dígitos)
- **UC-NNN** — `UC-001`, `UC-002`, … (numeración global y plana, 3 dígitos; la US padre se declara en frontmatter, no en el ID)
- **AC** — pendiente de fijar en el Paso 0 (ver más abajo).

---

## Paso 0 — Resolver la convención de numeración de AC

**Por qué este paso primero:** el `README.md` de tracking dice `AC-NNN local al UC`, pero el PRD usa `AC-01..AC-32 global`. Hay que decidir antes de escribir nada.

**Acciones:**

1. Leer `doc/planning/app_prd.md` §17 para confirmar que la numeración del PRD es global.
2. Plantear al humano las dos opciones con su tradeoff:
   - **Opción A — mantener el PRD (`AC-01..AC-32` global):** consistencia 1:1 con el documento canónico. Para añadir nuevos AC fuera del PRD, se siguen sumando globales (`AC-33`, `AC-34`…).
   - **Opción B — renumerar a local por UC (`AC-001..AC-NNN` por UC):** coherente con el `README.md` de tracking. Implica documentar la equivalencia con el PRD en cada AC (`origen: PRD AC-14`).
3. **🛑 PARADA — confirmación humana.** Esperar elección antes de continuar.
4. Si la decisión cambia el `README.md` de tracking (Opción A elegida), actualizar la sección "Convención de IDs" del `README.md` en este mismo paso.

---

## Paso 1 — Inventario desde el PRD

**Objetivo:** extraer la lista cerrada de US / UC / AC tal cual están en el PRD canónico, sin tocar código todavía.

**Acciones:**

1. Leer `doc/planning/app_prd.md` §6 ("User Stories y Use Cases") y §17 ("Criterios de Aceptación consolidado").
2. Construir mentalmente la tabla:

   | US    | UC      | AC del PRD     |
   |-------|---------|----------------|
   | US-01 | UC-001  | AC-01 a AC-03  |
   | US-01 | UC-002  | AC-04 a AC-08  |
   | US-01 | UC-003  | AC-09 a AC-13  |
   | US-02 | UC-004  | AC-14 a AC-18  |
   | US-02 | UC-005  | AC-19 a AC-21  |
   | US-02 | UC-006  | AC-22 a AC-26  |
   | US-03 | UC-007  | AC-27 a AC-32  |

3. **No escribir archivos todavía.** Esta tabla se usa como esqueleto para el Paso 2.

---

## Paso 2 — Verificación contra código

**Objetivo:** para cada AC del PRD, encontrar dónde está implementado (o constatar que no lo está). Esto produce el estado real de cada AC.

**Acciones:**

1. Leer los archivos clave del MVP:
   - `lib/routing/router.dart` — flujo splash / disclaimer / onboarding / menú.
   - `lib/ui/disclaimer/disclaimer_page.dart` — UC-001.
   - `lib/ui/onboarding/onboarding_page.dart`, `lib/ui/onboarding/onboarding_controller.dart` — UC-002.
   - `lib/domain/services/tdee_calculator.dart`, `lib/core/constants.dart` — UC-003.
   - `lib/ui/menu/menu_page.dart` — UC-004 y UC-006.
   - `lib/ui/recipe/recipe_detail_page.dart` — UC-005.
   - `lib/domain/services/plan_generator.dart` — UC-004 (AC-17) y UC-007.
   - `lib/data/repositories/*.dart` — persistencia (AC-08, AC-03, AC-24).
   - `test/tdee_calculator_test.dart`, `test/plan_generator_test.dart` — tests existentes.
2. Para cada AC asignar **un único estado**:
   - ✅ **implementado y verificable** — apuntar al `archivo.dart:línea-línea` que lo evidencia.
   - 🟡 **parcial / a verificar** — implementado pero con desviación (ej. faltan citas bibliográficas, regla blanda en lugar de dura, etc.). Anotar exactamente qué falta.
   - ⬜ **pendiente** — código no lo cubre todavía, pero no se ha decidido descartarlo.
   - ❌ **no implementado** — código claramente no lo cubre y conviene marcarlo como deuda.
3. Mantener un mapa interno (no como archivo) de AC → estado → evidencia → notas. Se mostrará en el Paso 3.

**Reglas:**
- Si un AC requiere validación visual (ej. AC-21 scroll preservation), marcar 🟡 con nota "verificar manualmente en clase".
- Si un AC del PRD entra en conflicto con la implementación actual (ej. AC-14 dice "7 días simultáneos" y la UI muestra "un día con selector"), **no** decidir unilateralmente. Marcar 🟡 y dejarlo explícito en el Paso 3 para que el humano elija.

---

## Paso 3 — Borrador visual en chat

**Objetivo:** presentar al humano, **sólo en el chat**, el resultado del análisis para revisión antes de tocar disco.

**Acciones:**

1. Presentar para cada US:
   - Título y declaración "Como… quiero… para…" del PRD.
   - Estado sugerido de la US (`review` si todos sus UCs están al menos parcialmente implementados; `in-progress` si alguno está claramente incompleto).
   - Tabla con sus UCs y estados sugeridos.
2. Presentar para cada UC:
   - Lista de sus AC con estado (✅/🟡/⬜/❌), evidencia en código y notas de desviación.
3. Al final, una sección **"Hallazgos que requieren decisión humana"** con la lista de ACs en estado 🟡 o ❌ que necesitan que el humano elija entre:
   - **(a)** ajustar el AC al comportamiento real del MVP (y registrar la decisión).
   - **(b)** mantener el AC como está y crear deuda técnica explícita (sin tocar el código en esta sesión).
4. **🛑 PARADA — confirmación humana.** No escribir nada en `doc/tracking/` hasta tener aprobación punto por punto de cada hallazgo.

---

## Paso 4 — Creación de archivos en `doc/tracking/`

**Sólo se ejecuta después de la confirmación del Paso 3.**

**Acciones:**

1. **Crear las 3 US** en `doc/tracking/us/`:
   - `US-01_perfil-usuario.md`
   - `US-02_menu-semanal.md`
   - `US-03_reglas-mediterraneas.md`

   Usar exactamente `doc/tracking/_templates/US-template.md`. Rellenar:
   - `frontmatter`: id, title, status (lo confirmado en Paso 3), owner (preguntar si no se sabe — por defecto el usuario actual), created/updated = fecha de hoy.
   - **Como… quiero… para…** copiado literal del PRD.
   - **Alcance** desde §5 del PRD (lo que aplica a esa US).
   - **Use Cases asociados** con sus IDs, títulos y estados.
   - **Dependencias** si las hay (UC-001 bloquea a UC-002, etc.).

2. **Crear los 7 UC** en `doc/tracking/uc/`:
   - `UC-001_aceptar-disclaimer.md`
   - `UC-002_introducir-datos-perfil.md`
   - `UC-003_calcular-tdee-macros.md`
   - `UC-004_visualizar-menu-semanal.md`
   - `UC-005_ver-detalle-receta.md`
   - `UC-006_regenerar-semana.md`
   - `UC-007_aplicar-reglas-frecuencia.md`

   Usar exactamente `doc/tracking/_templates/UC-template.md`. Rellenar:
   - `frontmatter`: id, title, parent_us, status, fechas.
   - **Objetivo** y **Descripción** desde el PRD.
   - **Notas técnicas** apuntando a los archivos `lib/` relevantes que implementan el UC.
   - **Acceptance Criteria** uno por uno, con:
     - Título corto (copiar del PRD).
     - Given/When/Then sintético si el PRD no lo da explícito.
     - **Estado** con el icono acordado en Paso 3.
     - **Evidencia** apuntando al archivo `lib/…:líneas` cuando exista.
   - **Evidencia** general del UC: enlace al PR original (`#3` o el que corresponda) si aplica.
   - **Dependencias** entre UCs (UC-002 depende de UC-001, etc.).

3. **Actualizar `doc/tracking/index.json`** con la estructura completa:
   ```json
   {
     "project": "potenzia_nutrition_app",
     "schema_version": "1.0",
     "updated": "YYYY-MM-DD",
     "user_stories": [
       { "id": "US-01", "title": "...", "status": "...", "file": "us/US-01_perfil-usuario.md", "use_cases": ["UC-001", "UC-002", "UC-003"] },
       ...
     ],
     "use_cases": [
       { "id": "UC-001", "title": "...", "parent_us": "US-01", "status": "...", "file": "uc/UC-001_aceptar-disclaimer.md", "acceptance_criteria_count": 3 },
       ...
     ]
   }
   ```

4. **Actualizar los índices del `doc/tracking/README.md`**:
   - Tabla "Índice de US" con las 3 US (ID, título, estado, conteo de UCs).
   - Tabla "Índice de UC" con los 7 UCs (ID, título, US padre, estado).

---

## Paso 5 — Verificación y resumen final

**Acciones:**

1. Listar lo creado:
   - Número de archivos US creados (esperado: 3).
   - Número de archivos UC creados (esperado: 7).
   - Total de AC documentados (esperado: 32 si se mantiene la numeración del PRD).
2. Resumen de estados:
   - Cuántos AC en ✅ / 🟡 / ⬜ / ❌.
   - Lista de las desviaciones aceptadas (qué ACs se ajustaron al comportamiento real) y las deudas técnicas creadas (qué ACs quedan abiertos contra el código actual).
3. Sugerir como siguiente paso al humano:
   - Revisar visualmente uno de los UCs generados (proponer UC-001 por simple) para validar el formato.
   - Decidir si los UCs con AC ❌ se llevan a `in-progress` para abrir trabajo, o se anotan como "deuda conocida del MVP" y se cierran como `done` con los ACs ❌ marcados.
4. **No hacer commit** salvo que el humano lo pida explícitamente.

---

## Recordatorios para Claude al ejecutar esta guía

- Responder en **español**.
- No tocar `lib/`, `test/`, ni ningún archivo del código de aplicación en esta sesión. Sólo `doc/tracking/` y opcionalmente `doc/tracking/README.md`.
- No crear archivos auxiliares (notas, decisiones, planning docs) más allá de los definidos en el Paso 4.
- No usar emojis salvo los iconos de estado (✅ 🟡 ⬜ ❌) ya acordados como convención visual.
- **No invocar SpecBox ni ningún otro framework SDD.** Este proyecto hace SDD puro: sólo los archivos `.md` del directorio `doc/tracking/` son la fuente de verdad operativa.
- Si en cualquier momento se detecta una contradicción entre PRD y código que no esté en la lista del Paso 3, **parar y preguntar**. No resolver unilateralmente.

---

*Guía creada el 2026-05-14 para uso en clase de Spec-Driven Development.*
