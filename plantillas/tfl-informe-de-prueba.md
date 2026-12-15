---
name: tfl-informe-de-prueba
description: Prepara un informe breve para pasar a ChatGPT al probar un cambio de TFLives en Studio o al investigar un fallo de un juego.
enabled: true
---

Identifica el lugar de prueba, la acción que debería realizar el jugador y el resultado esperado. Si el proyecto usa el marcador TFL, anota también la revisión visible. Trabaja en modo de prueba. Conserva el proyecto sin editar mientras recoges evidencia.

1. Ejecuta la acción una vez si puedes. Anota dispositivo, modo de prueba y pasos mínimos. Si la prueba requiere dos jugadores, comprueba qué ve cada uno o marca esa parte como pendiente.
2. Separa los mensajes del servidor de los del cliente. Guarda el primer error relevante, su ruta y línea. Omite nombres de usuarios, claves y datos privados.
3. Si hay un fallo repetible, prueba una sola variación que permita distinguir entre dos causas. Aclara qué hipótesis apoya el resultado.
4. Devuelve un bloque en español que pueda pegarse en ChatGPT con revisión, pasos, esperado, observado, evidencia y siguiente comprobación. Usa «pendiente» para lo que no hayas ejecutado.
