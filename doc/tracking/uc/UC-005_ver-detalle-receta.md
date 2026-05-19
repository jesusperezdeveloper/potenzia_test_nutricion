---
id: UC-005
title: Ver detalle de una receta
parent_us: US-02
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-005 — Ver detalle de una receta

> **US padre:** [US-02](../us/US-02_menu-semanal.md)

## Objetivo

Mostrar, al pulsar una ingesta del menú, la receta completa: ingredientes con cantidades, pasos numerados, kcal y macros totales, y la referencia textual a CIQUAL 2025 como fuente. Volver al menú sin perder la posición de scroll.

## Descripción

**Actor:** usuario en la pantalla de menú semanal.
**Pantallas:** Detalle de receta.

### Precondiciones
- Plan vigente cargado en UC-004.
- La receta pulsada existe en el catálogo embebido.

### Flujo principal
1. El usuario pulsa una ingesta en el menú.
2. La app navega a la pantalla de detalle.
3. Se muestra: nombre, hueco asignado, lista de ingredientes con cantidades (gramos o unidades), pasos numerados, kcal totales y macros totales (g CHO/PRO/GRA).
4. Se muestra una referencia textual a la fuente CIQUAL 2025.
5. El usuario pulsa "Volver".
6. La app regresa al menú en la misma posición de scroll.

### Flujos alternativos / errores
- Receta inexistente (caso degenerado por corrupción del asset): mostrar error y permitir volver.

### Postcondiciones
- Ninguna mutación de datos. Solo lectura.

## Notas técnicas

- Texto de la fuente fijo: "Macros calculados sobre CIQUAL 2025 — ANSES" (PRD §17.1 AC-20).
- Los ingredientes vienen del catálogo embebido (`RecipeIngredient` → `CiqualFood`), con `cantidad_g` y opcionalmente `cantidad_label` para display.
- Mantener `scrollPosition` en el estado del menú al hacer push del detalle; no rebuild de la lista al volver.

## Acceptance Criteria

### AC-19 — Detalle con ingredientes, pasos y macros
- **Given** una ingesta del menú
- **When** el usuario la pulsa
- **Then** se navega a una pantalla de detalle que muestra: nombre, hueco asignado, lista de ingredientes con cantidades en gramos o unidades, pasos de preparación numerados, kcal totales y macros totales (g CHO / g PRO / g GRA) de la receta
- **Estado:** ⬜ pendiente

### AC-20 — Referencia textual a CIQUAL 2025
- **Given** la pantalla de detalle de receta abierta
- **When** se renderiza
- **Then** incluye una referencia textual a la fuente del cálculo nutricional: "Macros calculados sobre CIQUAL 2025 — ANSES"
- **Estado:** ⬜ pendiente

### AC-21 — Volver sin perder scroll
- **Given** el usuario navegó al detalle desde una posición de scroll concreta del menú
- **When** pulsa "Volver"
- **Then** regresa al menú semanal manteniendo la posición de scroll previa
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas. -->

## Dependencias

- **Bloqueado por:** UC-004 (la entrada al detalle es desde el menú).
- **Bloquea a:** ninguno.
