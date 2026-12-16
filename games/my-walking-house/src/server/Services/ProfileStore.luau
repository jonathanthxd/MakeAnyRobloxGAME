-- Server-only, versioned DataStore adapter. Failed reads never become writes.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Domain = require(game:GetService("ReplicatedStorage"):WaitForChild("MWH"):WaitForChild("Domain"))

local ProfileStore = {}
local STORE_NAME = "MWH_Profile_DEV_v1"
local SESSION_SECONDS = 120
local storeOk, storeOrError = pcall(function()
	return DataStoreService:GetDataStore(STORE_NAME)
end)

local function validProfile(value)
	return type(value)=="table" and value.schema==1 and type(value.wallet)=="table"
		and type(value.house)=="table" and type(value.story)=="table"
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
