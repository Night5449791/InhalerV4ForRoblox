local AutoBreakout
local Range

local function customAllPosition(entitysettings)
	local returned = {}
	if entitylib.isAlive then
		local localPosition, sortingTable = entitysettings.Origin or entitylib.character.HumanoidRootPart.Position, {}
		for _, entity in entitylib.List do
			if not entitysettings.Players and entity.Player then continue end
			if not entitysettings.NPCs and entity.NPC then continue end
			if not (entity.Player and entity.Player.Team ~= teams.Police) then continue end
			local mag = (entity[entitysettings.Part].Position - localPosition).Magnitude
			if mag > entitysettings.Range then continue end
			if not entity.Character:GetAttribute('HasHandcuffs') then continue end
			if entity.Health <= 0 then continue end

			table.insert(sortingTable, {
				Entity = entity,
				Magnitude = entity.Target and -1 or mag
			})
		end

		table.sort(sortingTable, entitysettings.Sort or function(a, b)
			return a.Magnitude < b.Magnitude
		end)

		for _, v in sortingTable do
			if entitysettings.Wallcheck then
				if entitylib.Wallcheck(localPosition, v.Entity[entitysettings.Part].Position, entitysettings.Wallbang, v.Entity[entitysettings.Part], v.Entity) then continue end
			end
			table.insert(returned, v.Entity)
			if #returned >= (entitysettings.Limit or math.huge) then break end
		end
		table.clear(sortingTable)
	end
	table.clear(entitysettings)
	return returned
end

AutoBreakout = vape.Categories.Blatant:CreateModule({
	Name = 'AutoBreakout',
	Function = function(callback)
		if callback then
			repeat
				local entities = {}
				if entitylib.isAlive and lplr.Team ~= teams.Police then
					local serverPos = entitylib.character.Humanoid:FindFirstChild('HumanoidUnloadServerPosition')

					entities = customAllPosition({
						Players = true,
						Part = 'RootPart',
						Range = Range.Value,
						Origin = serverPos and serverPos.Value or nil
					})

					for _, entity in entities do
						notif('AutoBreakout', 'Breakout '..entity.Player.Name, 5)
						jb:FireServer('Breakout', entity.Player.Name)
						break
					end
				end

				task.wait(#entities > 0 and 20 or 0.1)
			until not AutoBreakout.Enabled
		end
	end,
	Tooltip = 'Automatically breakout nearby arrested entities.'
})
Range = AutoBreakout:CreateSlider({
	Name = 'Range',
	Min = 1,
	Max = 16,
	Default = 16,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end
})