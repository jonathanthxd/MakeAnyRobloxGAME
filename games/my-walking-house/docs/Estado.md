# Estado de implementación

Fecha de actualización: 2026-12-15 (Bogotá). Rama: `game/my-walking-house`.

## Resultado actual

Se creó un prototipo de código aislado con:

- catálogo de 6 destinos, 3 órdenes de ruta, 18 postales y 60 muebles a partir de la especificación;
- reloj de ciclo de 240 segundos, casas por jugador con hasta cinco pisos, regreso manual y rescate automático;
- guía inicial por aro y tabla, lámpara F01 única y omisión segura; casas con patas animadas, desplazamiento del entorno durante WALK y traslado del propietario a bordo;
- perfiles con `UpdateAsync`, llave por UserId, concesión de sesión y modo temporal sin sobrescribir datos si falla la lectura;
- recompensas del recorrido derivadas de los nodos recogidos, liquidación de viaje idempotente y secuencias de postal individuales;
- progresión de ocho tallas, compra gratuita de planos con botones, canjes de materiales y colocación con validación de propiedad, piso, área y ocupación;
- HUD adaptable inicial, bitácora de postales y catálogo de construcción;
- configuración de Rojo y comprobación estática para los catálogos.

## Verificación

**No está declarado listo.** La CI del PR #1 terminó con éxito en el commit e920b6f (GitHub Actions run 49694573221): pruebas del generador, compilación Luau, pruebas de dominio, Rojo del repositorio y Rojo de My Walking House, comprobación de su jerarquía y mocks. El código compila y se empaqueta de forma reproducible. No se pudo volver a consultar Roblox Studio en el entorno actual: el conector MCP de Studio desapareció tras un cambio de entorno. No se escribieron ni guardaron cambios en ningún lugar de Roblox durante esta sesión. La fila de Studio pasó a llamarse “Mi casa caminante”, pero no pude inspeccionar su contenido ni confirmar que sea una copia segura.

Los 68 casos Q001–Q068 siguen en estado `PENDING`. No hay capturas auténticas de Play, consola, mediciones de rendimiento ni pruebas con participantes. La CI incluye la nueva animación del paisaje; pasó en GitHub Actions run 49694573221.

## Límites conocidos

- La guía inicial de aro y tabla ya existe; faltan la práctica aislada de 35 s, su rescate, el registro de cada hito y pruebas de reingreso.
- Los mundos son escenas procedurales de bloques; faltan arte final, caminos y retos visuales completos, interacciones de colosos, peligros, salvamento específico y escenas finales.
- La colocación es funcional a nivel de servidor, pero faltan vista previa de cuadrícula, herramientas para mover/eliminar desde UI, comportamientos de cada mueble y los 30 paneles de la especificación.
- El modo de idioma cambia parte del HUD; no se tradujeron todos los diálogos ni pistas.
- No están integrados los seis pases, recibos, precios regionales ni IDs. No se gastó Robux.
- DataStore no se habilitó ni se probó en este lugar; una sesión puede ser temporal.
- No se verificaron cuatro clientes, móviles, asistencia, calidad gráfica o condiciones reales de publicación.

## Para continuar

1. Volver a enumerar las sesiones MCP de Roblox Studio; inspeccionar el lugar “Mi casa caminante” antes de editar y confirmar que es un lugar de desarrollo aislado.
2. Sincronizar esta rama en ese lugar con Rojo; comprobar scripts y árbol, luego guardar la copia de desarrollo.
3. Confirmar la CI final del PR; si aparecen fallos en Studio, corregirlos y repetir.
4. Ejecutar Q001–Q068 dentro de Studio, guardar evidencia en `evidence/`, probar dos dispositivos móviles y cinco participantes.
5. Completar las tareas bloqueadas de `work.json`; ejecutar el gate del repositorio solo cuando existan evidencias reales.
