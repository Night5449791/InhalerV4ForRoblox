local Killaura
local Targets
local Range
local Delay

local fireTouch = typeof(firetouchinterest) == 'function' and firetouchinterest or nil

local function swingAt(entity)
	if not fireTouch or not entitylib.isAlive or not entity or not entity.RootPart then return end
	if (entity.RootPart.Position - entitylib.character.RootPart.Position).Magnitude > 7 then return end

	local character = entitylib.character.Character
	local tool = character and character:FindFirstChildOfClass('Tool')
	local handle = tool and tool:FindFirstChild('Handle')
	if not handle then return end

	pcall(function()
		tool:Activate()
	end)

	pcall(fireTouch, handle, entity.RootPart, 0)
	task.wait(0.01)
	pcall(fireTouch, handle, entity.RootPart, 1)
end

Killaura = vape.Categories.Blatant:CreateModule({
	Name = 'Killaura',
	Function = function(callback)
		if callback then
			repeat
				local target = entitylib.EntityPosition({
					Range = Range.Value,
					Part = 'RootPart',
					Players = Targets.Players.Enabled,
					NPCs = Targets.NPCs.Enabled,
					Wallcheck = Targets.Walls.Enabled and true or nil
				})
				swingAt(target)
				task.wait(Delay.Value)
			until not Killaura.Enabled
		end
	end,
	Tooltip = 'Uses normal sword activation. The game checks handle size, transparency and swing timing, so no reach edits are applied'
})
Targets = Killaura:CreateTargets({
	Players = true
})
Range = Killaura:CreateSlider({
	Name = 'Range',
	Min = 1,
	Max = 10,
	Default = 6,
	Suffix = 'studs'
})
Delay = Killaura:CreateSlider({
	Name = 'Swing Delay',
	Min = 0.3,
	Max = 1,
	Decimal = 10,
	Default = 0.35,
	Suffix = 'seconds'
})
