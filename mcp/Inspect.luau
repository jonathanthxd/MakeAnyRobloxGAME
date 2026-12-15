-- Solo lectura. Ejecutar con execute_luau en Edit sobre el studio_id elegido.
local function describe(host, name)
	if not host then
		return "sin contenedor"
	end
	local child = host:FindFirstChild(name)
	if not child then
		return "libre"
	end
	return child.ClassName .. " con " .. #child:GetDescendants() .. " descendientes"
end

return {
	place = game.PlaceId,
	universe = game.GameId,
	playing = game:GetService("RunService"):IsRunning(),
	worldChildren = #workspace:GetChildren(),
	shared = describe(game:GetService("ReplicatedStorage"), "TFLShared"),
	server = describe(game:GetService("ServerScriptService"), "TFLServer"),
	client = describe(game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts"), "TFLClient"),
	world = describe(workspace, "TFLGarden"),
}
