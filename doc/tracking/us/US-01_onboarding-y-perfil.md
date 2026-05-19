---
id: US-01
title: Configurar perfil para recibir un plan a medida
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# US-01 — Configurar perfil para recibir un plan a medida

## Como… quiero… para…

> Como **adulto interesado en mejorar mi alimentación**, quiero **introducir mis datos antropométricos y mi objetivo**, para **que la app calcule mis necesidades energéticas y de macronutrientes**.

## Contexto y motivación

Primera experiencia del usuario al abrir la app. Sin onboarding no hay TDEE, no hay split de macros y no hay plan. Es el gate de entrada al producto.

- **Stakeholders:** PO (define rangos y disclaimer), usuario final (entrega 6 datos), legal (disclaimer obligatorio por no-aptitud para alergias/condiciones médicas).
- **Restricciones:** sin cuentas, sin backend, sin edición posterior dentro del MVP. Una sola vez en la vida de la instalación.

## Alcance

**Incluye:**
- Pantalla de disclaimer legal/médico bloqueante.
- Onboarding multistep con exactamente 6 campos (sexo, edad, peso, altura, actividad, objetivo).
- Cálculo automático en background de TMB (Harris-Benedict revisada Roza-Shizgal 1984), TDEE, target kcal/día y split de macros (g CHO/PRO/GRA) según objetivo.
- Persistencia local del perfil completo y de la marca temporal de aceptación del disclaimer.
- Sección "Mi objetivo" consultable desde el menú con los valores calculados.

**No incluye (fuera de alcance):**
- Edición del perfil o de los cálculos tras finalizar el onboarding (requiere reinstalar).
- Sistema imperial (lb, in). Solo métrico.
- Login, cuentas, recuperación, sincronización.
- Filtros de alergenos, intolerancias o preferencias dietéticas.

## Criterios de aceptación de la US (alto nivel)

1. El usuario nuevo no puede saltarse el disclaimer.
2. Tras finalizar el onboarding queda persistido un perfil con TDEE, target kcal y g de CHO/PRO/GRA diarios.
3. Al finalizar el onboarding se navega automáticamente al menú semanal ya generado.
4. Los valores calculados son consultables desde la app sin volver al onboarding.

## Use Cases asociados

| UC      | Título                                          | Estado |
|---------|-------------------------------------------------|--------|
| UC-001  | Aceptar disclaimer legal/médico                 | draft  |
| UC-002  | Introducir datos antropométricos y objetivo     | draft  |
| UC-003  | Calcular TDEE y reparto de macros               | draft  |

## Dependencias

- **Bloqueada por:** ninguna (entrada del producto).
- **Bloquea a:** US-02 (sin perfil no hay plan), US-03 indirectamente (las reglas se aplican al generar plan).

## Notas

- Fórmulas y constantes a citar en código con referencia bibliográfica (Roza-Shizgal 1984, factores 1,2/1,375/1,55/1,725/1,9). Algunos valores quedan marcados como "a verificar al implementar" en el PRD (ajuste calórico por objetivo, alcance de la regla de verdura).
- Trazabilidad PRD: §5.1, §6 US-01, §11 (modelo de datos `UserProfile`), §17.1 AC-01..AC-13.
