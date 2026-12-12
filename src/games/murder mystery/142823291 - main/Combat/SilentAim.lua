local SilentAim
local Target
local Mode
local IgnoredScripts
local Range
local HitChance
local HeadshotChance
local AutoFire
local CircleColor
local CircleTransparency
local CircleFilled
local CircleObject
local ProjectileRaycast = RaycastParams.new()
ProjectileRaycast.RespectCanCollide = true
local old
local rand = Random.new()

local function getMousePosition()
	if inputService.TouchEnabled then
		return gameCamera.ViewportSize / 2
	end

	return inputService:GetMouseLocation()
end

local function getTarget(origin, obj)
	if rand.NextNumber(rand, 0, 100) > (AutoFire.Enabled and 100 or HitChance.Value) then
		return
	end

	local targetPart = (rand.NextNumber(rand, 0, 100) < (AutoFire.Enabled and 100 or HeadshotChance.Value)) and 'Head' or 'RootPart'
	local entity = entitylib['Entity'..Mode.Value]({
		Range = Range.Value,
		Wallcheck = Target.Walls.Enabled and (obj or true) or nil,
		Part = targetPart,
		Origin = origin,
		Players = Target.Players.Enabled,
		NPCs = Target.NPCs.Enabled
	})

	if entity then
		targetinfo.Targets[entity] = os.clock() + 1
	end

	return entity, entity and entity[targetPart], origin
end

local function Hook(...)
	if debug.info(4, 's'):find('Gun') then
		local origin = nil
		if entitylib.isAlive then
			local attachment = entitylib.character.RootPart:FindFirstChild('GunRaycastAttachment')
			origin = attachment and attachment.WorldCFrame.Position or nil
		end

		local entity, targetPart = getTarget(origin)
		if entity and origin then
			ProjectileRaycast.CollisionGroup = targetPart.CollisionGroup
			ProjectileRaycast.FilterDescendantsInstances = {entity.Character, gameCamera}
			local oldray = ...
			local newray = Ray.new(oldray.Origin, CFrame.lookAt(oldray.Origin, targetPart.Position + targetPart.Velocity * 0.1).LookVector * oldray.Direction.Magnitude)

			debug.setstack(2, 2, newray)
			return old(newray)
		end
	end

	return old(...)
end

SilentAim = vape.Categories.Combat:CreateModule({
	Name = 'SilentAim',
	Function = function(callback)
		if CircleObject then
			CircleObject.Visible = callback and Mode.Value == 'Mouse'
		end

		if callback then
			old = hookfunction(debug.getupvalue(mm.WeaponService.GetMouseTargetCFrame, 2), function(...)
				return Hook(...)
			end)
		else
			if old then
				restorefunction(debug.getupvalue(mm.WeaponService.GetMouseTargetCFrame, 2))
				old = nil
			end
		end

		repeat
			if CircleObject then
				CircleObject.Position = getMousePosition()
			end

			if AutoFire.Enabled then
				local origin = nil
				if entitylib.isAlive then
					local attachment = entitylib.character.RootPart:FindFirstChild('GunRaycastAttachment')
					origin = attachment and attachment.WorldCFrame.Position or nil
				end

				local entity = entitylib['Entity'..Mode.Value]({
					Range = Range.Value,
					Wallcheck = Target.Walls.Enabled or nil,
					Part = 'Head',
					Origin = origin,
					Players = Target.Players.Enabled,
					NPCs = Target.NPCs.Enabled
				})

				if entity then
					local tool = getTool()
					if tool and tool.Name == 'Gun' then
						tool:Activate()
						task.wait(0.03)
					end
				end
			end

			task.wait()
		until not SilentAim.Enabled
	end,
	ExtraText = function()
		return 'MurderMystery'
	end,
	Tooltip = 'Silently adjusts your aim towards the enemy'
})
Target = SilentAim:CreateTargets({
	Players = true
})
Mode = SilentAim:CreateDropdown({
	Name = 'Mode',
	List = {'Mouse', 'Position'},
	Function = function(val)
		if CircleObject then
			CircleObject.Visible = SilentAim.Enabled and val == 'Mouse'
		end
	end,
	Tooltip = 'Mouse - Checks for entities near the mouses position\nPosition - Checks for entities near the local character'
})
Range = SilentAim:CreateSlider({
	Name = 'Range',
	Min = 1,
	Max = 1000,
	Default = 150,
	Function = function(val)
		if CircleObject then
			CircleObject.Radius = val
		end
	end,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end
})
HitChance = SilentAim:CreateSlider({
	Name = 'Hit Chance',
	Min = 0,
	Max = 100,
	Default = 100,
	Suffix = '%'
})
HeadshotChance = SilentAim:CreateSlider({
	Name = 'Headshot Chance',
	Min = 0,
	Max = 100,
	Default = 65,
	Suffix = '%'
})
AutoFire = SilentAim:CreateToggle({
	Name = 'AutoFire'
})
SilentAim:CreateToggle({
	Name = 'Range Circle',
	Function = function(callback)
		if callback then
			CircleObject = Drawing.new('Circle')
			CircleObject.Filled = CircleFilled.Enabled
			CircleObject.Color = Color3.fromHSV(CircleColor.Hue, CircleColor.Sat, CircleColor.Value)
			CircleObject.Position = vape.gui.AbsoluteSize / 2
			CircleObject.Radius = Range.Value
			CircleObject.NumSides = 100
			CircleObject.Transparency = 1 - CircleTransparency.Value
			CircleObject.Visible = SilentAim.Enabled and Mode.Value == 'Mouse'
		else
			pcall(function()
				CircleObject.Visible = false
				CircleObject:Remove()
			end)
		end
		CircleColor.Object.Visible = callback
		CircleTransparency.Object.Visible = callback
		CircleFilled.Object.Visible = callback
	end
})
CircleColor = SilentAim:CreateColorSlider({
	Name = 'Circle Color',
	Function = function(hue, sat, val)
		if CircleObject then
			CircleObject.Color = Color3.fromHSV(hue, sat, val)
		end
	end,
	Darker = true,
	Visible = false
})
CircleTransparency = SilentAim:CreateSlider({
	Name = 'Transparency',
	Min = 0,
	Max = 1,
	Decimal = 10,
	Default = 0.5,
	Function = function(val)
		if CircleObject then
			CircleObject.Transparency = 1 - val
		end
	end,
	Darker = true,
	Visible = false
})
CircleFilled = SilentAim:CreateToggle({
	Name = 'Circle Filled',
	Function = function(callback)
		if CircleObject then
			CircleObject.Filled = callback
		end
	end,
	Darker = true,
	Visible = false
})