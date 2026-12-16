-- Contract tests for the public progression and economy rules.
return function(t)
 local ReplicatedStorage=game:GetService("ReplicatedStorage")
 local Domain=require(ReplicatedStorage.MWH.Domain)
 local Economy=require(game:GetService("ServerScriptService").MWHServer.Services.EconomyService)
 local expect=t.expect

 -- The shared cycle changes phase at the documented exact boundaries.
 t.test("uses the 240 second cycle boundaries",function()
  local cases={{0,"DOCK"},{11.99,"DOCK"},{12,"EXPLORE"},{131.99,"EXPLORE"},{132,"RECALL"},{162,"SEAL"},{170,"WALK"},{239.99,"WALK"},{240,"DOCK"}}
  for _,case in ipairs(cases) do expect.equal(Domain.phaseAt(case[1]),case[2]) end
 end)

 -- Six nodes, P01, manual return, L1 and F07 match the acceptance scenario.
 t.test("settles Q013 and applies its purchases",function()
  local profile=Domain.newProfile()
  local trip={id="studio-q013",count=6,rewards={T=10,R=7,V=4},cardIds={"P01"}}
  local ok,result=Domain.settleTrip(profile,trip,true)
  expect.truthy(ok);expect.equal(result.buttons,14)
  expect.deepEqual(profile.wallet,{T=10,R=7,V=4,B=14})
  expect.truthy(Domain.hasPlan(profile,"F43"))
  local upgraded,level=Domain.upgrade(profile)
  expect.truthy(upgraded);expect.equal(level.id,"L1")
  expect.deepEqual(profile.wallet,{T=2,R=1,V=1,B=14})
  local licensed=Economy.License(profile,"F07")
  expect.truthy(licensed);expect.equal(profile.wallet.B,2)
 end)

 -- Eight nodes and three postals award exactly 16 buttons on manual return.
 t.test("settles Q014 once",function()
  local profile=Domain.newProfile()
  local trip={id="studio-q014",count=8,rewards={T=13,R=10,V=8},cardIds={"P01","P02","P03"}}
  local ok,result=Domain.settleTrip(profile,trip,true)
  expect.truthy(ok);expect.equal(result.buttons,16)
  expect.deepEqual(profile.wallet,{T=13,R=10,V=8,B=16})
  expect.equal(Domain.cardCount(profile),3)
  expect.falsy(Domain.settleTrip(profile,trip,true))
  expect.equal(profile.wallet.B,16)
 end)

 -- Automatic rescue preserves materials but pays no manual return bonus.
 t.test("settles Q015 automatically",function()
  local profile=Domain.newProfile()
  local ok,result=Domain.settleTrip(profile,{id="studio-q015",count=8,rewards={T=13,R=10,V=8},cardIds={"P01"}},false)
  expect.truthy(ok);expect.equal(result.buttons,12)
  expect.deepEqual(profile.wallet,{T=13,R=10,V=8,B=12})
  expect.equal(Domain.cardCount(profile),1)
 end)

 -- A postcard with no packages earns the documented four-button safe return.
 t.test("settles Q016 postcard-only return",function()
  local profile=Domain.newProfile()
  local ok,result=Domain.settleTrip(profile,{id="studio-q016-card",count=0,rewards={T=0,R=0,V=0},cardIds={"P01"}},true)
  expect.truthy(ok);expect.equal(result.buttons,4);expect.equal(profile.wallet.B,4)
 end)

 -- A truly empty trip must not mint buttons.
 t.test("settles Q016 empty return for zero buttons",function()
  local profile=Domain.newProfile()
  local ok,result=Domain.settleTrip(profile,{id="studio-q016-empty",count=0,rewards={T=0,R=0,V=0},cardIds={}},true)
  expect.truthy(ok);expect.equal(result.buttons,0);expect.equal(profile.wallet.B,0)
 end)

 -- The second floor is locked until the account has collected two cards.
 t.test("requires two postals before the second floor upgrade",function()
  local profile=Domain.newProfile()
  profile.wallet={T=8,R=6,V=3,B=0};expect.truthy(Domain.upgrade(profile))
  profile.wallet={T=22,R=14,V=8,B=0}
  local can,reason=Domain.canUpgrade(profile);expect.falsy(can);expect.equal(reason,"NEED_CARDS")
  profile.story.cardBits=3
  can=Domain.canUpgrade(profile);expect.truthy(can)
 end)

 -- Placement accepts an owned plan inside the home and rejects outside coordinates.
 t.test("checks furniture ownership and footprint",function()
  local profile=Domain.newProfile()
  expect.truthy(Domain.canPlace(profile,"F01",1,0,0))
  local ok,reason=Domain.canPlace(profile,"F01",1,11,0)
  expect.falsy(ok);expect.equal(reason,"OUTSIDE_FOOTPRINT")
  ok,reason=Domain.canPlace(profile,"F07",1,0,0)
  expect.falsy(ok);expect.equal(reason,"NO_PLAN")
 end)

 -- Invalid reward values are rejected before any wallet changes.
 t.test("rejects negative rewards without changing wallet",function()
  local profile=Domain.newProfile()
  local ok,reason=Domain.settleTrip(profile,{id="studio-invalid",count=1,rewards={T=-2,R=0,V=0}},false)
  expect.falsy(ok);expect.equal(reason,"INVALID_REWARD")
  expect.deepEqual(profile.wallet,{T=0,R=0,V=0,B=0})
 end)

 -- House names remain a closed, safe catalog.
 t.test("accepts only approved house names",function()
  expect.truthy(Domain.validateName("Brasa"))
  expect.truthy(Domain.validateName("Trébol"))
  expect.falsy(Domain.validateName("https://bad"))
 end)
end