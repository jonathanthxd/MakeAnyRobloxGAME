# Módulos independientes

Copia únicamente los que aporten al juego y comprueba las rutas del proyecto. No tienen dependencias. Sus pruebas se encuentran en tests/rules.luau en la biblioteca de origen.

| Archivo | Integración | Caso límite |
| --- | --- | --- |
| [Scope](Scope.luau) | Cliente o servidor. Registra funciones para desconectar señales, destruir vistas o cancelar tareas al cerrar | Ejecuta en orden inverso, continúa tras un error y devuelve los errores |
| [Flow](Flow.luau) | Servidor. Declara un grafo de estados y guarda la revisión al programar el siguiente cambio | Una tarea antigua no cambia una partida nueva |
| [Ledger](Ledger.luau) | Solo servidor. Construye las recetas en código de confianza. Reemplaza el estado por el primer valor devuelto | El intercambio es indivisible y repetir un ID no duplica premios. Acota los IDs a una sesión breve |
| [Bucket](Bucket.luau) | Solo servidor. Usa un depósito por jugador y acción. Descarta los depósitos al salir | Admite ráfagas breves y repone uso con un reloj fiable |

```luau
local Flow = require(script.Parent.Flow)
local graph = { wait = { play = true }, play = { score = true }, score = { wait = true } }
local state = Flow.new("wait", os.clock(), 5)
local expected = state.revision
-- Cuando se cumpla el plazo, valida que la ronda siga siendo la misma.
task.delay(5, function()
    state = Flow.change(state, expected, graph, "play", os.clock(), 90)
end)
```

```luau
local Ledger = require(script.Parent.Ledger)
local state = Ledger.new()
state = Ledger.exchange(state, "tutorial", {}, { wood = 4 })
local after, status = Ledger.exchange(state, "bench:1", { wood = 3 }, { chair = 1 })
if status == "applied" then
    state = after
end
```

```luau
local Scope = require(script.Parent.Scope)
local own = Scope.new()
local click = button.Activated:Connect(openMenu)
own:add(function() click:Disconnect() end)
-- Al desmontar la vista
for _, problem in ipairs(own:close()) do
    warn(problem)
end
```

```luau
local Bucket = require(script.Parent.Bucket)
local request = Bucket.new(3, 1, os.clock())
if Bucket.take(request, os.clock()) then
    -- Aún hay que validar identidad, permisos, distancia, inventario y estado.
end
```

Los cuatro componentes operan en memoria. La persistencia simultánea entre servidores, las migraciones y las compras requieren su propia política de guardado y recuperación. No guardes valores procedentes directamente del cliente.
