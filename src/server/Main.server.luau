--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.TFLShared.Config)
local Rules = require(script.Parent.Rules)
local Guard = require(script.Parent.Guard)
local Scene = require(script.Parent.Scene)

local function now()
	return workspace:GetServerTimeNow()
end

local world = Scene.build(Config.Mode)
local profiles = {}
local roundId = 0
local phase = "waiting"
local deadline = 0
local pulseAt = 0
local wave = 0
local team = Rules.new(Config.Mode, roundId)

local function resetPosition(player)
	local character = player.Character
	if character then
		local root = character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			character:PivotTo(world.spawn.CFrame * CFrame.new(0, 5, 0))
		end
	end
end

local function position(player)
	local character = player.Character
	if not character then
		return nil
	end
	local unit = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not unit or unit.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil
	end
	return root.Position
end

local function refresh(player, profile)
	local state = profile.state
	local done = state.count >= state.goal
	local text = Rules.hint(state, wave)
	if phase == "active" and done then
		Guard.award(profile, roundId)
	elseif phase == "results" then
		text = done and "¡Victoria! Nueva ronda en breve" or "Fin de ronda · Vuelve a intentarlo"
	elseif phase == "waiting" then
		text = "Preparando las islas"
	end
	player:SetAttribute("TFLHint", text)
	player:SetAttribute("TFLWins", profile.wins)
	player:SetAttribute("TFLScore", state.count)
	player:SetAttribute("TFLGoal", state.goal)
	player:SetAttribute("TFLNext", phase == "active" and Rules.remaining(state, wave) or "")
	player:SetAttribute("TFLTime", deadline)
	player:SetAttribute("TFLPulse", phase == "active" and not done and pulseAt or 0)
	player:SetAttribute("TFLPhase", phase)
end

local function refreshAll()
	for player, profile in pairs(profiles) do
		refresh(player, profile)
	end
end

local function newState()
	if Config.Mode == "equipo" then
		return team
	end
	return Rules.new(Config.Mode, roundId)
end

local function join(player)
	if profiles[player] or player.Parent ~= Players then
		return
	end
	local profile = { wins = 0, lastWin = 0, state = newState(), last = -1 }
	profiles[player] = profile
	player.RespawnLocation = world.spawn
	resetPosition(player)
	refresh(player, profile)
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(player)
	profiles[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do
	join(player)
end

for index, station in ipairs(world.stations) do
	local prompt = station:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(function(player)
			local profile = profiles[player]
			local pos = position(player)
			local clock = now()
			if phase ~= "active" or not profile or not pos then
				return
			end
			if not Guard.allowed(clock, deadline, profile.last, (pos - station.Position).Magnitude) then
				return
			end
			profile.last = clock
			if Rules.activate(profile.state, index) then
				if Config.Mode == "equipo" then
					refreshAll()
				else
					refresh(player, profile)
				end
			end
		end)
	end
end

local function startRound(clock)
	roundId = roundId + 1
	phase = "active"
	wave = 0
	team = Rules.new(Config.Mode, roundId)
	deadline = clock + Config.RoundSeconds
	pulseAt = Config.Mode == "refugio" and clock + 12 or 0
	for player, profile in pairs(profiles) do
		profile.state = newState()
		profile.last = -1
		resetPosition(player)
	end
	refreshAll()
	print("[TFL] " .. Config.Revision .. " · " .. Config.Mode .. " · ronda " .. roundId)
end

local function update(clock)
	if not next(profiles) then
		phase = "waiting"
		return
	end
	if phase == "waiting" or (phase == "results" and clock >= deadline) then
		startRound(clock)
		return
	end
	local allDone = true
	for player, profile in pairs(profiles) do
		local pos = position(player)
		if pos and pos.Y < world.spawn.Position.Y - 12 then
			resetPosition(player)
		end
		if profile.state.count < profile.state.goal then
			allDone = false
		end
	end
	if phase ~= "active" then
		return
	end
	if allDone or clock >= deadline then
		phase = "results"
		deadline = clock + Config.BreakSeconds
		pulseAt = 0
		refreshAll()
	elseif pulseAt > 0 and clock >= pulseAt then
		for player, profile in pairs(profiles) do
			local state = profile.state
			local spot = world.stations[Rules.target(state, wave)]
			local pos = position(player)
			if spot then
				Rules.pulse(state, pos ~= nil and (pos - spot.Position).Magnitude <= 7)
			end
		end
		wave = wave + 1
		pulseAt = clock + 12
		refreshAll()
	end
end

while world.root.Parent do
	update(now())
	task.wait(0.2)
end
