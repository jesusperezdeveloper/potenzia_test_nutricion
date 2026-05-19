---
id: UC-004
title: Visualizar el menú semanal
parent_us: US-02
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-004 — Visualizar el menú semanal

> **US padre:** [US-02](../us/US-02_menu-semanal.md)

## Objetivo

Mostrar el plan semanal vigente: 7 días × 5 ingestas, con totales kcal y macros por día y su desviación porcentual respecto al objetivo. Vista funcional 100 % offline.

## Descripción

**Actor:** usuario con perfil completo y plan vigente persistido.
**Pantallas:** Menú semanal.

### Precondiciones
- `UserProfile` completo con targets calculados (UC-003).
- `WeeklyPlan` persistido (generado al finalizar UC-002 o tras UC-006).

### Flujo principal
1. Cargar `WeeklyPlan` desde almacenamiento local.
2. Renderizar los 7 días en orden lunes→domingo.
3. Para cada día, listar las 5 ingestas en este orden: desayuno, media mañana, comida, merienda, cena.
4. Cada ingesta muestra nombre de receta y kcal.
5. Cada día muestra totales kcal y g totales de CHO/PRO/GRA con desviación porcentual frente al target del perfil.
6. Mostrar la sección "Mi objetivo" (de UC-003) accesible desde la pantalla.

### Flujos alternativos / errores
- Sin conexión a internet: la pantalla funciona idéntica (no depende de red).
- Plan corrupto/ausente (caso no esperado): mostrar mensaje y ofrecer regenerar (UC-006).

### Postcondiciones
- Ninguna mutación de datos. Solo lectura.

## Notas técnicas

- Cacheo de totales `kcal_totales` y macros totales por día en `DayPlan` para evitar recálculo en render.
- Render objetivo ≤ 500 ms desde tap (NFR §9 del PRD).
- Validación de planes en runtime: el plan persistido debe haber pasado las restricciones del motor; si no, mostrar warning interno y permitir regenerar.

## Acceptance Criteria

### AC-14 — 7 días × 5 ingestas en orden definido
- **Given** un plan semanal cargado
- **When** se renderiza la pantalla
- **Then** se muestran los 7 días de la semana (lunes a domingo) y, para cada día, las 5 ingestas en orden: desayuno, media mañana, comida, merienda, cena
- **Estado:** ⬜ pendiente

### AC-15 — Cada ingesta muestra al menos nombre y kcal
- **Given** una ingesta del menú
- **When** se renderiza en la lista
- **Then** muestra al menos el nombre de la receta y las kcal de la receta
- **Estado:** ⬜ pendiente

### AC-16 — Totales por día con desviación porcentual
- **Given** un día con sus 5 ingestas
- **When** se renderiza la cabecera del día
- **Then** se muestra el total kcal del día y los g totales de CHO/PRO/GRA, junto con la desviación porcentual respecto al objetivo (ej. "1.987 kcal · −1,3 % vs objetivo")
- **Estado:** ⬜ pendiente

### AC-17 — Desviación absoluta ≤ ±10 % en kcal y cada macro por día
- **Given** un plan generado y persistido
- **When** se verifica cada uno de los 7 días
- **Then** la desviación absoluta diaria es ≤ ±10 % respecto al target calórico y respecto a cada macro objetivo en gramos. Si el motor no encuentra combinación, prioriza target calórico y desvía macros, registrando un warning interno
- **Estado:** ⬜ pendiente

### AC-18 — Pantalla 100 % offline
- **Given** el dispositivo sin conexión a internet
- **When** el usuario abre la pantalla del menú semanal
- **Then** la pantalla es totalmente funcional y navegable sin red
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas, tests de integración (modo avión). -->

## Dependencias

- **Bloqueado por:** UC-002, UC-003 (sin perfil + plan no hay nada que mostrar).
- **Bloquea a:** UC-005 (tap → detalle), UC-006 (acción regenerar vive aquí).
