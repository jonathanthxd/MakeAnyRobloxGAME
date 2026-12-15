--!strict
-- Todo lo creado durante Play vive en un modelo separado. El editor conserva su mapa.
local Scene = {}
local v = Vector3.new
local rgb = Color3.fromRGB
local grass = rgb(121, 193, 133)
local slate = rgb(53, 93, 100)
local navy = rgb(24, 56, 68)
local paint = rgb(245, 239, 206)
local gold = rgb(255, 194, 82)

local function piece(root, name, size, frame, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = root
	return part
end

local function disk(root, name, pos, diameter, depth, color)
	local part = piece(root, name, v(depth, diameter, diameter), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), color, nil)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function island(root, pos, diameter)
	disk(root, "Roca", pos - v(0, 4, 0), diameter - 5, 5, slate)
	disk(root, "Suelo", pos - v(0, 1, 0), diameter, 2, grass)
	disk(root, "Anillo", pos - v(0, 2.1, 0), diameter + 0.1, 0.35, paint)
end

local function tree(root, pos)
	piece(root, "Tronco", v(1, 4, 1), CFrame.new(pos + v(0, 2, 0)), slate, nil)
	for n = 1, 2 do
		local size = n == 1 and 4.5 or 3.2
		local color = n == 1 and rgb(38, 132, 102) or rgb(162, 215, 105)
		piece(root, "Copa", v(size, 3, size), CFrame.new(pos + v(0, 2 + n * 2, 0)) * CFrame.Angles(0, n, 0), color, nil)
	end
end

local function sign(anchor, number)
	local board = Instance.new("BillboardGui")
	board.Name = "Sign"
	board.Size = UDim2.fromOffset(40, 40)
	board.StudsOffsetWorldSpace = v(0, 5, 0)
	board.AlwaysOnTop = true
	board.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Name = "Number"
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.BuilderSansExtraBold
	label.TextSize = 21
	label.Text = tostring(number)
	label.TextColor3 = navy
	label.BackgroundColor3 = gold
	label.BorderSizePixel = 0
	label.Parent = board
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = label
end

function Scene.build(mode)
	assert(not workspace:FindFirstChild("TFLGarden"), "TFLGarden ya existe. Usa una copia independiente.")
	local map = Instance.new("Model")
	map.Name = "TFLGarden"
	local center = v(0, 28, 0)
	island(map, center, 31)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "GardenSpawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = v(8, 1, 8)
	spawn.Position = center + v(0, 0.35, 0)
	spawn.Color = paint
	spawn.Parent = map
	local stations = {}
	for n = 1, 6 do
		local angle = math.pi * (n - 1) / 3
		local dir = v(math.sin(angle), 0, -math.cos(angle))
		local side = v(-dir.Z, 0, dir.X)
		local pos = center + dir * 43
		island(map, pos, 23)
		local frame = CFrame.lookAt(center + dir * 24, pos)
		piece(map, "Puente", v(8, 1, 24), frame * CFrame.new(0, -0.45, 0), paint, Enum.Material.WoodPlanks)
		for _, edge in ipairs({ -1, 1 }) do
			piece(map, "Borde", v(0.45, 1.25, 24), frame * CFrame.new(edge * 4, 0, 0), slate, nil)
		end
		tree(map, pos + dir * 6.8 + side * 4)
		tree(map, pos + dir * 5 - side * 6)
		local anchor = disk(map, "Station" .. n, pos + v(0, 0.15, 0), 10, 0.4, navy)
		local light = disk(map, "Luz", pos + v(0, 0.4, 0), 8.7, 0.2, gold)
		light.Material = Enum.Material.Neon
		light.CastShadow = false
		sign(anchor, n)
		if mode ~= "refugio" then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "Interact"
			prompt.ActionText = "Activar"
			prompt.ObjectText = "Estación " .. n
			prompt.MaxActivationDistance = 9
			prompt.RequiresLineOfSight = false
			prompt.HoldDuration = 0.15
			prompt.Parent = anchor
		end
		stations[n] = anchor
	end
	map.Parent = workspace
	return { root = map, spawn = spawn, stations = stations }
end

return Scene
