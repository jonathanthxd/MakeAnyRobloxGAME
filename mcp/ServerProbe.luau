-- Solo lectura, datamodel Server en Play. Adaptar las aserciones al juego final.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer(), "Se necesita Server en Play")
local garden = assert(workspace:FindFirstChild("TFLGarden"), "No apareció el mapa")
local points = 0
for i = 1, 6 do
	if garden:FindFirstChild("Station" .. i) then
		points = points + 1
	end
end
local results = {}
for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
	table.insert(results, {
		hasCharacter = player.Character ~= nil,
		phase = player:GetAttribute("TFLPhase"),
		score = player:GetAttribute("TFLScore"),
		goal = player:GetAttribute("TFLGoal"),
		nextIds = player:GetAttribute("TFLNext"),
		wins = player:GetAttribute("TFLWins"),
	})
end
return { stations = points, players = results, seconds = workspace:GetServerTimeNow() }
