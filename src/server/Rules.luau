--!strict
-- Dominio puro. No consulta servicios, tiempo real, jugadores ni objetos 3D.
local Rules = {}

local order = {
	circuito = { 1, 2, 3, 4, 5, 6 },
	reparto = { 1, 4, 2, 5, 3, 6 },
	taller = { 1, 2, 6, 3, 4, 6, 2, 5, 6 },
}
local labels = {
	islas = "Enciende las seis balizas",
	circuito = "Sigue la ruta en orden",
	reparto = "Entrega tres paquetes",
	equipo = "Enciendan las balizas juntos",
	refugio = "Resiste tres pulsos seguidos",
	taller = "Fabrica tres piezas",
}
local shelterOrder = { 1, 4, 2, 6, 3, 5 }

function Rules.new(mode, seed)
	assert(labels[mode], "Modo desconocido")
	local sequence = order[mode]
	return {
		mode = mode,
		seed = seed,
		count = 0,
		goal = mode == "refugio" and 3 or (sequence and #sequence or 6),
		seen = {},
	}
end

function Rules.target(state, wave)
	if state.count >= state.goal then
		return 0
	end
	if state.mode == "refugio" then
		return shelterOrder[1 + (wave + state.seed - 1) % #shelterOrder]
	end
	local sequence = order[state.mode]
	return sequence and sequence[state.count + 1] or 0
end

function Rules.hint(state, wave)
	if state.count >= state.goal then
		return "¡Objetivo cumplido!"
	end
	local target = Rules.target(state, wave)
	if state.mode == "refugio" then
		return "Quédate en la estación " .. target .. " al llegar el pulso"
	elseif state.mode == "reparto" then
		return (state.count % 2 == 0 and "Recoge en " or "Entrega en ") .. target
	elseif state.mode == "taller" then
		return (target == 6 and "Ensambla en " or "Busca material en ") .. target
	elseif target > 0 then
		return "Activa la estación " .. target
	end
	return labels[state.mode]
end

function Rules.activate(state, station)
	if state.count >= state.goal or state.mode == "refugio" then
		return false
	end
	if type(station) ~= "number" or station % 1 ~= 0 or station < 1 or station > 6 then
		return false
	end
	local expected = Rules.target(state, 0)
	if expected == 0 then
		if state.seen[station] then
			return false
		end
		state.seen[station] = true
	elseif expected ~= station then
		return false
	end
	state.count = state.count + 1
	return true
end

function Rules.pulse(state, sheltered)
	if state.mode ~= "refugio" or state.count >= state.goal then
		return
	end
	if sheltered then
		state.count = state.count + 1
	else
		state.count = 0
	end
end

function Rules.remaining(state, wave)
	local target = Rules.target(state, wave)
	local ids = {}
	for n = 1, 6 do
		if n == target or (target == 0 and not state.seen[n] and state.count < state.goal) then
			table.insert(ids, tostring(n))
		end
	end
	return table.concat(ids, " ")
end

return Rules
