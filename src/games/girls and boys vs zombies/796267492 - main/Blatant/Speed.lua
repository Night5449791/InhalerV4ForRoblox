local Speed
local SpeedValue
local original

Speed = vape.Categories.Blatant:CreateModule({
	Name = 'Speed',
	Function = function(callback)
		if callback then
			if entitylib.isAlive then
				local humanoid = entitylib.character.Humanoid
				original = humanoid.WalkSpeed or 16
			else
				original = 16
			end

			Speed:Clean(runService.PreSimulation:Connect(function()
				if entitylib.isAlive then
					local current = entitylib.character.Humanoid
					local value = SpeedValue.Value
					if current.WalkSpeed ~= value then
						current.WalkSpeed = value
					end
				end
			end))
		elseif entitylib.isAlive then
			local humanoid = entitylib.character.Humanoid
			humanoid.WalkSpeed = original or 16
		end
	end,
	Tooltip = 'Sets your walk speed instead of moving the character.'
})
SpeedValue = Speed:CreateSlider({
	Name = 'Speed',
	Min = 17,
	Max = 100,
	Default = 30,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end,
	Tooltip = 'Above 95 the game reads your movement as a fall and reports it.'
})
