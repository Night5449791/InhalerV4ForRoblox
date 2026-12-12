local run = function(func)
	func()
end
local cloneref = cloneref or function(obj)
	return obj
end

local playersService = cloneref(game:GetService('Players'))

local lplr = playersService.LocalPlayer
local vape = shared.vape
local entitylib = vape.Libraries.entity
local targetinfo = vape.Libraries.targetinfo
local trench = {}
local fireSignal = (getgenv and getgenv().firesignal) or _G.firesignal

run(function()
	trench.CanSpawn = workspace:WaitForChild('CanSpawn', 30)
end)

vape.Libraries.trench = trench
vape:Clean(function()
	vape.Libraries.trench = nil
end)

for _, v in {'AutoClicker', 'TriggerBot', 'VehicleFly'} do
	vape:Remove(v)
end
