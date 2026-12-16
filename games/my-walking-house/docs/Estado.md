# Estado de implementación

Fecha de actualización: 2026-12-15 (Bogotá). Rama: `game/my-walking-house`.

## Resultado actual

Prototipo jugable integrado en la experiencia de Roblox Studio que indicó el propietario:

- Experiencia Mi casa caminante, placeId `71107893008579`, universeId `10788477655`.
- Catálogos de datos: 6 destinos, 3 órdenes de ruta, 18 postales, 60 planos de muebles y progresión de 8 tallas.
- Ciclo autoritativo de 240 s, parcelas separadas por jugador, salida, recolección, retorno manual y rescate por cierre de parada.
- Casas con patas articuladas y movimiento; el jugador que está a bordo se traslada con ella.
- Guía por aro y tabla, lámpara inicial F01, ampliación, canjes, bitácora y colocación validada por servidor.
- Perfil con DataStore y token de sesión. Los datos de lectura fallida no se reemplazan con un perfil nuevo.
- HUD inicial bilingüe, catálogo y bitácora. La tecla/botón de idioma alterna las cadenas visibles de la interfaz principal.

## Verificación observada

- Roblox Studio conectado en modo Edit al lugar de destino; después se ejecutó Play y se guardó la versión de trabajo en el lugar de desarrollo.
- En Play se vio la primera parada, HUD, interacción de exploración, recolección de un paquete, regreso a casa y colocación de un mueble. Es una prueba de humo; no cubre todos los casos.
- La suite de Studio ejecutó 13 casos: 10 reglas de dominio y 3 integraciones de construcción; 13 pasaron y 0 fallaron. Incluye límites del ciclo, Q013–Q016, idempotencia, reglas de mejora, colocación, recompensas inválidas y nombres.
- DataStore: lectura persistente del perfil del lugar confirmada. Una prueba aislada con clave temporal comprobó Load, Save, Release y recarga del saldo; la clave de prueba se eliminó.
- Se añadió cierre seguro con BindToClose. En Play el perfil cargó como persistente; al detener el servidor, el perfil terminó sin token de sesión activo.
- El perfil de prueba que había salido antes de terminar la guía recuperó el aro en la siguiente ejecución; se confirmó aro visible y sin tabla hasta recogerlo.
- La consola de juego no mostró errores de scripts en la última ejecución. Los mensajes internos de herramientas/CoreGui no forman parte de la salida del juego.
- CI de la revisión actual: GitHub Actions run `49706647806`, commit `ea77197106722056d463fe27b03e7e45dd132f6e`; las comprobaciones del repositorio pasaron.

## Estado de aceptación

Este resultado se presenta como **prototipo jugable**, no como una versión que cumpla todos los criterios de la especificación. Q001–Q068 y A01–A18 siguen sin una batería completa de evidencias.

## Límites pendientes

- Faltan las pruebas completas de la guía en perfil nuevo, reentrada en cada hito, rescate de la práctica y veinte ciclos consecutivos.
- Los destinos se generan con geometría procedural de prototipo; faltan arte final, retos visuales completos, interacción de los seis colosos, peligros, audio y escenas narrativas finales.
- El editor tiene catálogo y colocación básicos. Faltan herramientas completas de mover/eliminar, comportamientos de los muebles, jardín/piscina y validación de todos los pisos y tallas.
- La interfaz no contiene las 30 vistas de la especificación ni se ha comprobado en móvil/tableta/mando, con texto grande, contraste alto, movimiento reducido y silencio.
- No se ha probado una sesión con cuatro jugadores ni una visita social de extremo a extremo. No se reunieron cinco participantes nuevos.
- Los seis Game Pass no tienen IDs ni recibos comprobados. No se muestran compras ni se gastó Robux.
- Faltan pruebas de fallos DataStore, concurrencia, migración y recuperación con sesiones simultáneas.
- Falta medir memoria, FPS y tiempo de carga en dispositivos reales, comprobar las doce familias de tomas y ensayar la reversión.

## Cómo probarlo

Abre el lugar guardado en Roblox Studio y pulsa Play. El botón de idioma permite alternar el HUD entre español e inglés. Prueba la casa, la salida durante Explore, los recursos, la baliza de retorno, la bitácora, los canjes y Construir. No se publicó la experiencia al público.

## Siguiente trabajo ejecutable

1. Recorrer Q001–Q068 en Studio y conservar una evidencia por caso; completar los subcasos de cada criterio.
2. Terminar la guía desde un perfil limpio y comprobar guardado, reconexión y liberación de sesión.
3. Completar los mundos, colosos, construcción y convivencia según las secciones 04–18 de la especificación.
4. Ejecutar pruebas multicliente y en dispositivos objetivo; corregir regresiones.
5. Mantener A01–A18 abiertos hasta que cada uno tenga evidencia real en la revisión que se entregará.