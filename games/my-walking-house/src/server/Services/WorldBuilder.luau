-- Original low-part-count scene builder for My Walking House.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage:WaitForChild("MWH"):WaitForChild("Config"))
local WorldBuilder={}

local function color(hex) return Color3.fromHex("#"..hex) end
local function part(parent,name,size,cf,tint,material,anchored,collide,transparency)
	local p=Instance.new("Part")
	p.Name=name; p.Size=size; p.CFrame=cf; p.Color=tint
	p.Material=material or Enum.Material.SmoothPlastic
	p.Anchored=anchored~=false; p.CanCollide=collide~=false
	p.Transparency=transparency or 0
	p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local function prompt(host,action,label,objectText,callback)
	local p=Instance.new("ProximityPrompt")
	p.ActionText=action; p.ObjectText=objectText
	p.KeyboardKeyCode=Enum.KeyCode.E; p.HoldDuration=0
	p.MaxActivationDistance=10; p.RequiresLineOfSight=false; p.Parent=host
	return p.Triggered:Connect(function(player) callback(player,label) end)
end

function WorldBuilder.BuildHome(player,slot,profile,callback)
	local level=Config.Levels[profile.house.level] or Config.Levels[0]
	local width=level.side*4; local depth=width*0.72
	local x=-90+(slot-1)*60; local origin=Vector3.new(x,7,0)
	local model=Instance.new("Model"); model.Name="Home_"..player.UserId
	model:SetAttribute("OwnerUserId",player.UserId); model:SetAttribute("Level",level.id)
	local wood=color("80513C"); local cream=color("F4E4C3")
	local clay=color("B84F39"); local brass=color("D6A856"); local teal=color("42777C")
	local center=part(model,"HouseBody",Vector3.new(width,1,depth),CFrame.new(origin),wood,Enum.Material.WoodPlanks)
	model.PrimaryPart=center
	part(model,"DoorFrameTop",Vector3.new(6.4,1.5,1),CFrame.new(origin+Vector3.new(0,8.85,depth/2)),brass,Enum.Material.Wood)
local firstWindow
local connections={}
local shaftX=width/2-4
local shaftZ=-depth/2+4
local function addFloorDeck(floor)
    local baseY=(floor-1)*10
    local shaftWidth=4
    local xLeft=-width/2
    local xHoleLeft=shaftX-shaftWidth/2
    local xHoleRight=shaftX+shaftWidth/2
    local leftWidth=xHoleLeft-xLeft
    local rightWidth=width/2-xHoleRight
    part(model,"Floor"..floor.."_Left",Vector3.new(leftWidth,1,depth),CFrame.new(origin+Vector3.new(xLeft+leftWidth/2,baseY,0)),wood,Enum.Material.WoodPlanks)
    part(model,"Floor"..floor.."_Right",Vector3.new(rightWidth,1,depth),CFrame.new(origin+Vector3.new(xHoleRight+rightWidth/2,baseY,0)),wood,Enum.Material.WoodPlanks)
    local frontStart=shaftZ+shaftWidth/2
    local frontLength=depth/2-frontStart
    local backEnd=shaftZ-shaftWidth/2
    local backLength=backEnd+depth/2
    part(model,"Floor"..floor.."_Front",Vector3.new(shaftWidth,1,frontLength),CFrame.new(origin+Vector3.new(shaftX,baseY,(frontStart+depth/2)/2)),wood,Enum.Material.WoodPlanks)
    part(model,"Floor"..floor.."_Back",Vector3.new(shaftWidth,1,backLength),CFrame.new(origin+Vector3.new(shaftX,baseY,(-depth/2+backEnd)/2)),wood,Enum.Material.WoodPlanks)
end
for floor=1,level.floors do
    local baseY=(floor-1)*10
    if floor>1 then addFloorDeck(floor) end
    local wallHeight=9.5
    local wallCenter=baseY+5
    part(model,"FrontWallLeft"..floor,Vector3.new(width*0.34,wallHeight,1),CFrame.new(origin+Vector3.new(-width*0.33,wallCenter,depth/2)),cream,Enum.Material.WoodPlanks)
    part(model,"FrontWallRight"..floor,Vector3.new(width*0.34,wallHeight,1),CFrame.new(origin+Vector3.new(width*0.33,wallCenter,depth/2)),cream,Enum.Material.WoodPlanks)
    part(model,"BackWall"..floor,Vector3.new(width,wallHeight,1),CFrame.new(origin+Vector3.new(0,wallCenter,-depth/2)),cream,Enum.Material.WoodPlanks)
    part(model,"LeftWall"..floor,Vector3.new(1,wallHeight,depth),CFrame.new(origin+Vector3.new(-width/2,wallCenter,0)),cream,Enum.Material.WoodPlanks)
    part(model,"RightWall"..floor,Vector3.new(1,wallHeight,depth),CFrame.new(origin+Vector3.new(width/2,wallCenter,0)),cream,Enum.Material.WoodPlanks)
    local window=part(model,"WindowLight"..floor,Vector3.new(width*0.18,3.4,0.3),CFrame.new(origin+Vector3.new(0,wallCenter,depth/2+0.58)),color("E8AE57"),Enum.Material.Neon,true,false,0.16)
    if floor==1 then firstWindow=window end
    local light=Instance.new("PointLight"); light.Color=color("E8AE57"); light.Brightness=0.9; light.Range=12; light.Parent=window
end
local roofY=level.floors*10+0.6
part(model,"Roof",Vector3.new(width+3,1.2,depth+3),CFrame.new(origin+Vector3.new(0,roofY,0)),clay,Enum.Material.Slate,true,false)
part(model,"Chimney",Vector3.new(3,5,3),CFrame.new(origin+Vector3.new(width*0.28,roofY+3,0)),wood,Enum.Material.Wood)
part(model,"ChimneyRing",Vector3.new(4,0.5,4),CFrame.new(origin+Vector3.new(width*0.28,roofY+5.7,0)),brass,Enum.Material.Metal)
local door=part(model,"Door",Vector3.new(5,8,0.8),CFrame.new(origin+Vector3.new(0,4,depth/2+0.7)),wood,Enum.Material.Wood,true,false)
table.insert(connections,prompt(door,"Explorar","EXPLORE","Brasa",callback))
local ramp=part(model,"Ramp",Vector3.new(8,0.8,12),CFrame.new(origin+Vector3.new(0,0.7,depth/2+7)),brass,Enum.Material.WoodPlanks)
local tutorialStage=profile.tutorial and profile.tutorial.stage or "START"
local hasLamp=false
for _,object in ipairs(profile.house.objects or {}) do if object.item=="F01" then hasLamp=true break end end
if not hasLamp and tutorialStage=="RING" then
    local board=part(model,"Guide_Board",Vector3.new(3.2,0.45,2.2),CFrame.new(origin+Vector3.new(4,2.1,depth/2+4)),wood,Enum.Material.WoodPlanks,true,false)
    table.insert(connections,prompt(board,"Recoger tabla","TUTORIAL_BOARD","Tabla de roble",callback))
elseif not hasLamp then
    local ring=part(model,"Guide_Ring",Vector3.new(2.2,0.35,2.2),CFrame.new(origin+Vector3.new(-4,2.2,depth/2+4)),brass,Enum.Material.Metal,true,false)
    ring.Shape=Enum.PartType.Cylinder
    table.insert(connections,prompt(ring,"Recoger aro","TUTORIAL_RING","Aro de latón",callback))
end
	local legs={}
	for i,corner in ipairs({Vector2.new(-1,-1),Vector2.new(1,-1),Vector2.new(-1,1),Vector2.new(1,1)}) do
		local lx=corner.X*(width/2-2); local lz=corner.Y*(depth/2-2)
		local upper=part(model,"LegUpper"..i,Vector3.new(2.4,4.2,2.4),CFrame.new(origin+Vector3.new(lx,-2.5,lz)),brass,Enum.Material.Metal)
		local foot=part(model,"Foot"..i,Vector3.new(3.2,1.1,4),CFrame.new(origin+Vector3.new(lx,-5.2,lz+1)),wood,Enum.Material.Wood)
		legs[i]={upper=upper,foot=foot,x=lx,z=lz,phase=(i%2)*math.pi}
	end
	if level.floors>=2 then
    part(model,"ServiceLift",Vector3.new(3,level.floors*10,3),CFrame.new(origin+Vector3.new(width/2-3,(level.floors-1)*5,0)),brass,Enum.Material.Metal,true,false,0.25)
    local ladder=Instance.new("TrussPart")
    ladder.Name="ServiceLadder"; ladder.Size=Vector3.new(2,(level.floors-1)*10+4,2)
    ladder.CFrame=CFrame.new(origin+Vector3.new(shaftX,(level.floors-1)*5+2.5,shaftZ))
    ladder.Anchored=true; ladder.CanCollide=true; ladder.Parent=model
end
	if level.floors>=3 then
		part(model,"GardenDeck",Vector3.new(width*0.72,0.6,depth*0.48),CFrame.new(origin+Vector3.new(0,level.floors*10+1,0)),teal,Enum.Material.Grass)
		for i=1,6 do part(model,"Planter"..i,Vector3.new(3,1.4,3),CFrame.new(origin+Vector3.new(-width*0.3+(i-1)*(width*0.12),level.floors*10+2,0)),wood,Enum.Material.Wood) end
	end
	if level.floors>=5 then
		local pool=part(model,"RoofPool",Vector3.new(width*0.28,0.5,depth*0.25),CFrame.new(origin+Vector3.new(width*0.28,level.floors*10+2,0)),color("6D98AC"),Enum.Material.Glass,true,false,0.25)
		pool:SetAttribute("WaterFeature",true)
	end
	local pipa=part(model,"Pipa",Vector3.new(1.5,1.1,1.2),CFrame.new(origin+Vector3.new(-width*0.22,4,depth*0.15)),cream,Enum.Material.Fabric,true,false)
	pipa.Shape=Enum.PartType.Ball
	local wingL=part(model,"PipaWingL",Vector3.new(0.2,1.2,2),pipa.CFrame*CFrame.new(-0.8,0,0),color("E8AE57"),Enum.Material.Fabric,true,false,0.12)
	local wingR=part(model,"PipaWingR",Vector3.new(0.2,1.2,2),pipa.CFrame*CFrame.new(0.8,0,0),color("E8AE57"),Enum.Material.Fabric,true,false,0.12)
	model.Parent=workspace:WaitForChild("MWH_Live"):WaitForChild("Homes")
	return {model=model,origin=origin,legs=legs,baseCFrame=CFrame.new(origin),window=firstWindow,ramp=ramp,door=door,connections=connections,pipa=pipa,wings={wingL,wingR},width=width,depth=depth}
end

function WorldBuilder.BuildWorld(worldId,routeIndex,callback)
	local data=Config.Worlds[worldId]; assert(data,"Unknown world "..tostring(worldId))
	local model=Instance.new("Model"); model.Name="Stop_"..worldId.."_R"..tostring(routeIndex)
	model:SetAttribute("WorldId",worldId)
		local ground=color(data.ground); local sky=color(data.sky); local accent=color(data.accent); local wood=color("80513C")
	-- Each stop has a distinct silhouette and material language; all geometry is original and generated locally.
	if worldId=="W01" then
		part(model,"JadeWater",Vector3.new(232,0.25,168),CFrame.new(0,1.75,145),Color3.fromRGB(47,130,126),Enum.Material.Glass,true,false,0.22)
		for i=1,5 do part(model,"ClockSpire"..i,Vector3.new(2,18+(i%2)*6,2),CFrame.new(-88+i*8,12,112),accent,Enum.Material.Metal) end
		for i=1,8 do local fish=part(model,"WindowFish"..i,Vector3.new(1.2,0.5,2),CFrame.new(-96+i*24,8,215),sky,Enum.Material.Neon,true,false,0.1); fish.Shape=Enum.PartType.Ball end
	elseif worldId=="W02" then
		for i=1,7 do local cloud=part(model,"CloudIsland"..i,Vector3.new(26,3,20),CFrame.new(-90+(i-1)*30,3+(i%2)*5,105+(i%3)*34),Color3.fromRGB(238,246,250),Enum.Material.SmoothPlastic,true,false); cloud.Shape=Enum.PartType.Cylinder end
		for i=1,3 do part(model,"WindmillSail"..i,Vector3.new(1,16,2),CFrame.new(-52+i*52,15,106),accent,Enum.Material.Fabric,true,false,0.08) end
	elseif worldId=="W03" then
		for i=1,7 do
			local tx=-100+(i-1)*32
			part(model,"HollowTree"..i,Vector3.new(7,28,7),CFrame.new(tx,15,212-(i%2)*20),wood,Enum.Material.Wood)
			local cap=part(model,"LanternCanopy"..i,Vector3.new(18,5,18),CFrame.new(tx,31,212-(i%2)*20),accent,Enum.Material.Neon,true,false,0.12); cap.Shape=Enum.PartType.Ball
		end
	elseif worldId=="W04" then
		for i=1,4 do
			local px=-96+(i-1)*64
			part(model,"CopperPipe"..i,Vector3.new(4,32,4),CFrame.new(px,16,214),accent,Enum.Material.Metal)
			part(model,"PressureGauge"..i,Vector3.new(8,8,1),CFrame.new(px,28,211),sky,Enum.Material.Glass,true,false,0.14)
		end
		part(model,"CanyonLeft",Vector3.new(24,40,180),CFrame.new(-128,20,150),wood,Enum.Material.Slate)
		part(model,"CanyonRight",Vector3.new(24,40,180),CFrame.new(128,20,150),wood,Enum.Material.Slate)
	elseif worldId=="W05" then
		for i=1,14 do
			local flake=part(model,"UpwardSnow"..i,Vector3.new(0.8,5,0.8),CFrame.new(-110+(i*17)%220,8+(i%5)*5,92+(i*19)%110),Color3.fromRGB(232,242,255),Enum.Material.Neon,true,false,0.12)
			flake:SetAttribute("MovesUp",true)
		end
		part(model,"MirrorLake",Vector3.new(90,0.35,52),CFrame.new(0,3.2,206),sky,Enum.Material.Glass,true,false,0.18)
	elseif worldId=="W06" then
		for i=1,12 do
			local env=part(model,"PaperWave"..i,Vector3.new(9,0.45,22),CFrame.new(-104+(i-1)*19,2.2,214),Color3.fromRGB(248,242,226),Enum.Material.SmoothPlastic,true,false)
			env.CFrame*=CFrame.Angles(0,0,(i%2==0 and 1 or -1)*0.1)
		end
		for i=1,12 do local star=part(model,"PunchedStar"..i,Vector3.new(1.2,1.2,0.2),CFrame.new(-88+(i-1)*16,28,224),accent,Enum.Material.Neon,true,false,0.1); star.Shape=Enum.PartType.Ball end
	end
	part(model,"FloatingIsland",Vector3.new(240,3,180),CFrame.new(0,0,145),ground,Enum.Material.Slate)
	part(model,"MainPath",Vector3.new(15,0.5,150),CFrame.new(0,2,145),color("F4E4C3"),Enum.Material.WoodPlanks)
	part(model,"SkyBackdrop",Vector3.new(240,1,180),CFrame.new(0,32,145),sky,Enum.Material.SmoothPlastic,true,false,0.35)
	local landmarks={Vector3.new(-78,5,92),Vector3.new(-38,5,120),Vector3.new(0,5,145),Vector3.new(38,5,170),Vector3.new(78,5,198)}
	for i,pos in ipairs(landmarks) do
		local size=Vector3.new(12,10+(i%2)*3,10)
		part(model,"Landmark"..string.char(64+i),size,CFrame.new(pos),i==3 and accent or wood,Enum.Material.WoodPlanks)
		part(model,"LandmarkRoof"..i,Vector3.new(size.X+2,2,size.Z+2),CFrame.new(pos+Vector3.new(0,size.Y/2+1,0)),accent,Enum.Material.Metal)
		local glow=part(model,"LandmarkWindow"..i,Vector3.new(2,4,0.3),CFrame.new(pos+Vector3.new(0,0,size.Z/2+0.2)),sky,Enum.Material.Neon,true,false,0.2)
		local l=Instance.new("PointLight"); l.Color=sky; l.Range=8; l.Brightness=0.55; l.Parent=glow
	end
	local beacon=part(model,"ReturnBeacon",Vector3.new(5,8,5),CFrame.new(0,6,70),accent,Enum.Material.Neon,true,false,0.35)
	local connections={prompt(beacon,"Volver a casa","RETURN","Baliza de regreso",callback)}
	local types={"T","R","V","T","R","V","T","R"}
	for i=1,8 do
		local px=-56+(i-1)*16; local pz=96+(i%3)*28
		local node=part(model,"Resource_"..i,Vector3.new(3,3,3),CFrame.new(px,4,pz),i%3==0 and color("6D98AC") or accent,Enum.Material.Glass,true,false,0.12)
		node.Shape=Enum.PartType.Ball
		local nodeId=worldId..":"..routeIndex..":"..i
		table.insert(connections,prompt(node,"Recoger",nodeId,"Paquete de "..types[i],callback))
	end
	for _,card in ipairs(Config.Postcards) do
		if card.world==worldId then
			local z=card.station=="B" and 118 or card.station=="C" and 150 or 184
			local x=card.station=="B" and -24 or card.station=="C" and 0 or 24
			local node=part(model,"Station_"..card.id,Vector3.new(8,3,5),CFrame.new(x,3.8,z),accent,Enum.Material.WoodPlanks)
			node:SetAttribute("CardId",card.id)
			table.insert(connections,prompt(node,"Resolver reto",card.id,card.title,callback))
		end
	end
	local giant=Instance.new("Model"); giant.Name="Colossus_"..data.colossus; giant.Parent=model
	local bodySize=worldId=="W01" and Vector3.new(42,20,52) or worldId=="W02" and Vector3.new(52,8,28)
		or worldId=="W03" and Vector3.new(30,18,18) or worldId=="W04" and Vector3.new(34,16,28)
		or worldId=="W05" and Vector3.new(48,18,30) or Vector3.new(42,8,32)
	local body=part(giant,"Body",bodySize,CFrame.new(0,28,244),wood,Enum.Material.Wood); body.Shape=Enum.PartType.Ball
	if worldId=="W01" then
		local shell=part(giant,"RoofShell",Vector3.new(52,14,48),CFrame.new(0,37,244),accent,Enum.Material.Slate,true,false,0.08); shell.Shape=Enum.PartType.Ball
		for i=1,8 do part(giant,"Chimney"..i,Vector3.new(3,9,3),CFrame.new(-20+(i-1)*5,46,232+(i%2)*16),wood,Enum.Material.Wood) end
	elseif worldId=="W02" then
		for side=-1,1,2 do local fin=part(giant,"SailFin"..side,Vector3.new(30,2,18),CFrame.new(side*34,29,242),accent,Enum.Material.Fabric,true,false,0.15); fin.Shape=Enum.PartType.Ball end
	elseif worldId=="W03" then
		part(giant,"Neck",Vector3.new(9,24,10),CFrame.new(0,42,258),wood,Enum.Material.Wood)
		part(giant,"Head",Vector3.new(14,12,14),CFrame.new(0,55,262),wood,Enum.Material.Wood)
		for side=-1,1,2 do part(giant,"Antler"..side,Vector3.new(2,22,2),CFrame.new(side*8,66,260),accent,Enum.Material.Neon) end
	elseif worldId=="W04" then
		for i=1,8 do local side=i%2==0 and 1 or -1; part(giant,"CrabLeg"..i,Vector3.new(3,4,28),CFrame.new(side*(16+math.floor((i-1)/2)*5),24,228+(i%4)*10),accent,Enum.Material.Metal) end
		for side=-1,1,2 do part(giant,"Pincer"..side,Vector3.new(12,16,12),CFrame.new(side*28,36,266),wood,Enum.Material.Metal) end
	elseif worldId=="W05" then
		local tail=part(giant,"GlassTail",Vector3.new(14,20,16),CFrame.new(0,34,218),sky,Enum.Material.Glass,true,false,0.16); tail.Shape=Enum.PartType.Ball
		for i=1,7 do part(giant,"RibLight"..i,Vector3.new(1,12,38),CFrame.new(-18+i*5,30,244),accent,Enum.Material.Neon,true,false,0.2) end
	else
		for side=-1,1,2 do for i=1,2 do local wing=part(giant,"PaperWing"..side.."_"..i,Vector3.new(26,2,34),CFrame.new(side*(16+i*18),31,244+(i==1 and -10 or 10)),accent,Enum.Material.SmoothPlastic,true,false,0.1); wing.Shape=Enum.PartType.Ball end end
	end
	model.Parent=workspace:WaitForChild("MWH_Live"):WaitForChild("World")
	return {model=model,connections=connections,giant=giant,origin=Vector3.new(0,26,244),worldId=worldId,basePivot=model:GetPivot()}
end

function WorldBuilder.AnimateWorld(target,progress)
	if not target or not target.model or not target.model.Parent or not target.basePivot then return end
	local travel=math.clamp(tonumber(progress) or 0,0,1)*96
	target.model:PivotTo(CFrame.new(-travel,0,0)*target.basePivot)
end

function WorldBuilder.AnimateHome(home,timeValue,moving)
    if not home or not home.model.Parent then return Vector3.zero end
    local nextOffset=moving and Vector3.new(math.sin(timeValue*0.35)*6,math.sin(timeValue*2)*0.22,0) or Vector3.zero
    local delta=nextOffset-(home.offset or Vector3.zero)
    home.offset=nextOffset
    home.model:PivotTo(CFrame.new(home.origin+nextOffset))
    local sway=moving and math.sin(timeValue*0.8)*0.65 or 0
    for _,leg in ipairs(home.legs) do
        local step=math.sin(timeValue*3+leg.phase)*(moving and 1.8 or 0.06)
        local lateral=math.cos(timeValue*2.1+leg.phase)*(moving and 0.7 or 0.03)
        leg.upper.CFrame=CFrame.new(home.origin+nextOffset+Vector3.new(leg.x+lateral,-2.5+sway*0.12,leg.z+step*0.35))*CFrame.Angles(step*0.04,0,lateral*0.03)
        leg.foot.CFrame=CFrame.new(home.origin+nextOffset+Vector3.new(leg.x+lateral,-5.2+math.max(0,step)*0.18,leg.z+1+step))
    end
    home.pipa.CFrame=CFrame.new(home.origin+nextOffset+Vector3.new(-home.width*0.22,4+math.sin(timeValue*2)*0.16,home.depth*0.15))
    home.wings[1].CFrame=home.pipa.CFrame*CFrame.new(-0.8,0,0)*CFrame.Angles(0,0,math.sin(timeValue*8)*0.35)
    home.wings[2].CFrame=home.pipa.CFrame*CFrame.new(0.8,0,0)*CFrame.Angles(0,0,-math.sin(timeValue*8)*0.35)
    return delta
end

function WorldBuilder.Destroy(target)
	if not target then return end
	for _,connection in ipairs(target.connections or {}) do connection:Disconnect() end
	if target.model and target.model.Parent then target.model:Destroy() end
end
return table.freeze(WorldBuilder)
