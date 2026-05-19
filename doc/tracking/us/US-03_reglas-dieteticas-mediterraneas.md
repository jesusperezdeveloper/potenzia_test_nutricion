---
id: US-03
title: Que el plan respete reglas dietéticas mediterráneas
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# US-03 — Que el plan respete reglas dietéticas mediterráneas

## Como… quiero… para…

> Como **usuario que confía en la app**, quiero **que el plan semanal cumpla pautas mediterráneas reconocidas**, para **no comer pasta cinco veces por semana ni saltarme el pescado**.

## Contexto y motivación

US-02 cubre el "hay un plan"; US-03 cubre el "el plan es mediterráneo de verdad". Sin estas reglas el motor podría generar combinaciones que cumplen kcal/macros pero violan el marco doctrinal (Fundación Dieta Mediterránea, SENC 2025/26, UNESCO 2013). El PO pone esto como requisito no negociable.

- **Stakeholders:** PO, nutricionista colaborador (valida que las cuotas semanales sean realistas), usuario final (confianza nutricional).
- **Restricciones:** las reglas deben ser configurables en código (constantes nombradas), no hard-coded, para poder ajustarlas tras QA.

## Alcance

**Incluye:**
- Cuotas máximas semanales para categorías de menor frecuencia (pasta no integral, embutido magro).
- Cuotas mínimas semanales para categorías obligatorias (pescado, legumbres).
- Regla de presencia diaria de verdura/hortaliza.
- Modelado de estas reglas como restricciones del motor (duras, no relajables) en US-02.

**No incluye (fuera de alcance):**
- Vistas de UI que muestren explícitamente "esta semana llevas X raciones de pescado". El cumplimiento se valida por test, no se expone al usuario en MVP.
- Reglas adicionales (lácteos, frutos secos, AOVE, etc.) — quedan para versiones posteriores.

## Criterios de aceptación de la US (alto nivel)

1. Todo plan generado cumple las cuotas semanales y la presencia diaria de verdura definidas en UC-007.
2. Las constantes que definen las cuotas viven en una única ubicación nombrada del código, no dispersas en la lógica del motor.

## Use Cases asociados

| UC      | Título                              | Estado |
|---------|-------------------------------------|--------|
| UC-007  | Aplicar reglas de frecuencia semanal | draft  |

## Dependencias

- **Bloqueada por:** US-02 (las reglas se ejercitan al generar plan; sin motor no hay donde aplicarlas).
- **Bloquea a:** ninguna.

## Notas

- AC-31 (verdura/hortaliza ≥1 ingesta/día) tiene alcance de hueco "a verificar al implementar": el PRD sugiere comida o cena.
- Trazabilidad PRD: §6 US-03, §12 (motor — restricciones duras), §13 (categorías del catálogo), §17.1 AC-27..AC-32.
