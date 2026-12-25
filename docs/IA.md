# Uso de modelos de IA en Dintel

> **Guía técnica, no asesoría legal.** Un abogado ecuatoriano especializado en datos personales debe revisarla antes de usar datos reales o firmar un contrato.

Vuelve al [README](../README.md). **Estado: apagada.** Primero los datos del comprobante se escriben a mano. En el prototipo la lectura es una simulación.

## Para qué serviría

Leer la foto de una transferencia y proponer **monto, fecha y referencia**. Nada más.

**No puede**
- Registrar un pago ni decidir de qué unidad es.
- Afirmar que un comprobante es auténtico: eso lo confirma el movimiento del banco.
- Calcular intereses, enviar avisos de mora o proponer restricciones.
- Responder sobre deudas en WhatsApp: el agente usa menú y palabras clave.

## Cómo se conecta

```mermaid
flowchart LR
  V["Vecino envía la foto"] --> S["Servidor<br/>valida el archivo"]
  S --> P{"¿IA activa?"}
  P -->|no| M["Datos escritos a mano"]
  P -->|sí| L["Modelo<br/>propone tres datos"]
  L --> C["Servidor<br/>valida formato y repetidos"]
  M --> A["Administración<br/>compara con el banco"]
  C --> A
  A -->|aprueba| DB[("PostgreSQL")]
```

## Reglas técnicas

1. El modelo devuelve tres campos con formato fijo. Todo lo demás se descarta.
2. El texto dentro de la imagen es dato, no instrucción.
3. No se le envía el nombre del vecino, la unidad ni su saldo.
4. Un campo dudoso queda vacío; no se adivina.
5. Los datos leídos se muestran junto a la foto y se pueden corregir.
6. Hay un tope de gasto mensual. Al llegar, se vuelve al registro a mano.

Antes de usar un modelo conviene probar un lector de texto (OCR) en el propio servidor: la foto no sale de ahí.

La base no deja activar la IA sin evaluación aprobada:

```sql
create table ia_configuracion (
  edificio_id uuid primary key references edificios(id),
  activa boolean not null default false,
  proveedor text,
  modelo text,
  tope_mensual_usd numeric(10,2) not null default 0,
  evaluacion_aprobada_en date,
  autorizacion_firmada_en date,
  check (not activa or (proveedor is not null and modelo is not null
    and tope_mensual_usd > 0 and evaluacion_aprobada_en is not null
    and autorizacion_firmada_en is not null))
);
alter table ia_configuracion enable row level security;
```

## Qué exige la norma ecuatoriana

La [Resolución SPDP-SPD-2026-0009-R](https://www.spdp.gob.ec/wp-content/uploads/2026/08/ResolIA.pdf) aplica cuando un sistema de IA trata datos personales, aunque el proveedor esté en otro país:

- **Antes de desarrollar:** gestión de riesgos y evaluación de impacto (artículo 6).
- **Informar a la persona** que hay tratamiento automatizado y para qué (artículo 5).
- **Anotarlo** en el registro de actividades de tratamiento.
- **Auditar** según el riesgo.

La [reforma 0037-R](https://avl.com.ec/la-spdp-publica-resolucion-que-modifica-el-uso-de-sistemas-de-ia/) extiende estos deberes al encargado que tenga acceso, visibilidad o control de los datos. Quitar los datos personales antes de enviar reduce el riesgo, pero no reemplaza la evaluación.

## Elegir proveedor

- [ ] Contrato **comercial o de API**, no una cuenta personal de chat.
- [ ] No entrena con los datos. Anthropic lo establece en sus [términos comerciales](https://www.anthropic.com/legal/commercial-terms).
- [ ] Tiempo de conservación conocido y aceptado. Cambia según el modelo y la función: [referencia de Claude](https://platform.claude.com/docs/en/build-with-claude/api-and-data-retention).
- [ ] Acuerdo de tratamiento de datos guardado.
- [ ] Costo probado con comprobantes ficticios.
- [ ] El código usa una interfaz propia, para cambiar de proveedor sin rehacer el sistema.

## Pruebas antes de activar

- [ ] 50 comprobantes ficticios de varios bancos, con respuesta esperada.
- [ ] Foto borrosa: deja el campo vacío.
- [ ] Foto con instrucciones escritas: no cambia nada.
- [ ] Referencia repetida: la detecta el servidor.
- [ ] Proveedor caído: se puede registrar a mano.

## Evaluación de impacto resumida

Se completa y se firma antes de activar.

| Pregunta | Respuesta |
|---|---|
| ¿Qué problema resuelve que el registro a mano no pueda? | [ ] |
| ¿Qué datos llegan al modelo? | [ ] |
| ¿Qué pasa si responde mal? | [ ] |
| ¿Cómo se detecta y quién corrige? | [ ] |
| ¿Hay datos de salud, de menores o de otra categoría especial? | [ ] |
| Riesgo final y decisión | [ ] |
| Fecha y responsable | [ ] |
