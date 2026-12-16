-- Server-only, versioned DataStore adapter. Failed reads never become writes.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local shared=game:GetService("ReplicatedStorage"):WaitForChild("MWH")
local Domain=require(shared:WaitForChild("Domain"))
local Config=require(shared:WaitForChild("Config"))

local ProfileStore = {}
local STORE_NAME = "MWH_Profile_DEV_v1"
local SESSION_SECONDS = 120
local storeOk, storeOrError = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)

local function validWhole(value,minValue,maxValue)
	return type(value)=="number" and value==value and value%1==0 and value>=minValue and value<=maxValue
end
local function validProfile(value)
	if type(value)~="table" or value.schema~=1 or type(value.wallet)~="table"
		or type(value.house)~="table" or type(value.story)~="table"
		or type(value.tutorial)~="table" or type(value.plans)~="table"
		or type(value.records)~="table" or type(value.options)~="table"
		or type(value.lastSettledTrips)~="table"
		or (value.pendingTrip~=nil and type(value.pendingTrip)~="table") then return false end
	if not validWhole(value.house.level,0,7) or not Domain.validateName(value.house.name)
		or not validWhole(value.revision or 0,0,1000000000)
		or not validWhole(value.nextObjectId,1,1000000000) then return false end
	for _,key in ipairs({"T","R","V","B"}) do
		if not validWhole(value.wallet[key],0,1000000000) then return false end
	end
	if not validWhole(value.story.cardBits,0,262143)
		or type(value.story.endingSeen)~="boolean"
		or not validWhole(value.story.masteredWorldBits,0,63) then return false end
	if value.session~=nil then
		if type(value.session)~="table" or type(value.session.token)~="string"
			or not validWhole(value.session.expiresAt,0,10000000000) then return false end
	end
	if value.pendingTrip~=nil then
		local trip=value.pendingTrip
		if type(trip.id)~="string" or #trip.id<1 or #trip.id>80
			or not validWhole(trip.count,0,8) or type(trip.rewards)~="table"
			or type(trip.cardIds or {})~="table" or #(trip.cardIds or {})>3
			or type(trip.collected or {})~="table" or type(trip.puzzles or {})~="table" then return false end
		for _,key in ipairs({"T","R","V"}) do
			if not validWhole(trip.rewards[key] or 0,0,1000000) then return false end
		end
	end
	local tutorialStages={START=true,RING=true,DONE=true,EXPLORING=true,COLLECTED=true,RETURNED=true}
	if not tutorialStages[value.tutorial.stage] or type(value.tutorial.skipped)~="boolean" then return false end
	local knownPlans={}
	for _,item in ipairs(Config.Furniture) do knownPlans[item.id]=true end
	if #value.plans<1 or #value.plans>60 then return false end
	local planSet={}
	for _,plan in ipairs(value.plans) do
		if not knownPlans[plan] or planSet[plan] then return false end
		planSet[plan]=true
	end
	if type(value.house.objects)~="table" or #value.house.objects>Config.Levels[value.house.level].limit then return false end
	local objectIds={}
	for _,object in ipairs(value.house.objects) do
		if type(object)~="table" or not knownPlans[object.item]
			or not validWhole(object.id,1,1000000000)
			or not validWhole(object.floor,1,Config.Levels[value.house.level].floors)
			or not validWhole(object.i,-20,20) or not validWhole(object.j,-20,20)
			or not validWhole(object.quarter or 0,0,3) or objectIds[object.id] then return false end
		objectIds[object.id]=true
	end
	if not validWhole(value.records.completedTrips or 0,0,1000000000)
		or not validWhole(value.records.earnedButtons or 0,0,1000000000)
		or type(value.records.bestMs)~="table" then return false end
	return true
end

function ProfileStore.Load(userId)
	local fallback=Domain.newProfile()
	if not storeOk then return fallback,nil,"SESSION_ONLY:"..tostring(storeOrError) end
	local token=HttpService:GenerateGUID(false)
	local key="u_"..tostring(userId)
	local now=os.time()
	local ok,result=pcall(function()
		return storeOrError:UpdateAsync(key,function(old)
			if old~=nil and not validProfile(old) then return old end
			old=old or fallback
			local session=old.session
			if session and session.expiresAt and session.expiresAt>now and session.token~=token then return old end
			local copy=table.clone(old)
			copy.session={token=token,expiresAt=now+SESSION_SECONDS}
			return copy
		end)
	end)
	if not ok then return fallback,nil,"SESSION_ONLY:"..tostring(result) end
	if not validProfile(result) then return fallback,nil,"LOCKED_OR_INVALID_PROFILE" end
	if not result.session or result.session.token~=token then return fallback,nil,"LOCKED" end
	return result,token,"PERSISTENT"
end

function ProfileStore.Save(userId,token,profile)
	if not storeOk or not token then return false,"SESSION_ONLY" end
	local key="u_"..tostring(userId)
	local snapshot=table.clone(profile)
	local now=os.time()
	local ok,result=pcall(function()
		return storeOrError:UpdateAsync(key,function(current)
			if not validProfile(current) or not current.session or current.session.token~=token then return nil end
			if (current.revision or 0)>(snapshot.revision or 0) then return current end
			local copy=table.clone(snapshot)
			copy.session={token=token,expiresAt=now+SESSION_SECONDS}
			copy.savedAt=now
			return copy
		end)
	end)
	if not ok then return false,tostring(result) end
	if not result or not result.session or result.session.token~=token then return false,"SESSION_LOST" end
	return true,"SAVED"
end

function ProfileStore.Release(userId,token,profile)
	if not storeOk or not token then return false,"SESSION_ONLY" end
	local key="u_"..tostring(userId)
	local snapshot=table.clone(profile)
	local now=os.time()
	local ok,result=pcall(function()
		return storeOrError:UpdateAsync(key,function(current)
			if not validProfile(current) or not current.session or current.session.token~=token then return nil end
			if (current.revision or 0)>(snapshot.revision or 0) then return current end
			local copy=table.clone(snapshot)
			copy.session=nil
			copy.savedAt=now
			return copy
		end)
	end)
	if not ok then return false,tostring(result) end
	return result~=nil,"RELEASED"
end

return table.freeze(ProfileStore)
