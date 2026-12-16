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
	part(model,"FrontWallLeft",Vector3.new(width*0.35,10,1),CFrame.new(origin+Vector3.new(-width*0.325,5,depth/2)),cream,Enum.Material.WoodPlanks)
	part(model,"FrontWallRight",Vector3.new(width*0.35,10,1),CFrame.new(origin+Vector3.new(width*0.325,5,depth/2)),cream,Enum.Material.WoodPlanks)
	part(model,"BackWall",Vector3.new(width,10,1),CFrame.new(origin+Vector3.new(0,5,-depth/2)),cream,Enum.Material.WoodPlanks)
	part(model,"LeftWall",Vector3.new(1,10,depth),CFrame.new(origin+Vector3.new(-width/2,5,0)),cream,Enum.Material.WoodPlanks)
	part(model,"RightWall",Vector3.new(1,10,depth),CFrame.new(origin+Vector3.new(width/2,5,0)),cream,Enum.Material.WoodPlanks)
	part(model,"Roof",Vector3.new(width+3,1.2,depth+3),CFrame.new(origin+Vector3.new(0,10.6,0)),clay,Enum.Material.Slate)
	local window=part(model,"WindowLight",Vector3.new(width*0.18,4,0.35),CFrame.new(origin+Vector3.new(0,5,depth/2+0.58)),color("E8AE57"),Enum.Material.Neon,true,false,0.16)
	local light=Instance.new("PointLight"); light.Color=color("E8AE57"); light.Brightness=1.3; light.Range=16; light.Parent=window
	part(model,"Chimney",Vector3.new(3,5,3),CFrame.new(origin+Vector3.new(width*0.28,13,0)),wood,Enum.Material.Wood)
	part(model,"ChimneyRing",Vector3.new(4,0.5,4),CFrame.new(origin+Vector3.new(width*0.28,15.7,0)),brass,Enum.Material.Metal)
	local door=part(model,"Door",Vector3.new(5,8,0.8),CFrame.new(origin+Vector3.new(0,4,depth/2+0.7)),wood,Enum.Material.Wood)
	local connections={prompt(door,"Explorar","EXPLORE","Brasa",callback)}
	local ramp=part(model,"Ramp",Vector3.new(8,0.8,12),CFrame.new(origin+Vector3.new(0,0.7,depth/2+7)),brass,Enum.Material.WoodPlanks)
	local legs={}
	for i,corner in ipairs({Vector2.new(-1,-1),Vector2.new(1,-1),Vector2.new(-1,1),Vector2.new(1,1)}) do
		local lx=corner.X*(width/2-2); local lz=corner.Y*(depth/2-2)
		local upper=part(model,"LegUpper"..i,Vector3.new(2.4,4.2,2.4),CFrame.new(origin+Vector3.new(lx,-2.5,lz)),brass,Enum.Material.Metal)
		local foot=part(model,"Foot"..i,Vector3.new(3.2,1.1,4),CFrame.new(origin+Vector3.new(lx,-5.2,lz+1)),wood,Enum.Material.Wood)
		legs[i]={upper=upper,foot=foot,x=lx,z=lz,phase=(i%2)*math.pi}
	end
	for f=2,level.floors do
		local fy=(f-1)*10
		part(model,"Floor"..f,Vector3.new(width,1,depth),CFrame.new(origin+Vector3.new(0,fy,0)),wood,Enum.Material.WoodPlanks)
		part(model,"Story"..f,Vector3.new(width*0.7,1,depth*0.7),CFrame.new(origin+Vector3.new(0,fy+5,0)),cream,Enum.Material.WoodPlanks)
		part(model,"Window"..f,Vector3.new(width*0.24,3,0.3),CFrame.new(origin+Vector3.new(0,fy+5,depth/2+0.65)),color("E8AE57"),Enum.Material.Neon,true,false,0.18)
	end
	if level.floors>=2 then part(model,"ServiceLift",Vector3.new(3,level.floors*10,3),CFrame.new(origin+Vector3.new(width/2-3,level.floors*5,0)),brass,Enum.Material.Metal) end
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
	return {model=model,origin=origin,legs=legs,baseCFrame=CFrame.new(origin),window=window,ramp=ramp,door=door,connections=connections,pipa=pipa,wings={wingL,wingR},width=width,depth=depth}
end

function WorldBuilder.BuildWorld(worldId,routeIndex,callback)
	local data=Config.Worlds[worldId]; assert(data,"Unknown world "..tostring(worldId))
	local model=Instance.new("Model"); model.Name="Stop_"..worldId.."_R"..tostring(routeIndex)
	model:SetAttribute("WorldId",worldId)
	local ground=color(data.ground); local sky=color(data.sky); local accent=color(data.accent); local wood=color("80513C")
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
	local body=part(giant,"Body",Vector3.new(28,18,42),CFrame.new(0,26,244),wood,Enum.Material.Wood); body.Shape=Enum.PartType.Ball
	for i=1,4 do
		local wing=part(giant,"Silhouette"..i,Vector3.new(5,2,18),CFrame.new((i%2==0 and 1 or -1)*(8+i*3),30,244+(i<3 and -12 or 12)),accent,Enum.Material.Neon,true,false,0.28)
		wing.Shape=Enum.PartType.Ball
	end
	model.Parent=workspace:WaitForChild("MWH_Live"):WaitForChild("World")
	return {model=model,connections=connections,giant=giant,origin=Vector3.new(0,26,244),worldId=worldId}
end

function WorldBuilder.AnimateHome(home,timeValue,moving)
	if not home or not home.model.Parent then return end
	local sway=moving and math.sin(timeValue*0.8)*0.65 or 0
	for _,leg in ipairs(home.legs) do
		local step=math.sin(timeValue*3+leg.phase)*(moving and 1.8 or 0.06)
		local lateral=math.cos(timeValue*2.1+leg.phase)*(moving and 0.7 or 0.03)
		leg.upper.CFrame=CFrame.new(home.origin+Vector3.new(leg.x+lateral,-2.5+sway*0.12,leg.z+step*0.35))*CFrame.Angles(step*0.04,0,lateral*0.03)
		leg.foot.CFrame=CFrame.new(home.origin+Vector3.new(leg.x+lateral,-5.2+math.max(0,step)*0.18,leg.z+1+step))
	end
	home.pipa.CFrame=CFrame.new(home.origin+Vector3.new(-home.width*0.22,4+math.sin(timeValue*2)*0.16,home.depth*0.15))
	home.wings[1].CFrame=home.pipa.CFrame*CFrame.new(-0.8,0,0)*CFrame.Angles(0,0,math.sin(timeValue*8)*0.35)
	home.wings[2].CFrame=home.pipa.CFrame*CFrame.new(0.8,0,0)*CFrame.Angles(0,0,-math.sin(timeValue*8)*0.35)
end

function WorldBuilder.Destroy(target)
	if not target then return end
	for _,connection in ipairs(target.connections or {}) do connection:Disconnect() end
	if target.model and target.model.Parent then target.model:Destroy() end
end
return table.freeze(WorldBuilder)
