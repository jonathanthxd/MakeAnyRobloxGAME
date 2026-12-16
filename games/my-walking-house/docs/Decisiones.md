# Decisiones de implementación

- **Motor y sincronización:** Luau con Rojo y una raíz de proyecto propia; los scripts del juego no se mezclan con el simulador de la biblioteca.
- **Autoridad:** el servidor decide viajes, objetos coleccionados, solución de retos, economía, mejoras, propiedad de planos y muebles. El cliente solo solicita acciones.
- **Guía inicial:** el aro de latón habilita la tabla; la tabla concede una sola lámpara F01. Omitir también concede F01 sin costo.
- **Marcha:** durante WALK, el paisaje de la parada avanza hasta 96 studs y el entorno se reconstruye en la siguiente parada. Las patas de cada casa caminan y el servidor traslada al dueño que está a bordo. Un TrussPart comunica los pisos superiores.
- **Tiempo:** un reloj por servidor basado en `Workspace:GetServerTimeNow()`; el ciclo definido mide 240 s. El ordinal comienza en −1 para generar la primera parada inmediatamente. Al cerrar una parada, los viajes activos se liquidan como rescate.
- **Recompensa de recursos:** N1–N6 producen T=10, R=7, V=4; N1–N8 producen T=13, R=10, V=8. Con paquetes, B=min(nodos+4,12) y el regreso manual añade 4. Con cero paquetes, una postal nueva da 4 B al volver manualmente y un viaje realmente vacío da 0 B (Q016).
- **Postales:** secuencias 0–3 por jugador. Un fallo reinicia solo el reto actual; la postal se registra una vez al completar.
- **Perfil:** `UpdateAsync` con sesión de 120 s renovada por guardado; los cierres normales liberan el token mediante PlayerRemoving y BindToClose. En cierre abrupto queda un vencimiento de seguridad. Un fallo de carga produce perfil temporal y nunca reemplaza una carga válida.
- **Constructor:** cuadrícula de 4 studs, pisos habilitados por talla, hueco de escalera con TrussPart, límite por nivel, puerta despejada, objetos anclados no colisionables; el servidor comprueba posición y solapamiento.
- **Pases:** no integrados mientras no se conozcan IDs/precios vigentes y no se haya revisado el recibo. No se muestran ventas ni se simulan recibos.
- **Arte:** geometría procedural original de baja carga para poder iterar. No representa todavía la calidad ni el detalle final de las doce familias visuales.
- **Lugar actual:** la implementación está en el lugar vacío Mi casa caminante, placeId 71107893008579, universeId 10788477655. El lugar se guarda desde Studio. No se publica al público desde este proceso.
- **Pruebas registradas:** 10/10 reglas de dominio pasan en UnitTest; se verificó un ciclo DataStore Load/Save/Release/Load con una clave temporal eliminada al terminar. La aceptación integral Q001–Q068 sigue pendiente.

- **Reentrada de guía:** mientras falte F01, estados de tutorial antiguos como EXPLORING, COLLECTED o RETURNED recuperan el aro; RING recupera la tabla. F01 guardada es lo que cierra esta secuencia.
