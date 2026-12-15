--!strict
-- Un limitador por jugador y acción. La hora procede del servidor.
local Bucket = {}

function Bucket.new(capacity, rate, now)
	assert(capacity >= 1 and rate > 0 and now >= 0)
	return { capacity = capacity, tokens = capacity, rate = rate, last = now }
end

function Bucket.take(state, now)
	if not (now >= state.last and now < math.huge) then
		return false
	end
	state.tokens = math.min(state.capacity, state.tokens + (now - state.last) * state.rate)
	state.last = now
	if state.tokens < 1 then
		return false
	end
	state.tokens = state.tokens - 1
	return true
end

return Bucket
