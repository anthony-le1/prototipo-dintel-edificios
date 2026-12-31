# Estado de Dintel

> Léelo al iniciar y actualízalo al terminar cada tarea. Lo marcado como hecho **existe y funciona**.

**Última actualización:** 2026-12-31
**Fase actual:** cimientos escritos. La construcción no ha empezado.

## Hecho ✅

- Prototipo visual en `docs/prototipo/`, con agente de WhatsApp de demostración.
- Reglas críticas en `docs/sql/reglas.sql` y sus pruebas, ejecutadas en PostgreSQL 16.
- README y documentos: base de datos, decisiones, seguridad, cumplimiento, IA y borrador de contrato.

## En curso 🔄

- Nada.

## Antes de producción 🔒

- [ ] Completar la [lista obligatoria de seguridad](ANTES-DE-PRODUCCION.md), incluido activar Dependabot. Sin ella no se cargan datos reales.

## Siguiente ⏭️

1. Anthony revisa y aprueba las demás [decisiones](DECISIONES.md). El stack (D-01) ya está aprobado: FastAPI, PostgreSQL y n8n.
2. Leer el Decreto 462 completo con un abogado.
3. S0 · Cimientos: proyecto, Docker Compose según [Seguridad §8](SEGURIDAD.md#8-contenedores), migraciones y pruebas en la integración continua.
