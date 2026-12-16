# Decisiones de implementación

- **Motor y sincronización:** Luau con Rojo y una raíz de proyecto propia; los scripts del juego no se mezclan con el simulador de la biblioteca.
- **Autoridad:** el servidor decide viajes, objetos coleccionados, solución de retos, economía, mejoras, propiedad de planos y muebles. El cliente solo solicita acciones.
- **Guía inicial:** el aro de latón habilita la tabla; la tabla concede una sola lámpara F01. Omitir también concede F01 sin costo.
- **Marcha:** durante WALK, el paisaje de la parada avanza hasta 96 studs y el entorno se reconstruye en la siguiente parada. Las patas de cada casa caminan y el servidor traslada al dueño que está a bordo. Un TrussPart comunica los pisos superiores.
- **Tiempo:** un reloj por servidor basado en `Workspace:GetServerTimeNow()`; el ciclo definido mide 240 s. Al cerrar una parada, los viajes activos se liquidan como rescate.
- **Recompensa de recursos:** N1–N6 producen T=10, R=7, V=4; N1–N8 producen T=13, R=10, V=8. La liquidación de botones usa cuatro de base más uno por nodo y hasta cuatro de regreso manual, conforme a Q013–Q016.
- **Postales:** secuencias 0–3 por jugador. Un fallo reinicia solo el reto actual; la postal se registra una vez al completar.
- **Perfil:** `UpdateAsync` con sesión de 120 s renovada por guardado; fallo de carga produce perfil temporal de sesión y nunca reemplaza una carga válida.
- **Constructor:** cuadrícula de 4 studs, pisos habilitados por talla, hueco de escalera con TrussPart, límite por nivel, puerta despejada, objetos anclados no colisionables; el servidor comprueba posición y solapamiento.
- **Pases:** no integrados mientras no se conozcan IDs/precios vigentes y no se haya revisado el recibo. No se muestran ventas ni se simulan recibos.
- **Arte:** geometría procedural original de baja carga para poder iterar. No representa todavía la calidad ni el detalle final de las doce familias visuales.
- **Lugar:** solo se puede sincronizar sobre una copia vacía y separada de desarrollo. No se publica desde este proceso.
