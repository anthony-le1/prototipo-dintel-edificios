# Dintel

Administración de edificios y conjuntos: **estado de pago por departamento**, **revisión de comprobantes**, **mora e intereses**, **informe mensual** y **cuenta del vecino**, con agente de WhatsApp.

**Estado:** prototipo visual terminado y cimientos escritos · la construcción todavía no empieza · **Actualizado:** 2026-12-25

![Portada de Dintel](docs/portada.jpg)

**Stack:** Python · FastAPI · PostgreSQL · n8n · Docker · HTMX

## Contenido

[Qué resuelve](#qué-resuelve) · [Pilares](#pilares) · [Diseño](#diseño) · [Arquitectura](#arquitectura) · [Tecnologías](#tecnologías) · [Módulos](#módulos) · [Roles](#roles) · [Modelo de datos](#modelo-de-datos) · [Seguridad](#seguridad-y-datos-personales) · [Costos](#ambientes-y-costos) · [Plan](#plan-de-construcción)

**En archivos aparte**

- [Estado](docs/ESTADO.md): qué existe y qué sigue; se lee primero
- [Base de datos](docs/BASE-DE-DATOS.md): tablas, reglas y [SQL ya probado](docs/sql/reglas.sql)
- [Decisiones](docs/DECISIONES.md): qué se propone, por qué y qué falta preguntar
- [Seguridad](docs/SEGURIDAD.md): aislamiento, n8n, respaldos e incidentes
- [Cumplimiento](docs/CUMPLIMIENTO.md): datos personales y lista previa a la primera venta
- [IA](docs/IA.md): lectura de comprobantes, límites y qué exige activarla
- [Contrato, borrador](docs/legal/CONTRATO-BORRADOR.md): para revisar con un abogado
- [CLAUDE.md](CLAUDE.md): reglas para trabajar en este repositorio
- [Prototipo](docs/PROTOTIPO.md): cómo abrirlo, manual de uso y créditos

## Qué resuelve

Los pagos llegan como fotos por WhatsApp, alguien los pasa a Excel y nadie sabe con certeza quién debe. Desde el 3 de agosto de 2026, el [Decreto 462](https://aena.com.ec/nuevas-reglas-para-morosos-en-condominios-decreto-ejecutivo-462-reforma-la-propiedad-horizontal-en-ecuador/) pide además un informe cada mes, intereses calculados y avisos con plazos.

**La regla que no se puede romper:** ningún pago se registra sin que una persona lo apruebe, y una referencia bancaria se registra una sola vez.

**Antes de construir:** conseguir un edificio dispuesto a probar con sus saldos y leer el Decreto 462 completo con un abogado. Ya hay competencia en Ecuador, como Cuotafy; hace falta una razón clara para elegir Dintel.

## Pilares

1. **El sistema lee, la persona decide.** Un comprobante leído es una propuesta hasta que la administración lo aprueba.
2. **Las cuentas se pueden explicar.** Cada interés guarda su mes, su tasa y su base.
3. **Lo registrado no se edita.** Un error se corrige con un movimiento nuevo.
4. **Cada vecino ve solo su unidad.** La base lo impide, no solo la pantalla.
5. **El informe sale solo.** Por código de unidad, sin nombres ni celulares.
6. **Listo para más de un edificio.** Toda tabla lleva `edificio_id`.

## Diseño

> El prototipo es la referencia visual. Si no coincide con esta sección, manda el [registro de cambios](#registro-de-cambios-de-diseño); si el cambio no está anotado, manda el prototipo.

![Animación de la portada de Dintel](docs/pantallas/animacion.gif)

El GIF va a pocos cuadros para que pese poco; en el prototipo el movimiento es fluido.

**Estilo:** corporativo limpio, dentro de la línea de lujo minimalista y serio. Blanco, grafito y azul petróleo; el edificio en 3D es el único elemento expresivo.

**Frase de portada:** El edificio, al día y a la vista.

### Color

![Paleta de Dintel](docs/pantallas/paleta.svg)

| Nombre | Valor | Dónde se usa |
|---|---|---|
| `blanco` | `#FFFFFF` | Fondo general |
| `acero` | `#EEF1F3` | Bloques de apoyo |
| `grafito` | `#12191F` | Texto y portada |
| `tinta-suave` | `#53606B` | Texto secundario |
| `linea` | `#DCE1E5` | Separadores decorativos |
| `borde-control` | `#7A8690` | Bordes de campos y botones |
| `petroleo` | `#0E5166` | Botón principal y selección |
| `al-dia` | `#F2B766` | Ventana encendida: al día |
| `mora` | `#AE2A20` | Solo para mora y errores |
| `registrado` | `#1D6B45` | Confirmaciones |

Contraste calculado con la fórmula de WCAG 2.2:

| Uso | Colores | Contraste | Resultado |
|---|---|---|---|
| Texto | `#12191F` sobre `#FFFFFF` | 17,7:1 | Cumple para texto |
| Texto secundario | `#53606B` sobre `#EEF1F3` | 5,7:1 | Cumple para texto |
| Botón principal | `#FFFFFF` sobre `#0E5166` | 8,8:1 | Cumple para texto |
| Mora | `#AE2A20` sobre `#FBEDEB` | 5,8:1 | Cumple para texto |
| Borde de control | `#7A8690` sobre `#EEF1F3` | 3,3:1 | Cumple para controles |

### Tipografía

| Uso | Familia | Peso | Detalle |
|---|---|---|---|
| Títulos y cifras | Inter Tight | 500 | Espaciado −0.025em |
| Texto y tablas | Inter | 400 a 600 | `1rem`, cifras de ancho fijo |

El estado nunca depende solo del color: siempre va escrito. En el sistema, las tipografías se sirven desde el propio servidor.

### Pantallas

| | |
|---|---|
| ![Resumen de Dintel](docs/pantallas/01-resumen.jpg)<br/>**Resumen.** Edificio, recaudación y pendientes | ![Pagos de Dintel](docs/pantallas/02-comprobantes.jpg)<br/>**Pagos.** Comprobante leído y qué revisar |
| ![Mora de Dintel](docs/pantallas/03-mora.jpg)<br/>**Mora.** Períodos, capital, interés y etapa | ![Informe de Dintel](docs/pantallas/04-informe.jpg)<br/>**Informe.** Por código de unidad |
| ![Vecino de Dintel](docs/pantallas/05-vecino.jpg)<br/>**Vecino.** Su deuda y envío de comprobante | ![Tableta de Dintel](docs/pantallas/tableta.jpg)<br/>**Tableta.** Conserva las dos columnas |

### Movimiento

| Qué se mueve | Cuándo | Cómo |
|---|---|---|
| **Edificio** | Al abrir | Los pisos bajan y se acomodan uno a uno; luego se encienden las ventanas, unos 3 s |
| **Ventana** | Al registrar un pago | Cambia al color del nuevo estado |
| **Giro** | Al mover el cursor | El edificio gira unos grados |
| **Lectura** | Al abrir un comprobante | Una línea recorre el recibo una sola vez |

El edificio usa three.js y solo se dibuja mientras algo cambia. Sin WebGL se muestra una imagen; el mismo dato está en la lista de departamentos.

### Agente de WhatsApp

| | |
|---|---|
| ![Dintel en celular](docs/pantallas/celular-portada.jpg) | ![Agente de WhatsApp de Dintel en celular](docs/pantallas/celular-whatsapp.jpg) |

- **Posición:** abajo a la derecha. No oscurece la página; el mismo botón abre y cierra.
- **Verde de WhatsApp** en el botón y la cabecera; colores de la marca en el resto.
- **Se presenta como asistente automático** y ofrece hablar con una persona.

### Cómo pasa el diseño al sistema

Se parte de `docs/prototipo/css/estilos.css`. Los colores quedan en variables; ninguno se escribe suelto:

```css
:root {
  --background: #FFFFFF;
  --foreground: #12191F;
  --card: #EEF1F3;
  --muted-foreground: #53606B;
  --primary: #0E5166;
  --primary-foreground: #FFFFFF;
  --destructive: #AE2A20;
  --success: #1D6B45;
  --border: #DCE1E5;
  --input: #7A8690;
}
```

### Qué se mantiene y qué puede cambiar

**Se mantiene**

- Limpio y sobrio: tablas claras, un botón principal por pantalla.
- El edificio como resumen visual.
- El rojo solo para mora. Sin lenguaje que avergüence a quien debe.

**Puede cambiar**

- Número de pisos y departamentos: el edificio 3D se arma con los datos.
- Para conjuntos de casas, la vista cambia a un plano.
- Nombre y logotipo, cuando exista una marca real.

### Registro de cambios de diseño

| Fecha | Cambio | Motivo |
|---|---|---|
| 2026-12-25 | Se documenta el diseño del prototipo | Punto de partida |

## Arquitectura

```mermaid
flowchart LR
  subgraph Personas
    V["Vecino"]
    A["Administración"]
    D["Directiva"]
    W["Usuario de WhatsApp"]
  end
  subgraph Servidor["Servidor · Docker Compose"]
    CAD["Caddy<br/>HTTPS"]
    API["FastAPI<br/>páginas y API"]
    DB[("PostgreSQL<br/>RLS y funciones")]
    N8["n8n<br/>avisos y tareas"]
    RES["Respaldo cifrado"]
  end
  subgraph Terceros
    META["WhatsApp Cloud API"]
    IA["Modelo de lectura<br/>apagado"]
  end
  V -->|su unidad| CAD
  A --> CAD
  D -->|solo lectura| CAD
  W --> META
  CAD --> API
  API -->|rol sin privilegios| DB
  N8 -->|token interno| API
  N8 --> META
  META -->|webhook con firma| CAD
  DB --> RES
  API -.->|si se activa| IA
```

### Cómo se conecta cada pieza

| De | A | Por dónde | Protección |
|---|---|---|---|
| Navegador | FastAPI | HTTPS por Caddy | Sesión en cookie `HttpOnly`, token CSRF y límite por IP |
| FastAPI | PostgreSQL | Rol sin privilegios de dueño | RLS: cada transacción fija su `edificio_id` |
| n8n | FastAPI | API interna | Token propio, red privada y solo dos operaciones: leer y confirmar avisos |
| n8n | WhatsApp | API oficial de Meta | Credenciales guardadas en n8n |
| WhatsApp | FastAPI | Webhook | Firma HMAC verificada antes de leer |
| PostgreSQL | Almacenamiento externo | Copia diaria | Cifrada; 30 días |

**n8n nunca toca la base de datos.** Si se cae, el sistema sigue atendiendo y los avisos quedan en espera.

### Qué automatiza n8n

| Flujo | Qué hace |
|---|---|
| **Tasa del mes** | Avisa a la administración que revise la tasa activa del Banco Central; una persona la confirma |
| **Recordatorio amable** | Unos días antes del vencimiento, a quien aceptó recibirlo |
| **Pago registrado** | Confirma al vecino |
| **Informe listo** | Avisa a la administración antes del día 10 |

### Flujo principal

```mermaid
sequenceDiagram
  actor V as Vecino
  actor A as Administración
  participant F as FastAPI
  participant B as PostgreSQL
  participant N as n8n
  V->>F: foto o datos de la transferencia
  F->>F: lee monto, fecha y referencia
  F->>B: guarda el pago «en revisión»
  A->>F: compara con el banco y elige la unidad
  F->>B: registrar_pago()
  alt Referencia nueva
    B->>B: cubre intereses y luego la expensa más antigua
    B-->>A: registrado, con su detalle
    N->>F: pide los avisos pendientes
    N-->>V: WhatsApp «pago registrado»
  else Referencia repetida
    B-->>A: rechaza el registro
  end
```

## Tecnologías

| Necesidad | Herramienta | Por qué |
|---|---|---|
| Servidor y API | Python + FastAPI | Validación con tipos, documentación automática y buen camino hacia análisis de datos |
| Pantallas | Jinja2 + HTMX | Reutiliza el HTML y CSS del prototipo; un solo servicio y menos memoria al desarrollar |
| Escena 3D | three.js | Ya está hecha en el prototipo |
| Base de datos | PostgreSQL 16 | Reglas y permisos por fila dentro de la base |
| Cambios de esquema | Alembic | Migraciones versionadas |
| Automatización | n8n | Los flujos se ven y se ajustan sin tocar el sistema |
| Despliegue | Docker Compose + Caddy | Lo mismo en local y en el servidor, con HTTPS automático |
| Pruebas | pytest, axe y OWASP ZAP | Reglas, accesibilidad y seguridad |

**Diferencia con Trufa, Brasa y los demás:** aquellos usan Next.js y Supabase. Aquí el servidor es propio, así que respaldos, actualizaciones y vigilancia quedan de nuestro lado.

**Licencia de n8n:** la edición gratuita permite crear y mantener automatizaciones para clientes y cobrar por ello, siempre que no se venda el acceso a n8n ni el cliente arme sus propios flujos allí. Hay que releer sus [preguntas frecuentes](https://docs.n8n.io/n8n-community-license/community-license/license-faq) antes de firmar.

## Módulos

| Módulo | Qué hace | Fase |
|---|---|---|
| Unidades y expensas | Alícuotas, vencimientos y expensas del mes | MVP |
| Comprobantes | Bandeja, referencia repetida, abonos y pagos sin identificar | MVP |
| Mora | Interés por mes o fracción y avisos con plazo | MVP |
| Informe mensual | Por unidad; queda guardado como se emitió | MVP |
| Cuenta del vecino | Su deuda y envío de comprobantes | MVP |
| WhatsApp | Saldo desde el celular registrado y envío de comprobantes | Fase 2 |
| Lectura de comprobantes con IA | Propone datos; la persona aprueba | Fase 2 |
| Convenios | Cuotas, vencimiento y reconocimiento por escrito | Fase 2 |
| Asambleas y liquidaciones | Aprobación de deudas con dos o más expensas vencidas | Fase 2 |
| Gastos del edificio | Presupuesto y comprobantes de egresos | Futuro |

## Roles

| Rol | Alcance |
|---|---|
| **Vecino** | Ve su unidad y envía comprobantes. |
| **Administración** | Unidades, pagos, mora, avisos e informe. |
| **Directiva** | Consulta totales e informes. No registra pagos. |

## Modelo de datos

```mermaid
erDiagram
  edificios ||--|{ unidades : tiene
  unidades ||--o{ unidad_personas : vincula
  usuarios ||--o{ unidad_personas : ocupa
  unidades ||--o{ expensas : debe
  expensas ||--o{ intereses : genera
  unidades ||--o{ pagos : envia
  pagos ||--o{ aplicaciones : cubre
  expensas ||--o{ aplicaciones : recibe
  unidades ||--o{ avisos_mora : recibe
  edificios ||--o{ informes : emite
```

El detalle está en [Base de datos](docs/BASE-DE-DATOS.md).

### Estados de `pagos`

```mermaid
stateDiagram-v2
  [*] --> en_revision
  en_revision --> registrado : aprueba una persona
  en_revision --> rechazado : con motivo
  registrado --> [*]
  rechazado --> [*]
```

Un pago registrado no se edita. Si hubo un error, se registra la reversión con su motivo (módulo por definir en la S3).

## Seguridad y datos personales

**Acceso**
- Permisos en dos capas: FastAPI revisa el rol y PostgreSQL aplica RLS.
- Bloqueo de 15 minutos tras 3 intentos y dos pasos para el rol con más permisos.
- n8n no se publica en internet: se entra por túnel o VPN.

**Datos personales**
- La deuda de una persona es información delicada: el vecino ve solo la suya, y el agente no responde por otra unidad.
- El informe va por código, sin nombres. Aun así, un código puede identificar a alguien: **la forma de difundirlo la define un abogado**.
- El comprobante trae datos bancarios. Se guarda en un espacio privado, con enlaces que vencen.

El detalle está en [Seguridad](docs/SEGURIDAD.md) y [Cumplimiento](docs/CUMPLIMIENTO.md). Es una guía técnica, no asesoría legal.

## Ambientes y costos

| Servicio | Al inicio | Con cliente |
|---|---|---|
| Servidor | Docker en la computadora | Servidor virtual pequeño, a cotizar |
| n8n | Edición gratuita, en el mismo equipo | Igual, en el mismo servidor |
| WhatsApp | Número de prueba de Meta | Meta cobra por mensaje; lo paga el cliente |
| Dominio | No hace falta | A nombre del cliente |
| Respaldo externo | Carpeta local | Almacenamiento aparte, a cotizar |

El costo que no se ve es el **mantenimiento del servidor**: debe estar en el precio mensual.

## Estructura prevista

```text
app/
  main.py                 Arranque y seguridad
  rutas/                  Una por módulo
  servicios/              Llaman a las funciones SQL
  plantillas/             HTML con Jinja2
  estaticos/              CSS, JS y tipografías
migraciones/              Alembic
pruebas/                  pytest y SQL
n8n/flujos/               Flujos exportados, sin credenciales
Dockerfile · .dockerignore · compose.yaml · Caddyfile
docs/                     Esta documentación
```

## Plan de construcción

| Fase | Entrega | Se da por terminada cuando |
|---|---|---|
| S0 · Cimientos | Proyecto FastAPI, Docker Compose, migraciones y pruebas | `docs/sql/pruebas.sql` pasa en la integración continua |
| S1 · Acceso | Login, dos pasos para administración, roles e invitación de vecinos | Un vecino no lee otra unidad ni por la API |
| S2 · Unidades y expensas | Alícuotas, vencimientos y carga inicial de saldos | El total coincide con el Excel del edificio |
| S3 · Comprobantes | Bandeja, registro, abonos y reversión | Una referencia no entra dos veces |
| S4 · Mora | Tasas, intereses, avisos y plazos | El cálculo coincide con casos revisados por un contador |
| S5 · Informe y resumen 3D | Informe mensual y edificio con datos reales | Un informe emitido no cambia |
| S6 · Avisos con n8n y WhatsApp | Recordatorios, saldo y envío de comprobantes | El agente no revela una deuda ajena |
| S7 · Cierre | OWASP ZAP, accesibilidad, respaldo y manuales | Restaurar un respaldo funciona |
| **Antes de producción** 🔒 | [Lista obligatoria de seguridad](docs/ANTES-DE-PRODUCCION.md) | Todas las casillas están marcadas, con fecha |

**Este plan no ha empezado.** Se activa cuando Anthony apruebe las [decisiones](docs/DECISIONES.md). Hasta entonces solo se usan datos ficticios.

**Fuera de la versión 1:** conexión directa con bancos, contabilidad completa, facturación electrónica, control de accesos y aplicación móvil nativa.

## Ver el prototipo

```bash
python -m http.server 8000 -d docs/prototipo
```

Abre `http://localhost:8000`. El manual de uso está en [Prototipo](docs/PROTOTIPO.md).

---

Proyecto de Anthony L.
