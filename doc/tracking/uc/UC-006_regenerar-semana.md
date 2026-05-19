---
id: UC-006
title: Regenerar la semana entera
parent_us: US-02
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-006 — Regenerar la semana entera

> **US padre:** [US-02](../us/US-02_menu-semanal.md)

## Objetivo

Permitir al usuario sustituir el plan vigente por uno nuevo bajo confirmación explícita, ejecutando el motor de planificación con sus targets y respetando las reglas de US-03. Sin cooldown. Si el motor falla, mantener el plan anterior.

## Descripción

**Actor:** usuario en el menú semanal.
**Pantallas:** Menú semanal (con diálogo de confirmación modal).

### Precondiciones
- Plan vigente persistido.
- `UserProfile` con targets calculados.

### Flujo principal
1. El usuario pulsa "Regenerar semana".
2. Aparece un diálogo modal con texto: "Se sustituirá tu plan actual por uno nuevo. ¿Continuar?" y botones "Cancelar" y "Regenerar".
3. El usuario pulsa "Regenerar".
4. El motor genera un nuevo `WeeklyPlan` respetando target kcal, split de macros y reglas de frecuencia (UC-007).
5. El nuevo plan se persiste sustituyendo al anterior.
6. La pantalla se refresca con el plan nuevo.

### Flujos alternativos / errores
- Usuario pulsa "Cancelar": no se hace nada, el plan se mantiene.
- Motor no encuentra combinación válida (caso degenerado del catálogo): mostrar mensaje informativo y conservar el plan anterior intacto.
- Sin cooldown: el usuario puede regenerar tantas veces como quiera.

### Postcondiciones
- `WeeklyPlan` actualizado (o intacto si falla).
- Probabilidad alta de que el nuevo plan sea distinto del anterior (a verificar al implementar la fuente de aleatoriedad).

## Notas técnicas

- Estrategia de aleatoriedad/diversidad marcada como "a verificar al implementar" (PRD §15.3).
- Persistencia: una sola fila `WeeklyPlan` que se sustituye; no se guarda histórico en MVP.
- La regeneración debe ser síncrona o con loader visible; objetivo NFR ≤ 2 s en gama media (PRD §9).

## Acceptance Criteria

### AC-22 — Botón "Regenerar semana" visible en el menú
- **Given** el usuario está en la pantalla del menú semanal
- **When** la mira
- **Then** existe un botón visible "Regenerar semana"
- **Estado:** ⬜ pendiente

### AC-23 — Diálogo de confirmación con texto y botones especificados
- **Given** el usuario pulsa "Regenerar semana"
- **When** aparece el diálogo
- **Then** muestra el texto literal "Se sustituirá tu plan actual por uno nuevo. ¿Continuar?" con botones "Cancelar" y "Regenerar"
- **Estado:** ⬜ pendiente

### AC-24 — Regeneración crea nuevo plan, persiste y refresca
- **Given** el usuario confirma la regeneración
- **When** el motor termina
- **Then** se genera un nuevo plan respetando target kcal, split de macros y reglas de frecuencia; se persiste sustituyendo al anterior; la pantalla se refresca
- **Estado:** ⬜ pendiente

### AC-25 — Sin cooldown entre regeneraciones
- **Given** el usuario acaba de regenerar
- **When** pulsa "Regenerar semana" de nuevo inmediatamente
- **Then** el flujo se ejecuta sin bloqueos ni esperas artificiales
- **Estado:** ⬜ pendiente

### AC-26 — Si el motor falla, mensaje informativo y plan anterior intacto
- **Given** el motor no logra generar un plan que cumpla las restricciones
- **When** termina con error
- **Then** se muestra un mensaje informativo al usuario y el plan anterior permanece intacto en almacenamiento local
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas, tests del motor con catálogos degenerados. -->

## Dependencias

- **Bloqueado por:** UC-003 (necesita targets), UC-004 (la acción vive en el menú), UC-007 (motor aplica las reglas).
- **Bloquea a:** ninguno.
