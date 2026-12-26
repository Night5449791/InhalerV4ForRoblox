local Velocity
local Chance
local Targeting
local rand, old = Random.new()

local function velocityFunction(...)
	if rand:NextNumber(0, 100) > Chance.Value then return old(...) end

	local args = table.pack(...)
	local check = (not Targeting.Enabled) or entitylib.EntityPosition({
		Range = 50,
		Part = 'RootPart',
		Players = true
	})

	if check then
		return
	end

	return old(unpack(args, 1, args.n))
end

Velocity = vape.Categories.Combat:CreateModule({
	Name = 'Velocity',
	Function = function(callback)
		if callback then
			old = hookfunction(debug.getupvalue(sg.Feedback.hurt, 7), function(...)
				return velocityFunction(...)
			end)
		else
			if old then
				restorefunction(debug.getupvalue(sg.Feedback.hurt, 7))
				old = nil
			end
		end
	end,
	Tooltip = 'Reduces knockback taken'
})
Horizontal = Velocity:CreateSlider({
	Name = 'Horizontal',
	Min = 0,
	Max = 100,
	Default = 0,
	Suffix = '%'
})
Vertical = Velocity:CreateSlider({
	Name = 'Vertical',
	Min = 0,
	Max = 100,
	Default = 0,
	Suffix = '%'
})
Chance = Velocity:CreateSlider({
	Name = 'Chance',
	Min = 0,
	Max = 100,
	Default = 100,
	Suffix = '%'
})
Targeting = Velocity:CreateToggle({Name = 'Only when targeting'})