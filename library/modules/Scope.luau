--!strict
-- Un ámbito por menú, personaje o ronda. Cada dueño registra su acción de salida.
local Scope = {}
Scope.__index = Scope

function Scope.new()
	return setmetatable({ closed = false, tasks = {} }, Scope)
end

function Scope:add(cleanup)
	assert(type(cleanup) == "function", "Se necesita una función de limpieza")
	if self.closed then
		cleanup()
	else
		table.insert(self.tasks, cleanup)
	end
end

function Scope:close()
	local errors = {}
	if self.closed then
		return errors
	end
	self.closed = true
	for i = #self.tasks, 1, -1 do
		local ok, message = pcall(self.tasks[i])
		self.tasks[i] = nil
		if not ok then
			table.insert(errors, tostring(message))
		end
	end
	return errors
end

return Scope
