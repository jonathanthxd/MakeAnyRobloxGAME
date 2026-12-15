"""Pruebas de integración en una API mínima de memoria. No inician Roblox Studio."""
from pathlib import Path
import sys

from lua54 import run, ROOT

sys.path.insert(0, str(ROOT))
from tools import game

model = r"""
local events = {}
local function signal()
    local obj={}
    function obj:Connect(fn) self.callback=fn end
    function obj:Fire(...) self.callback(...) end
    return obj
end
local mt={}
local function vec(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)
end
function mt.__add(a,b) return vec(a.X+b.X, a.Y+b.Y, a.Z+b.Z) end
function mt.__sub(a,b) return vec(a.X-b.X, a.Y-b.Y, a.Z-b.Z) end
function mt.__mul(a,b) return vec(a.X*b, a.Y*b, a.Z*b) end
local fm={}
local function frame(x,y,z)
    return setmetatable({pos=type(x)=='table' and x or vec(x or 0,y or 0,z or 0)},fm)
end
function fm.__mul(a,b) return frame(a.pos+b.pos) end
local Vector3={new=vec,zero=vec(0,0,0)}
local CFrame={new=frame,lookAt=frame,Angles=function() return frame() end}
local Dim={new=function(...) return {...} end,fromScale=frame,fromOffset=frame}
local UDim,UDim2,Vector2=Dim,Dim,Dim
local Color3={fromRGB=vec}
local Enum=setmetatable({},{__index=function() return {} end})
math.clamp=function(n,a,b) return math.min(b,math.max(n,a)) end
local objects={}
local Instance={}
function Instance.new(kind)
    local o={ClassName=kind,Name=kind,Triggered=signal(),attrib={}}
    function o:IsA(k) return self.ClassName==k or (self.ClassName=='Part' and k=='BasePart') end
    function o:Destroy() self.Parent=nil end
    function o:FindFirstChild(n)
        for _,x in ipairs(objects) do if rawget(x,'Parent')==self and x.Name==n then return x end end
    end
    function o:FindFirstChildOfClass(n)
        for _,x in ipairs(objects) do if rawget(x,'Parent')==self and x.ClassName==n then return x end end
    end
    function o:SetAttribute(k,v) self.attrib[k]=v end
    function o:GetAttribute(k) return self.attrib[k] end
    o.WaitForChild=o.FindFirstChild
    function o:PivotTo(cf) self:FindFirstChild('HumanoidRootPart').Position=cf.pos end
    setmetatable(o,{__index=function(t,k)
        if k=='Position' and rawget(t,'CFrame') then return t.CFrame.pos end
        if k=='CFrame' and rawget(t,'Position') then return frame(t.Position) end
        if k=='Parent' then return nil end
        return t:FindFirstChild(k)
    end})
    table.insert(objects,o)
    return o
end
local workspace=Instance.new('Workspace')
local clock=0
function workspace:GetServerTimeNow() return clock end
local Players=Instance.new("Players")
Players.PlayerAdded=signal()
Players.PlayerRemoving=signal()
local people={}
function Players:GetPlayers() return people end
local function player()
    local p=Instance.new("Player")
    p.Parent=Players
    p.Character=Instance.new("Model")
    local r=Instance.new("Part")
    r.Name='HumanoidRootPart'
    r.Parent=p.Character
    r.Position=vec(0,0,0)
    local human=Instance.new("Humanoid")
    human.Health=100
    human.Parent=p.Character
    local gui=Instance.new("PlayerGui")
    gui.Parent=p
    table.insert(people,p)
    return p
end
local a,b=player(),player()
Players.LocalPlayer=a
local starter=Instance.new('StarterPlayer')
local scripts=Instance.new('StarterPlayerScripts')
scripts.Parent=starter
local services={Players=Players,ServerScriptService=Instance.new('ServerScriptService'),
    ReplicatedStorage=Instance.new('ReplicatedStorage'),StarterPlayer=starter,
    RunService={IsStudio=function() return true end,IsRunning=function() return false end}}
local game={PlaceId=0,GetService=function(_,n) return services[n] end}
"""
parts = game.sources(ROOT)
installer = game.installer(parts, "mock")
run(model + 'local function install()\n' + installer + """
end
local data=install()
assert(data.scripts==6 and #data.folders==3)
local server=services.ServerScriptService.TFLServer
assert(server.Main.Source:find("Players"))
assert(not pcall(install))
assert(services.ServerScriptService.TFLServer==server)
assert(scripts.TFLClient.Hud.ClassName=="LocalScript")
assert(services.ReplicatedStorage.TFLShared.Config.ClassName=="ModuleScript")
""")
for mode in game.MODES[1:]:
    program = model + "\nlocal mode='" + mode + "'\n"
    program += """
local modules={Config={Mode=mode,Revision='test',RoundSeconds=90,BreakSeconds=6,Title="TEST"}}
local script={Parent={Rules='Rules',Guard='Guard',Scene='Scene'}}
services.ReplicatedStorage.TFLShared={Config='Config'}
local function require(k) return assert(modules[k]) end
local task={}
"""
    for p, cls, source in parts:
        if p[-1] in ("Rules","Guard","Scene"):
            program += 'modules.' + p[-1] + '=(function()\n' + source + '\nend)()\n'
        if p[-1] in ("Main", "Hud"):
            program += 'local function ' + p[-1] + '()\n' + source + '\nend\n'
    program += r"""
local function tick() clock=clock+0.5 end
local function visit(n,p)
    local place=workspace.TFLGarden['Station'..n]
    p.Character.HumanoidRootPart.Position=place.Position
    tick()
    if place.Interact then place.Interact.Triggered:Fire(p) end
end
local thread=coroutine.create(Main)
task.wait=coroutine.yield
local function resume(t)
    local ok,err=coroutine.resume(t)
    if not ok then error(err) end
end
resume(thread)
local hud=coroutine.create(Hud)
resume(hud)
assert(a.PlayerGui.TFLGardenHUD.Round.Title.Text=='TEST')
assert(a.attrib.TFLPhase=='active' and a.attrib.TFLScore==0)
if mode~='refugio' then
    workspace.TFLGarden.Station1.Interact.Triggered:Fire(a)
    assert(a.attrib.TFLScore==0,'remote distance')
    local paths={reparto={1,4,2,5,3,6},taller={1,2,6,3,4,6,2,5,6}}
    for i,n in ipairs(paths[mode] or {1,2,3,4,5,6}) do
        visit(n,mode=='equipo' and i%2==0 and b or a)
        assert(a.attrib.TFLScore==i,'missed station '..n)
    end
else
    for j=1,3 do
        visit(tonumber(a.attrib.TFLNext),a)
        clock=a.attrib.TFLPulse
        resume(thread)
        assert(a.attrib.TFLScore==j)
    end
end
assert(a.attrib.TFLWins==1 and b.attrib.TFLWins==(mode=='equipo' and 1 or 0))
resume(hud)
assert(a.PlayerGui.TFLGardenHUD.Round.Goal.Text:find('cumplido'))
clock=91
resume(thread)
assert(a.attrib.TFLPhase=='results')
clock=98
resume(thread)
assert(a.attrib.TFLPhase=='active' and a.attrib.TFLScore==0 and a.attrib.TFLWins==1)
Players.PlayerRemoving:Fire(b)
Players.PlayerRemoving:Fire(a)
resume(thread)
local c=player()
Players.PlayerAdded:Fire(c)
resume(thread)
assert(c.attrib.TFLWins==0 and c.attrib.TFLPhase=='active')
"""
    run(program)
print("OK · Instalador, colisiones y 6 recorridos con HUD y dos jugadores simulados")
