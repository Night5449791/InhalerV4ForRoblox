local Killaura
local Targets
local Range
local Delay
local MaxTargets

local fireTouch = typeof(firetouchinterest) == 'function' and firetouchinterest or nil

local function swingAt(entities)
	if not fireTouch or not entitylib.isAlive or #entities == 0 then return end

	local character = entitylib.character.Character
	local tool = character and character:FindFirstChildOfClass('Tool')
	local handle = tool and tool:FindFirstChild('Handle')
	if not handle then return end

	local roots = {}
	for _, entity in entities do
		local root = entity.RootPart
		if root then
			roots[#roots + 1] = root
		end
	end
	if #roots == 0 then return end

	pcall(tool.Activate, tool)
	for _, root in roots do
		pcall(fireTouch, handle, root, 0)
	end
	task.wait(0.01)
	for _, root in roots do
		pcall(fireTouch, handle, root, 1)
	end
end

Killaura = vape.Categories.Blatant:CreateModule({
	Name = 'Killaura',
	Function = function(callback)
		if callback then
			repeat
				local entities = entitylib.AllPosition({
					Range = math.min(Range.Value, 7),
					Part = 'RootPart',
					Players = Targets.Players.Enabled,
					NPCs = Targets.NPCs.Enabled,
					Wallcheck = Targets.Walls.Enabled and true or nil,
					Limit = MaxTargets.Value
				})
				swingAt(entities)
				task.wait(Delay.Value)
			until not Killaura.Enabled
		end
	end,
	Tooltip = 'Swings your equipped sword through nearby targets in one arc. The game checks handle size, transparency and swing timing, so no reach edits are applied'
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
MaxTargets = Killaura:CreateSlider({
	Name = 'Max Targets',
	Min = 1,
	Max = 8,
	Default = 3
})
Delay = Killaura:CreateSlider({
	Name = 'Swing Delay',
	Min = 0.3,
	Max = 1,
	Decimal = 10,
	Default = 0.35,
	Suffix = 'seconds'
})
