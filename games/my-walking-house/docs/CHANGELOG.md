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
