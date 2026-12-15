--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.TFLShared.Config)
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "TFLGardenHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local ink = Color3.fromRGB(19, 48, 54)
local lime = Color3.fromRGB(207, 249, 131)
local gold = Color3.fromRGB(255, 211, 117)
local white = Color3.fromRGB(246, 250, 245)
local panel = Instance.new("Frame")
panel.Name = "Round"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 6)
panel.Size = UDim2.new(0.94, 0, 0, 94)
panel.BackgroundColor3 = ink
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
local bounds = Instance.new("UISizeConstraint")
bounds.MaxSize = Vector2.new(460, 94)
bounds.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = panel

local function label(name, y, height, size, color)
	local item = Instance.new("TextLabel")
	item.Name = name
	item.Position = UDim2.fromOffset(10, y)
	item.Size = UDim2.new(1, -20, 0, height)
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.BuilderSansBold
	item.TextColor3 = color
	item.TextScaled = true
	item.Text = ""
	item.Parent = panel
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 9
	limit.MaxTextSize = size
	limit.Parent = item
	return item
end

local title = label("Title", 6, 18, 15, lime)
title.Text = Config.Title
local hint = label("Goal", 27, 26, 20, white)
local stats = label("Stats", 55, 18, 14, gold)
local track = Instance.new("Frame")
track.Name = "Track"
track.Position = UDim2.fromOffset(16, 80)
track.Size = UDim2.new(1, -32, 0, 5)
track.BackgroundColor3 = Color3.fromRGB(80, 106, 109)
track.BorderSizePixel = 0
track.Parent = panel
local fill = Instance.new("Frame")
fill.Name = "Progress"
fill.BackgroundColor3 = lime
fill.BorderSizePixel = 0
fill.Parent = track

local function setText(item, value)
	if item.Text ~= value then
		item.Text = value
	end
end

local function updateMarkers()
	local scene = workspace:FindFirstChild("TFLGarden")
	if not scene then
		return
	end
	local choices = " " .. (player:GetAttribute("TFLNext") or "") .. " "
	for n = 1, 6 do
		local spot = scene:FindFirstChild("Station" .. n)
		if spot then
			local active = string.find(choices, " " .. n .. " ", 1, true) ~= nil
			local board = spot:FindFirstChild("Sign")
			local num = board and board:FindFirstChild("Number")
			if num and num:IsA("TextLabel") then
				if active then
					num.BackgroundColor3 = lime
					num.Text = "› " .. n
				else
					num.BackgroundColor3 = white
					num.Text = tostring(n)
				end
			end
			local prompt = spot:FindFirstChildOfClass("ProximityPrompt")
			if prompt then
				prompt.Enabled = active
			end
		end
	end
end

local previous = -1
local previousGoal = -1
local nextScan = 0
local lastChoice = ""
while gui.Parent do
	local score = player:GetAttribute("TFLScore") or 0
	local goal = player:GetAttribute("TFLGoal") or 1
	local clock = workspace:GetServerTimeNow()
	local left = math.max(0, math.ceil((player:GetAttribute("TFLTime") or 0) - clock))
	local pulse = player:GetAttribute("TFLPulse") or 0
	local count = pulse > 0 and "  ·  Pulso " .. math.max(0, math.ceil(pulse - clock)) or ""
	local wins = player:GetAttribute("TFLWins") or 0
	setText(hint, player:GetAttribute("TFLHint") or "Preparando las islas")
	setText(stats, string.format("%d/%d  ·  %ds  ·  Victorias %d%s", score, goal, left, wins, count))
	if previous ~= score or previousGoal ~= goal then
		fill.Size = UDim2.fromScale(math.clamp(score / math.max(goal, 1), 0, 1), 1)
		previous = score
		previousGoal = goal
	end
	local choice = player:GetAttribute("TFLNext") or ""
	if lastChoice ~= choice or clock >= nextScan then
		updateMarkers()
		nextScan = clock + 1
		lastChoice = choice
	end
	task.wait(0.2)
end
