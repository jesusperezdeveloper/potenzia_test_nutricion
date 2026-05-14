Quiero que generes un documento de auditoría de cobertura de producción para este proyecto.

## Contexto

Este proyecto es el MVP de una app de nutrición construido durante una masterclass. Quiero analizarlo contra las 8 dimensiones que toda app debe cumplir para considerarse lista para producción (metodología Spec Driven Development).

## Tarea

1. Analiza el código fuente de este proyecto: estructura de carpetas, package.json, archivos de configuración, migraciones de Supabase si existen, variables de entorno, componentes principales, llamadas a APIs externas, configuración de despliegue.

2. Para cada una de las 8 dimensiones (lista abajo), determina el estado real basándote en lo que ves en el código (no en lo que asumes). Usa estos valores:
   - ✅ Documentada y cubierta · está implementado y es producción-ready
   - 🟡 Parcial · está implementado pero falta algo o tiene riesgo conocido
   - ⬜ Pendiente · no está implementado o tiene un problema crítico

3. Crea el archivo `doc/concepts/prod_current_coverage.md` con la estructura exacta que te detallo abajo. Si la carpeta `doc/concepts/` no existe, créala.

## Las 8 dimensiones

1. **Identidad** — Auth, roles, recuperación de contraseña, sesiones, multi-dispositivo
2. **Datos** — Modelo de datos, migraciones versionadas, integridad referencial, backups
3. **Pantallas** — Patrones de estado, realtime, caché, sincronización entre dispositivos
4. **Lógica de negocio** — Centralización, testeabilidad, reutilización (cron, API, app)
5. **Permisos** — RLS en todas las tablas, secretos en backend (nunca frontend), auditoría
6. **Comunicación externa** — APIs externas con retries, caché, monitorización de costes
7. **Archivos** — Buckets privados, URLs firmadas, compresión cliente, CDN
8. **Despliegue** — Entornos dev/staging/prod, CI/CD, rollback, monitorización en prod

## Estructura del documento

```markdown
---
proyecto: "[nombre del proyecto detectado en package.json o README]"
fecha-auditoria: [fecha de hoy en formato YYYY-MM-DD]
tipo: "COVERAGE"
identidad: [emoji]
datos: [emoji]
pantallas: [emoji]
logica: [emoji]
permisos: [emoji]
comunicacion: [emoji]
archivos: [emoji]
despliegue: [emoji]
---

# Cobertura de Producción · [nombre del proyecto]

> Auditoría automática del estado actual del proyecto contra las 8 dimensiones de Spec Driven Development.

## Resumen ejecutivo

- ✅ Cubiertas: X/8
- 🟡 Parciales: X/8
- ⬜ Pendientes: X/8

**Veredicto:** [Prototipo / MVP avanzado / Cerca de producción / Producción]

**Top 3 prioridades para llegar a producción:**
1. [Dimensión + acción concreta]
2. [Dimensión + acción concreta]
3. [Dimensión + acción concreta]

---

## 1 · Identidad [emoji]

### Estado actual
[Qué encontraste en el código. Sé específico: cita archivos, líneas, configuraciones.]

### Qué falta para producción
- [Punto concreto]
- [Punto concreto]

### Evidencia
- `ruta/al/archivo.ts:L42` — [qué viste ahí]
- [si no hay evidencia, anótalo explícitamente]

---

## 2 · Datos [emoji]

[Misma estructura que 1]

---

## 3 · Pantallas y navegación [emoji]

[Misma estructura]

---

## 4 · Lógica de negocio [emoji]

[Misma estructura]

---

## 5 · Permisos [emoji]

[Misma estructura. ⚠️ Presta especial atención aquí — busca API keys en frontend, ausencia de políticas RLS en migraciones, llamadas a APIs externas desde código de cliente.]

---

## 6 · Comunicación externa [emoji]

[Misma estructura]

---

## 7 · Archivos [emoji]

[Misma estructura]

---

## 8 · Despliegue y entornos [emoji]

[Misma estructura]

---

## Roadmap recomendado

| Prioridad | Dimensión | Acción concreta | Estimación |
|---|---|---|---|
| 🔴 1 | [Dim] | [Acción] | [horas/días] |
| 🔴 2 | [Dim] | [Acción] | [horas/días] |
| 🟠 3 | [Dim] | [Acción] | [horas/días] |
| ... | ... | ... | ... |

## Notas para Claude en futuras iteraciones

- Stack detectado: [framework, backend, hosting]
- Convenciones del proyecto: [naming, estructura, patrones]
- Restricciones conocidas: [lo que encuentres en READMEs, comentarios, etc.]
```

## Reglas importantes

- **No inventes.** Si no encuentras evidencia de algo, escribe "No hay evidencia en el código revisado" en lugar de asumir.
- **Sé honesto en los emojis.** Si una dimensión está mal cubierta, ponlo en ⬜ aunque suene duro. El valor de este documento está en que sea preciso.
- **Cita archivos y líneas reales.** "RLS no aplicado en `meals`" no vale; "RLS no aplicado en `meals` (verificado en `supabase/migrations/20240115_init.sql` no contiene `ENABLE ROW LEVEL SECURITY`)" sí vale.
- **Si el código no tiene migraciones de Supabase versionadas en el repo**, marca Datos en 🟡 o ⬜ y dilo explícitamente.
- **Si encuentras API keys o secretos en código del cliente**, marca Permisos en ⬜ y destaca esto como prioridad 1 en el roadmap.

Empieza analizando la estructura del repo y luego procede dimensión por dimensión.
