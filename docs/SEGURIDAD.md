# Seguridad de Dintel

> **Guía técnica, no asesoría legal.** Un abogado ecuatoriano especializado en datos personales debe revisarla antes de usar datos reales o firmar un contrato.

Vuelve al [README](../README.md). Referencias: OWASP Top 10 y ASVS nivel 2.

## 1. Aislamiento

- **RLS en todas las tablas de negocio.** El `edificio_id` sale de la sesión; si llega en la URL, el formulario o el chat, se ignora.
- La aplicación usa un rol que no es dueño de las tablas: el dueño se salta RLS.
- El contexto se fija por transacción, para que una conexión reutilizada no mezcle datos.
- Las reglas y sus pruebas están en [`sql/`](sql/reglas.sql).

## 2. n8n

n8n guarda credenciales y ejecuta tareas, así que es la pieza más delicada.

- **No se publica en internet.** Se entra por túnel SSH o VPN, con usuario propio y dos pasos.
- No tiene acceso a PostgreSQL. Solo llama a la API interna para leer avisos y confirmar envíos.
- Su token es exclusivo, se puede revocar y no sirve para nada más.
- Los flujos se guardan en `n8n/flujos/` **sin credenciales**. Se revisa antes de cada commit.
- Se desactivan los nodos que ejecutan comandos y se actualiza al menos una vez al mes.
- Las ejecuciones guardadas se borran a los 7 días: contienen celulares.

## 3. WhatsApp

- Se verifica la firma HMAC de Meta antes de leer el mensaje.
- Un mensaje repetido no crea dos operaciones: su identificador es único.
- Un número desconocido recibe solo información general.

## 4. Acceso, servidor y secretos

- Contraseñas con Argon2id. Bloqueo de 15 minutos tras 3 intentos; dos pasos para el rol con más permisos.
- Cookies `HttpOnly`, `Secure` y `SameSite`; token CSRF en cada formulario.
- CSP sin código en línea. Jinja2 con escape automático: `|safe` no se usa con datos de personas.
- Los archivos subidos se validan por contenido y tamaño, y se guardan fuera de la carpeta pública. Sin SVG.
- Cortafuegos con solo 80 y 443 abiertos; SSH con llave. PostgreSQL no se expone.
- Los secretos van en variables del servidor, nunca en el repositorio. Uno expuesto se cambia ese mismo día.
- La auditoría solo admite registros nuevos. Los registros técnicos llevan identificadores, no nombres ni celulares.

## 5. Respaldos

- Copia diaria con `pg_dump`, cifrada y **fuera del servidor**, durante 30 días. Incluye archivos y flujos de n8n.
- Una vez al mes se restaura en un ambiente de prueba. Un respaldo que no se ha restaurado no cuenta.

## 6. Si ocurre un incidente

1. **Contener:** cerrar sesiones, cambiar claves y desactivar la función afectada. No borrar evidencia.
2. **Avisar.** Meta interna: avisar a la administración del edificio en menos de 24 horas.
3. **Documentar** en `docs/incidentes/AAAA-MM-DD.md`: qué pasó, qué datos, cuántas personas y qué se hizo.
4. **Corregir** y probar que no se repite.

| Quién avisa | A quién | Plazo máximo |
|---|---|---|
| Anthony, como encargado | La administración del edificio | 2 días |
| La administración del edificio, como responsable | Superintendencia de Protección de Datos y ARCOTEL | 5 días |
| La administración del edificio, como responsable | Personas afectadas, si hay riesgo para ellas | 3 días |

Son los plazos de los artículos 43 y 46 de la [LOPDP](https://procuraduria.utpl.edu.ec/sitios/documentos/NormativasPublicas/Ley%20de%20Org%C3%A1nica%20de%20Protecci%C3%B3n%20de%20Datos.pdf). Desde septiembre de 2026 la notificación se hace por el sistema de la Superintendencia y exige un protocolo de incidentes ([resumen](https://tempolegal.com/resoluciones-spdp-2026-que-hacer-empresa/)).

## 7. Pruebas antes de cada entrega

- [ ] `docs/sql/pruebas.sql` pasa completo.
- [ ] Un vecino no lee ni envía nada en nombre de otra unidad.
- [ ] El agente no responde por otra unidad, aunque insistan.
- [ ] El informe no contiene nombres ni celulares.
- [ ] El interés coincide con casos revisados a mano.
- [ ] Un mensaje de WhatsApp con firma falsa se rechaza.
- [ ] n8n no responde desde internet.
- [ ] Con n8n apagado, el sistema atiende; al volver, cada aviso sale una sola vez.
- [ ] No aparecen datos personales en los registros.
- [ ] Restauración de respaldo probada.
- [ ] OWASP ZAP y `pip-audit` sin hallazgos altos.
