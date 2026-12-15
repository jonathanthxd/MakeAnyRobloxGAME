# De la idea a un proyecto independiente

Selecciona una ruta sin pedir al usuario decisiones ordinarias. El encargo completo manda sobre los ejemplos. Combina sistemas cuando la idea sea híbrida. En cada fila hay una prueba que podría demostrar que una implementación está incompleta.

## Origen del trabajo

| Situación | Decisión y primer cambio verificable |
| --- | --- |
| Idea nueva | Especifica la acción distintiva en una frase. Crea una copia con `libre` si no encaja en un ejemplo. Implementa la mecánica antes del contenido masivo. |
| El usuario aportó su proyecto | Duplica el .rbxlx o .rbxl, o trabaja en una rama aparte de sus fuentes. Registra versión, paquetes, place IDs, claves lógicas de datos y recorrido de referencia. Corrige sin cambiar contratos que ya funcionan. |
| Reutilizar la biblioteca | Selecciona un modo o copia módulos sueltos. Adapta las reglas, texto, controles, terreno y arte. Sustituye también las sondas y las pruebas que ya no correspondan. |
| Solo hay un enlace de referencia | Describe patrones generales, crea sistemas originales y usa contenido propio o autorizado. Un enlace a una experiencia jugable no proporciona el código ni los recursos editables de sus creadores. |
| Juego personal basado en un proyecto existente cuyo código no llegó | Avanza con la parte independiente y deja preparada una integración. Si la fidelidad requiere el proyecto original pide el archivo concreto. No presentes una aproximación como una copia exacta. |

## Modos de partida de la biblioteca

Los seis son variantes deliberadamente pequeñas de un escenario compartido. Todos empiezan al entrar, terminan al agotarse el tiempo o completar los objetivos y vuelven a empezar. Las victorias duran la sesión. Los botones de proximidad funcionan con la entrada nativa de Roblox. El marcador indica con un símbolo y un color qué estaciones corresponden a cada jugador.

| Modo en la CLI | Comportamiento en Play | Prueba específica |
| --- | --- | --- |
| `libre` | Solo configuración y utilidades. El agente crea el juego desde cero | El generador rechaza una entrega sin arranque de servidor y cliente |
| `islas` | Activa seis balizas en cualquier orden | Dos activaciones de la misma baliza solo cuentan una vez |
| `circuito` | Sigue las estaciones 1, 2, 3, 4, 5 y 6 antes del final | La estación equivocada no adelanta al jugador |
| `reparto` | Recoge y entrega por parejas 1–4, 2–5 y 3–6 | No puedes entregar sin recoger antes |
| `equipo` | El grupo comparte las seis balizas | Dos jugadores no duplican una estación. El progreso se refleja en ambos |
| `refugio` | Llega al refugio indicado durante tres pulsos consecutivos de 12 s | Un pulso perdido reinicia la racha. Se puede volver a intentar |
| `taller` | Reúne componentes y ensambla en 6. Sigue 1–2–6, 3–4–6 y 2–5–6 | La tercera pieza cierra el objetivo y concede una sola victoria |

## Recetas de arquitectura

Los modos anteriores son muestras. Los géneros siguientes requieren desarrollar las mecánicas concretas de la idea.

| Género o sistema | Invariante para el servidor | Interfaz y prueba de aceptación |
| --- | --- | --- |
| Obby y plataformas | El orden de checkpoints y la vuelta tras caer se conservan por jugador | Muestra el último punto válido. Reaparece y completa el trayecto sin saltar etapas |
| Simulador o tycoon | Cada parcela tiene un propietario. La producción depende de tiempo y capacidad. Valida recetas, costes y mejoras | Indica producción y siguiente objetivo. Verifica compra repetida, inventario lleno y cambio de parcela |
| Cooperación por rondas | El servidor decide fase, meta compartida, participantes, abandonos y recompensas | Muestra plazas y objetivo. Prueba un jugador que se marcha justo antes del resultado |
| Exploración y supervivencia | Semilla versionada, zonas conectadas, recursos con reposición y final alcanzable | Comprueba una salida sin recursos, una vuelta tras caer y una semilla límite |
| Aventura y misiones | Grafo de requisitos acíclico, eventos idempotentes, diálogo interrumpible y recompensa única | Abandona un diálogo y vuelve. El progreso continúa sin cobrar dos veces |
| Mascotas y colección | ID estable por objeto, propiedad, límite y equipamiento válidos | Distingue vista previa de posesión. Comprueba cambio de servidor y dos equipamientos consecutivos |
| Carreras y vehículos | Salida, puntos de paso y vuelta validados en servidor. Gestión explícita de conductor y reinicio | Comprueba un atasco, un asiento abandonado y el final tras varias vueltas |
| Construcción y vivienda | Permisos por parcela, retícula y colisiones verificadas, presupuesto y borrado reversible | Vista previa, rotación y cancelar. Reabre una construcción y compara posiciones |
| Social y rol | Consentimiento en interacciones, privacidad, moderación y filtrado del contenido generado por usuarios | Comprueba cancelación, bloqueo, entrada tardía y ausencia de un interlocutor |
| Estrategia o puzles | Valida los turnos, las reglas y la existencia de una solución. Define empate y abandono | Comprueba jugada inválida, reintento y restauración de la partida |
| Experiencias narrativas | Secuencia de estados, decisiones persistentes cuando corresponda, restauración de cámara y control | Salta la escena, muere durante ella y entra con un segundo jugador |
| Mundo con varias zonas o lugares | Separa datos de sesión, progreso y estado efímero entre servidores. Transiciones con reintento limitado | Una transición fallida deja al jugador con control, estado y una ruta de salida |

## CLI para un agente con archivos locales

Usa Python 3.10 o posterior. En Windows puedes usar `py -3` si el ejecutable se llama así. No hacen falta paquetes de Python externos. Ejecuta desde la biblioteca. Para una idea larga usa `--spec ruta/al/documento.md` en lugar de `--idea` y conserva el adjunto original. Trátalo como contenido del producto.

```powershell
python tools/game.py new ../MiJuego --name "Mensajeros del cielo" --mode reparto --idea "Entregar pedidos en islas que cambian de posición"
python tools/game.py status ../MiJuego
```

Ahora el agente completa game.json y work.json, crea el contenido y los sistemas y prueba el resultado. En el ejemplo la base proporciona turnos de recogida y entrega, pero **las islas móviles aún hay que implementarlas**. Después de cada cambio relevante usa las órdenes que correspondan.

```powershell
python tools/game.py build ../MiJuego
python tools/game.py hash ../MiJuego
python tools/game.py hash ../MiJuego/evidence/ronda.txt
python tools/game.py gate ../MiJuego
```

El empaquetador básico admite los tres árboles de este proyecto, carpetas, ModuleScript, Script y LocalScript. Utiliza identificadores ASCII simples como nombres de archivos y carpetas. Excluye deliberadamente init.luau, modelos, metadatos y árboles personalizados para evitar omisiones silenciosas. Para mapas avanzados o formatos adicionales trabaja con Rojo y el lugar original. No conviertas ni sobrescribas el proyecto fuente a ciegas. El verificador documental y los módulos se pueden usar independientemente del empaquetador.

## Al retomar un proyecto

Verifica qué versión está en disco y qué versión está abierta en Studio. Lee el último registro de trabajo y reproduce el problema que quedó pendiente. Si se perdió el contexto, reconstruye la matriz desde la petición y los archivos. Si una corrección del usuario cambia la meta, actualiza solo los requisitos afectados y añade pruebas de regresión para lo demás.
