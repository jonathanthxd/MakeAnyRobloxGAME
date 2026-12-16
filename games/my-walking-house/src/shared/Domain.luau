-- Pure progression and validation rules. No Roblox services or side effects.
local Config = require(script.Parent.Config)
local Domain = {}

function Domain.newProfile()
	return {
		schema=1, revision=0, nextObjectId=1,
		tutorial={stage="START",skipped=false},
		wallet=table.clone(Config.StartingWallet),
		house={name="Brasa",level=0,objects={},colors={wall="IVORY",trim="WALNUT",roof="CLAY"}},
		plans=table.clone(Config.StartingPlans),
		story={cardBits=0,endingSeen=false,masteredWorldBits=0},
		records={completedTrips=0,earnedButtons=0,distanceStuds=0,bestMs={}},
		options={locale="AUTO",visits="INVITE",motion="SYSTEM",subtitles=true},
	}
end

function Domain.phaseAt(elapsed)
	local t=elapsed % Config.Cycle.length
	if t < Config.Cycle.dockEnd then return "DOCK", t end
	if t < Config.Cycle.exploreEnd then return "EXPLORE", t end
	if t < Config.Cycle.recallEnd then return "RECALL", t end
	if t < Config.Cycle.sealEnd then return "SEAL", t end
	return "WALK", t
end

function Domain.hasPlan(profile, planId)
	return table.find(profile.plans, planId) ~= nil
end

function Domain.hasCard(profile, cardId)
	local n=tonumber(string.match(cardId or "", "^P(%d+)$"))
	return n ~= nil and bit32.band(profile.story.cardBits, bit32.lshift(1,n-1)) ~= 0
end

function Domain.cardCount(profile)
	local count=0
	for i=0,17 do
		if bit32.band(profile.story.cardBits, bit32.lshift(1,i)) ~= 0 then count+=1 end
	end
	return count
end

function Domain.canUpgrade(profile)
	local nextLevel=Config.Levels[profile.house.level+1]
	if not nextLevel then return false,"MAX_LEVEL" end
	if Domain.cardCount(profile) < nextLevel.cards then return false,"NEED_CARDS" end
	for key,cost in pairs(nextLevel.cost) do
		if (profile.wallet[key] or 0) < cost then return false,"NEED_ITEMS" end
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

function Domain.settleTrip(profile, trip, grantButtons)
	if profile.lastSettledTrip == trip.id then return false,"ALREADY_APPLIED" end
	if type(trip.id)~="string" or #trip.id>80 then return false,"INVALID_TRIP" end
	local rewards=trip.rewards or {T=0,R=0,V=0,B=0}
	for _,key in ipairs({"T","R","V"}) do
		local n=rewards[key] or 0
		if n<0 or n%1~=0 then return false,"INVALID_REWARD" end
		profile.wallet[key]=(profile.wallet[key] or 0)+n
	end
	local buttons=(grantButtons and 4 or 0)+(trip.buttons or 0)
	profile.wallet.B=(profile.wallet.B or 0)+buttons
	profile.records.earnedButtons+=buttons
	if trip.cardId and not Domain.hasCard(profile,trip.cardId) then
		local i=tonumber(string.match(trip.cardId,"^P(%d+)$"))
		if i and i>=1 and i<=18 then
			profile.story.cardBits=bit32.bor(profile.story.cardBits,bit32.lshift(1,i-1))
			local card=Config.Postcards[i]
			if card and not table.find(profile.plans,card.plan) then table.insert(profile.plans,card.plan) end
		end
	end
	profile.records.completedTrips+=1
	profile.lastSettledTrip=trip.id
	profile.revision+=1
	return true,{buttons=buttons,wallet=profile.wallet}
end

function Domain.canPlace(profile, itemId, floor, x, z)
	if not Domain.hasPlan(profile,itemId) then return false,"NO_PLAN" end
	local item
	for _,entry in ipairs(Config.Furniture) do if entry.id==itemId then item=entry break end end
	if not item then return false,"UNKNOWN_ITEM" end
	local level=Config.Levels[profile.house.level]
	if floor<1 or floor>level.floors then return false,"LOCKED_FLOOR" end
	if #profile.house.objects>=level.limit then return false,"HOUSE_FULL" end
	if math.abs(x)>level.side*2 or math.abs(z)>level.side*2 then return false,"OUTSIDE_FOOTPRINT" end
	return true,item
end

function Domain.validateName(name)
	local allowed={Brasa=true,Miga=true,Nube=true,["Trébol"]=true,Faro=true,Ronda=true,Menta=true,Canela=true}
	return allowed[name]==true
end

return table.freeze(Domain)
