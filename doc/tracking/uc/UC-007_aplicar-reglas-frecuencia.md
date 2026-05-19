---
id: UC-007
title: Aplicar reglas de frecuencia semanal
parent_us: US-03
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-007 — Aplicar reglas de frecuencia semanal

> **US padre:** [US-03](../us/US-03_reglas-dieteticas-mediterraneas.md)

## Objetivo

Garantizar que cualquier plan generado por el motor (en UC-002 inicial o en UC-006 regeneración) respeta las cuotas semanales y la presencia diaria de verdura definidas por el marco mediterráneo. Las constantes que definen las cuotas viven como constantes nombradas en código, no hard-coded en la lógica del motor.

## Descripción

**Actor:** sistema (motor de planificación, sin UI propia).
**Pantallas:** ninguna. El cumplimiento se observa en los planes generados (UC-004) y se verifica por tests.

### Precondiciones
- Catálogo de recetas etiquetado con `categorias_frecuencia` (PRD §11, §13).
- Motor de planificación con backtracking + heurística (PRD §12).

### Flujo principal
1. El motor inicia la generación del plan (35 huecos).
2. Para cada candidato a colocar en un hueco, comprueba que añadirlo no viola ninguna cuota máxima ya acumulada parcialmente.
3. Al final de la semana, verifica las cuotas mínimas (pescado ≥3, legumbres ≥2). Si no se cumplen, hace pasada de reemplazo intentando intercambiar recetas en huecos compatibles.
4. Verifica que cada día tiene al menos una ingesta con verdura/hortaliza (alcance de hueco a fijar al implementar, sugerido comida o cena).
5. Si tras la pasada de reemplazo no se cumplen las restricciones duras, falla y entrega control a UC-006 / inicialización para mostrar mensaje (AC-26).

### Flujos alternativos / errores
- Catálogo demasiado pequeño para cumplir las cuotas: el motor falla; el plan anterior se mantiene (UC-006 AC-26).

### Postcondiciones
- Todo plan persistido cumple las 5 reglas (AC-27..AC-31).
- Las constantes que definen las cuotas son fácilmente localizables y editables.

## Notas técnicas

- **Categorías esperadas** en `Recipe.categorias_frecuencia`: `pasta_no_integral`, `embutido_magro`, `pescado_azul`, `pescado_blanco`, `legumbre`, `verdura` (PRD §11, §13).
- **Constantes nombradas** (ejemplo de naming):
  - `MAX_PASTA_NO_INTEGRAL_SEMANAL = 1`
  - `MAX_EMBUTIDO_MAGRO_SEMANAL = 2`
  - `MIN_PESCADO_SEMANAL = 3`
  - `MIN_LEGUMBRE_SEMANAL = 2`
- AC-31 ("verdura ≥1 ingesta/día"): el PRD deja "a verificar al implementar" qué huecos cuentan. Decisión recomendada: comida o cena.
- Las reglas se aplican como restricciones **duras** (no relajables) según PRD §12.2.

## Acceptance Criteria

### AC-27 — Pasta no integral ≤ 1 vez/semana
- **Given** cualquier plan generado por el motor
- **When** se cuentan las apariciones de recetas con categoría `pasta_no_integral` en los 35 huecos de la semana
- **Then** el total es ≤ 1
- **Estado:** ⬜ pendiente

### AC-28 — Embutidos magros ≤ 2 veces/semana
- **Given** cualquier plan generado por el motor
- **When** se cuentan las apariciones de recetas con categoría `embutido_magro` en los 35 huecos de la semana
- **Then** el total es ≤ 2
- **Estado:** ⬜ pendiente

### AC-29 — Pescado (azul + blanco) ≥ 3 veces/semana
- **Given** cualquier plan generado por el motor
- **When** se cuentan las apariciones de recetas con categoría `pescado_azul` o `pescado_blanco` en los 35 huecos de la semana
- **Then** el total combinado es ≥ 3
- **Estado:** ⬜ pendiente

### AC-30 — Legumbres ≥ 2 veces/semana
- **Given** cualquier plan generado por el motor
- **When** se cuentan las apariciones de recetas con categoría `legumbre` en los 35 huecos de la semana
- **Then** el total es ≥ 2
- **Estado:** ⬜ pendiente

### AC-31 — Verdura/hortaliza en al menos 1 ingesta de cada día
- **Given** cualquier plan generado por el motor
- **When** se evalúa cada uno de los 7 días
- **Then** al menos una ingesta del día (típicamente comida o cena; alcance exacto a fijar al implementar) contiene verdura u hortaliza. La regla no aplica al desayuno
- **Estado:** ⬜ pendiente

### AC-32 — Reglas de frecuencia configurables como constantes nombradas
- **Given** el código del motor
- **When** se buscan las cuotas máximas y mínimas
- **Then** están definidas como constantes nombradas en una única ubicación localizable, no hard-coded ni dispersas en la lógica del algoritmo
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, tests con catálogos sintéticos verificando AC-27..AC-31. -->

## Dependencias

- **Bloqueado por:** US-02 (UC-006 ejecuta el motor que aplica estas reglas).
- **Bloquea a:** UC-006 (las regeneraciones deben pasar las reglas), UC-002 (la generación inicial también).
