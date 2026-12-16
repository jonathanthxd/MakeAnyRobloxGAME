-- Run from a Studio test harness after mapping Domain to ReplicatedStorage.MWH.Domain.
return function(Domain)
	local profile=Domain.newProfile()
	assert(profile.house.level==0 and profile.wallet.T==0,"default profile")
	assert(Domain.phaseAt(0)=="DOCK","dock start")
	assert(Domain.phaseAt(12)=="EXPLORE","explore start")
	assert(Domain.phaseAt(132)=="RECALL","recall start")
	assert(Domain.phaseAt(162)=="SEAL","seal start")
	assert(Domain.phaseAt(170)=="WALK","walk start")
	assert(Domain.phaseAt(240)=="DOCK","cycle rollover")
	profile.wallet.T=8; profile.wallet.R=6; profile.wallet.V=3
	local ok=Domain.upgrade(profile)
	assert(ok and profile.house.level==1,"L0 to L1")
	assert(profile.wallet.T==0 and profile.wallet.R==0 and profile.wallet.V==0,"upgrade costs")
	local trip={id="trip-test-1",count=1,rewards={T=3,R=2,V=1},cardIds={"P01","P02"}}
	assert(Domain.settleTrip(profile,trip,true),"trip settles")
	assert(not Domain.settleTrip(profile,trip,true),"trip is idempotent")
	assert(profile.wallet.B==5,"route count and manual return bonus")
	local six=Domain.newProfile()
	local sixTrip={id="trip-six",count=6,rewards={T=10,R=7,V=4},cardIds={"P01"}}
	assert(Domain.settleTrip(six,sixTrip,true) and six.wallet.B==14,"six-node manual reward")
	local eight=Domain.newProfile()
	local eightTrip={id="trip-eight",count=8,rewards={T=13,R=10,V=8},cardIds={"P01","P02","P03"}}
	assert(Domain.settleTrip(eight,eightTrip,true) and eight.wallet.B==16,"eight-node manual reward")
	local rescue=Domain.newProfile()
	local rescueTrip={id="trip-rescue",count=8,rewards={T=13,R=10,V=8},cardIds={"P01"}}
	assert(Domain.settleTrip(rescue,rescueTrip,false) and rescue.wallet.B==12,"automatic rescue reward")
	assert(Domain.cardCount(profile)==2 and Domain.hasPlan(profile,"F43"),"cards and plans grant")
	local enough=Domain.canPlace(profile,"F01",1,0,0)
	assert(enough,"owned item in bounds")
	assert(Domain.validateName("Brasa") and not Domain.validateName("https://bad"),"closed names")
	local invalid={id="bad",rewards={T=-2,R=0,V=0},buttons=0}
	assert(not Domain.settleTrip(profile,invalid,false),"reject negative reward")
	return true
end
