-- Server-authoritative core loop, profile mutations, and expedition rewards.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local HttpService=game:GetService("HttpService")

local shared=ReplicatedStorage:WaitForChild("MWH")
local Config=require(shared:WaitForChild("Config"))
local Domain=require(shared:WaitForChild("Domain"))
local WorldBuilder=require(script.Parent:WaitForChild("Services"):WaitForChild("WorldBuilder"))
local ProfileStore=require(script.Parent:WaitForChild("Services"):WaitForChild("ProfileStore"))
local BuildService=require(script.Parent:WaitForChild("Services"):WaitForChild("BuildService"))
local EconomyService=require(script.Parent:WaitForChild("Services"):WaitForChild("EconomyService"))

local live=Workspace:FindFirstChild("MWH_Live") or Instance.new("Folder")
live.Name="MWH_Live"; live.Parent=Workspace
local homesFolder=live:FindFirstChild("Homes") or Instance.new("Folder")
homesFolder.Name="Homes"; homesFolder.Parent=live
local worldFolder=live:FindFirstChild("World") or Instance.new("Folder")
worldFolder.Name="World"; worldFolder.Parent=live
local remotes=shared:FindFirstChild("Net") or Instance.new("Folder")
remotes.Name="Net"; remotes.Parent=shared
local request=remotes:FindFirstChild("Request") or Instance.new("RemoteEvent")
request.Name="Request"; request.Parent=remotes
local stateEvent=remotes:FindFirstChild("State") or Instance.new("RemoteEvent")
stateEvent.Name="State"; stateEvent.Parent=remotes

local profiles,tokens,persistence,homes,slots,trips,rate={},{},{},{},{},{},{}
local saving,dirty,lastLeaseRenewal={},{},{}
local worldInstance,activeWorldId=nil,nil
local cycleOrdinal=-1
local epoch=Workspace:GetServerTimeNow()
local currentPhase="DOCK"

local function rootPart(player)
	local character=player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end
local function teleport(player,position)
	local character=player.Character
	if character and character.Parent then character:PivotTo(CFrame.new(position)) end
end
local function homePosition(player)
	return homes[player] and homes[player].origin+(homes[player].offset or Vector3.zero)+Vector3.new(0,5,homes[player].depth*0.5+10) or Vector3.new(0,8,0)
end
local function nearHome(player)
	local home=homes[player]; local root=rootPart(player)
	if not home or not root then return false end
	local relative=root.Position-home.origin-(home.offset or Vector3.zero)
	local level=profiles[player] and Config.Levels[profiles[player].house.level]
	return level~=nil and math.abs(relative.X)<=home.width/2+3 and math.abs(relative.Z)<=home.depth/2+13
		and relative.Y>=-10 and relative.Y<=level.floors*10+8
end
local function message(player,text)
	if profiles[player] then stateEvent:FireClient(player,{kind="Notice",text=text}) end
end
local function rateAllowed(player,key,seconds)
	local user=rate[player] or {}; rate[player]=user
	local now=os.clock()
	if now-(user[key] or 0)<seconds then return false end
	user[key]=now
	return true
end
local function markDirty(player)
	if not profiles[player] then return end
	dirty[player]=true
	if saving[player] then return end
	saving[player]=true
	task.spawn(function()
		while dirty[player] and profiles[player] do
			dirty[player]=false
			local ok,why=ProfileStore.Save(player.UserId,tokens[player],profiles[player])
			if ok and persistence[player]=="SAVE_PENDING" then persistence[player]="PERSISTENT" end
			if not ok and (persistence[player]=="PERSISTENT" or persistence[player]=="SAVE_PENDING") then
				persistence[player]="SAVE_PENDING"
				message(player,"Aún no se confirmó el guardado. Tu progreso queda en memoria mientras reintentamos.")
				task.wait(2)
				local retry=ProfileStore.Save(player.UserId,tokens[player],profiles[player])
				if retry then persistence[player]="PERSISTENT"
				else message(player,"Guardado pendiente. No cierres la sesión hasta que vuelva a confirmarse.") end
			end
		end
		saving[player]=nil
	end)
end
local function restoreLampVisual(player)
	local profile=profiles[player]; local home=homes[player]
	if not profile or not home then return end
	local already=false
	for _,object in ipairs(profile.house.objects) do if object.item=="F01" then already=true break end end
	if not already then return end
	if home.model:FindFirstChild("F01_HomecomingLamp") then return end
	local lamp=Instance.new("Model"); lamp.Name="F01_HomecomingLamp"; lamp:SetAttribute("OwnerUserId",player.UserId)
	local base=Instance.new("Part"); base.Name="CopperFoot"; base.Size=Vector3.new(1.5,0.5,1.5); base.Anchored=true
	base.Material=Enum.Material.Metal; base.Color=Color3.fromHex("#B84F39")
	base.CFrame=CFrame.new(home.origin+Vector3.new(-3,1,0)); base.Parent=lamp
	local bulb=Instance.new("Part"); bulb.Name="WarmGlass"; bulb.Shape=Enum.PartType.Ball
	bulb.Size=Vector3.new(1.3,1.3,1.3); bulb.Anchored=true; bulb.Material=Enum.Material.Neon
	bulb.Color=Color3.fromHex("#E8AE57"); bulb.CFrame=base.CFrame*CFrame.new(0,1,0); bulb.Parent=lamp
	local light=Instance.new("PointLight"); light.Color=bulb.Color; light.Range=14; light.Brightness=1.4; light.Parent=bulb
	lamp.Parent=home.model
end
local function placeLamp(player)
	local profile=profiles[player]; local home=homes[player]
	if not profile or not home then return false end
	local hadPlan=Domain.hasPlan(profile,"F01")
	if not hadPlan then table.insert(profile.plans,"F01") end
	local already=false
	for _,object in ipairs(profile.house.objects) do if object.item=="F01" then already=true break end end
	if already then restoreLampVisual(player); return false end
	table.insert(profile.house.objects,{id=profile.nextObjectId,item="F01",floor=1,i=-1,j=1,quarter=0,color="HONEY",on=true})
	profile.nextObjectId+=1
	profile.tutorial.stage="DONE"
	profile.revision+=1
	restoreLampVisual(player)
	return true
end

local startTrip
local handleTutorialPrompt
local function updateHome(player)
	local old=homes[player]
	local offset=old and old.offset or Vector3.zero
	if old then WorldBuilder.Destroy(old) end
	homes[player]=WorldBuilder.BuildHome(player,slots[player] or 1,profiles[player],function(actor,actionId)
		if actor~=player then return end
		if actionId=="EXPLORE" then startTrip(actor)
		elseif handleTutorialPrompt then handleTutorialPrompt(actor,actionId) end
	end)
	homes[player].offset=offset
	homes[player].model:PivotTo(CFrame.new(homes[player].origin+offset))
	restoreLampVisual(player)
	BuildService.RenderHome(profiles[player],homes[player])
end

handleTutorialPrompt=function(player,actionId)
	local profile=profiles[player]
	if not profile or not profile.tutorial or not rateAllowed(player,"tutorial",0.5) then return end
	if actionId=="TUTORIAL_RING" and profile.tutorial.stage=="START" then
		profile.tutorial.stage="RING"; profile.revision+=1
		updateHome(player); markDirty(player)
		message(player,"Aro recogido. Ahora busca la tabla de roble.")
	elseif actionId=="TUTORIAL_BOARD" and profile.tutorial.stage=="RING" then
		if placeLamp(player) then
			updateHome(player); markDirty(player)
			message(player,"Guía completa. F01 queda en casa y no gastaste botones.")
		end
	end
end

startTrip=function(player)
	local profile=profiles[player]
	if not profile or persistence[player]=="LOCKED" or persistence[player]=="LOCKED_OR_INVALID_PROFILE" then return end
	local phase,offset=Domain.phaseAt(Workspace:GetServerTimeNow()-epoch)
	local remaining=(phase=="EXPLORE" and Config.Cycle.exploreEnd-offset)
		or (phase=="RECALL" and Config.Cycle.recallEnd-offset) or 0
	if phase~="EXPLORE" and phase~="RECALL" then message(player,"La siguiente parada abre pronto."); return end
	if remaining<=Config.Cycle.closeExitAt then message(player,"La rampa ya está cerrando."); return end
	if trips[player] then message(player,"Ya estás explorando esta parada."); return end
	if not rateAllowed(player,"explore",0.6) then return end
	local newTrip={
		id=HttpService:GenerateGUID(false),active=true,world=activeWorldId or "W01",
		cycle=cycleOrdinal,serverId=game.JobId,collected={},count=0,rewards={T=0,R=0,V=0},buttons=0,cardIds={},puzzles={}
	}
	trips[player]=newTrip; profile.pendingTrip=newTrip
	profile.tutorial.stage=profile.tutorial.stage=="START" and "EXPLORING" or profile.tutorial.stage
	profile.revision+=1; markDirty(player)
	teleport(player,Vector3.new(0,5,62))
	message(player,"Sigue las huellas. Recoge paquetes y vuelve por la baliza.")
end

local function settle(player,manual)
	local trip=trips[player]; local profile=profiles[player]
	if not trip or not trip.active or not profile then return false end
	trip.active=false
	local ok,result=Domain.settleTrip(profile,trip,manual==true)
	if not ok and result~="ALREADY_APPLIED" then
		message(player,"No pudimos cerrar este viaje. Tu carga sigue protegida.")
		trip.active=true
		return false
	end
	profile.pendingTrip=nil
	trips[player]=nil
	if profile.tutorial.stage=="COLLECTED" then profile.tutorial.stage="RETURNED" end
	profile.revision+=1; markDirty(player)
	teleport(player,homePosition(player))
	return true
end

local function handleWorldPrompt(player,actionId)
	local profile=profiles[player]
	local trip=trips[player]
	if not profile then return end
	if actionId=="RETURN" then
		if trip then
			if rateAllowed(player,"return",0.6) and settle(player,true) then message(player,"Llegaste a casa. La carga ya está a salvo.") end
		else message(player,"No tienes un viaje abierto.") end
		return
	end
	local worldId,route,node=string.match(actionId,"^(W%d%d):(%d+):(%d+)$")
	if worldId then
		if not trip or not trip.active then message(player,"Primero sal por la puerta de tu casa."); return end
		if worldId~=trip.world then message(player,"Ese paquete pertenece a otra parada."); return end
		local nodeIndex=tonumber(node)
		local root=rootPart(player)
		local expected=Vector3.new(-56+(nodeIndex-1)*16,4,96+(nodeIndex%3)*28)
		if not root or (root.Position-expected).Magnitude>16 then return end
		local phase=Domain.phaseAt(Workspace:GetServerTimeNow()-epoch)
		if phase~="EXPLORE" and phase~="RECALL" then message(player,"La parada ya se está cerrando."); return end
		if trip.count>=8 then message(player,"Mochila llena. Todavía caben postales."); return end
		if trip.collected[actionId] then message(player,"Ya recogiste este paquete."); return end
		if not rateAllowed(player,"collect",0.22) then return end
		trip.collected[actionId]=true; trip.count+=1
		local index=tonumber(node)
		local yields=({
			[1]={T=5},[2]={T=5},[3]={R=3},[4]={R=4},
			[5]={V=2},[6]={V=2},[7]={T=3},[8]={R=3,V=4}
		})[index]
		if not yields then trip.collected[actionId]=nil; trip.count-=1; return end
		for key,amount in pairs(yields) do trip.rewards[key]+=amount end
		profile.pendingTrip=trip; profile.revision+=1
		if trip.count>=2 and profile.tutorial.stage=="EXPLORING" then profile.tutorial.stage="COLLECTED" end
		markDirty(player); message(player,"Paquete guardado · "..trip.count.."/8")
		return
	end
	local cardId=string.match(actionId,"^(P%d%d)$")
	if cardId then
		if not trip or not trip.active then message(player,"Sal primero a explorar."); return end
		local number=tonumber(string.sub(cardId,2))
		local card=Config.Postcards[number]
		if not card or card.world~=trip.world then message(player,"Esta postal pertenece a otra parada."); return end
		local stationPos=card.station=="B" and Vector3.new(-24,3.8,118) or card.station=="C" and Vector3.new(0,3.8,150) or Vector3.new(24,3.8,184)
		local root=rootPart(player)
		if not root or (root.Position-stationPos).Magnitude>18 then return end
		if Domain.hasCard(profile,cardId) or table.find(trip.cardIds,cardId) then message(player,"Ya tienes esta postal."); return end
		if #trip.cardIds>=3 then message(player,"Ya recuperaste las tres postales de esta parada."); return end
		trip.puzzles=trip.puzzles or {}
		trip.puzzles[cardId]=trip.puzzles[cardId] or {steps={}}
		stateEvent:FireClient(player,{kind="PuzzleStart",cardId=cardId,title=card.title,clue=card.clue,progress=#trip.puzzles[cardId].steps})
		return
	end
end

local function onPrompt(player,actionId) handleWorldPrompt(player,actionId) end
local function handlePuzzleInput(player,payload)
	local profile=profiles[player]; local trip=trips[player]
	local cardId=payload.cardId; local symbol=payload.symbol
	if not profile or not trip or not trip.active or type(cardId)~="string" or #cardId~=3 or not string.match(cardId,"^P%d%d$")
		or type(symbol)~="number" or symbol%1~=0 or symbol<0 or symbol>3 then return end
	if not rateAllowed(player,"puzzle",0.2) then return end
	local phase=Domain.phaseAt(Workspace:GetServerTimeNow()-epoch)
	if phase~="EXPLORE" and phase~="RECALL" then return end
	local number=tonumber(string.sub(cardId,2)); local card=number and Config.Postcards[number]
	local puzzle=trip.puzzles and trip.puzzles[cardId]
	if not card or card.world~=trip.world or not puzzle or Domain.hasCard(profile,cardId) or table.find(trip.cardIds,cardId) then return end
	local stationPos=card.station=="B" and Vector3.new(-24,3.8,118) or card.station=="C" and Vector3.new(0,3.8,150) or Vector3.new(24,3.8,184)
	local root=rootPart(player)
	if not root or (root.Position-stationPos).Magnitude>18 then return end
	local sequence=card.sequence
	if type(sequence)~="table" or #sequence~=3 then message(player,"Reto no disponible."); return end
	local steps=puzzle.steps or {}; local expected=sequence[#steps+1]
	if symbol~=expected then
		puzzle.steps={}; trip.puzzles[cardId]=puzzle
		stateEvent:FireClient(player,{kind="PuzzleFeedback",cardId=cardId,progress=0,reset=true})
		message(player,"La secuencia no encaja. Prueba otra vez sin perder nada.")
		return
	end
	table.insert(steps,symbol); puzzle.steps=steps; trip.puzzles[cardId]=puzzle
	if #steps>=#sequence then
		table.insert(trip.cardIds,cardId)
		profile.pendingTrip=trip; profile.revision+=1; markDirty(player)
		stateEvent:FireClient(player,{kind="PuzzleFeedback",cardId=cardId,progress=3,complete=true,story=card.story,plan=card.plan})
		message(player,"Postal recuperada · "..(Domain.cardCount(profile)+#trip.cardIds).."/18")
	else
		stateEvent:FireClient(player,{kind="PuzzleFeedback",cardId=cardId,progress=#steps,complete=false})
	end
end

local function snapshot(player,now)
	local profile=profiles[player]; if not profile then return nil end
	local elapsed=now-epoch
	local phase,offset=Domain.phaseAt(elapsed)
	local boundary=phase=="DOCK" and Config.Cycle.dockEnd
		or phase=="EXPLORE" and Config.Cycle.exploreEnd
		or phase=="RECALL" and Config.Cycle.recallEnd
		or phase=="SEAL" and Config.Cycle.sealEnd or Config.Cycle.walkEnd
	local world=activeWorldId or "W01"
	return {kind="Snapshot",phase=phase,seconds=math.max(0,math.ceil(boundary-offset)),world=world,
		worldName=Config.Worlds[world].name,worldEnglish=Config.Worlds[world].en,wallet=table.clone(profile.wallet),level=profile.house.level,
		cards=Domain.cardCount(profile),cardBits=profile.story.cardBits,tripCount=trips[player] and trips[player].count or 0,
		tripOpen=trips[player]~=nil,planCount=#profile.plans,plans=table.clone(profile.plans),objectCount=#profile.house.objects,
		persistence=persistence[player] or "LOADING",tutorial=profile.tutorial.stage}
end
local function push(player)
	local data=snapshot(player,Workspace:GetServerTimeNow())
	if data then stateEvent:FireClient(player,data) end
end

request.OnServerEvent:Connect(function(player,payload)
	if type(payload)~="table" or type(payload.action)~="string" or #payload.action>32 then return end
	local profile=profiles[player]
	if not profile then return end
	if persistence[player]=="LOCKED" or persistence[player]=="LOCKED_OR_INVALID_PROFILE" then
		message(player,"Tu casa sigue abierta en otra sesión o no pudimos leerla con seguridad."); return
	end
	local action=payload.action
	if action=="PuzzleInput" then handlePuzzleInput(player,payload)
	elseif action=="Explore" then
		if nearHome(player) then startTrip(player) else message(player,"Acércate a tu propia casa para salir.") end
	elseif action=="Return" then
		local root=rootPart(player)
		if trips[player] and root and (root.Position-Vector3.new(0,5,70)).Magnitude<=24 then handleWorldPrompt(player,"RETURN") end
	elseif action=="Upgrade" then
		if not nearHome(player) then message(player,"Acércate a tu propia casa para ampliarla."); return end
		if not rateAllowed(player,"upgrade",0.6) then return end
		local ok,detail=Domain.upgrade(profile)
		if not ok then
			local text=detail=="NEED_CARDS" and "Necesitas más postales para ampliar."
				or detail=="MAX_LEVEL" and "Tu casa ya alcanzó su talla máxima." or "Te faltan materiales para ampliar."
			message(player,text); return
		end
		updateHome(player); markDirty(player); message(player,"Casa ampliada · "..detail.name)
	elseif action=="License" then
		if not rateAllowed(player,"license",0.25) then return end
		local ok,detail=EconomyService.License(profile,payload.itemId)
		if ok then markDirty(player); message(player,"Plano desbloqueado · "..tostring(payload.itemId))
		else
			local texts={NEED_BUTTONS="Te faltan botones.",POSTCARD_REQUIRED="Consigue la postal indicada.",ALREADY_OWNED="Ya tienes ese plano.",NOT_FOR_SALE="Este plano no se compra."}
			message(player,texts[detail] or "No se pudo desbloquear el plano.")
		end
	elseif action=="Place" then
		if not rateAllowed(player,"place",0.35) then return end
		local ok,detail=BuildService.Place(player,profile,homes[player],payload)
		if ok then markDirty(player); message(player,"Mueble colocado en tu casa.")
		else
			local texts={NO_PLAN="Desbloquea primero ese plano.",HOUSE_FULL="La casa está llena.",CELL_OCCUPIED="Ese espacio ya está ocupado.",
				OUTSIDE_FOOTPRINT="Ese espacio queda fuera de la casa.",LOCKED_FLOOR="Ese piso todavía no existe.",KEEP_DOOR_CLEAR="Deja libre la entrada.",TOO_FAR="Acércate a tu casa."}
			message(player,texts[detail] or "No se pudo colocar el mueble.")
		end
	elseif action=="Store" then
		if not rateAllowed(player,"store",0.35) then return end
		local ok,detail=BuildService.Store(player,profile,homes[player],payload.objectId)
		if ok then markDirty(player); message(player,"Mueble guardado en tus planos.")
		else message(player,detail=="TOO_FAR" and "Acércate a tu casa." or "No se pudo guardar ese mueble.") end
	elseif action=="Convert" then
		if not rateAllowed(player,"convert",0.35) then return end
		local ok,detail=EconomyService.Convert(profile,payload.from,payload.to,payload.lots)
		if ok then markDirty(player); message(player,"Canje completado.")
		else message(player,detail=="NEED_ITEMS" and "No tienes materiales suficientes." or "Ese canje no está disponible.") end
	elseif action=="Maintenance" then
		if not rateAllowed(player,"maintenance",1) then return end
		local ok,detail=EconomyService.Maintenance(profile,payload.method)
		if ok then markDirty(player); message(player,"Mantenimiento pagado.")
		else message(player,detail=="NEED_ITEMS" and "Te faltan recursos para el mantenimiento." or "El mantenimiento se solicita en la mansión.") end
	elseif action=="PlaceLamp" then
		if not nearHome(player) then message(player,"Acércate a tu casa para colocar la lámpara."); return end
		if not rateAllowed(player,"place",0.6) then return end
		if placeLamp(player) then
		updateHome(player); markDirty(player); message(player,"Tu lámpara de regreso ya está en casa.")
		else message(player,"La lámpara ya está colocada.") end
	elseif action=="SkipGuide" then
		if not rateAllowed(player,"tutorial",0.5) then return end
		profile.tutorial.skipped=true
		placeLamp(player)
		profile.tutorial.stage="DONE"; profile.revision+=1
		updateHome(player); markDirty(player)
		message(player,"Guía omitida. Brasa conserva su primera lámpara.")
	elseif action=="Snapshot" then push(player) end
end)

local function allocateSlot(player)
	for i=1,4 do
		local used=false
		for owner,slot in pairs(slots) do if slot==i and owner~=player then used=true break end end
		if not used then slots[player]=i; return i end
	end
end
local function loadPlayer(player)
	if #Players:GetPlayers()>4 then player:Kick("My Walking House admite hasta cuatro jugadores por servidor."); return end
	local profile,token,status=ProfileStore.Load(player.UserId)
	profiles[player]=profile; tokens[player]=token; persistence[player]=string.match(status or "","^SESSION_ONLY") and "SESSION_ONLY" or status; lastLeaseRenewal[player]=Workspace:GetServerTimeNow()
	local slot=allocateSlot(player)
	if not slot then player:Kick("El convoy está completo."); return end
	updateHome(player)
	if profile.pendingTrip and profile.pendingTrip.id then
		local restored=profile.pendingTrip
		restored.cardIds=restored.cardIds or {}; restored.puzzles=restored.puzzles or {}; restored.collected=restored.collected or {}
		restored.rewards=restored.rewards or {T=0,R=0,V=0}; restored.count=restored.count or 0
		if restored.serverId==game.JobId and restored.cycle==cycleOrdinal then trips[player]=restored
		else
			Domain.settleTrip(profile,restored,false); profile.pendingTrip=nil; markDirty(player)
		end
	end
	if status=="LOCKED" or status=="LOCKED_OR_INVALID_PROFILE" then
		persistence[player]=status; message(player,"Tu casa sigue abierta en otra sesión. No reemplazamos tus datos.")
	elseif persistence[player]=="SESSION_ONLY" then
		message(player,"Guardado no disponible en este lugar. Esta sesión será temporal.")
	end
	player.CharacterAdded:Connect(function()
		task.wait(0.35)
		if homes[player] then teleport(player,homePosition(player)) end
	end)
	if player.Character and homes[player] then teleport(player,homePosition(player)) end
	push(player)
end
local function buildStop(ordinal)
	if worldInstance then WorldBuilder.Destroy(worldInstance); worldInstance=nil end
	local worldIndex=(ordinal%6)+1
	local routeIndex=(math.floor(ordinal/6)%3)+1
	activeWorldId=Config.Routes[routeIndex][worldIndex]
	worldInstance=WorldBuilder.BuildWorld(activeWorldId,routeIndex,onPrompt)
end
local function closeTrips()
	for player,trip in pairs(trips) do
		if trip and trip.active and profiles[player] then
			if settle(player,false) then message(player,"Pipa te trajo a casa. Conservas tu carga.") end
		end
	end
end

Players.PlayerAdded:Connect(function(player) task.spawn(loadPlayer,player) end)
local releaseStarted={}
local releasePending=0
local function releasePlayerProfile(player)
	if releaseStarted[player] then return end
	releaseStarted[player]=true
	releasePending+=1
	local profile=profiles[player]
	if profile then
		local trip=trips[player]
		if trip and trip.active then
			local ok=Domain.settleTrip(profile,trip,false)
			if ok then profile.pendingTrip=nil end
		end
		if tokens[player] then
			local ok,why=ProfileStore.Release(player.UserId,tokens[player],profile)
			if not ok then warn("My Walking House profile release pending for "..player.UserId..": "..tostring(why)) end
		end
	end
	releasePending-=1
end
Players.PlayerRemoving:Connect(function(player)
	releasePlayerProfile(player)
	WorldBuilder.Destroy(homes[player])
	profiles[player]=nil; tokens[player]=nil; homes[player]=nil; trips[player]=nil; slots[player]=nil; persistence[player]=nil; rate[player]=nil; lastLeaseRenewal[player]=nil
end)
game:BindToClose(function()
	for player in pairs(profiles) do
		if not releaseStarted[player] then task.spawn(releasePlayerProfile,player) end
	end
	local deadline=os.clock()+25
	while releasePending>0 and os.clock()<deadline do task.wait(0.1) end
end)
for _,player in ipairs(Players:GetPlayers()) do task.spawn(loadPlayer,player) end

local lastPush=0
while true do
	local now=Workspace:GetServerTimeNow()
	local elapsed=now-epoch
	local ordinal=math.floor(elapsed/Config.Cycle.length)
	local phase=Domain.phaseAt(elapsed)
	if ordinal~=cycleOrdinal then cycleOrdinal=ordinal; buildStop(ordinal) end
	if currentPhase=="RECALL" and phase=="SEAL" then closeTrips() end
	currentPhase=phase
	local _,offset=Domain.phaseAt(elapsed)
	local walking=phase=="WALK"
	if worldInstance then
		local span=math.max(1,Config.Cycle.walkEnd-Config.Cycle.sealEnd)
		local walkProgress=walking and math.clamp((offset-Config.Cycle.sealEnd)/span,0,1) or 0
		WorldBuilder.AnimateWorld(worldInstance,walkProgress)
	end
	for owner,home in pairs(homes) do
		local delta=WorldBuilder.AnimateHome(home,now,walking)
		if delta and delta.Magnitude>0 then
			local root=rootPart(owner); local profile=profiles[owner]
			if root and profile and profile.house then
				local oldOffset=(home.offset or Vector3.zero)-delta
				local relative=root.Position-home.origin-oldOffset
				local level=Config.Levels[profile.house.level]
				if level and math.abs(relative.X)<=home.width/2+2 and math.abs(relative.Z)<=home.depth/2+12
					and relative.Y>=-6 and relative.Y<=level.floors*10+8 then root.CFrame=root.CFrame+delta end
			end
		end
	end
	for _,player in ipairs(Players:GetPlayers()) do
		if persistence[player]=="PERSISTENT" and now-(lastLeaseRenewal[player] or now)>=35 then
			lastLeaseRenewal[player]=now
			markDirty(player)
		end
	end
	if now-lastPush>=1 then
		lastPush=now
		for _,player in ipairs(Players:GetPlayers()) do push(player) end
	end
	task.wait(0.1)
end
