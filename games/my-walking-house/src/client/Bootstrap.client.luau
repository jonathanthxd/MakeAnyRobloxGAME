-- Responsive, touch-friendly UI for My Walking House.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local LocalizationService=game:GetService("LocalizationService")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("MWH")
local Config=require(shared:WaitForChild("Config"))
local net=shared:WaitForChild("Net")
local request=net:WaitForChild("Request")
local stateEvent=net:WaitForChild("State")
local locale=string.sub(LocalizationService.RobloxLocaleId or "es",1,2)=="en" and "en" or "es"
local coords={i=0,j=0,floor=1,quarter=0}
local selectedItem=nil
local latestCardCount=0
local textByLocale={
  es={title="MI CASA CAMINANTE",explore="Explorar",returnHome="Volver",upgrade="Ampliar",build="Construir",
    lamp="Lámpara",guide="Guía",logbook="Bitácora",trade="Canjear",destination="Destino",wallet="Saldo",
    tutorialStart="Guía: recoge el aro de latón en la rampa.",tutorialRing="Guía: recoge ahora la tabla de roble.",tutorialDone="Guía completa. La casa está lista.",
    progress="Casa",hint="Sal por la puerta, recoge paquetes y vuelve por la baliza.",close="Cerrar",
    catalog="PLANOS DE MUEBLES",select="Selecciona un plano",floor="Piso",place="Colocar",rotate="Girar",
    purchase="Comprar",owned="Tienes",postcard="Gana la postal",buttons="Botones",items="Materiales",
    empty="Sin selección",phaseDock="Muelle · salida en ",phaseExplore="Explora · quedan ",
    phaseRecall="Regreso · quedan ",phaseSeal="Cerrando parada · ",phaseWalk="La casa camina · ",
    logTitle="BITÁCORA",tradeTitle="CANJE DE MATERIALES",tradeHint="Elige un canje por lote. No hay compras con dinero real.",
    move="Mover",notOwned="Plano bloqueado",source="Origen",lang="ES",loading="Abriendo tu casa…",temporary="Sesión temporal · guardado sin confirmar."},
  en={title="MY WALKING HOUSE",explore="Explore",returnHome="Return",upgrade="Upgrade",build="Build",
    lamp="Lamp",guide="Guide",logbook="Logbook",trade="Exchange",destination="Destination",wallet="Wallet",
    tutorialStart="Guide: collect the brass ring on the ramp.",tutorialRing="Guide: collect the oak board next.",tutorialDone="Guide complete. Your home is ready.",
    progress="House",hint="Leave through the door, collect parcels, and return to the beacon.",close="Close",
    catalog="FURNITURE PLANS",select="Choose a plan",floor="Floor",place="Place",rotate="Rotate",
    purchase="Buy",owned="Owned",postcard="Earn postcard",buttons="Buttons",items="Materials",
    empty="No selection",phaseDock="Dock · departure in ",phaseExplore="Explore · ",phaseRecall="Return · ",
    phaseSeal="Stop closing · ",phaseWalk="The house is walking · ",logTitle="LOGBOOK",
    tradeTitle="MATERIAL EXCHANGE",tradeHint="Choose one exchange lot. No real-money purchases.",
    move="Move",notOwned="Plan locked",source="Source",lang="EN",loading="Opening your home…",temporary="Temporary session · save not confirmed."}
}
local function L(key) return textByLocale[locale][key] or key end
local palette={paper=Color3.fromRGB(244,228,195),ink=Color3.fromRGB(41,54,70),
  teal=Color3.fromRGB(66,119,124),clay=Color3.fromRGB(184,79,57),brass=Color3.fromRGB(232,174,87)}
local gui=Instance.new("ScreenGui")
gui.Name="MWH_HUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=15
gui.Parent=player:WaitForChild("PlayerGui")
local function label(parent,name,text,pos,size,fontSize,color,bold)
  local item=Instance.new("TextLabel")
  item.Name=name; item.Text=text; item.Position=pos; item.Size=size; item.BackgroundTransparency=1
  item.TextColor3=color or palette.paper; item.TextSize=fontSize
  item.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
  item.TextXAlignment=Enum.TextXAlignment.Left; item.TextWrapped=true; item.Parent=parent
  return item
end
local function panel(name,position,size)
  local frame=Instance.new("Frame")
  frame.Name=name; frame.AnchorPoint=Vector2.new(1,0); frame.Position=position; frame.Size=size
  frame.BackgroundColor3=palette.ink; frame.BorderSizePixel=3; frame.BorderColor3=palette.brass
  frame.Parent=gui
  return frame
end
local shell=panel("Panel",UDim2.new(0,316,0,16),UDim2.fromOffset(300,438))
shell.AnchorPoint=Vector2.new(0,0)
shell.Position=UDim2.fromOffset(16,16)
label(shell,"Title",L("title"),UDim2.fromOffset(12,8),UDim2.new(1,-50,0,26),18,palette.brass,true)
local langButton=Instance.new("TextButton")
langButton.Name="Language"; langButton.Text=L("lang"); langButton.Position=UDim2.new(1,-42,0,8)
langButton.Size=UDim2.fromOffset(30,25); langButton.BackgroundColor3=palette.teal
langButton.TextColor3=palette.paper; langButton.Font=Enum.Font.GothamBold; langButton.TextSize=12
langButton.Parent=shell
local phaseLabel=label(shell,"Phase","",UDim2.fromOffset(12,38),UDim2.new(1,-24,0,24),16,palette.paper,true)
local worldLabel=label(shell,"World",L("destination")..": Puerto Hundido",UDim2.fromOffset(12,62),UDim2.new(1,-24,0,22),14,palette.paper,false)
local walletLabel=label(shell,"Wallet","T 0   R 0   V 0   B 0",UDim2.fromOffset(12,84),UDim2.new(1,-24,0,22),14,palette.brass,true)
local progressLabel=label(shell,"Progress",L("progress").." L0 · 0/18",UDim2.fromOffset(12,106),UDim2.new(1,-24,0,22),14,palette.paper,false)
local hint=label(shell,"Hint",L("hint"),UDim2.fromOffset(12,130),UDim2.new(1,-24,0,38),13,palette.paper,false)
local notice=label(shell,"Notice","",UDim2.fromOffset(12,169),UDim2.new(1,-24,0,38),13,palette.brass,true)
local controls=Instance.new("Frame")
controls.Name="Controls"; controls.BackgroundTransparency=1
controls.Position=UDim2.fromOffset(10,217); controls.Size=UDim2.new(1,-20,0,170); controls.Parent=shell
local grid=Instance.new("UIGridLayout")
grid.CellSize=UDim2.new(0.48,-4,0,38); grid.CellPadding=UDim2.fromOffset(5,5)
grid.SortOrder=Enum.SortOrder.LayoutOrder; grid.Parent=controls
local function button(parent,name,caption,order,action)
  local b=Instance.new("TextButton")
  b.Name=name; b.Text=caption; b.LayoutOrder=order; b.AutoButtonColor=true
  b.BackgroundColor3=palette.teal; b.BorderSizePixel=2; b.BorderColor3=palette.brass
  b.TextColor3=palette.paper; b.TextSize=14; b.Font=Enum.Font.GothamBold
  b.Selectable=true; b.Parent=parent
  if action then b.Activated:Connect(function() request:FireServer({action=action}) end) end
  return b
end
button(controls,"Explore",L("explore"),1,"Explore")
button(controls,"Return",L("returnHome"),2,"Return")
button(controls,"Upgrade",L("upgrade"),3,"Upgrade")
local buildButton=button(controls,"Build",L("build"),4,nil)
button(controls,"Lamp",L("lamp"),5,"PlaceLamp")
button(controls,"Skip",L("guide"),6,"SkipGuide")
local logbookButton=button(controls,"Logbook",L("logbook"),7,nil)
local tradeButton=button(controls,"Trade",L("trade"),8,nil)
local logbook=panel("Logbook",UDim2.new(1,-16,0,16),UDim2.new(0,340,0.78,0))
logbook.Visible=false
local logTitle=label(logbook,"LogTitle",L("logTitle").." · 0/18",UDim2.fromOffset(12,8),UDim2.new(1,-54,0,28),17,palette.brass,true)
local function closeButton(parent)
  local b=Instance.new("TextButton")
  b.Name="Close"; b.Text="×"; b.Position=UDim2.new(1,-38,0,6); b.Size=UDim2.fromOffset(28,28)
  b.BackgroundColor3=palette.clay; b.TextColor3=palette.paper; b.TextSize=20
  b.Font=Enum.Font.GothamBold; b.Parent=parent
  return b
end
closeButton(logbook).Activated:Connect(function() logbook.Visible=false end)
local cardsList=Instance.new("ScrollingFrame")
cardsList.Name="Cards"; cardsList.Position=UDim2.fromOffset(8,42); cardsList.Size=UDim2.new(1,-16,1,-50)
cardsList.BackgroundTransparency=1; cardsList.BorderSizePixel=0; cardsList.ScrollBarThickness=6
cardsList.CanvasSize=UDim2.fromOffset(0,0); cardsList.Parent=logbook
local cardsLayout=Instance.new("UIListLayout")
cardsLayout.Padding=UDim.new(0,4); cardsLayout.Parent=cardsList
local cardLabels={}
for index,card in ipairs(Config.Postcards) do
  local row=Instance.new("TextLabel")
  row.Name=card.id; row.Size=UDim2.new(1,-8,0,36); row.BackgroundColor3=palette.teal
  row.BorderSizePixel=1; row.BorderColor3=palette.brass; row.TextColor3=palette.paper
  row.Font=Enum.Font.Gotham; row.TextSize=14; row.TextXAlignment=Enum.TextXAlignment.Left
  row.TextWrapped=true; row.Text="  "..card.id.." · "..card.title.." · "..card.world
  row.Parent=cardsList; cardLabels[index]=row
end
cardsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
  cardsList.CanvasSize=UDim2.fromOffset(0,cardsLayout.AbsoluteContentSize.Y+8)
end)
local buildPanel=panel("Builder",UDim2.new(1,-16,0,16),UDim2.new(0,360,0.78,0))
buildPanel.Visible=false
label(buildPanel,"Title",L("catalog"),UDim2.fromOffset(12,8),UDim2.new(1,-55,0,27),16,palette.brass,true)
closeButton(buildPanel).Activated:Connect(function() buildPanel.Visible=false end)
local selectionLabel=label(buildPanel,"Selection",L("select"),UDim2.fromOffset(12,40),UDim2.new(1,-24,0,38),13,palette.paper,true)
local catalog=Instance.new("ScrollingFrame")
catalog.Name="Catalog"; catalog.Position=UDim2.fromOffset(8,80); catalog.Size=UDim2.new(1,-16,0.58,-80)
catalog.BackgroundTransparency=1; catalog.BorderSizePixel=0; catalog.ScrollBarThickness=6
catalog.CanvasSize=UDim2.fromOffset(0,0); catalog.Parent=buildPanel
local catalogLayout=Instance.new("UIListLayout")
catalogLayout.Padding=UDim.new(0,3); catalogLayout.Parent=catalog
local planRows={}
for _,item in ipairs(Config.Furniture) do
  local row=Instance.new("TextButton")
  row.Name=item.id; row.Size=UDim2.new(1,-8,0,36); row.BackgroundColor3=palette.teal
  row.BorderSizePixel=1; row.BorderColor3=palette.brass; row.TextColor3=palette.paper
  row.Font=Enum.Font.Gotham; row.TextSize=13; row.TextXAlignment=Enum.TextXAlignment.Left
  row.TextWrapped=true; row.Parent=catalog
  row.Activated:Connect(function()
    local owned=planRows[item.id] and planRows[item.id].owned
    if owned then
      selectedItem=item
      selectionLabel.Text=string.format("%s · %s · %s",item.id,locale=="en" and item.en or item.es,L("floor").." 1")
    elseif string.match(item.source,"^%d+%s+B$") then
      request:FireServer({action="License",itemId=item.id})
    else
      notice.Text=string.match(item.source,"^P%d%d$") and L("postcard") or L("notOwned")
    end
  end)
  planRows[item.id]={button=row,item=item,owned=false}
end
catalogLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
  catalog.CanvasSize=UDim2.fromOffset(0,catalogLayout.AbsoluteContentSize.Y+8)
end)
local placementStatus=label(buildPanel,"Placement","X 0 · Z 0 · "..L("floor").." 1 · 0°",UDim2.new(0,12,0.65,0),UDim2.new(1,-24,0,24),13,palette.brass,true)
local placementControls=Instance.new("Frame")
placementControls.BackgroundTransparency=1; placementControls.Position=UDim2.new(0,10,0.70,0)
placementControls.Size=UDim2.new(1,-20,0,104); placementControls.Parent=buildPanel
local controlGrid=Instance.new("UIGridLayout")
controlGrid.CellSize=UDim2.new(0.32,-3,0,32); controlGrid.CellPadding=UDim2.fromOffset(4,4); controlGrid.Parent=placementControls
local function updatePlacement()
  placementStatus.Text=string.format("X %d · Z %d · %s %d · %d°",coords.i,coords.j,L("floor"),coords.floor,coords.quarter*90)
end
local function stepButton(name,caption,callback)
  local b=button(placementControls,name,caption,0,nil)
  b.Activated:Connect(callback); return b
end
stepButton("Left","←",function() coords.i=math.max(-10,coords.i-1); updatePlacement() end)
stepButton("Front","↑",function() coords.j=math.min(10,coords.j+1); updatePlacement() end)
stepButton("Right","→",function() coords.i=math.min(10,coords.i+1); updatePlacement() end)
stepButton("Back","↓",function() coords.j=math.max(-10,coords.j-1); updatePlacement() end)
stepButton("FloorDown","−",function() coords.floor=math.max(1,coords.floor-1); updatePlacement() end)
stepButton("FloorUp","+ "..L("floor"),function() coords.floor=math.min(5,coords.floor+1); updatePlacement() end)
stepButton("Rotate",L("rotate"),function() coords.quarter=(coords.quarter+1)%4; updatePlacement() end)
local placeButton=stepButton("Place",L("place"),function()
  if not selectedItem then notice.Text=L("empty"); return end
  request:FireServer({action="Place",itemId=selectedItem.id,floor=coords.floor,i=coords.i,j=coords.j,quarter=coords.quarter})
end)
placeButton.BackgroundColor3=palette.clay
local tradePanel=panel("TradePanel",UDim2.new(1,-16,0,16),UDim2.new(0,340,0,278))
tradePanel.Visible=false
label(tradePanel,"Title",L("tradeTitle"),UDim2.fromOffset(12,8),UDim2.new(1,-52,0,27),16,palette.brass,true)
closeButton(tradePanel).Activated:Connect(function() tradePanel.Visible=false end)
label(tradePanel,"Hint",L("tradeHint"),UDim2.fromOffset(12,40),UDim2.new(1,-24,0,42),13,palette.paper,false)
local function tradeRow(text,from,to,y)
  local b=button(tradePanel,"Trade_"..from..to,text,0,nil)
  b.Position=UDim2.fromOffset(12,y); b.Size=UDim2.new(1,-24,0,37)
  b.Activated:Connect(function() request:FireServer({action="Convert",from=from,to=to,lots=1}) end)
end
tradeRow("5 T  →  1 V","T","V",92)
tradeRow("4 R  →  1 V","R","V",136)
tradeRow("3 V  →  2 T","V","T",180)
tradeRow("3 V  →  2 R","V","R",224)
buildButton.Activated:Connect(function()
  buildPanel.Visible=not buildPanel.Visible
  logbook.Visible=false; tradePanel.Visible=false
  request:FireServer({action="Snapshot"})
end)
logbookButton.Activated:Connect(function()
  logbook.Visible=not logbook.Visible
  buildPanel.Visible=false; tradePanel.Visible=false
  request:FireServer({action="Snapshot"})
end)
tradeButton.Activated:Connect(function()
  tradePanel.Visible=not tradePanel.Visible
  buildPanel.Visible=false; logbook.Visible=false
end)
langButton.Activated:Connect(function()
  locale=locale=="es" and "en" or "es"
  notice.Text=L("lang")
  shell.Title.Text=L("title")
  controls.Explore.Text=L("explore"); controls.Return.Text=L("returnHome"); controls.Upgrade.Text=L("upgrade")
  buildButton.Text=L("build"); controls.Lamp.Text=L("lamp"); controls.Skip.Text=L("guide")
  logbookButton.Text=L("logbook"); tradeButton.Text=L("trade"); langButton.Text=L("lang")
  logTitle.Text=L("logTitle").." · "..tostring(latestCardCount).."/18"
  buildPanel.Title.Text=L("catalog"); tradePanel.Title.Text=L("tradeTitle")
  selectionLabel.Text=selectedItem and selectedItem.id.." · "..(locale=="en" and selectedItem.en or selectedItem.es) or L("select")
  placementStatus.Text=string.format("X %d · Z %d · %s %d · %d°",coords.i,coords.j,L("floor"),coords.floor,coords.quarter*90)
  request:FireServer({action="Snapshot"})
end)
local puzzlePanel=panel("PostcardPuzzle",UDim2.new(0.5,0,0.5,0),UDim2.fromOffset(440,300))
puzzlePanel.AnchorPoint=Vector2.new(0.5,0.5); puzzlePanel.Visible=false
local puzzleTitle=label(puzzlePanel,"PuzzleTitle","POSTAL",UDim2.fromOffset(14,12),UDim2.new(1,-60,0,28),18,palette.brass,true)
local puzzleClose=closeButton(puzzlePanel)
puzzleClose.Activated:Connect(function() puzzlePanel.Visible=false end)
local puzzleClue=label(puzzlePanel,"Clue","",UDim2.fromOffset(14,48),UDim2.new(1,-28,0,90),15,palette.paper,false)
local puzzleProgress=label(puzzlePanel,"PuzzleProgress","",UDim2.fromOffset(14,142),UDim2.new(1,-28,0,30),14,palette.brass,true)
local activePuzzle=nil
local inputButtons=Instance.new("Frame")
inputButtons.BackgroundTransparency=1; inputButtons.Position=UDim2.fromOffset(14,188)
inputButtons.Size=UDim2.new(1,-28,0,54); inputButtons.Parent=puzzlePanel
local inputGrid=Instance.new("UIGridLayout")
inputGrid.CellSize=UDim2.new(0.22,-4,0,46); inputGrid.CellPadding=UDim2.fromOffset(6,4); inputGrid.Parent=inputButtons
for _,symbol in ipairs({0,1,2,3}) do
  local b=button(inputButtons,"Symbol"..symbol,tostring(symbol),symbol+1,nil)
  b.Activated:Connect(function()
    if activePuzzle then request:FireServer({action="PuzzleInput",cardId=activePuzzle.cardId,symbol=symbol}) end
  end)
end
local function resize()
  local width=math.clamp(gui.AbsoluteSize.X-32,280,360)
  shell.Size=UDim2.new(0,math.min(width,320),0,438)
  buildPanel.Size=UDim2.new(0,width,0,math.max(340,gui.AbsoluteSize.Y-32))
  logbook.Size=UDim2.new(0,width,0,math.max(300,gui.AbsoluteSize.Y-32))
  tradePanel.Size=UDim2.new(0,width,0,278)
  catalog.Size=UDim2.new(1,-16,0,math.max(150,buildPanel.AbsoluteSize.Y-280))
  catalog.Position=UDim2.fromOffset(8,80)
  placementStatus.Position=UDim2.new(0,12,1,-145)
  placementControls.Position=UDim2.new(0,10,1,-112)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function phaseText(phase,seconds)
  local key=phase=="DOCK" and "phaseDock" or phase=="EXPLORE" and "phaseExplore"
    or phase=="RECALL" and "phaseRecall" or phase=="SEAL" and "phaseSeal" or "phaseWalk"
  return L(key)..seconds.." s"
end
stateEvent.OnClientEvent:Connect(function(data)
  if type(data)~="table" then return end
  if data.kind=="PuzzleStart" then
    activePuzzle={cardId=data.cardId}
    puzzleTitle.Text=(data.cardId or "POSTAL").." · "..(data.title or "")
    puzzleClue.Text=data.clue or ""
    puzzleProgress.Text=string.format("%s  %s",L("move"),tostring(data.progress or 0).."/3")
    puzzlePanel.Visible=true
    return
  elseif data.kind=="PuzzleFeedback" then
    if data.reset then puzzleProgress.Text="0/3 · "..(locale=="en" and "Try again" or "Intenta otra vez")
    elseif data.complete then
      puzzleProgress.Text=data.story or (locale=="en" and "Postcard recovered" or "Postal recuperada")
      activePuzzle=nil
    else puzzleProgress.Text=tostring(data.progress or 0).."/3" end
    return
  end
  if data.kind=="Notice" then notice.Text=data.text or ""; return end
  if data.kind~="Snapshot" then return end
  phaseLabel.Text=phaseText(data.phase or "DOCK",data.seconds or 0)
  worldLabel.Text=L("destination")..": "..tostring(locale=="en" and data.worldEnglish or data.worldName or "Puerto Hundido")
  local wallet=data.wallet or {}
  walletLabel.Text=string.format("T %d   R %d   V %d   B %d",wallet.T or 0,wallet.R or 0,wallet.V or 0,wallet.B or 0)
  progressLabel.Text=string.format("%s L%d · %d/18 · %d/8",L("progress"),data.level or 0,data.cards or 0,data.tripCount or 0)
  if data.persistence=="LOADING" then hint.Text=L("loading")
  elseif data.persistence~="PERSISTENT" then hint.Text=L("temporary")
  elseif data.tutorial=="START" or data.tutorial=="EXPLORING" or data.tutorial=="COLLECTED" or data.tutorial=="RETURNED" then hint.Text=L("tutorialStart")
  elseif data.tutorial=="RING" then hint.Text=L("tutorialRing")
  else hint.Text=L("hint") end
  latestCardCount=data.cards or 0
  local bits=data.cardBits or 0
  local count=0
  for index,row in ipairs(cardLabels) do
    local owned=bit32.band(bits,bit32.lshift(1,index-1))~=0
    row.TextColor3=owned and palette.brass or palette.paper
    if owned then count+=1 end
  end
  logTitle.Text=L("logTitle").." · "..count.."/18"
  local owned={}
  for _,id in ipairs(data.plans or {}) do owned[id]=true end
  for id,entry in pairs(planRows) do
    entry.owned=owned[id]==true
    local item=entry.item
    local caption=locale=="en" and item.en or item.es
    local suffix=entry.owned and (" · "..L("owned"))
      or (string.match(item.source,"^P%d%d$") and (" · "..L("postcard"))
      or (" · "..item.source))
    entry.button.Text="  "..item.id.." · "..caption..suffix
    entry.button.TextColor3=entry.owned and palette.brass or palette.paper
  end
end)
request:FireServer({action="Snapshot"})
