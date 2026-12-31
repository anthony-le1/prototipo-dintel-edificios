# CLAUDE.md — Dintel

Instrucciones para cualquier IA o persona que trabaje en este repositorio. Léelas antes de empezar.

## Estado

**Cimientos escritos; la construcción no ha empezado.** Lee primero `docs/ESTADO.md`. Cuando Anthony apruebe las decisiones, se arranca por la S0. El prototipo está en `docs/prototipo/` y es la referencia de diseño. No cargues datos reales de personas en este repositorio.

## Qué leer

| Si la tarea toca… | Lee antes |
|---|---|
| Diseño, colores o animaciones | `README.md`, sección Diseño |
| Base de datos | `docs/BASE-DE-DATOS.md` y `docs/sql/reglas.sql` |
| n8n, WhatsApp, Docker o el servidor | `docs/SEGURIDAD.md` |
| Datos de personas, formularios o avisos | `docs/CUMPLIMIENTO.md` |
| Lectura de comprobantes o un modelo de IA | `docs/IA.md` |
| Una decisión ya tomada | `docs/DECISIONES.md` |

## Reglas que no se rompen

1. **Cada edificio ve solo lo suyo.** `edificio_id` y RLS en toda tabla. El valor sale de la sesión, nunca del navegador ni del chat.
2. **La aplicación no se conecta como dueña de la base.** El dueño se salta RLS.
3. **n8n no toca la base ni se publica en internet.** Sus flujos se guardan sin credenciales.
4. **Secretos fuera del código y del repositorio.**
5. **Nada de datos personales** en registros, errores ni mensajes de commit.
6. **No se agrega un dato personal ni un proveedor** sin anotarlo en `docs/CUMPLIMIENTO.md`.
7. **Nada se borra.** Se anula o se corrige con motivo.
8. **Ningún pago se registra solo.** Siempre lo aprueba una persona con `registrar_pago()`.
9. **Lo registrado y lo emitido no se edita.** Se corrige con un movimiento nuevo.
10. **El interés va por mes o fracción de mes,** con la tasa activa del Banco Central. No se calcula por día.
11. **Nadie ve la deuda de otra unidad,** tampoco por WhatsApp.
12. **El sistema no corta accesos ni servicios.**

No se afirma que el sistema «cumple la ley» en textos comerciales. Eso lo confirma un abogado.

## Antes de producción 🔒

Si la tarea es desplegar, cargar datos reales o entregar a un cliente, lee primero `docs/ANTES-DE-PRODUCCION.md`. Si queda una casilla sin marcar, **detente y díselo a Anthony**. No la marques sin haberlo comprobado.

## Al terminar

- Actualiza `docs/ESTADO.md`: qué quedó hecho y qué sigue.
- Regla nueva en la base: agrega su prueba en `docs/sql/pruebas.sql`.
- Cambio visual: actualiza la captura y el registro de cambios de diseño del README.
- Decisión nueva: anótala en `docs/DECISIONES.md`.
