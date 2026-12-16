-- Studio integration contract for recovering an unfinished first-run guide.
return function(t)
	local Workspace=game:GetService("Workspace")
	local WorldBuilder=require(game:GetService("ServerScriptService").MWHServer.Services.WorldBuilder)
	local live=Workspace:FindFirstChild("MWH_Live")
	local createdLive=false
	if not live then
		live=Instance.new("Folder");live.Name="MWH_Live";live.Parent=Workspace;createdLive=true
	end
	local homes=live:FindFirstChild("Homes")
	local createdHomes=false
	if not homes then
		homes=Instance.new("Folder");homes.Name="Homes";homes.Parent=live;createdHomes=true
	end
	local nextId=0
	local function preview(stage,objects)
		nextId+=1
		local profile={house={level=0,objects=objects or {}},tutorial={stage=stage}}
		local home=WorldBuilder.BuildHome({UserId=900000000+nextId},4,profile,function() end)
		local result={ring=home.model:FindFirstChild("Guide_Ring")~=nil,board=home.model:FindFirstChild("Guide_Board")~=nil}
		WorldBuilder.Destroy(home)
		return result
	end
	t.test("restores the ring for a returning unfinished profile",function()
		local result=preview("EXPLORING",{})
		t.expect.truthy(result.ring);t.expect.falsy(result.board)
	end)
	t.test("shows the board after the ring is collected",function()
		local result=preview("RING",{})
		t.expect.truthy(result.board);t.expect.falsy(result.ring)
	end)
	t.test("does not recreate the guide after the lamp is saved",function()
		local result=preview("DONE",{{item="F01"}})
		t.expect.falsy(result.ring);t.expect.falsy(result.board)
	end)
	if createdHomes then homes:Destroy() end
	if createdLive then live:Destroy() end
end
