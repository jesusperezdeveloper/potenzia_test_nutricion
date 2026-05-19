# Tracking — Spec-Driven Development

Single source of truth para la especificación de **Potenzia Nutrition App**.
Spec-Driven Development puro, sin framework. Toda la trazabilidad está aquí.

## Estructura

```
doc/tracking/
├── README.md            ← este archivo (convenciones + índice)
├── index.json           ← mapa máquina-legible US ↔ UC ↔ AC ↔ estado
├── us/                  ← User Stories (objetivo y alcance)
│   └── US-NN_<slug>.md
├── uc/                  ← Use Cases (unidad técnica con sus ACs)
│   └── UC-NNN_<slug>.md
├── _templates/          ← plantillas para crear nuevos US y UC
│   ├── US-template.md
│   └── UC-template.md
└── backlog-*.md         ← documentos transversales (backlog, notas, etc.)
```

## Convención de IDs

- **US-NN** — User Story. Numeración correlativa global (`US-01`, `US-02`, …).
- **UC-NNN** — Use Case. Numeración correlativa **global y plana** (`UC-001`, `UC-002`, …, `UC-027`, …). La US padre se declara en el frontmatter del UC, no en el ID.
- **AC-NNN** — Acceptance Criterion. Numeración **local al UC** (`AC-001`, `AC-002`, …). Viven dentro del archivo del UC.

### Slugs

- `kebab-case`, ASCII, sin acentos.
- Descriptivo y corto (3–5 palabras): `US-01_onboarding-usuario.md`, `UC-014_generar-menu-semanal.md`.

## Estados

| Estado        | Significado                                                   |
|---------------|---------------------------------------------------------------|
| `draft`       | Redactado, pendiente de revisión                              |
| `ready`       | Aprobado, listo para implementar                              |
| `in-progress` | En desarrollo                                                 |
| `review`      | Implementado, pendiente de validar ACs                        |
| `done`        | Todos los ACs verificados                                     |
| `blocked`     | Bloqueado (anotar motivo en el archivo)                       |
| `wontdo`      | Descartado (mantener archivo, marcar motivo)                  |

## Flujo de trabajo

1. **Crear US** — copiar `_templates/US-template.md` a `us/US-NN_<slug>.md` y describir objetivo, alcance y lista de UCs hijos.
2. **Crear UC** — copiar `_templates/UC-template.md` a `uc/UC-NNN_<slug>.md`. Declarar la US padre en el frontmatter. Definir ACs internos.
3. **Implementar** — cambiar estado del UC a `in-progress`, abrir rama, codear.
4. **Verificar ACs** — al cerrar, marcar cada AC como cumplido (`✅`) y pasar el UC a `done`.
5. **Actualizar `index.json`** — refleja el estado global (puede automatizarse más adelante).

## Índice de US

<!-- Se mantiene a mano por ahora. Cuando crezca, se genera desde index.json. -->

| ID    | Título                                                     | Estado | UCs                       |
|-------|------------------------------------------------------------|--------|---------------------------|
| US-01 | Configurar perfil para recibir un plan a medida            | draft  | UC-001, UC-002, UC-003    |
| US-02 | Ver mi menú semanal generado                               | draft  | UC-004, UC-005, UC-006    |
| US-03 | Que el plan respete reglas dietéticas mediterráneas        | draft  | UC-007                    |

## Índice de UC

| ID      | Título                                          | US padre | Estado |
|---------|-------------------------------------------------|----------|--------|
| UC-001  | Aceptar disclaimer legal/médico                 | US-01    | draft  |
| UC-002  | Introducir datos antropométricos y objetivo     | US-01    | draft  |
| UC-003  | Calcular TDEE y reparto de macros               | US-01    | draft  |
| UC-004  | Visualizar el menú semanal                      | US-02    | draft  |
| UC-005  | Ver detalle de una receta                       | US-02    | draft  |
| UC-006  | Regenerar la semana entera                      | US-02    | draft  |
| UC-007  | Aplicar reglas de frecuencia semanal            | US-03    | draft  |

## Trazabilidad PRD ↔ tracking

Mapping del PRD ([`doc/planning/app_prd.md`](../planning/app_prd.md)) a este tracking. Los IDs de AC se conservan globales (AC-01..AC-32) tal como aparecen en el PRD para mantener trazabilidad directa.

| AC (PRD)         | UC      | US     |
|------------------|---------|--------|
| AC-01..AC-03     | UC-001  | US-01  |
| AC-04..AC-08     | UC-002  | US-01  |
| AC-09..AC-13     | UC-003  | US-01  |
| AC-14..AC-18     | UC-004  | US-02  |
| AC-19..AC-21     | UC-005  | US-02  |
| AC-22..AC-26     | UC-006  | US-02  |
| AC-27..AC-32     | UC-007  | US-03  |
