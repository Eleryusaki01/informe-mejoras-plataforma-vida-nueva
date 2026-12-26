# Informe técnico — Mejoras a la Plataforma Escolar Vida Nueva y QuizDock

**Fecha:** 26 de diciembre de 2026  
**Ámbito:** Plataforma Escolar Vida Nueva (`www.uevidanueva.online`) y su integración con QuizDock (`juegos-vn.2-25-220-225.sslip.io`).

## 1. Resumen ejecutivo

Durante la jornada de trabajo se corrigieron fallos críticos de la plataforma y se amplió la integración con QuizDock para que los docentes puedan crear y asignar tests por curso y materia, y para que los estudiantes puedan responderlos en dos modalidades: en vivo (con PIN) o como tarea asíncrona dentro de un plazo configurable. También se reforzó la identidad de los participantes y se corrigieron problemas de sesión, visualización y estabilidad.

## 2. Trabajos realizados

### 2.1 Juego del Cuarenta
- Se corrigió un bloqueo (deadlock) de PostgreSQL en la señalización de voz en vivo: la creación de tablas e índices se ejecutaba en cada petición y competía con los INSERT concurrentes. Ahora la estructura se verifica una sola vez por proceso y los endpoints de voz reintentan ante `DeadlockDetected` y `SerializationFailure`.
- Al cerrar una sala por parte del creador, los rivales son retirados automáticamente, se detiene su llamada de voz/micrófono y se les muestra un aviso de "Sala eliminada" antes de redirigirlos al lobby con el mensaje correspondiente.

### 2.2 Panel del estudiante
- El botón de correo de la barra superior funciona igual que en el panel docente: panel desplegable con últimos mensajes, fotos de remitentes, indicador de no leídos, actualización periódica, apertura del mensaje en el marco interno y cierre con clic fuera o tecla Escape.
- Se agregó el acceso directo a "Juegos educativos (mis tests)" dentro del menú JUEGOS.

### 2.3 Integración QuizDock: roles e identidad
- La plataforma inyecta el nombre real del usuario autenticado mediante el encabezado `X-Local-User` a través de nginx, y QuizDock lo utiliza para el REST y para el socket. Se evita que un estudiante suplante el nombre de otra persona.
- Solo las cuentas con rol docente pueden reclamar el asiento de anfitrión y acceder al área de creación/presentación de tests. A los docentes activos se les asigna además el rol `host` permanente al entrar a QuizDock, de modo que varios docentes pueden crear tests aunque otro ocupe el asiento de anfitrión.
- Los estudiantes acceden como jugadores (`player`): no pueden crear tests, no pueden reclamar el asiento de anfitrión y no pueden cerrar sesión dentro de QuizDock.
- Al cerrar sesión en la plataforma se elimina la cookie de QuizDock mediante el puente `/musica/juegos-salir`; si entra otro estudiante en el mismo navegador, el estado local de QuizDock se limpia automáticamente al detectar el cambio de identidad.
- En la pantalla de ingreso a una partida se muestran el nombre real y la fotografía del estudiante, con el campo "Apodo", el botón de avatar aleatorio y el selector de presencia ocultos. El apodo se fuerza en el servidor y la presencia se establece en "A distancia" para que la pregunta y las opciones lleguen al dispositivo.
- La fotografía real del estudiante se usa también en el lobby, la lista de jugadores, el podio y los resultados: el avatar enviado es la URL de la foto y el componente de avatar de QuizDock se amplió para renderizar imágenes.

### 2.4 Asignación de tests por curso y materia
- Se creó el módulo `/musica/juegos/tests` para docentes y estudiantes.
- El docente ve sus cuestionarios de QuizDock, su estado (Listo/Borrador), número de preguntas y si están en vivo; puede abrirlos en QuizDock, asignarlos a una combinación de curso y materia de su carga académica y quitar asignaciones.
- Se detectan las partidas en vivo consultando Redis de QuizDock; si el docente presentó un quiz, el estudiante ve en su lista el PIN de la sala y el botón "Unirse ahora" que abre directamente `/join/<PIN>`.
- El estudiante ve los tests asignados a su curso; la lista se actualiza automáticamente cada 10 segundos.

### 2.5 Modo tarea asíncrono
- Cada asignación admite una fecha y hora de cierre opcional. Los estudiantes pueden responder el test como tarea individual desde la plataforma, sin que el docente esté conectado, dentro del plazo configurado.
- El intento es único; la calificación se realiza en el servidor consultando directamente las preguntas y respuestas de QuizDock, sin exponer las respuestas correctas en el formulario.
- Se soportan preguntas de opción única, opción múltiple, verdadero/falso, respuesta escrita, numérica e `image_choice` (ordenamiento y encuestas quedan excluidas del puntaje).
- El docente dispone de una pantalla de resultados por asignación con la lista de estudiantes del curso, estado de entrega, puntaje y fecha de envío.
- Al finalizar un intento, el estudiante observa su resultado (`aciertos/total`); si pasó la fecha límite, el test aparece como cerrado.

### 2.6 Otras correcciones realizadas
- Se diagnosticó y corrigió el cierre de Firefox por memoria (OOM killer): una pestaña de video consumió 25 GB de RAM. Se ajustó el perfil (límite de procesos de contenido, descarga de pestañas inactivas) y se programó un vigilante de memoria.
- Se corrigió la conexión Bluetooth del auricular (estaba en perfil de manos libres mononucleo a 16 kHz en lugar de A2DP estéreo).
- Se detuvo un servicio en bucle que generaba pitidos por intentar transmitir audio desde una PC apagada.
- Se restauraron preferencias de red de Firefox que desactivaban preconexiones y prefetch, penalizando la navegación.

**Nota:** las correcciones de los puntos 2.1 a 2.5 corresponden a cambios en la plataforma y en QuizDock y se encuentran respaldadas en los enlaces de la sección 4. Las tareas de soporte del punto 2.6 son ajustes de configuración del equipo y no alteran el código de la plataforma.

## 3. Verificación

| Comprobación | Resultado |
|---|---|
| Señalización de voz de Cuarenta concurrente | Sin errores de deadlock en el registro tras el despliegue |
| Cierre de sala con rival conectado | Rival retirado con aviso y micrófono liberado |
| Panel de correo del estudiante | Muestra mensajes recientes, no leídos y abre el mensaje en el marco |
| Reclamación de anfitrión por estudiante | Rechazada (HTTP 403) |
| Creación de quiz por estudiante | Rechazada (HTTP 403) |
| Reclamación de anfitrión por docente | Aceptada (HTTP 200) |
| Eliminación de cookie de QuizDock al salir | Respuesta 303 con `Set-Cookie` expirada |
| Asignación a un curso y visualización del estudiante | Visible con PIN en vivo y enlace `/join/<PIN>` |
| Envío de tarea asíncrona | Formulario de 10 preguntas, envío 10/10, estado Entregado |
| Resultados del docente | Lista del curso con estado, puntaje y fecha |
| Estado del servicio de la plataforma | Activo y sin errores tras reinicio |

## 4. Enlaces y respaldos

- **Carpeta de Google Drive con el informe y los archivos de respaldo:**  
  https://drive.google.com/open?id=1R5xuT7x9YiU3CJagZUOdPpDXQTP87g5v
- **Repositorio de documentación en GitHub:**  
  https://github.com/Eleryusaki01/informe-mejoras-plataforma-vida-nueva
- **Plataforma escolar:** https://www.uevidanueva.online
- **Instancia de QuizDock:** https://juegos-vn.2-25-220-225.sslip.io

Los archivos que respaldan este informe son:

| Archivo | Contenido |
|---|---|
| `INFORME_TECNICO_MEJORAS_PLATAFORMA_VIDA_NUEVA.pdf` | Este informe. |
| `documentacion_tecnica.md` | Detalle de los cambios, archivos modificados y decisiones. |
| `esquema_tablas_juegos.sql` | DDL de las tablas `juegos_asignaciones` y `juegos_intentos`. |
| `parches_quizdock.md` | Relación de parches aplicados a QuizDock y su destino. |

Los enlaces de Google Drive y GitHub deben abrirse sin necesidad de iniciar sesión.
