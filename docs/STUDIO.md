# Integración con Studio

## Comprobar la conexión

La vía local necesita Roblox Studio y un cliente que pueda hablar con su servidor MCP integrado. El [plugin oficial](https://github.com/Roblox/roblox-studio-agent-plugin) explica su instalación en ChatGPT de escritorio y Codex CLI. Si ya funciona, conserva la conexión. El chat web puede trabajar con archivos, pero el servidor local por sí solo no es accesible desde la nube.

En Windows, con Studio abierto, busca **Assistant → … → Settings → MCP Servers → Enable Studio as MCP server**. En algunas versiones figura como **Manage MCP Servers**. Usa Quick Connect con el cliente de confianza instalado y abre una conversación nueva. Un cliente conectado puede modificar otros lugares a los que tenga acceso la cuenta. Trabaja sobre copias. [Referencia actual del servidor](https://create.roblox.com/docs/studio/mcp).

Antes de editar, enumera herramientas y su esquema. Los nombres pueden variar por versión. Cuando se solicite `studio_id`, usa el identificador de la ventana que acabas de verificar. Al cambiar de lugar vuelve a enumerar. Nunca deduzcas el ID a partir del nombre del juego.

| Necesidad | Operación cuando esté disponible | Comprobación |
| --- | --- | --- |
| Elegir sesión | `list_roblox_studios`, `get_studio_state` | Ventana, nombre, lugar, modo, clientes disponibles |
| Abrir una copia | `open_place` sobre un archivo local nuevo o una plantilla de la lista real | Confirma el destino otra vez. No cierres cambios de terceros |
| Inventariar | `search_game_tree`, `inspect_instance`, `script_read` o [Inspect](../mcp/Inspect.luau) con `execute_luau` en Edit | Jerarquía, contenido, scripts, posibles colisiones |
| Crear o corregir | `multi_edit` en Edit y `execute_luau` para instancias | Lee de vuelta el código y las propiedades reales. Si el MCP limita el tamaño, trabaja por módulo |
| Probar | `start_stop_play`, controles de entrada, `get_console_output`, `screen_capture` | Estado activo, acciones de jugador, resultado visible, errores separados por lado |
| Medir | `execute_luau` en Server o Client, según el modelo disponible | Compara [servidor](../mcp/ServerProbe.luau) y [cliente](../mcp/ClientProbe.luau). Adapta ambos al mapa final |
| Conservar | Detener Play y usar `save_place` en el destino correcto | Comprueba la versión guardada. Guardar no equivale a publicar |

No asumas que el MCP puede simular dos clientes o un teléfono. Descubre las capacidades y usa los modos de prueba de Studio si están accesibles. Los cambios hechos en Play suelen perderse al detener la prueba. Vuelve a Edit y reaplica cualquier corrección persistente. Si una plantilla nunca se ha guardado, Studio puede exigir el primer guardado manual. Si hay archivos locales, usa una copia independiente de un .rbxlx con ruta propia desde el comienzo para evitar depender de ese diálogo.

## Elegir una sola fuente para el código

**Agente con acceso a disco.** Trabaja en una carpeta nueva. `python tools/game.py build RUTA` produce un archivo local de partida con los scripts. Copia Game.rbxlx fuera del directorio de compilación para abrirlo en Studio. El escenario del ejemplo se genera durante Play. Para un escenario editado a mano, preserva esa copia de Studio y actualiza el código mediante Rojo o mediante ediciones selectivas. Reconstruir un lugar solo desde los scripts perdería el arte que no está en el disco. Entrega la copia guardada que contenga el mapa final y vuelve a probarla.

**GitHub y MCP sin acceso al disco.** Lee los archivos por ruta. Para un juego original puedes crear carpetas propias en Edit y escribir el código directamente. Para usar el ejemplo, consulta [src](../src) y la tabla siguiente. En un lugar nuevo crea los contenedores de tipo Folder y usa las rutas exactas. Inserta módulos primero, después scripts. Si `multi_edit` tiene otra firma, consulta su esquema, evita adivinar parámetros y confirma el tipo con Explorer. El agente puede adaptar el código sin instalar nada. Mantén una copia persistente del trabajo en el lugar de desarrollo.

| Origen | Destino en el lugar | Tipo |
| --- | --- | --- |
| src/shared/Config.luau | ReplicatedStorage.TFLShared.Config | ModuleScript |
| src/server/Rules.luau | ServerScriptService.TFLServer.Rules | ModuleScript |
| src/server/Guard.luau | ServerScriptService.TFLServer.Guard | ModuleScript |
| src/server/Scene.luau | ServerScriptService.TFLServer.Scene | ModuleScript |
| src/server/Main.server.luau | ServerScriptService.TFLServer.Main | Script |
| src/client/Hud.client.luau | StarterPlayer.StarterPlayerScripts.TFLClient.Hud | LocalScript |

**Instalador opcional.** El empaquetador produce Install.luau a partir de los scripts inspeccionados. Ejecuta su contenido en Edit únicamente sobre una base local nueva sin arte ni trabajo ajeno. No le pases una URL para ejecutarla. El instalador rechaza Play, lugares con PlaceId y carpetas ocupadas. Ante un fallo revierte solo sus objetos recién creados. Si el cliente no permite escribir Source, utiliza `multi_edit` o el archivo .rbxlx. No sirve para actualizar un proyecto en uso.

**GitHub y Rojo.** El código se edita en el repositorio local. En la raíz del juego, con [Rokit](https://github.com/rojo-rbx/rokit) instalado, ejecuta `rokit install`, instala una vez `rojo plugin install` y usa `rojo serve`. Conecta el plugin al lugar de desarrollo, revisa el diff y reserva TFLClient, TFLServer y TFLShared para los archivos administrados. Detén la sincronización si propone eliminar arte ajeno. Las ediciones directas por MCP de esos scripts se sobrescriben al sincronizar. Conserva su fuente en disco. No uses simultáneamente [Script Sync](https://create.roblox.com/docs/scripting/sync) en los mismos directorios.

## Si algo falla

- Si solo tienes acceso al sitio web de GitHub y el enlace privado no abre, busca el conector de GitHub de la cuenta autorizada. Nunca pegues contraseñas o cookies en un chat. Si ya tienes una copia local, sigue con ella.
- Si el servicio MCP se desconecta, registra lugar y última edición verificada. Vuelve a consultar sesiones antes de escribir. Continúa las tareas que dependan solo de archivos.
- Si algo solo ocurre al publicar, compara permisos de los recursos, propietario, IDs de lugar y experiencia, APIs disponibles en Studio y estado del guardado. No habilites acceso a datos reales solo para probar.
- El error de una herramienta no prueba que la edición haya fallado. Relee el estado antes de repetir la llamada.
