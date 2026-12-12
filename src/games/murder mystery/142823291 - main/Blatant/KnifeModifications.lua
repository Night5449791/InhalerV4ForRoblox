local KnifeModifications
local ThrowPercent
local AlwaysActive
local Haste
local connections = {}
local thread
local old, oldval

local function RemoveKnife()
	if thread then
		task.cancel(thread)
		thread = nil
	end

	if old then
		debug.setupvalue(old, 11, oldval)
		old = nil
	end

	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
end

local function ApplyKnife(tool)
	if tool and tool:FindFirstChild('KnifeServer') then
		if thread then
			task.cancel(thread)
		end

		thread = task.spawn(function()
			if not tool:GetAttribute('EquippedPerk') then
				while not tool:GetAttribute('EquippedPerk') do
					task.wait()
				end

				task.wait()
			end

			for _, connection in getconnections(lplr.PlayerGui.InputContext.GameplayContext.Throw.Pressed) do
				if connection.Function and debug.info(connection.Function, 's'):find('KnifeClient') then
					old = debug.getupvalue(connection.Function, 1)
					oldval = debug.getupvalue(old, 11)
					debug.setupvalue(old, 11, oldval * (ThrowPercent.Value / 100))
					break
				end
			end

			if AlwaysActive.Enabled then
				table.insert(connections, tool.Handle.Touched:Connect(function(part)
					if playersService:GetPlayerFromCharacter(part.Parent) then
						tool.Events.HandleTouched:FireServer(part)
					end
				end))
			end

			if Haste.Enabled and entitylib.isAlive then
				task.defer(function()
					entitylib.character.Humanoid.WalkSpeed = 18
				end)
			end

			table.insert(connections, tool.AncestryChanged:Connect(function(_, parent)
				if parent ~= lplr.Character then
					RemoveKnife()
				end
			end))

			thread = nil
		end)
	end
end

local function LocalAdded(entity)
	KnifeModifications:Clean(entity.Character.ChildAdded:Connect(ApplyKnife))
	task.spawn(ApplyKnife, entity.Character:FindFirstChildWhichIsA('Tool'))
end

KnifeModifications = vape.Categories.Blatant:CreateModule({
	Name = 'KnifeModifications',
	Function = function(callback)
		if callback then
			KnifeModifications:Clean(entitylib.Events.LocalAdded:Connect(LocalAdded))
			if entitylib.isAlive then
				task.spawn(LocalAdded, entitylib.character)
			end
		else
			RemoveKnife()
		end
	end,
	Tooltip = 'Apply various modifications to the knife.'
})
ThrowPercent = KnifeModifications:CreateSlider({
	Name = 'Throw multiplier',
	Min = 0,
	Max = 100,
	Function = function(val)
		if old then
			debug.setupvalue(old, 11, oldval * (ThrowPercent.Value / 100))
		end
	end,
	Default = 50,
	Suffix = '%',
	Tooltip = 'Multiplier for changing the throw windup rate.'
})
AlwaysActive = KnifeModifications:CreateToggle({
	Name = 'Always active',
	Function = function()
		if KnifeModifications.Enabled then
			RemoveKnife()
			ApplyKnife(entitylib.isAlive and entitylib.character.Character:FindFirstChildWhichIsA('Tool') or nil)
		end
	end,
	Tooltip = 'Keep knife hit detection enabled at all times.'
})
Haste = KnifeModifications:CreateToggle({
	Name = 'Haste',
	Function = function()
		if KnifeModifications.Enabled then
			RemoveKnife()
			ApplyKnife(entitylib.isAlive and entitylib.character.Character:FindFirstChildWhichIsA('Tool') or nil)
		end
	end,
	Tooltip = 'Apply the 2+ haste speed bonus for equipping the knife.'
})