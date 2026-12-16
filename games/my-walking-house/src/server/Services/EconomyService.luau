-- Server-authoritative furniture licenses and closed-loop material exchanges.
local shared=game:GetService("ReplicatedStorage"):WaitForChild("MWH")
local Config=require(shared:WaitForChild("Config"))
local Domain=require(shared:WaitForChild("Domain"))
local EconomyService={}
local RECIPES={
  ["T:V"]={input="T",output="V",cost=5,gain=1},
  ["R:V"]={input="R",output="V",cost=4,gain=1},
  ["V:T"]={input="V",output="T",cost=3,gain=2},
  ["V:R"]={input="V",output="R",cost=3,gain=2}
}
local function findItem(itemId)
  for _,item in ipairs(Config.Furniture) do if item.id==itemId then return item end end
end
function EconomyService.License(profile,itemId)
  if type(itemId)~="string" or #itemId~=3 then return false,"UNKNOWN_ITEM" end
  if Domain.hasPlan(profile,itemId) then return false,"ALREADY_OWNED" end
  local item=findItem(itemId)
  if not item then return false,"UNKNOWN_ITEM" end
  if string.match(item.source,"^P%d%d$") then return false,"POSTCARD_REQUIRED" end
  local amount=tonumber(string.match(item.source,"^(%d+)%s+B$"))
  if not amount then return false,"NOT_FOR_SALE" end
  if (profile.wallet.B or 0)<amount then return false,"NEED_BUTTONS" end
  profile.wallet.B-=amount
  table.insert(profile.plans,itemId)
  profile.revision+=1
  return true,amount
end
function EconomyService.Convert(profile,from,to,lots)
  if type(lots)~="number" or lots%1~=0 or lots<1 or lots>10 then return false,"INVALID_LOTS" end
  local recipe=RECIPES[tostring(from)..":"..tostring(to)]
  if not recipe then return false,"INVALID_RECIPE" end
  local cost=recipe.cost*lots
  if (profile.wallet[recipe.input] or 0)<cost then return false,"NEED_ITEMS" end
  profile.wallet[recipe.input]-=cost
  profile.wallet[recipe.output]=(profile.wallet[recipe.output] or 0)+recipe.gain*lots
  profile.revision+=1
  return true,{from=recipe.input,to=recipe.output,lots=lots}
end
function EconomyService.Maintenance(profile,method)
  if profile.house.level<7 then return false,"NOT_REQUIRED" end
  if method~="B" and method~="MATERIALS" then return false,"INVALID_METHOD" end
  if method=="B" then
    if (profile.wallet.B or 0)<8 then return false,"NEED_BUTTONS" end
    profile.wallet.B-=8
  else
    local cost={T=10,R=7,V=4}
    for key,value in pairs(cost) do
      if (profile.wallet[key] or 0)<value then return false,"NEED_ITEMS" end
    end
    for key,value in pairs(cost) do profile.wallet[key]-=value end
  end
  profile.revision+=1
  return true
end
return table.freeze(EconomyService)