# Prototipo de Dintel

![Portada de Dintel](portada.jpg)

> Prototipo de demostración. La marca, las personas, los precios y las cifras son ficticios, y nada se guarda en un servidor.

## Cómo abrirlo

No necesita instalación. Desde la raíz del repositorio:

```bash
python -m http.server 8000 -d docs/prototipo
```

Luego abre `http://localhost:8000`. También funciona con la extensión Live Server de VS Code.

## Manual de uso

- **Resumen:** pasa el cursor o toca una ventana para ver el departamento. También se elige en la lista.
- **Pagos:** hay un caso normal, uno incompleto, uno sin identificar y uno repetido. Al registrar, el edificio cambia.
- **Mora:** la tasa es editable y el interés se recalcula por mes o fracción. Cada deuda avanza de aviso a convenio.
- **Informe:** «Copiar informe» lo deja listo para pegar en una hoja de cálculo.
- **Vecino:** envía un comprobante; llega a la bandeja de Pagos.
- **WhatsApp:** botón verde abajo a la derecha. Responde solo por el departamento 402.
- **Movimiento reducido:** si el equipo tiene activada esa opción, no hay animaciones.

Al recargar la página, todo vuelve a los datos de ejemplo.

## Manual técnico

HTML, CSS y JavaScript sin framework. Las tipografías se cargan desde Google Fonts y three.js r128 desde cdnjs.

```text
docs/prototipo/
  index.html               Estructura de la página
  css/estilos.css          Estilos, por secciones
  js/agente-whatsapp.js    Menú y conversación de demostración
  js/app.js                Lógica, datos de ejemplo y configuración del agente
  js/edificio.js          Escena en 3D
  img/                     Imágenes
```

El agente se configura en `js/app.js`, en `agenteWA({ … })`. Para abrir el chat de un número real, agrega `tel` con código de país y sin `+`: `tel: '593XXXXXXXXX'`.

## Imágenes

`img/edificio.webp` es una captura del propio edificio 3D. No hay fotos de terceros.
