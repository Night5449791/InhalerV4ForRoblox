local Disabler
local Speed
local FlyDis
local state = false

local function AddGlider(glider)
	if not glider then return end

	for _, part in glider:QueryDescendants('BasePart') do
		part.Transparency = 1
	end

	for _, light in glider:QueryDescendants('PointLight') do
		light.Enabled = false
	end

	Disabler:Clean(glider.DescendantAdded:Connect(function(obj)
		if obj:IsA('BasePart') then
			obj.Transparency = 1
		elseif obj:IsA('PointLight') then
			obj.Enabled = false
		end
	end))
end

local function LocalAdded(char)
	Disabler:Clean(char.Character.ChildAdded:Connect(function(obj)
		if obj.Name == 'Glider' then
			AddGlider(obj)
		end
	end))

	Disabler:Clean(char.Humanoid.Animator.AnimationPlayed:Connect(function(track)
		if track.Animation.AnimationId == 'rbxassetid://1678614837' then
			track:Stop()
		end
	end))

	for _, track in char.Humanoid.Animator:GetPlayingAnimationTracks() do
		if track.Animation.AnimationId == 'rbxassetid://1678614837' then
			track:Stop()
		end
	end

	AddGlider(char.Character:FindFirstChild('Glider'))
end

Disabler = vape.Categories.Blatant:CreateModule({
	Name = 'Disabler',
	Function = function(callback)
		if callback then
			if Speed.Enabled then
				local disabled = false
				getInCallback = function()
					jb:FireServer('GliderStop')
				end

				Disabler:Clean(lplr:GetAttributeChangedSignal('DealershipGetawayCutscene'):Connect(function()
					disabled = lplr:GetAttribute('DealershipGetawayCutscene')
					if disabled then
						getInCallback()
					end
				end))

				Disabler:Clean(entitylib.Events.LocalAdded:Connect(LocalAdded))
				Disabler:Clean(task.spawn(function()
					repeat
						if entitylib.isAlive and not (entitylib.character.Sit or lplr.Character:FindFirstChild('Glider') or disabled) then
							jb:FireServer('Glider')
						end

						task.wait(0.1)
					until false
				end))

				if entitylib.isAlive then
					task.spawn(LocalAdded, entitylib.character)
				end
			end

			if FlyDis.Enabled then
				local cd = os.clock()
				local extraCd = os.clock()

				repeat
					if entitylib.isAlive then
						local newState = cd > os.clock() or vape.Modules.Fly.Enabled

						if not isnetworkowner(entitylib.character.RootPart) and extraCd < os.clock() then
							if newState then
								jb:FireServer('Heartbeat')
								jb:FireServer('StartRagdolling')
								extraCd = os.clock() + 0.1
							end
						end

						if state ~= newState then
							if newState then
								jb:FireServer('StartRagdolling')
								cd = os.clock() + 0.1
							else
								jb:FireServer('Heartbeat')
							end

							state = newState
						end
					end

					task.wait()
				until not (Disabler.Enabled and FlyDis.Enabled)
			end
		else
			if state then
				jb:FireServer('Heartbeat')
				state = false
			end

			if getInCallback then
				jb:FireServer('GliderStop')
				getInCallback = nil
			end
		end
	end,
	Tooltip = 'Uses certain methods to weaken anticheat checks.'
})
Speed = Disabler:CreateToggle({
	Name = 'Speed',
	Default = true,
	Function = function()
		if Disabler.Enabled then
			Disabler:Toggle()
			Disabler:Toggle()
		end
	end
})
FlyDis = Disabler:CreateToggle({
	Name = 'Fly',
	Default = true,
	Function = function()
		if Disabler.Enabled then
			Disabler:Toggle()
			Disabler:Toggle()
		end
	end
})