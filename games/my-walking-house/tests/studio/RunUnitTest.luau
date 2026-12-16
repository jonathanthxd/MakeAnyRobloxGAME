-- RunUnitTest: discovers and runs case modules under ServerStorage.UnitTest.Cases.
-- Usage: require(ServerStorage.UnitTest.RunUnitTest)(filter, timeout)
local ServerStorage=game:GetService("ServerStorage")
local expect={}
local function fmt(v) return type(v)=="string" and string.format("%q",v) or tostring(v) end
function expect.equal(actual,expected) if actual~=expected then error("expected "..fmt(expected)..", got "..fmt(actual),2) end end
function expect.truthy(value) if not value then error("expected truthy, got "..fmt(value),2) end end
function expect.falsy(value) if value then error("expected falsy, got "..fmt(value),2) end end
function expect.near(actual,expected,tolerance)
 tolerance=tolerance or 1e-6
 if type(actual)~="number" or math.abs(actual-expected)>tolerance then error("numbers differ beyond tolerance",2) end
end
function expect.throws(fn) local ok,err=pcall(fn); if ok then error("expected the function to throw",2) end; return err end
function expect.deepEqual(actual,expected)
 local function equal(a,b)
  if a==b then return true end
  if type(a)~="table" or type(b)~="table" then return false end
  for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
  for k in pairs(b) do if a[k]==nil then return false end end
  return true
 end
 if not equal(actual,expected) then error("tables differ",2) end
end
local function runOne(fn,timeout)
 local done,ok,err=false,false,nil
 local start=os.clock()
 task.spawn(function() ok,err=pcall(fn); done=true end)
 local waited=0
 while not done and waited<timeout do waited+=task.wait() end
 local elapsed=waited>0 and waited or os.clock()-start
 if not done then return "timeout",elapsed,"exceeded "..timeout.."s" end
 if ok then return "pass",elapsed,nil end
 return "fail",elapsed,tostring(err)
end
return function(filter,timeout)
 timeout=timeout or 5
 local totals={run=0,passed=0,failed=0}
 local cases=ServerStorage.UnitTest.Cases
 for _,module in ipairs(cases:GetDescendants()) do
  if module:IsA("ModuleScript") and (filter==nil or string.find(module.Name,filter,1,true)) then
   local okRequire,caseFn=pcall(require,module)
   if not okRequire or type(caseFn)~="function" then
    totals.run+=1;totals.failed+=1
    warn("[FAIL] "..module.Name.." | case module must return a function: "..tostring(caseFn))
   else
    local t={expect=expect}
    function t.test(name,fn)
     totals.run+=1
     local status,elapsed,message=runOne(fn,timeout)
     if status=="pass" then
      totals.passed+=1;print(string.format("[PASS] %s > %s (%.3fs)",module.Name,name,elapsed))
     else
      totals.failed+=1;warn(string.format("[%s] %s > %s (%.3fs) | %s",string.upper(status),module.Name,name,elapsed,message))
     end
    end
    local okRun,err=pcall(caseFn,t)
    if not okRun then totals.run+=1;totals.failed+=1;warn("[FAIL] "..module.Name.." | "..tostring(err)) end
   end
  end
 end
 print(string.format("[SUMMARY] %d run, %d passed, %d failed",totals.run,totals.passed,totals.failed))
 return totals
end