# Decisiones de Dintel

Son **propuestas** hasta que Anthony las confirme. Al aprobar una, cambia su estado a «Aprobada» y anota la fecha. Vuelve al [README](../README.md).

| # | Decisión | Motivo | Estado |
|---|---|---|---|
| D-01 | Python con FastAPI | Suma un stack distinto al portafolio y acerca el proyecto al análisis de datos | Aprobada 2026-12-25 |
| D-02 | Jinja2 y HTMX, sin una aplicación aparte para las pantallas | Reutiliza el prototipo y consume menos memoria. Si las pantallas crecen, se evalúa React | Propuesta |
| D-03 | `edificio_id` y RLS en todas las tablas desde el inicio | Añadirlo después obliga a migrar todo | Propuesta |
| D-04 | Las reglas críticas viven en PostgreSQL | Una validación solo en pantalla se puede saltar | Propuesta |
| D-05 | n8n solo envía avisos y tareas; no escribe en la base | Si falla, el sistema sigue atendiendo | Propuesta |
| D-06 | Un servidor propio con Docker Compose | Un solo costo y mismo entorno en local. A cambio, el mantenimiento es nuestro | Propuesta |
| D-07 | Una persona aprueba cada pago | Una foto se puede alterar; el banco es la prueba | Propuesta |
| D-08 | Referencia única entre pagos registrados del edificio | Evita cobrar dos veces el mismo comprobante. **Riesgo:** dos bancos podrían repetir número; si pasa, se agrega el banco a la regla | Propuesta |
| D-09 | El interés se guarda como un cargo por mes o fracción | Si cambia la tasa o hay un abono, el cálculo anterior queda explicado | Propuesta |
| D-10 | Cada pago cubre primero intereses y luego expensas | Es el orden que se atribuye al artículo 19.6 del Decreto 462; hay que confirmarlo en el texto oficial | Propuesta |
| D-11 | El informe va por código y se guarda como se emitió | Cumple el deber de informar con los datos mínimos | Propuesta |
| D-12 | El sistema avisa, pero **no bloquea** accesos por su cuenta | Una restricción mal aplicada afecta derechos; la decide una persona | Propuesta |
| D-13 | La lectura con IA empieza apagada | Primero se registran los datos a mano; la IA exige evaluación previa | Propuesta |

### La D-01 con más detalle

| Opción | A favor | En contra |
|---|---|---|
| **FastAPI + PostgreSQL + n8n** (elegida) | Aprendizaje nuevo y control total | Acceso, respaldos y servidor se construyen desde cero |
| Next.js + Supabase, como Trufa | Reutiliza acceso, auditoría y avisos ya probados; se termina antes | No aporta un stack nuevo |

Anthony eligió la primera el 2026-12-25. Si aparece un cliente con prisa, se vuelve a revisar.

## Preguntas para el primer cliente

- [ ] ¿Cuántas unidades hay y cómo se calcula la alícuota de cada una?
- [ ] ¿Qué día vence la expensa según su reglamento interno?
- [ ] ¿En qué bancos reciben y se puede descargar el movimiento de la cuenta?
- [ ] ¿Cómo llevan hoy los saldos y desde cuándo hay deuda?
- [ ] ¿La asamblea ya aprobó cómo difundir el informe mensual?
- [ ] ¿Qué áreas comunes se restringirían por mora y quién lo decide?
- [ ] ¿Quién es el dueño y quién el arrendatario en cada unidad? Cambia a quién se avisa.

## Pendientes generales

- [ ] Revisar en SENADI que el nombre Dintel esté disponible.
- [ ] Releer la licencia de n8n antes de firmar.
- [ ] Contrato y anticipo antes de cargar datos reales.
