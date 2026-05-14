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

| ID    | Título | Estado | UCs |
|-------|--------|--------|-----|
| _ninguna todavía_ | | | |

## Índice de UC

| ID      | Título | US padre | Estado |
|---------|--------|----------|--------|
| _ninguno todavía_ | | | |
