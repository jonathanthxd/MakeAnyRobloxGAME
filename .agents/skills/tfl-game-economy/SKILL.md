---
name: tfl-game-economy
description: Diseñar y comprobar progreso gratuito, recompensas, inventarios y opciones cosméticas en Roblox.
---

Identifica primero qué resultado valora un jugador tras cada partida. Crea una tabla de fuentes, consumos, topes, moneda y ámbito de persistencia. Calcula tiempo hasta la primera mejora y hasta un objetivo avanzado para una persona principiante, una habitual y una experta. Mide intentos fallidos además de victorias.

- Simula varias sesiones con cero compras. Evita bloqueos de progreso, esperas punitivas, saldos negativos e intercambios circulares que generen valor infinito. Ajusta costes con datos de pruebas, sin presentar expectativas como ingresos reales.
- Las acciones envían una intención. En el servidor resuelve el precio, comprueba requisitos, aplica el intercambio y registra el identificador de operación. Comprueba la repetición de eventos y el abandono durante el guardado. Para intercambios locales usa library/modules/Ledger.luau.
- Diferencia un cosmético permanente, un producto consumible y una recompensa del mundo. En productos pagados, integra un único dueño de ProcessReceipt y garantiza deduplicación persistente por PurchaseId antes de confirmar la concesión. Si no hay persistencia fiable deja esa entrega pendiente. No mezcles pruebas con cobros reales.
- Da una vista previa legible, precio claro y opción de salir. El bucle completo debe funcionar gratis cuando ese sea el diseño acordado. Comprueba rechazo, reintentos y retorno a la partida.
- Documenta productos reales solo si existen. Separa las pruebas con doble local de las verificadas en Roblox y cualquier configuración por autorizar.
