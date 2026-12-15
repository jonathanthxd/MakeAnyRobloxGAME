--!strict
-- Máquina de estados con plazo y protección contra temporizadores antiguos.
local Flow = {}

function Flow.new(initial, time, duration)
	assert(type(initial) == "string" and duration >= 0 and time >= 0)
	return { name = initial, untilTime = time + duration, revision = 1 }
end

function Flow.change(state, expected, graph, destination, time, duration)
	if expected ~= state.revision then
		return state, "stale"
	end
	local exits = graph[state.name]
	if not exits or not exits[destination] then
		return state, "forbidden"
	end
	local result = Flow.new(destination, time, duration)
	result.revision = state.revision + 1
	return result, "changed"
end

function Flow.remaining(state, time)
	return math.max(0, state.untilTime - time)
end

return Flow
