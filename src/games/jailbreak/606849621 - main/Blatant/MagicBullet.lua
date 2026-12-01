local MagicBullet

MagicBullet = vape.Categories.Blatant:CreateModule({
	Name = 'MagicBullet',
	Function = function(callback)
		if callback then
			local old, old2, did

			MagicBullet:Clean(runService.Heartbeat:Connect(function()
				task.defer(function()
					local equipped = jb.ItemSystemController:GetLocalEquipped()

					if equipped and equipped.IsShooting then
						local root = entitylib.character.RootPart
						local entity = entitylib.EntityMouse({
							Part = 'RootPart',
							Range = math.huge,
							Players = true
						})

						if entity and not ((root.Position - entity.RootPart.Position).Magnitude < equipped.Config.BulletSpeed and (not entitylib.Wallcheck(root.Position, entity.RootPart.Position, root.Position, entity.RootPart, entity))) then
							did = true
							old = root.CFrame
							root.CFrame = CFrame.new(entity.RootPart.Position + Vector3.new(0, entity.VehicleState and 3 or -1, 0))
							sethiddenproperty(root, 'PhysicsRepRootPart', entity.RootPart)
							sethiddenproperty(root, 'PhysicsRepRootRef', InstanceHandle.new(entity.RootPart))
						else
							old = nil

							if did and root then
								sethiddenproperty(root, 'PhysicsRepRootPart', nil)
								sethiddenproperty(root, 'PhysicsRepRootRef', nil)
								did = false
							end
						end
					end
				end)
			end))

			local bindKey1 = httpService:GenerateGUID(false)
			local bindKey2 = httpService:GenerateGUID(false)

			runService:BindToRenderStep(bindKey1, 0, function()
				if old then
					local root = entitylib.character.RootPart
					old2 = root.CFrame
					root.CFrame = old
				end
			end)

			runService:BindToRenderStep(bindKey2, 800, function()
				if old2 then
					entitylib.character.RootPart.CFrame = old2
					old2 = nil
				end
			end)

			MagicBullet:Clean(runService.PreRender:Connect(function()
				if old then
					entitylib.character.RootPart.CFrame = old
					old = nil
				end
			end))

			MagicBullet:Clean(function()
				runService:UnbindFromRenderStep(bindKey1)
				runService:UnbindFromRenderStep(bindKey2)
			end)
		end
	end,
	Tooltip = 'Teleport and hit anyone no matter how far they are.\n(use SilentAim & GunModifications Instant Bullet)'
})