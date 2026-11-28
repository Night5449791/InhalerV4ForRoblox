local Killaura
local Range
local Part
local Delay
local TeamCheck

local function closestTarget(root, range, teamCheck)
	local best, bestDistance
	local rootPosition = root.Position
	local isTarget = redwood.isTarget
	for _, plr in playersService:GetPlayers() do
		if plr ~= lplr and (not teamCheck or isTarget(plr)) then
			local character = plr.Character
			local other = character and character:FindFirstChild('HumanoidRootPart')
			if other then
				local distance = (other.Position - rootPosition).Magnitude
				if distance <= range and (not bestDistance or distance < bestDistance) then
					best, bestDistance = plr, distance
				end
			end
		end
	end

	return best
end

Killaura = vape.Categories.Blatant:CreateModule({
	Name = 'Killaura',
	Function = function(callback)
		if callback then
			local swingAt = 0

			repeat
				local tool = redwood.meleeTool()
				local character = lplr.Character
				local root = character and character:FindFirstChild('HumanoidRootPart')
				local now = os.clock()

				if tool and root and now >= swingAt then
					local target = closestTarget(root, Range.Value, TeamCheck.Enabled)
					if target then
						redwood.attack(target, Part.Value)
						swingAt = now + Delay.Value
					end
				end

				task.wait(0.05)
			until not Killaura.Enabled or vape.Loaded == nil
		end
	end,
	Tooltip = 'Hits everyone in range with your equipped melee weapon'
})
Range = Killaura:CreateSlider({
	Name = 'Range',
	Min = 1,
	Max = 30,
	Default = 10,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end,
	Tooltip = 'Keep it close to the weapon range, the server still validates the distance'
})
Part = Killaura:CreateDropdown({
	Name = 'Part',
	List = {'Head', 'RootPart'}
})
Delay = Killaura:CreateSlider({
	Name = 'Attack delay',
	Min = 0.1,
	Max = 2,
	Decimal = 10,
	Default = 0.2,
	Suffix = function(val)
		return 's'
	end
})
TeamCheck = Killaura:CreateToggle({
	Name = 'Team check',
	Default = true,
	Tooltip = 'Skips teammates and friends'
})
