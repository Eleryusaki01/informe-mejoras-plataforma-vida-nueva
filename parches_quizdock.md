# Parches aplicados a QuizDock (v0.17.2)

Instancia en Docker Compose (`/home/borys/quizdock-casaos`), con volumenes de
solo lectura en `parches/` para conservar los cambios al recrear el contenedor.

| Archivo | Destino en el contenedor | Cambio |
|---|---|---|
| `client-index.html` | `/app/client/index.html` | Referencia a `qd-session.js` y al bundle con soporte de foto. |
| `client-qd-session.js` | `/app/client/qd-session.js` | Identidad automatica desde la plataforma (`/musica/juegos-identidad`), limpieza de estado al cambiar de usuario, presencia remota forzada, ocultamiento de apodo/avatar/presencia/cerrar sesion, foto real en la pantalla de ingreso. |
| `client-index-bundle.js` | `/app/client/assets/vn-bundle.js` | Componente de avatar modificado para renderizar una fotografia cuando el avatar es una URL. |
| `game.gateway.js` | `/app/dist/game/game.gateway.js` | El handshake del socket toma `X-Local-User` del encabezado inyectado por nginx antes que el valor del cliente. |
| `game.service.js` | `/app/dist/game/game.service.js` | El apodo de juego se toma siempre de la cuenta; limite de avatar ampliado a 300 caracteres. |
| `contracts-index.js` | `/app/node_modules/.../@quiz-dock/contracts/dist/cjs/index.js` | `NICKNAME_MAX` ampliado de 20 a 48 caracteres. |

La configuracion del servidor web de `serverhome` se actualizo para inyectar
`X-Local-User`, bloquear la reclamacion de anfitrion y el cierre de sesion de
QuizDock a estudiantes, y publicar los puntos de acceso de identidad y salida.
Se conservaron respaldos de `docker-compose.prod.yml` y de la configuracion de
nginx con marca de fecha.
