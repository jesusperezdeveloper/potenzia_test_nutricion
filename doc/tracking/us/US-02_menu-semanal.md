---
id: US-02
title: Ver mi menú semanal generado
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# US-02 — Ver mi menú semanal generado

## Como… quiero… para…

> Como **usuario con perfil calculado**, quiero **ver un menú semanal completo de 7 días**, para **saber qué comer cada día sin tener que pensarlo**.

## Contexto y motivación

Es la pantalla núcleo del producto. Toda la propuesta de valor del MVP se materializa aquí: un plan ya hecho, equilibrado, realista y trazable a CIQUAL. Sin esta vista el producto no entrega nada.

- **Stakeholders:** PO (define formato 7×5 y umbrales de desviación), usuario final (consume el plan), nutricionista colaborador (revisa que el resultado tenga sentido clínico).
- **Restricciones:** 100 % offline, sin backend, sin lista de la compra, sin marcar comidas como hechas, sin regenerar plato individual.

## Alcance

**Incluye:**
- Vista del menú semanal (7 días × 5 ingestas = 35 huecos) con totales kcal/macros por día y desviación porcentual vs objetivo.
- Detalle de cada receta (ingredientes con cantidades, pasos numerados, kcal, macros, referencia CIQUAL 2025).
- Botón "Regenerar semana" con diálogo de confirmación; sustituye el plan completo.
- Mensaje informativo y conservación del plan anterior si el motor no logra generar uno válido.

**No incluye (fuera de alcance):**
- Regenerar un único plato.
- Lista de la compra, registro de ingestas, marcar comida como hecha.
- Edición manual de recetas.
- Sincronización entre dispositivos.

## Criterios de aceptación de la US (alto nivel)

1. La vista carga sin conexión y muestra los 7 días en orden lunes→domingo con sus 5 ingestas.
2. Cada día respeta desviación ≤ ±10 % en kcal y en cada macro vs target.
3. Cada receta del plan está en el catálogo curado y muestra macros calculados desde CIQUAL 2025.
4. Regenerar sustituye el plan vigente y persiste sin cooldown ni pérdida del anterior si falla.

## Use Cases asociados

| UC      | Título                                 | Estado |
|---------|----------------------------------------|--------|
| UC-004  | Visualizar el menú semanal             | draft  |
| UC-005  | Ver detalle de una receta              | draft  |
| UC-006  | Regenerar la semana entera             | draft  |

## Dependencias

- **Bloqueada por:** US-01 (sin perfil calculado no hay targets).
- **Bloquea a:** ninguna dentro del MVP. Es la salida del flujo.

## Notas

- El motor de planificación implementa US-03 internamente al ejecutar UC-004/UC-006. Las reglas de frecuencia son hard requirement, no se ven en UI pero se observan en los planes generados.
- Trazabilidad PRD: §5.1, §6 US-02, §10 (arquitectura), §11 (`WeeklyPlan`, `DayPlan`), §12 (motor), §17.1 AC-14..AC-26.
