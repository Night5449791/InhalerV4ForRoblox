local AutoSpawn

local function click(button)
	if typeof(fireSignal) == 'function' then
		fireSignal(button.MouseButton1Click)
		return
	end

	for _, v in getconnections(button.MouseButton1Click) do
		pcall(v.Function)
	end
end

local function getSpawnParts()
	local playerGui = lplr.PlayerGui
	local button = playerGui:FindFirstChild('SpawnButton', true)
	if not button then return end

	local map = playerGui:FindFirstChild('MapFrame', true)
	local team = lplr.Team
	local teamButton = map and team and map:FindFirstChild(team.Name, true)
	return button, teamButton
end

AutoSpawn = vape.Categories.Utility:CreateModule({
	Name = 'AutoSpawn',
	Function = function(callback)
		if callback then
			if not trench.CanSpawn then return end

			if typeof(fireSignal) ~= 'function' and typeof(getconnections) ~= 'function' then
				vape:CreateNotification('Trench War', 'AutoSpawn needs the executor to support firesignal', 10, 'alert')
				return
			end

			local armed = true
			local wasCanSpawn = trench.CanSpawn.Value
			local characterConnection
			local humanoidConnection

			local function watchCharacter()
				if humanoidConnection then
					humanoidConnection:Disconnect()
					humanoidConnection = nil
				end

				local character = lplr.Character
				local humanoid = character and character:FindFirstChildOfClass('Humanoid')
				if humanoid then
					humanoidConnection = humanoid.Died:Connect(function()
						armed = true
					end)
				end
			end

			characterConnection = lplr.CharacterAdded:Connect(watchCharacter)
			watchCharacter()

			repeat
				if trench.CanSpawn.Value ~= wasCanSpawn then
					wasCanSpawn = trench.CanSpawn.Value
					if wasCanSpawn then
						armed = true
					end
				end

				if armed and trench.CanSpawn.Value then
					local button, teamButton = getSpawnParts()
					if button and button.Visible then
						armed = false
						click(button)
						task.wait(0.25)

						if teamButton then
							click(teamButton)
						end
					end
				end

				task.wait(0.5)
			until not AutoSpawn.Enabled or vape.Loaded == nil

			if characterConnection then
				characterConnection:Disconnect()
			end
			if humanoidConnection then
				humanoidConnection:Disconnect()
			end
		end
	end,
	Tooltip = 'Picks your team spawn on the deployment map after each death and at the start of a round'
})
