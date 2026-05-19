---
id: UC-002
title: Introducir datos antropométricos y objetivo
parent_us: US-01
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-002 — Introducir datos antropométricos y objetivo

> **US padre:** [US-01](../us/US-01_onboarding-y-perfil.md)

## Objetivo

Recoger los 6 datos del usuario (sexo, edad, peso, altura, actividad, objetivo) con validación de rango y navegación atrás sin pérdida, persistirlos al finalizar y disparar UC-003 + navegación al menú generado.

## Descripción

**Actor:** usuario nuevo, tras aceptar disclaimer.
**Pantallas:** Onboarding (multistep, 6 pasos).

### Precondiciones
- UC-001 cumplido (disclaimer aceptado).
- No existe `UserProfile` persistido.

### Flujo principal
1. La app muestra el paso 1 (sexo): selección excluyente hombre/mujer.
2. Pulsar "Siguiente" → paso 2 (edad): número entero, rango 18–99.
3. Paso 3 (peso): decimal con 1 decimal, rango 30,0–250,0 kg.
4. Paso 4 (altura): entero, rango 120–220 cm.
5. Paso 5 (nivel de actividad): única entre sedentario/ligero/moderado/activo/muy_activo.
6. Paso 6 (objetivo): única entre perder/mantener/ganar.
7. Pulsar "Finalizar" → persistir los 6 datos como `UserProfile` y disparar UC-003.
8. Navegar a la pantalla de menú semanal con un plan ya generado.

### Flujos alternativos / errores
- Valor fuera de rango: error inline rojo bajo el campo, botón "Siguiente" deshabilitado hasta corregir.
- Retroceder a un paso anterior: los valores ya introducidos se mantienen.
- Cierre de la app a mitad del onboarding: en MVP no se persiste estado parcial; al reabrir empieza desde el primer paso pendiente (definición exacta a confirmar en `/plan`).

### Postcondiciones
- `UserProfile` persistido con los 6 campos crudos.
- UC-003 ejecutado: `tdee_kcal`, `target_kcal_dia` y g de CHO/PRO/GRA persistidos.
- Plan semanal inicial generado y visible.

## Notas técnicas

- Unidades únicamente métricas (kg, cm). No mostrar toggle imperial.
- Tipos sugeridos: `sexo: enum`, `edad_anios: int`, `peso_kg: decimal(4,1)`, `altura_cm: int`.
- Validación de rangos en el formulario y en la capa de persistencia.
- Stack de navegación debe conservar valores al hacer back (Navigator 2.0 / state holder por step).

## Acceptance Criteria

### AC-04 — Orden y campos exactos del onboarding
- **Given** el usuario inicia el onboarding tras aceptar el disclaimer
- **When** recorre los pasos
- **Then** se le solicitan exactamente 6 datos en este orden: sexo (hombre/mujer), edad (años), peso (kg, 1 decimal), altura (cm, entero), nivel de actividad (5 opciones excluyentes), objetivo (3 opciones excluyentes)
- **Estado:** ⬜ pendiente

### AC-05 — Validación de rangos con error inline
- **Given** un valor fuera de rango (edad <18 o >99, peso <30,0 o >250,0 kg, altura <120 o >220 cm)
- **When** el usuario lo introduce
- **Then** el campo muestra error inline rojo y el botón "Siguiente" queda deshabilitado
- **Estado:** ⬜ pendiente

### AC-06 — Sistema métrico únicamente
- **Given** los campos peso y altura
- **When** el usuario los visualiza
- **Then** solo se ofrece kg y cm; no existe opción de unidades imperiales
- **Estado:** ⬜ pendiente

### AC-07 — Navegación atrás sin pérdida de datos
- **Given** el usuario ha introducido datos en pasos anteriores
- **When** retrocede a un paso anterior y vuelve a avanzar
- **Then** los valores previos siguen presentes en sus campos
- **Estado:** ⬜ pendiente

### AC-08 — Persistencia y navegación al menú al finalizar
- **Given** los 6 campos están dentro de rango
- **When** el usuario pulsa "Finalizar"
- **Then** los 6 datos se persisten en almacenamiento local y la app navega automáticamente a la pantalla de menú semanal con un plan ya generado
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas, tests al cerrar el UC. -->

## Dependencias

- **Bloqueado por:** UC-001.
- **Bloquea a:** UC-003 (cálculo), UC-004 (visualización del plan inicial).
