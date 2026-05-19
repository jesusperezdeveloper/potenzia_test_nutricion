---
id: UC-003
title: Calcular TDEE y reparto de macros
parent_us: US-01
status: draft
owner: PO
created: 2026-05-14
updated: 2026-05-14
---

# UC-003 — Calcular TDEE y reparto de macros

> **US padre:** [US-01](../us/US-01_onboarding-y-perfil.md)

## Objetivo

Calcular en background, al cerrar el onboarding, el TMB (Harris-Benedict revisada Roza-Shizgal 1984), el TDEE (TMB × factor de actividad), el target calórico diario ajustado por objetivo y el split de macros en gramos. Persistir todo junto al perfil y exponerlo en una sección "Mi objetivo" del menú.

## Descripción

**Actor:** sistema (sin UI propia; se dispara desde UC-002).
**Pantallas:** ninguna; los resultados se muestran en una sección del menú (UC-004).

### Precondiciones
- `UserProfile` con los 6 campos crudos recién persistido por UC-002.

### Flujo principal
1. Tomar sexo, edad, peso_kg, altura_cm del perfil.
2. Calcular TMB con Harris-Benedict revisada (Roza-Shizgal 1984), constantes diferenciadas por sexo.
3. Multiplicar TMB por el factor de actividad correspondiente (sedentario 1,2 / ligero 1,375 / moderado 1,55 / activo 1,725 / muy activo 1,9). Resultado = TDEE.
4. Ajustar el target calórico según objetivo: perder = TDEE − 500 kcal · mantener = TDEE · ganar = TDEE + 300 kcal.
5. Aplicar el split de macros: perder 40/30/30 · mantener 50/20/30 · ganar 50/25/25 (% CHO/PRO/GRA).
6. Convertir % a gramos diarios usando 4 kcal/g CHO, 4 kcal/g PRO, 9 kcal/g GRA.
7. Persistir `tdee_kcal`, `target_kcal_dia`, `target_g_cho_dia`, `target_g_pro_dia`, `target_g_gra_dia` en el `UserProfile`.

### Flujos alternativos / errores
- Datos del perfil inconsistentes (edad/peso/altura fuera de rango por bug de UC-002): no ejecutar, registrar warning interno.
- Cualquier error de persistencia: relanzar para que UC-002 muestre error y permita reintento.

### Postcondiciones
- Perfil enriquecido con los 5 valores derivados.
- Pantalla "Mi objetivo" muestra kcal/día y g de CHO/PRO/GRA.

## Notas técnicas

- **Citar publicación en código:** Roza AM, Shizgal HM. *The Harris Benedict equation reevaluated: resting energy requirements and the body cell mass.* Am J Clin Nutr. 1984;40(1):168-182.
- Constantes a documentar con comentario y referencia bibliográfica.
- Factores de actividad y ajuste calórico marcados como "a verificar al implementar" en el PRD §15.3 — confirmar fuente antes de cerrar el UC.
- Cálculo puramente determinístico, sin red, sin estado mutable.

## Acceptance Criteria

### AC-09 — TMB con Harris-Benedict revisada por sexo, constantes citadas
- **Given** un `UserProfile` con sexo, edad, peso_kg y altura_cm válidos
- **When** se ejecuta el cálculo
- **Then** el TMB se calcula con la fórmula Harris-Benedict revisada (Roza-Shizgal 1984) diferenciada por sexo, las constantes están documentadas en código y citadas en comentarios con referencia a la publicación
- **Estado:** ⬜ pendiente

### AC-10 — TDEE = TMB × factor de actividad
- **Given** un TMB calculado y un nivel de actividad seleccionado
- **When** se obtiene el TDEE
- **Then** se multiplica el TMB por el factor correspondiente: sedentario 1,2 · ligero 1,375 · moderado 1,55 · activo 1,725 · muy activo 1,9
- **Estado:** ⬜ pendiente

### AC-11 — Target kcal/día ajustado por objetivo
- **Given** un TDEE y un objetivo seleccionado
- **When** se calcula el target diario
- **Then** se aplica: perder = TDEE − 500 kcal · mantener = TDEE · ganar = TDEE + 300 kcal (fuente bibliográfica a documentar al implementar)
- **Estado:** ⬜ pendiente

### AC-12 — Split de macros por objetivo, gramos derivados y persistidos
- **Given** un target kcal/día y un objetivo
- **When** se calcula el reparto de macros
- **Then** se aplican los porcentajes — perder 40/30/30 · mantener 50/20/30 · ganar 50/25/25 (CHO/PRO/GRA) — los gramos diarios se derivan (4/4/9 kcal/g) y se persisten en el perfil
- **Estado:** ⬜ pendiente

### AC-13 — Valores calculados consultables desde "Mi objetivo"
- **Given** el perfil con valores calculados ya persistidos
- **When** el usuario abre el menú semanal
- **Then** existe una sección "Mi objetivo" que muestra kcal/día y g diarios de CHO/PRO/GRA
- **Estado:** ⬜ pendiente

## Evidencia

<!-- PRs, capturas, tests unitarios del motor de cálculo. -->

## Dependencias

- **Bloqueado por:** UC-002 (necesita los 6 datos crudos).
- **Bloquea a:** UC-004 (la pantalla "Mi objetivo" vive en el menú), UC-006 (el motor consume estos targets).
