---
id: UC-001
title: Aceptar disclaimer legal/médico
parent_us: US-01
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-001 — Aceptar disclaimer legal/médico

> **US padre:** [US-01](../us/US-01_onboarding-y-perfil.md)

## Objetivo

Mostrar al usuario, en el primer arranque, un disclaimer bloqueante que explicite que la app no es apta para alergias/intolerancias/condiciones médicas, no sustituye consejo profesional y guarda los datos solo en el dispositivo. Sin aceptación no se accede al onboarding.

## Descripción

**Actor:** usuario nuevo (primera apertura de la app).
**Pantallas:** Disclaimer.

### Precondiciones
- Primera apertura tras instalación limpia (no existe registro `disclaimer_aceptado_en` en almacenamiento local).

### Flujo principal
1. La app detecta que no hay aceptación previa y muestra la pantalla de disclaimer.
2. El usuario lee el texto.
3. El usuario marca la checkbox "He leído y entiendo".
4. El botón "Continuar" se habilita.
5. El usuario pulsa "Continuar".
6. El sistema persiste la marca temporal de aceptación en almacenamiento local.
7. La app navega al primer paso del onboarding (UC-002).

### Flujos alternativos / errores
- Si la checkbox no está marcada, el botón "Continuar" queda deshabilitado.
- Si el almacenamiento local falla al persistir, mostrar error y permitir reintento (no avanzar).

### Postcondiciones
- `disclaimer_aceptado_en` persistido con timestamp.
- En arranques posteriores, la pantalla no vuelve a aparecer mientras la app esté instalada.

## Notas técnicas

- Persistir en la misma capa que `UserProfile` (a decidir en `/plan`: drift/Isar/Hive).
- Texto del disclaimer debe ser revisable sin recompilar idealmente; en MVP puede vivir como string hard-codeado.
- Requisito legal: el texto debe nombrar explícitamente "alergias, intolerancias, condiciones médicas" y la frase "no sustituye consejo profesional sanitario".

## Acceptance Criteria

### AC-01 — Disclaimer mostrado en primer arranque con contenido explícito
- **Given** la app se abre por primera vez tras instalación
- **When** se carga la pantalla inicial
- **Then** se muestra un disclaimer cuyo texto indica explícitamente que la app no es apta para personas con alergias, intolerancias o condiciones médicas, que no sustituye el consejo de un profesional sanitario, y que los datos se almacenan únicamente en el dispositivo
- **Estado:** ⬜ pendiente

### AC-02 — El disclaimer no se puede saltar
- **Given** el usuario está en la pantalla de disclaimer y la checkbox "He leído y entiendo" no está marcada
- **When** intenta pulsar "Continuar"
- **Then** el botón está deshabilitado y la navegación no avanza
- **Estado:** ⬜ pendiente

### AC-03 — El disclaimer no reaparece tras aceptarse
- **Given** el usuario ya aceptó el disclaimer en una sesión anterior y la app está instalada
- **When** abre la app de nuevo
- **Then** la pantalla de disclaimer no se muestra y la app navega al estado posterior (onboarding o menú)
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas, tests al cerrar el UC. -->

## Dependencias

- **Bloqueado por:** ninguno.
- **Bloquea a:** UC-002 (no se puede iniciar el onboarding sin disclaimer aceptado).
