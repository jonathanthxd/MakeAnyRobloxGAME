-- Server-authoritative home furnishing renderer and placement validation.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local shared=ReplicatedStorage:WaitForChild("MWH")
local Config=require(shared:WaitForChild("Config"))
local Domain=require(shared:WaitForChild("Domain"))
local BuildService={}
local CELL=4
local ITEM_BY_ID={}
for _,item in ipairs(Config.Furniture) do ITEM_BY_ID[item.id]=item end
local COLORS={
  Color3.fromRGB(184,79,57),Color3.fromRGB(232,174,87),Color3.fromRGB(66,119,124),
  Color3.fromRGB(244,228,195),Color3.fromRGB(128,81,60),Color3.fromRGB(142,123,172),
  Color3.fromRGB(116,150,106),Color3.fromRGB(68,86,112)
}
local function addPart(model,name,size,cf,tint,material,shape)
  local part=Instance.new("Part")
  part.Name=name
  part.Size=size
  part.CFrame=cf
  part.Color=tint
  part.Material=material or Enum.Material.SmoothPlastic
  part.Anchored=true
  part.CanCollide=false
  part.CanTouch=false
  part.CanQuery=false
  part.CastShadow=false
  if shape then part.Shape=shape end
  part.Parent=model
  return part
end
local function renderOne(folder,home,object)
  local item=ITEM_BY_ID[object.item]
  if not item or item.id=="F01" then return end
  local level=Config.Levels[home.level]
  if not level then return end
  local floor=math.clamp(math.floor(tonumber(object.floor) or 1),1,level.floors)
  local model=Instance.new("Model")
  model.Name="Placed_"..item.id.."_"..tostring(object.id)
  model:SetAttribute("OwnerUserId",home.ownerUserId)
  model:SetAttribute("ObjectId",object.id)
  model:SetAttribute("ItemId",item.id)
  local x=(tonumber(object.i) or 0)*CELL
  local z=(tonumber(object.j) or 0)*CELL
  local yOffset=0.5+(floor-1)*10
  local wall=item.layer=="W"
  if wall then z=-home.depth/2+1.25; yOffset+=2.4 end
  local quarter=(tonumber(object.quarter) or 0)%4
  local frame=CFrame.new(home.origin+Vector3.new(x,yOffset,z))*CFrame.Angles(0,quarter*math.pi/2,0)
  local w,d=item.w*CELL,item.d*CELL
  if wall then w=math.min(w,home.width*0.72); d=0.55 end
  local h=math.clamp(item.h,0.08,9.5)
  local itemNumber=tonumber(string.sub(item.id,2)) or 1
  local tint=COLORS[(itemNumber-1)%#COLORS+1]
  local accent=COLORS[(itemNumber+1)%#COLORS+1]
  local mainHeight=item.layer=="X" and 0.12 or math.clamp(h,0.35,3.2)
  local mainShape=(item.layer=="O" and Enum.PartType.Ball)
    or (item.w==1 and item.d==1 and Enum.PartType.Cylinder)
    or Enum.PartType.Block
  local main=addPart(model,"Form",Vector3.new(w,mainHeight,d),
    frame*CFrame.new(0,mainHeight/2,0),tint,
    item.layer=="X" and Enum.Material.Fabric or Enum.Material.SmoothPlastic,mainShape)
  if item.layer~="X" then
    addPart(model,"WarmInlay",Vector3.new(math.max(0.3,w*0.68),0.18,math.max(0.3,d*0.68)),
      frame*CFrame.new(0,math.min(h*0.68,h-0.2),0),accent,Enum.Material.Wood)
    local mark=addPart(model,"Postmark",Vector3.new(math.max(0.35,w*0.18),math.max(0.35,h*0.18),0.24),
      frame*CFrame.new(0,math.max(0.4,h*0.52),d/2+0.14),Color3.fromRGB(244,228,195),Enum.Material.Neon,Enum.PartType.Ball)
    mark.Transparency=0.12
    if h>4 then
      addPart(model,"Crown",Vector3.new(math.max(0.5,w*0.24),0.42,math.max(0.5,d*0.24)),
        frame*CFrame.new(0,h*0.78,0),accent,Enum.Material.Metal,Enum.PartType.Ball)
    end
  end
  model.PrimaryPart=main
  model.Parent=folder
end
function BuildService.RenderHome(profile,home)
  if not profile or not home or not home.model then return end
  local old=home.model:FindFirstChild("Furnishings")
  if old then old:Destroy() end
  local folder=Instance.new("Folder")
  folder.Name="Furnishings"
  folder.Parent=home.model
  home.ownerUserId=home.model:GetAttribute("OwnerUserId")
  local proxy={model=folder,origin=home.origin,width=home.width,depth=home.depth,
    level=profile.house.level,ownerUserId=home.ownerUserId}
  for _,object in ipairs(profile.house.objects or {}) do renderOne(folder,proxy,object) end
end
function BuildService.Place(player,profile,home,payload)
  if type(payload)~="table" or not profile or not home then return false,"INVALID_REQUEST" end
  local itemId=payload.itemId
  if type(itemId)~="string" or #itemId>3 then return false,"UNKNOWN_ITEM" end
  local floor,i,j,quarter=payload.floor,payload.i,payload.j,payload.quarter
  local values={floor,i,j,quarter}
  for index=1,4 do
    local value=values[index]
    if type(value)~="number" or value~=value or value%1~=0 then return false,"INVALID_POSITION" end
  end
  if math.abs(i)>20 or math.abs(j)>20 or quarter<0 or quarter>3 then return false,"INVALID_POSITION" end
  local item=ITEM_BY_ID[itemId]
  if not item or itemId=="F01" then return false,"UNKNOWN_ITEM" end
  if not Domain.hasPlan(profile,itemId) then return false,"NO_PLAN" end
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root then return false,"TOO_FAR" end
  local delta=root.Position-home.origin
  local maxHeight=Config.Levels[profile.house.level].floors*10+8
  if math.abs(delta.X)>home.width/2+3 or math.abs(delta.Z)>home.depth/2+13
    or delta.Y < -10 or delta.Y > maxHeight then return false,"TOO_FAR" end
  local valid,reason=Domain.canPlace(profile,itemId,floor,i*CELL,j*CELL)
  if not valid then return false,reason end
  local w,d=item.w,item.d
  if quarter%2==1 then w,d=d,w end
  if math.abs(i*CELL)+w*CELL/2>home.width/2-1.5
    or math.abs(j*CELL)+d*CELL/2>home.depth/2-1.5 then return false,"OUTSIDE_FOOTPRINT" end
  if floor==1 and j>=1 and i==0 and math.abs(j*CELL-home.depth/2)<5 then return false,"KEEP_DOOR_CLEAR" end
  if item.layer~="X" and item.layer~="W" then
    for _,placed in ipairs(profile.house.objects) do
      local other=ITEM_BY_ID[placed.item]
      if other and other.layer~="X" and other.layer~="W" and placed.floor==floor then
        local ow,od=other.w,other.d
        if (placed.quarter or 0)%2==1 then ow,od=od,ow end
        if math.abs(i-placed.i)<(w+ow)/2 and math.abs(j-placed.j)<(d+od)/2 then
          return false,"CELL_OCCUPIED"
        end
      end
    end
  end
  local object={id=profile.nextObjectId,item=itemId,floor=floor,i=i,j=j,quarter=quarter,color="HONEY",on=true}
  profile.nextObjectId+=1
  table.insert(profile.house.objects,object)
  profile.revision+=1
  BuildService.RenderHome(profile,home)
  return true,object
end
function BuildService.Store(player,profile,home,objectId)
  if type(objectId)~="number" or objectId%1~=0 then return false,"INVALID_OBJECT" end
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if not root or not home then return false,"TOO_FAR" end
  local delta=root.Position-home.origin
  if math.abs(delta.X)>home.width/2+3 or math.abs(delta.Z)>home.depth/2+13
    or delta.Y < -10 or delta.Y > Config.Levels[profile.house.level].floors*10+8 then return false,"TOO_FAR" end
  for index,object in ipairs(profile.house.objects) do
    if object.id==objectId and object.item~="F01" then
      table.remove(profile.house.objects,index)
      profile.revision+=1
      BuildService.RenderHome(profile,home)
      return true
    end
  end
  return false,"UNKNOWN_OBJECT"
end
return table.freeze(BuildService)