--!strict
-- Las comparaciones positivas descartan distancias no finitas y tiempos fuera de la ronda.
local Guard = {}

function Guard.allowed(now, deadline, last, distance)
	return now >= 0 and now < deadline and now - last >= 0.25 and distance >= 0 and distance <= 10
end

function Guard.award(profile, roundId)
	if profile.lastWin >= roundId then
		return false
	end
	profile.lastWin = roundId
	profile.wins = profile.wins + 1
	return true
end

return Guard
