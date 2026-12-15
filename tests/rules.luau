-- Ejecutar con luau tests/rules.luau o con el adaptador de Lua para el dominio puro.
local Rules = require("../src/server/Rules")
local Guard = require("../src/server/Guard")
local n = 0
local function expect(test)
	n = n + 1
	assert(test, "Aserción " .. n)
end

for _, mode in ipairs({ "islas", "equipo" }) do
	local s = Rules.new(mode, 0)
	local other = Rules.new(mode, 0)
	expect(Rules.remaining(s, 0) == "1 2 3 4 5 6")
	for _, bad in ipairs({ "3", false, {}, -2, 0, 2.5, 7, math.huge, 0 / 0 }) do
		expect(not Rules.activate(s, bad))
	end
	for i = 6, 1, -1 do
		expect(Rules.activate(s, i))
		expect(not Rules.activate(s, i))
		expect(s.count == 7 - i and other.count == 0)
	end
	expect(Rules.remaining(s, 0) == "")
end
for mode, path in pairs({
	circuito = { 1, 2, 3, 4, 5, 6 },
	reparto = { 1, 4, 2, 5, 3, 6 },
	taller = { 1, 2, 6, 3, 4, 6, 2, 5, 6 },
}) do
	local s = Rules.new(mode, 0)
	expect(s.goal == #path)
	for i, station in ipairs(path) do
		expect(Rules.target(s, 0) == station)
		expect(not Rules.activate(s, station % 6 + 1))
		expect(Rules.activate(s, station))
		expect(s.count == i)
	end
	expect(not Rules.activate(s, 1))
	expect(Rules.target(s, 0) == 0)
end
local s = Rules.new("refugio", 1)
expect(not Rules.activate(s, 1))
expect(Rules.target(s, 0) ~= Rules.target(s, 1))
Rules.pulse(s, true)
Rules.pulse(s, false)
expect(s.count == 0)
for _ = 1, 4 do
	Rules.pulse(s, true)
end
expect(s.count == 3)
Rules.pulse(s, false)
expect(s.count == 3 and Rules.target(s, 6) == 0)
local profile = { lastWin = 0, wins = 0 }
expect(Guard.award(profile, 1))
expect(not Guard.award(profile, 1))
expect(Guard.award(profile, 3))
expect(not Guard.award(profile, 2))
expect(profile.wins == 2)
expect(Guard.allowed(1, 2, 0.75, 10))
expect(not Guard.allowed(1, 2, 0.76, 10))
expect(not Guard.allowed(2, 2, 0, 1))
expect(not Guard.allowed(1, 2, 0, 11))
expect(not Guard.allowed(1, 2, 0, 0 / 0))
local Ledger = require("../library/modules/Ledger")
local Bucket = require("../library/modules/Bucket")
local Flow = require("../library/modules/Flow")
local Scope = require("../library/modules/Scope")
local initial = Ledger.new()
local inventory = Ledger.exchange(initial, "start", {}, { leaf = 3 })
expect(initial.items.leaf == nil and inventory.items.leaf == 3)
local after, status = Ledger.exchange(inventory, "one", { leaf = 3 }, { tree = 1 })
expect(status == "applied" and after.items.leaf == 0 and after.items.tree == 1)
expect(Ledger.exchange(after, "one", {}, { tree = 100 }) == after)
expect(Ledger.exchange(after, "two", { leaf = 1 }, { tree = 1 }) == after)
for _, invalid in ipairs({ -1, 1.1, 0 / 0, math.huge, "3", false, 1000000001 }) do
	expect(Ledger.exchange(inventory, "bad", { leaf = 1 }, { fruit = invalid }) == inventory)
end
expect(inventory.items.leaf == 3)
local bucket = Bucket.new(2, 1, 10)
expect(Bucket.take(bucket, 10) and Bucket.take(bucket, 10))
expect(not Bucket.take(bucket, 9) and not Bucket.take(bucket, 10.5))
expect(Bucket.take(bucket, 11) and not Bucket.take(bucket, math.huge))
local graph = { start = { play = true }, play = { finish = true } }
local first = Flow.new("start", 100, 5)
expect(Flow.remaining(first, 102) == 3 and Flow.remaining(first, 110) == 0)
expect(Flow.change(first, 1, graph, "finish", 101, 5) == first)
local second = Flow.change(first, 1, graph, "play", 105, 5)
expect(second.name == "play" and second.revision == 2)
expect(Flow.change(second, 1, graph, "finish", 110, 10) == second)
local scope = Scope.new()
local sequence = {}
scope:add(function()
	table.insert(sequence, "a")
end)
scope:add(function()
	error("expected")
end)
scope:add(function()
	table.insert(sequence, "b")
end)
expect(#scope:close() == 1)
expect(table.concat(sequence) == "ba" and #scope:close() == 0)
scope:add(function()
	table.insert(sequence, "c")
end)
expect(table.concat(sequence) == "bac")
print("OK · " .. n .. " comprobaciones del dominio")
