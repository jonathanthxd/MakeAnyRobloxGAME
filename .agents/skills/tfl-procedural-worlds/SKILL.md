---
name: tfl-procedural-worlds
description: Construir y verificar mapas procedurales de Roblox con rutas transitables, semillas repetibles, puntos de aparición y presupuestos de escena.
---

Define primero una topología de zonas y adyacencias. Cada zona necesita función jugable, acceso y un elemento que permita reconocerla. Registra semilla y versión del algoritmo. Usa generadores Random.new separados para geometría, recompensas y decoración para que cambiar el follaje no cambie la ruta.

1. Coloca aparición segura, destino y conexiones necesarias antes de decorar. Reserva altura libre, distancia de salto según el personaje, espacio para la cámara y accesos de vuelta. Conserva las piezas del usuario fuera del contenedor generado.
2. Comprueba la conectividad del grafo desde la salida. Valida suelo, pendientes, obstáculos, áreas de interacción y puntos de llegada con consultas espaciales y recorridos reales. Una ruta en el grafo puede ser imposible con el avatar.
3. Limita los intentos de colocación. Si se agotan, usa una ubicación determinista o regenera solo la región inválida. Evita ciclos infinitos. Alinea los bordes de regiones adyacentes a la misma referencia.
4. Divide la creación de mundos grandes en lotes. El servidor decide colisiones y premios. El cliente puede añadir decoración local que no cambie las rutas. Diseña la recuperación al alejarse y volver con streaming.
5. Prueba varias semillas, bordes y regeneraciones. Guarda una semilla fallida para reproducirla. Compara tiempos, instancias y memoria antes y después de regenerar. Corrige hasta que los objetivos sean alcanzables sin atajos.
