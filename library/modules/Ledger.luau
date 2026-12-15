--!strict
-- Operación pura sobre inventario y monedas de sesión, solo en servidor.
-- Usar IDs de operación internos de la ronda. No procesar recibos de Robux con este módulo.
local Ledger = {}
local limit = 1000000000

local function natural(x)
	return type(x) == "number" and x >= 0 and x <= limit and x % 1 == 0
end

local function copy(t)
	local out = {}
	for k, v in pairs(t) do
		out[k] = v
	end
	return out
end

function Ledger.new()
	return { items = {}, applied = {}, version = 1 }
end

function Ledger.exchange(state, id, costs, awards)
	assert(type(id) == "string" and #id > 0 and #id <= 100)
	if state.applied[id] then
		return state, "duplicate"
	end
	local nextItems = copy(state.items)
	for item, count in pairs(costs) do
		local current = nextItems[item] or 0
		if not natural(count) or not natural(current) or count > current then
			return state, "cost"
		end
		nextItems[item] = current - count
	end
	for item, count in pairs(awards) do
		local current = nextItems[item] or 0
		if not natural(count) or not natural(current) or current + count > limit then
			return state, "limit"
		end
		nextItems[item] = current + count
	end
	local applied = copy(state.applied)
	applied[id] = true
	return { items = nextItems, applied = applied, version = state.version }, "applied"
end

return Ledger
