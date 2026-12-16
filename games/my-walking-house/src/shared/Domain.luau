-- Pure progression and validation rules. No Roblox services or side effects.
local Config=require(script.Parent.Config)
local Domain={}

function Domain.newProfile()
	return {
		schema=1,revision=0,nextObjectId=1,
		tutorial={stage="START",skipped=false},
		wallet=table.clone(Config.StartingWallet),
		house={name="Brasa",level=0,objects={},colors={wall="IVORY",trim="WALNUT",roof="CLAY"}},
		plans=table.clone(Config.StartingPlans),
		story={cardBits=0,endingSeen=false,masteredWorldBits=0},
		records={completedTrips=0,earnedButtons=0,distanceStuds=0,bestMs={}},
		options={locale="AUTO",visits="INVITE",motion="SYSTEM",subtitles=true},
		lastSettledTrips={},
	}
end

function Domain.phaseAt(elapsed)
	local t=elapsed%Config.Cycle.length
	if t<Config.Cycle.dockEnd then return "DOCK",t end
	if t<Config.Cycle.exploreEnd then return "EXPLORE",t end
	if t<Config.Cycle.recallEnd then return "RECALL",t end
	if t<Config.Cycle.sealEnd then return "SEAL",t end
	return "WALK",t
end

function Domain.hasPlan(profile,planId)
	return table.find(profile.plans,planId)~=nil
end

function Domain.hasCard(profile,cardId)
	local n=tonumber(string.match(cardId or "","^P(%d+)$"))
	return n~=nil and n>=1 and n<=18 and bit32.band(profile.story.cardBits,bit32.lshift(1,n-1))~=0
end

function Domain.cardCount(profile)
	local count=0
	for i=0,17 do if bit32.band(profile.story.cardBits,bit32.lshift(1,i))~=0 then count+=1 end end
	return count
end

function Domain.canUpgrade(profile)
	local level=profile.house.level
	local nextLevel=Config.Levels[level+1]
	if not nextLevel then return false,"MAX_LEVEL" end
	if Domain.cardCount(profile)<nextLevel.cards then return false,"NEED_CARDS" end
	for key,cost in pairs(nextLevel.cost) do
		if (profile.wallet[key] or 0)<cost then return false,"NEED_ITEMS" end
	end
	return true,nextLevel
end

function Domain.upgrade(profile)
	local ok,nextLevel=Domain.canUpgrade(profile)
	if not ok then return false,nextLevel end
	for key,cost in pairs(nextLevel.cost) do profile.wallet[key]-=cost end
	profile.house.level=nextLevel.id:byte(2)-48
	profile.revision+=1
	return true,nextLevel
end

local function validAmount(value)
	return type(value)=="number" and value==value and value>=0 and value%1==0 and value<1000000
end

local function grantCard(profile,cardId)
	if type(cardId)~="string" or not string.match(cardId,"^P%d%d$") then return false end
	local n=tonumber(string.sub(cardId,2))
	if not n or n<1 or n>18 or Domain.hasCard(profile,cardId) then return false end
	profile.story.cardBits=bit32.bor(profile.story.cardBits,bit32.lshift(1,n-1))
	local card=Config.Postcards[n]
	if card and not Domain.hasPlan(profile,card.plan) then table.insert(profile.plans,card.plan) end
	return true
end

function Domain.settleTrip(profile,trip,manual)
	if type(trip)~="table" or type(trip.id)~="string" or #trip.id<1 or #trip.id>80 then return false,"INVALID_TRIP" end
	profile.lastSettledTrips=profile.lastSettledTrips or {}
	if table.find(profile.lastSettledTrips,trip.id) then return false,"ALREADY_APPLIED" end
	local rewards=trip.rewards or {}
	for _,key in ipairs({"T","R","V"}) do
		local amount=rewards[key] or 0
		if not validAmount(amount) then return false,"INVALID_REWARD" end
	end
	local count=trip.count or 0
	if not validAmount(count) or count>8 then return false,"INVALID_COUNT" end
	local hasNewCard=false
	for _,cardId in ipairs(trip.cardIds or {}) do
		local number=type(cardId)=="string" and string.match(cardId,"^P%d%d$") and tonumber(string.sub(cardId,2))
		if number and number>=1 and number<=18 and not Domain.hasCard(profile,cardId) then hasNewCard=true; break end
	end
	if not hasNewCard and trip.cardId then
		local cardId=trip.cardId
		local number=type(cardId)=="string" and string.match(cardId,"^P%d%d$") and tonumber(string.sub(cardId,2))
		hasNewCard=number~=nil and number>=1 and number<=18 and not Domain.hasCard(profile,cardId)
	end
	local buttons=0
	if count>0 then
		buttons=math.min(count+4,12)
		if manual then buttons+=Config.Cycle.returnBonus end
	elseif manual and hasNewCard then
		buttons=Config.Cycle.returnBonus
	end
	for _,key in ipairs({"T","R","V"}) do profile.wallet[key]=(profile.wallet[key] or 0)+rewards[key] end
	profile.wallet.B=(profile.wallet.B or 0)+buttons
	profile.records.earnedButtons+=buttons
	local awarded={}
	local seen={}
	for _,cardId in ipairs(trip.cardIds or {}) do
		if not seen[cardId] and grantCard(profile,cardId) then table.insert(awarded,cardId) end
		seen[cardId]=true
	end
	if trip.cardId and not seen[trip.cardId] and grantCard(profile,trip.cardId) then table.insert(awarded,trip.cardId) end
	profile.records.completedTrips+=1
	table.insert(profile.lastSettledTrips,trip.id)
	while #profile.lastSettledTrips>16 do table.remove(profile.lastSettledTrips,1) end
	profile.lastSettledTrip=trip.id
	profile.pendingTrip=nil
	profile.revision+=1
	return true,{buttons=buttons,wallet=profile.wallet,awarded=awarded}
end

function Domain.canPlace(profile,itemId,floor,x,z)
	if not Domain.hasPlan(profile,itemId) then return false,"NO_PLAN" end
	local item
	for _,entry in ipairs(Config.Furniture) do if entry.id==itemId then item=entry break end end
	if not item then return false,"UNKNOWN_ITEM" end
	local level=Config.Levels[profile.house.level]
	if type(floor)~="number" or floor%1~=0 or floor<1 or floor>level.floors then return false,"LOCKED_FLOOR" end
	if #profile.house.objects>=level.limit then return false,"HOUSE_FULL" end
	if type(x)~="number" or x~=x or type(z)~="number" or z~=z then return false,"INVALID_POSITION" end
	if math.abs(x)>level.side*2 or math.abs(z)>level.side*2 then return false,"OUTSIDE_FOOTPRINT" end
	return true,item
end

function Domain.validateName(name)
	local allowed={Brasa=true,Miga=true,Nube=true,["Trébol"]=true,Faro=true,Ronda=true,Menta=true,Canela=true}
	return allowed[name]==true
end
return table.freeze(Domain)
