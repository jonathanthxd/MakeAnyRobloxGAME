---
name: tfl-mobile-performance
description: Medir y corregir el coste de escenas, interfaces, VFX y lógica de Roblox en equipos modestos y pantallas táctiles.
---

Elige una ruta repetible con cámara, calidad gráfica, población, escena y duración conocidas. Recorre entrada, interacción más cargada y cambio de zona. Registra el equipo y distingue simulador de hardware real.

1. Toma una medición base. Registra tiempo por fotograma, picos, memoria, instancias, trabajo de scripts y red según las herramientas disponibles. Un objetivo de 60 FPS deja unos 16,7 ms y uno de 30 FPS unos 33,3 ms por fotograma. Ajusta el objetivo al dispositivo y al encargo.
2. Reproduce el pico. Separa CPU, GPU, físicas, carga y replicación. Cambia un factor cada vez. Revisa consultas por fotograma, conexiones duplicadas, sombras de objetos pequeños, partículas superpuestas, transparencias y texturas de alta resolución.
3. Reduce primero el coste que mediste. Usa señales para cambios discretos y actualizaciones espaciadas para información lenta. Preserva indicaciones jugables incluso si se reducen efectos decorativos.
4. Verifica zonas seguras, recortes, teclado táctil, botones visibles y compatibilidad con movimiento y salto. Comprueba orientación y resolución admitidas. Repite tras reaparecer y cambiar de cámara.
5. Recorre varias rondas y cierra menús repetidamente. Compara registros en las mismas condiciones. Si aumentan memoria o conexiones, busca quién conserva referencias. Incluye mediciones antes y después cuando existan.
