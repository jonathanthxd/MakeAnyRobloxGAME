-- Responsive pixel-paper HUD; the client only requests actions verified by the server.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("MWH")
local Config=require(shared:WaitForChild("Config"))
local net=shared:WaitForChild("Net")
local request=net:WaitForChild("Request")
local stateEvent=net:WaitForChild("State")

local palette={paper=Color3.fromRGB(244,228,195),ink=Color3.fromRGB(41,54,70),
	teal=Color3.fromRGB(66,119,124),clay=Color3.fromRGB(184,79,57),brass=Color3.fromRGB(232,174,87)}
local gui=Instance.new("ScreenGui")
gui.Name="MWH_HUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=10
gui.Parent=player:WaitForChild("PlayerGui")

local shell=Instance.new("Frame")
shell.Name="Panel"; shell.Position=UDim2.fromOffset(16,16); shell.Size=UDim2.fromOffset(300,314)
shell.BackgroundColor3=palette.ink; shell.BorderSizePixel=3; shell.BorderColor3=palette.brass; shell.Parent=gui

local function label(parent,name,text,pos,size,fontSize,color,bold)
	local item=Instance.new("TextLabel")
	item.Name=name; item.Text=text; item.Position=pos; item.Size=size; item.BackgroundTransparency=1
	item.TextColor3=color or palette.paper; item.TextSize=fontSize; item.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
	item.TextXAlignment=Enum.TextXAlignment.Left; item.TextWrapped=true; item.Parent=parent
	return item
end
label(shell,"Title","MY WALKING HOUSE",UDim2.fromOffset(12,8),UDim2.new(1,-24,0,26),18,palette.brass,true)
local phaseLabel=label(shell,"Phase","Preparando el convoy…",UDim2.fromOffset(12,38),UDim2.new(1,-24,0,24),16,palette.paper,true)
local worldLabel=label(shell,"World","Destino: Puerto Hundido",UDim2.fromOffset(12,62),UDim2.new(1,-24,0,22),14,palette.paper,false)
local walletLabel=label(shell,"Wallet","T 0   R 0   V 0   B 0",UDim2.fromOffset(12,84),UDim2.new(1,-24,0,22),14,palette.brass,true)
local progressLabel=label(shell,"Progress","Casa L0 · Postales 0/18",UDim2.fromOffset(12,106),UDim2.new(1,-24,0,22),14,palette.paper,false)
local hint=label(shell,"Hint","Sal por la puerta, reúne paquetes y vuelve por la baliza.",UDim2.fromOffset(12,130),UDim2.new(1,-24,0,36),13,palette.paper,false)
local notice=label(shell,"Notice","",UDim2.fromOffset(12,166),UDim2.new(1,-24,0,34),13,palette.brass,true)

local controls=Instance.new("Frame")
controls.Name="Controls"; controls.BackgroundTransparency=1
controls.Position=UDim2.fromOffset(10,212); controls.Size=UDim2.new(1,-20,0,96); controls.Parent=shell
local grid=Instance.new("UIGridLayout")
grid.CellSize=UDim2.new(0.48,-4,0,38); grid.CellPadding=UDim2.fromOffset(5,5)
grid.SortOrder=Enum.SortOrder.LayoutOrder; grid.Parent=controls
local function button(name,text,order,action)
	local b=Instance.new("TextButton")
	b.Name=name; b.Text=text; b.LayoutOrder=order; b.AutoButtonColor=true
	b.BackgroundColor3=palette.teal; b.BorderSizePixel=2; b.BorderColor3=palette.brass
	b.TextColor3=palette.paper; b.TextSize=14; b.Font=Enum.Font.GothamBold; b.Selectable=true; b.Parent=controls
	if action then b.Activated:Connect(function() request:FireServer({action=action}) end) end
	return b
end
button("Explore","Explorar",1,"Explore")
button("Return","Volver",2,"Return")
button("Upgrade","Ampliar",3,"Upgrade")
button("Lamp","Colocar lámpara",4,"PlaceLamp")
button("Skip","Omitir guía",5,"SkipGuide")
local logbookButton=button("Logbook","Bitácora",6,nil)

local logbook=Instance.new("Frame")
logbook.Name="Logbook"; logbook.Visible=false; logbook.AnchorPoint=Vector2.new(1,0)
logbook.Position=UDim2.new(1,-16,0,16); logbook.Size=UDim2.new(0,320,0.72,0)
logbook.BackgroundColor3=palette.ink; logbook.BorderSizePixel=3; logbook.BorderColor3=palette.brass; logbook.Parent=gui
label(logbook,"LogTitle","BITÁCORA · 0/18",UDim2.fromOffset(12,8),UDim2.new(1,-54,0,28),17,palette.brass,true)
local close=Instance.new("TextButton")
close.Name="Close"; close.Text="×"; close.Position=UDim2.new(1,-38,0,6); close.Size=UDim2.fromOffset(28,28)
close.BackgroundColor3=palette.clay; close.TextColor3=palette.paper; close.TextSize=20; close.Font=Enum.Font.GothamBold; close.Parent=logbook
close.Activated:Connect(function() logbook.Visible=false end)
local list=Instance.new("ScrollingFrame")
list.Name="Cards"; list.Position=UDim2.fromOffset(8,42); list.Size=UDim2.new(1,-16,1,-50)
list.BackgroundTransparency=1; list.BorderSizePixel=0; list.ScrollBarThickness=5; list.CanvasSize=UDim2.fromOffset(0,0); list.Parent=logbook
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,4); layout.Parent=list
local cardLabels={}
for i,card in ipairs(Config.Postcards) do
	local row=Instance.new("TextLabel")
	row.Name=card.id; row.Size=UDim2.new(1,-8,0,34); row.BackgroundColor3=palette.teal
	row.BorderSizePixel=1; row.BorderColor3=palette.brass; row.TextColor3=palette.paper
	row.Font=Enum.Font.Gotham; row.TextSize=14; row.TextXAlignment=Enum.TextXAlignment.Left
	row.Text="  "..card.id.." · "..card.title.." · "..card.world; row.Parent=list
	cardLabels[i]=row
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	list.CanvasSize=UDim2.fromOffset(0,layout.AbsoluteContentSize.Y+8)
end)
logbookButton.Activated:Connect(function() logbook.Visible=not logbook.Visible; request:FireServer({action="Snapshot"}) end)

local function resize()
	local width=math.clamp(gui.AbsoluteSize.X*0.42,260,320)
	shell.Size=UDim2.new(0,width,0,314)
	logbook.Size=UDim2.new(0,math.min(width,320),0.72,0)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()

local function phaseText(phase,seconds)
	if phase=="DOCK" then return "Muelle · salida en "..seconds.." s" end
	if phase=="EXPLORE" then return "Explora · quedan "..seconds.." s" end
	if phase=="RECALL" then return "Regreso · quedan "..seconds.." s" end
	if phase=="SEAL" then return "Cerrando parada · "..seconds.." s" end
	return "La casa camina · "..seconds.." s"
end
stateEvent.OnClientEvent:Connect(function(data)
	if type(data)~="table" then return end
	if data.kind=="Notice" then notice.Text=data.text or ""; return end
	if data.kind~="Snapshot" then return end
	phaseLabel.Text=phaseText(data.phase or "DOCK",data.seconds or 0)
	worldLabel.Text="Destino: "..tostring(data.worldName or "Puerto Hundido")
	local w=data.wallet or {}
	walletLabel.Text=string.format("T %d   R %d   V %d   B %d",w.T or 0,w.R or 0,w.V or 0,w.B or 0)
	progressLabel.Text=string.format("Casa L%d · Postales %d/18 · Carga %d/8",data.level or 0,data.cards or 0,data.tripCount or 0)
	if data.persistence=="PERSISTENT" then hint.Text="Guardado activo · toca Explorar para salir."
	elseif data.persistence=="LOADING" then hint.Text="Abriendo tu casa…"
	else hint.Text="Sesión temporal · el guardado necesita configuración en este lugar." end
	local bits=data.cardBits or 0
	local count=0
	for i,row in ipairs(cardLabels) do
		local owned=bit32.band(bits,bit32.lshift(1,i-1))~=0
		row.TextColor3=owned and palette.brass or palette.paper
		if owned then count+=1 end
	end
	local heading=logbook:FindFirstChild("LogTitle")
	if heading then heading.Text="BITÁCORA · "..count.."/18" end
end)
request:FireServer({action="Snapshot"})
