# Cambios

## Prototipo inicial

- Se añadieron la raíz Rojo aislada, configuración autoritativa y reglas de dominio.
- Se añadieron perfil con concesión de sesión, casas y seis escenas procedurales.
- Se conectaron ciclo, viajes, recolección, rescate, ampliaciones, bitácora, mobiliario y canjes.
- Se añadieron secuencias de tres símbolos para cada postal.
- Se conservaron los escenarios originales Q001–Q068; todos siguen pendientes de observación real.

## Verificación automática

- GitHub Actions run 49691928480: compilación Luau, pruebas de reglas, construcciones Rojo y jerarquía del juego aprobadas.
- No cambia el estado pendiente de Q001–Q068, que requieren observar la experiencia en Roblox Studio.

## Guía y marcha

- La primera sesión guía al jugador a recoger el aro y después la tabla; el servidor concede F01 una vez, y el botón de omisión conserva esa recompensa.
- Las casas se desplazan durante WALK con su dueño a bordo; se añadió el hueco de escalera y una TrussPart para subir.
- Se amplió la validación de perfil para rechazar esquemas inconsistentes sin sobrescribirlos.

## Marcha del entorno y verificación final

- Durante WALK, la escena se traslada de forma gradual hasta 96 studs y se reconstruye al llegar a la siguiente parada.
- GitHub Actions run 49694573221, commit e920b6fd16ec92d544989a07f5138e546d14c4c3: compilación Luau, reglas, ambos builds Rojo, jerarquía del juego, pruebas estáticas y mocks aprobados.
- La CI no simula Roblox Studio; Q001–Q068 continúan PENDING y no se declara aceptación del juego.


## Integración en el lugar de desarrollo

- Conexión de Roblox Studio confirmada para Mi casa caminante (placeId 71107893008579, universeId 10788477655).
- La primera parada se construye desde el inicio del servidor; el ordinal inicial se establece en −1.
- Q016 corregido: una postal nueva sin paquetes paga 4 B al volver manualmente; una salida realmente vacía paga 0 B.
- BindToClose comparte una liberación idempotente con PlayerRemoving y espera el guardado final hasta 25 s.
- Suite de Studio: 10/10 pruebas de dominio. DataStore habilitado por el propietario; una clave temporal verificó carga, guardado, liberación y recarga, y fue eliminada.
- Prueba de humo en Play: inicio, HUD, recolección, regreso y colocación; no equivale a aceptación completa Q001–Q068.
- El lugar se guarda para prueba privada. No se publica al público ni se integran compras.

- GitHub Actions run 49706647806 aprobó la revisión actual ea77197106722056d463fe27b03e7e45dd132f6e tras alinear la prueba estática con Q016 y comprobar BindToClose.


## Recuperación de la guía y verificación de escena

- Un perfil que empezó a explorar antes de recoger el aro ya no pierde la guía: el aro reaparece al volver; la tabla aparece tras el aro, y F01 guardada retira ambos.
- El HUD vuelve a mostrar la pista de inicio para estados heredados de tutorial incompleto.
- Añadidos tres casos de integración de WorldBuilder; suite completa de Studio: 13/13.
- En Play, el perfil persistente de prueba mostró el aro al cargar. Se detuvo la sesión y se confirmó que el bloqueo DataStore quedó liberado.

- GitHub Actions run 49707664579 aprobó la integración de recuperación de guía, sus tres pruebas de WorldBuilder y el resto del pipeline.
