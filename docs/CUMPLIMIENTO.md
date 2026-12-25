# Cumplimiento y datos personales de Dintel

> **Guía técnica, no asesoría legal.** Un abogado ecuatoriano especializado en datos personales debe revisarla antes de usar datos reales o firmar un contrato.

Vuelve al [README](../README.md). Normativa de datos personales revisada el 2026-12-25: LOPDP, su reglamento y las resoluciones 2026 de la Superintendencia de Protección de Datos Personales (SPDP).

## Primero: qué contrata el cliente

Todavía no hay cliente ni alcance definido. Las obligaciones dependen de lo que se venda, así que **las secciones siguientes aplican completas solo al nivel 3**.

| Nivel | Qué incluye | ¿Anthony trata datos? | Qué se firma |
|---|---|---|---|
| **1. Página web** | Sitio informativo y botón que abre el WhatsApp de la administración del edificio | No, si no hay formularios que guarden ni analítica | Contrato de desarrollo y entrega (Parte 1 del borrador) |
| **2. Web y agente** | Lo anterior y un agente que responde mensajes | **Depende de dónde funcione**, ver abajo | Parte 1 y, si los mensajes pasan por cuentas o servidores de Anthony o conserva acceso, también la Parte 2 |
| **3. Sistema con panel** | Usuarios, pagos, mora, informes y administración | **Sí**, como encargado | Contrato completo y revisión legal a fondo |

### El agente: cuándo Anthony queda fuera de los datos

«Solo conectar» no basta por sí mismo: si el número y el mensaje de una persona pasan por un servidor de Anthony, lo prudente es asumir que hay tratamiento de datos aunque no se guarden (el abogado lo confirma). Para reducirlo al mínimo:

- [ ] La cuenta de Meta, el número, el alojamiento y el dominio están **a nombre de la administración del edificio**, y los paga la administración del edificio.
- [ ] Las conversaciones no se guardan fuera de WhatsApp, y los registros técnicos no llevan teléfonos ni textos.
- [ ] Los comprobantes llegan directo al WhatsApp de la administración del edificio.
- [ ] Al entregar, Anthony retira sus accesos y se firma un acta. Si da mantenimiento, el acceso es temporal y queda registrado.
- [ ] Sin modelo de IA. Si se agrega, aplica [IA](IA.md) completo.

Si se cumple todo, Anthony actúa como desarrollador. Si conserva acceso o aloja el agente, es encargado y necesita al menos la Parte 2. **Opción más simple:** la aplicación WhatsApp Business de la administración del edificio, con mensaje de bienvenida y respuestas rápidas, sin ningún servidor.

Pasar de nivel obliga a revisar esta tabla **antes** de activar lo nuevo.

## 1. Quién responde por los datos

| Papel | Quién | Qué implica |
|---|---|---|
| Responsable | La administración del edificio | Decide para qué usa los datos, informa a las personas y obtiene su consentimiento |
| Encargado | La empresa de Anthony | Trata los datos solo según las instrucciones escritas de la administración del edificio |
| Subencargados | Los proveedores de la tabla de abajo | Deben constar en el contrato |

Ser encargado **no libera de obligaciones**: la ley prevé sanciones propias para el encargado. Y si la empresa usara los datos para fines propios, pasaría a ser responsable.

Base: artículos 34 y 47 de la [LOPDP](https://procuraduria.utpl.edu.ec/sitios/documentos/NormativasPublicas/Ley%20de%20Org%C3%A1nica%20de%20Protecci%C3%B3n%20de%20Datos.pdf) y 40 a 47 del [reglamento](https://www.gob.ec/regulaciones/reglamento-general-ley-organica-proteccion-datos-personales-0).

## 2. Qué se guarda y qué no

**Personas:** dueños, arrendatarios y personal de administración.

| Dato | ¿Se guarda? | Motivo |
|---|---|---|
| Nombre, celular y correo | Sí | Identificar al vecino y avisarle |
| Unidad y relación con ella | Sí | Saber a quién corresponde la deuda |
| Expensas, pagos e intereses | Sí | Administrar el edificio |
| Foto del comprobante | Sí, en archivo privado | Respaldo del pago. Puede traer datos bancarios de terceros |
| Número de cuenta bancaria | No se transcribe | Basta la referencia |
| Motivo personal del atraso | No | Si alguien lo cuenta, no se guarda |
| Cédula | No en la versión 1 | Solo si el abogado la exige para la liquidación |

Un dato que no está en esta tabla no se pide.

## 3. ¿Es tratamiento a gran escala?

**Hay que consultarlo antes de vender.** La norma incluye datos de **crédito** entre los que califican directamente. Que una deuda de expensas entre ahí no está claro: lo define el abogado o una consulta a la SPDP.

La [Resolución SPDP-SPD-2026-0005-R](https://www.spdp.gob.ec/wp-content/uploads/2026/08/Resolucion0005.pdf) suma seis variables. Con **6 puntos o más**, exige evaluación de impacto previa, delegado de protección de datos, registro ampliado y auditoría cada 12 meses. No encontramos una excepción por tamaño de empresa.

| Variable | Menos puntos | Más puntos |
|---|---|---|
| Personas en 12 meses | Hasta 1.000: 1 | 1.001 a 10.000: 2 · hasta 100.000: 3 · más: 4 |
| Tipos de datos por persona | Hasta 10: 0,5 | 11 a 30: 1 · 31 a 100: 2 · más: 3 |
| Categoría | Básicos: 0,5 | Una especial: 2 · varias, o grupos vulnerables: 3 |
| Frecuencia | Puntual: 0,5 | Periódica: 1 · continua: 2 |
| Permanencia | Ocasional: 0,5 | Menos de 3 años: 1 · 3 años o más: 2 |
| Alcance | Local: 1 | Nacional: 2 · transfronterizo: 3 |

- **Califican directamente, sin sumar:** salud, biometría, geolocalización, crédito, videovigilancia de espacios públicos y datos sistemáticos de menores.
- La norma tiene una contradicción: el artículo 11 dice que hasta 1.000 personas con datos básicos no llega al umbral, pero la fórmula puede dar más. Ante la duda, se hace una consulta a la SPDP.
- **Se calcula con cada cliente antes de firmar** y se guarda el resultado.

## 4. Informar y pedir permiso

- Aviso de privacidad visible antes de pedir datos: quién los usa, para qué, cuánto tiempo y cómo reclamar.
- Un consentimiento por finalidad y sin marcar por defecto. Administrar una cuenta no autoriza a enviar promociones.
- Se guarda fecha, finalidad, versión del texto y canal.
- **BAJA** detiene los avisos y queda registrada.
- Menores de 15 años: consiente su representante. De 15 a 17, pueden consentir con información sencilla.
- Una frase del contrato no basta para probar el consentimiento: el sistema debe poder mostrar el registro.

## 5. Derechos de las personas

Pueden pedir acceso, corrección, eliminación, oposición y una copia de sus datos.

1. La solicitud llega a la administración del edificio; si llega a Anthony, se la pasa el mismo día.
2. Se verifica la identidad sin pedir más datos de los necesarios.
3. Se responde en 5 días como meta interna. El artículo 62 fija 10 días para contestar el requerimiento.
4. Eliminar significa anonimizar: quedan montos y fechas sin datos de la persona.

## 6. Cuánto tiempo se guarda

| Dato | Plazo propuesto |
|---|---|
| Pagos, expensas e intereses | Mientras se administre el edificio; plazo final con el abogado y el contador |
| Foto del comprobante | 12 meses después de registrado |
| Personas que dejaron la unidad | 24 meses; luego se anonimizan |
| Conversaciones de WhatsApp | 6 meses |
| IP en la auditoría | 90 días |
| Respaldos | 30 días |

Los documentos contables siguen los plazos tributarios, fuera de este sistema.

## 7. Proveedores y contenido

| Proveedor | Para qué | Qué recibe | Estado |
|---|---|---|---|
| Proveedor del servidor | Alojar todo el sistema | Todos los del sistema | Por elegir |
| Meta (WhatsApp) | Mensajes | Celular y contenido del chat | Previsto |
| Almacenamiento externo | Respaldos | Copia cifrada | Por elegir |
| Proveedor de IA | Leer comprobantes | La imagen, sin nombre ni unidad añadidos | **No activo** |

- n8n no es un proveedor externo: funciona en el mismo servidor.
- Los proveedores suelen operar fuera del Ecuador. La SPDP indicó en 2026 que un encargado en el extranjero **no** es una transferencia internacional, siempre que haya un encargo válido y no use los datos para fines propios. Es una opinión no vinculante. [Oficio 0300](https://www.spdp.gob.ec/docs/consultas-absueltas/2026-2/oficio-n-spdp-ird-2026-0300-o/)
- Antes de activar uno: revisar su acuerdo de datos, la región donde aloja y guardar una copia.
- Sin reseñas inventadas, urgencia falsa ni promesas sin respaldo.

## 8. Antes de la primera venta

**Empresa**
- [ ] Constituir la S.A.S. o definir con el abogado y el contador cómo se factura mientras tanto. Hasta que exista, quien firma es Anthony como persona natural y puede responder con su patrimonio.
- [ ] Consultar si la empresa necesita **delegado de protección de datos** propio. La Resolución SPDP-SPD-2025-0028-R incluye a quienes se dedican a tecnologías de la información, con mención al desarrollo o despliegue de IA. [Resumen](https://msconsultores.com.ec/sentinel/empresas-obligadas-dpd/)
- [ ] Registro de actividades de tratamiento de la empresa.
- [ ] Protocolo de incidentes probado una vez.

**Cliente**
- [ ] Puntaje de gran escala calculado y guardado.
- [ ] Contrato y anexo de datos firmados ([borrador](legal/CONTRATO-BORRADOR.md)).
- [ ] Evaluación de impacto, si corresponde, **antes** de cargar datos.
- [ ] Aviso de privacidad y consentimientos aprobados por la administración del edificio.
- [ ] Cuenta de Meta Business a nombre de la administración del edificio.
- [ ] Pruebas de [Seguridad](SEGURIDAD.md) completas.

**Multas previstas para empresas privadas:** 0,1 % a 0,7 % del volumen de negocio por faltas leves y 0,7 % a 1 % por graves (artículos 71 y 72). No notificar una vulneración es falta grave.

## 9. Decreto 462 y propiedad horizontal

Reforma el reglamento de la Ley de Propiedad Horizontal. Es del 31 de julio de 2026 y se publicó en el Registro Oficial el 3 de agosto. **Esta tabla sale de resúmenes privados, no del texto oficial:** hay que leer el decreto completo antes de construir la S4.

| Tema | Qué dicen los resúmenes | Qué hace Dintel |
|---|---|---|
| Inicio de la mora | Desde el día siguiente al vencimiento, sin aviso previo | Empieza a contar ese día |
| Interés | Tasa activa del Banco Central por cada mes o fracción de mes | Un cargo por mes, con su tasa |
| Orden de un pago | Cobranza, intereses, extraordinarias, fondo de reserva y ordinarias | Intereses y luego expensas; faltan los otros conceptos |
| Aviso | Con el detalle; 5 días para pagar, justificar o pedir convenio | Guarda envío, plazo y respuesta |
| Respuesta | La administración resuelve en otros 5 días | Recordatorio del plazo |
| Informe | En los primeros 10 días del mes: estado por unidad y cartera vencida | Se prepara solo, por código |
| Restricciones | Solo áreas no indispensables; nunca agua potable, ingreso o parqueadero propio | No corta nada; solo avisa |
| Levantarlas | En 24 horas después del pago o convenio | Alerta a la administración |
| Dos o más expensas vencidas | La asamblea aprueba la liquidación en 30 días | Fase 2 |
| Convenio | Por escrito; dos cuotas incumplidas vencen el saldo | Fase 2 |

**Punto abierto:** el decreto pide difundir el estado de cada unidad y la ley de datos pide proteger a la persona. Mientras un abogado no lo resuelva, el informe no lleva nombres y su canal lo decide la administración.

Resúmenes consultados: [AENA](https://aena.com.ec/nuevas-reglas-para-morosos-en-condominios-decreto-ejecutivo-462-reforma-la-propiedad-horizontal-en-ecuador/) · [Lexis](https://www.lexis.com.ec/noticias/decreto-reforma-el-reglamento-de-propiedad-horizontal-sobre-mora-y-cobro) · [Boletín Contable](https://boletincontable.com/2026/08/03/reforma-reglamento-propiedad-horizontal-decreto-462/) · [Puente & Asociados](https://puenteasociados.com.ec/reformas-al-regimen-de-propiedad-horizontal-decreto-ejecutivo-no-462/) · [Terranec](https://terranec.com/blog/intereses-mora-alicuotas-decreto-462-calculadora)

## Fuentes

- [LOPDP](https://procuraduria.utpl.edu.ec/sitios/documentos/NormativasPublicas/Ley%20de%20Org%C3%A1nica%20de%20Protecci%C3%B3n%20de%20Datos.pdf) · [Reglamento](https://www.gob.ec/regulaciones/reglamento-general-ley-organica-proteccion-datos-personales-0)
- [Norma de IA, 0009-R](https://www.spdp.gob.ec/wp-content/uploads/2026/08/ResolIA.pdf) · [su reforma, 0037-R](https://avl.com.ec/la-spdp-publica-resolucion-que-modifica-el-uso-de-sistemas-de-ia/)
- [Norma de gran escala, 0005-R](https://www.spdp.gob.ec/wp-content/uploads/2026/08/Resolucion0005.pdf)
- [Encargados en el extranjero, oficio 0300](https://www.spdp.gob.ec/docs/consultas-absueltas/2026-2/oficio-n-spdp-ird-2026-0300-o/)
- [Resumen de resoluciones 2026](https://tempolegal.com/resoluciones-spdp-2026-que-hacer-empresa/) y [actividades con delegado obligatorio](https://msconsultores.com.ec/sentinel/empresas-obligadas-dpd/): fuentes privadas, confirmar con el texto oficial
