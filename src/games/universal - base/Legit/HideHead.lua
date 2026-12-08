local HideHead

HideHead = vape.Legit:CreateModule({
	Name = 'HideHead',
	Function = function(callback)
		if not callback then return end
		local animationId = 'rbxassetid://68339848'
		local animation, track, diedConn

		local function stopAll(character)
			local humanoid = character and character:FindFirstChildOfClass('Humanoid')
			if not humanoid then
				return
			end

			pcall(function()
				for _, playing in ipairs(humanoid:GetPlayingAnimationTracks()) do
					local anim = playing.Animation
					if anim and anim.AnimationId == animationId then
						playing:Stop(0)
						playing:Destroy()
					end
				end
			end)
		end

		local function stop()
			stopAll(lplr.Character)

			if diedConn then
				pcall(function()
					diedConn:Disconnect()
				end)
				diedConn = nil
			end

			if track then
				pcall(function()
					track:Stop(0.1)
					track:Destroy()
				end)
				track = nil
			end

			if animation then
				pcall(function()
					animation:Destroy()
				end)
				animation = nil
			end
		end

		local function play(character)
			if not HideHead.Enabled then
				return
			end

			character = character or lplr.Character
			local humanoid = character and (character:FindFirstChildOfClass('Humanoid') or character:WaitForChild('Humanoid', 5))
			if not humanoid or not HideHead.Enabled or humanoid.RigType ~= Enum.HumanoidRigType.R6 then
				return
			end

			stop()
			stopAll(character)

			animation = Instance.new('Animation')
			animation.AnimationId = animationId
			local suc, newTrack = pcall(function()
				return humanoid:LoadAnimation(animation)
			end)
			if not suc or not newTrack then
				stop()
				return
			end

			track = newTrack
			track.Priority = Enum.AnimationPriority.Action
			track:Play(0.1, 1, 1)
			track:AdjustSpeed(0)
			track:AdjustWeight(1)

			diedConn = humanoid.Died:Connect(function()
				stop()
			end)
		end

		HideHead:Clean(function()
			stop()
		end)
		HideHead:Clean(lplr.CharacterAdded:Connect(function(character)
			task.wait(0.35)
			play(character)
		end))
		play(lplr.Character)
	end,
	Tooltip = 'Hides your head with a frozen R6 animation'
})
