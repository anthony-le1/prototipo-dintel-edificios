# Base de datos de Dintel

Diseño propuesto para PostgreSQL 16. Vuelve al [README](../README.md).

Las reglas críticas ya están escritas en [`sql/reglas.sql`](sql/reglas.sql) y tienen sus pruebas en [`sql/pruebas.sql`](sql/pruebas.sql). Las demás tablas se crean al construir.

## Convenciones

- Llave primaria `uuid`. `edificio_id` en toda tabla de negocio; en la lista de abajo no se repite.
- Las llaves foráneas incluyen `edificio_id`, para que nada apunte a datos ajenos.
- Dinero en `numeric(10,2)`; momentos en `timestamptz`; días en `date`. Zona horaria: `America/Guayaquil`.
- Nombres en español y `snake_case`.
- La aplicación se conecta con un rol que **no es dueño** de las tablas y no puede borrar.

## Tablas

| Tabla | Campos principales |
|---|---|
| **edificios** | nombre, dirección, zona horaria |
| **usuarios** | nombre, correo, celular, clave con hash, activo |
| **unidad_personas** | usuario, unidad, relación (`dueño` / `arrendatario`), desde, hasta |
| **unidades** | código, alícuota |
| **expensas** | unidad, período, valor, vence |
| **tasas** | desde, tasa anual, quién la confirmó |
| **intereses** | expensa, mes de mora, tasa, base, valor — **no se edita** |
| **pagos** | unidad, monto, referencia, fecha, estado, saldo a favor, quién revisó |
| **aplicaciones** | pago, expensa, concepto (`interes` / `capital`), monto — **no se edita** |
| **avisos_mora** | unidad, detalle, enviado, vence, respuesta, resolución |
| **convenios** | unidad, deuda reconocida, cuotas, estado |
| **informes** | período, corte, contenido, quién emitió — **no se edita** |
| **consentimientos** | persona, finalidad, versión, canal, fecha, baja |
| **auditoria** | usuario, acción, registro, detalle — **solo insert** |

## Qué impide la base

| Riesgo | Cómo se evita | Qué pasa en la prueba |
|---|---|---|
| El mismo comprobante entra dos veces | Índice único de referencia entre pagos registrados | El segundo se rechaza |
| Un vecino registra su propio pago | RLS y `registrar_pago()` exigen el rol | Rechazado |
| Un vecino mira otra unidad | RLS por `unidad_id` | Ve cero filas |
| El interés se cobra dos veces | `unique (expensa_id, mes_n)` | Repetir la tarea no agrega cargos |
| Se cobra sin tasa | `cargar_intereses()` se detiene si falta | Avisa qué falta |
| Alguien cambia un pago registrado | Disparador que lo impide | Rechazado |
| Un informe cambia después de emitido | Un informe por período y sin edición | Rechazado |

## Cómo sabe la base quién pregunta

FastAPI abre cada petición en una transacción y fija el contexto a partir de la sesión, nunca de lo que envía el navegador:

```sql
begin;
select set_config('app.edificio_id', '<uuid de la sesión>', true);
-- consultas de la petición
commit;
```

El `true` final borra el valor al terminar. Así una conexión reutilizada no arrastra el permiso de otra persona. Sin contexto, no se ve ninguna fila.

## Cómo se calcula el interés

**Capital pendiente × tasa anual ÷ 12, por cada mes o fracción de mes** desde el día siguiente al vencimiento. Un día de atraso cuenta como un mes.

Ejemplo con tasa de 6,88 %, alícuota de $72 y vencimiento el 10 de noviembre. Al 25 de diciembre van un mes y una fracción, es decir, 2:

`72 × 6,88 % ÷ 12 = $0,41` por mes → **$0,82** ($0,41 + $0,41).

- Cada mes es un cargo aparte con la tasa de esa fecha, redondeado a centavos. El prototipo redondea el total, por eso puede diferir en un centavo.
- La tasa se carga con su fecha y una persona la confirma en la página del Banco Central. 6,88 % es la de noviembre de 2026 según [Terranec](https://terranec.com/blog/intereses-mora-alicuotas-decreto-462-calculadora).
- **Por confirmar con un abogado:** si se usa la tasa de cada mes, como aquí, o la del día del cobro.

## Ejecutar las pruebas

Con Docker, desde la raíz del repositorio:

```bash
docker run --rm -d --name dintel-db -e POSTGRES_PASSWORD=local -v "$PWD/docs/sql:/sql" postgres:16
docker exec dintel-db sh -c 'until pg_isready -h 127.0.0.1 -q; do sleep 1; done'
docker exec dintel-db psql -U postgres -v ON_ERROR_STOP=1 -q -f /sql/reglas.sql
docker exec dintel-db psql -U postgres -q -f /sql/pruebas.sql
docker stop dintel-db
```

La segunda parte imprime `ok` por cada regla y se detiene en el primer fallo.
