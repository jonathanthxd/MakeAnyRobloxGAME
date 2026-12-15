---
name: tfl-playtest-analyst
description: Evaluar una partida de Roblox desde la perspectiva de un usuario nuevo, reproducir fallos, corregirlos y reunir pruebas de aceptación.
---

Entra como jugador nuevo sin usar teletransporte de depuración. Registra la primera señal que explica el objetivo, el primer acto con consecuencia, la primera recompensa y el camino a la segunda partida. Toma tiempos observados. Si un bot completó la ruta, no atribuyas sus opiniones a jugadores humanos.

- Compara los pasos del jugador con cada condición solicitada. Registra fallos de lógica, presentación, comprensión y rendimiento por separado. Prioriza pérdida de datos, imposibilidad de avanzar y desincronización antes de detalles estéticos.
- Prueba un recorrido exitoso, uno incompleto y un reintento. Si hay más jugadores, uno entra tarde, otro abandona durante una transición y ambos comprueban la misma acción. Revisa qué es local y qué se replica.
- Guarda el primer error de cada causa, la ruta del objeto, el estado esperado, el real y una forma de reproducirlo. Modifica la causa y repite el recorrido original y uno adyacente.
- Para retención distingue una predicción de un dato. Si hay telemetría autorizada, mide entradas, acción entendida, ronda terminada y segunda partida por cohorte sin guardar identificadores innecesarios.
- Al cerrar vuelve a abrir la versión guardada y revisa el estado inicial. Devuelve pruebas ligadas a esa versión. Cualquier requisito fallido vuelve a la cola de trabajo.
