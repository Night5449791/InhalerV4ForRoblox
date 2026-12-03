local GameTheme
local Mode
local SnowParticle
local Modes = {
	Winter = function()
		if SnowParticle.Enabled then
			local part = Instance.new('Part')
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CastShadow = false
			part.Size = Vector3.one * 200
			part.Transparency = 1
			part.Parent = workspace
			local particleemitter = Instance.new('ParticleEmitter')
			particleemitter.Acceleration = Vector3.new(0, -4, 0)
			particleemitter.EmissionDirection = Enum.NormalId.Bottom
			particleemitter.LightEmission = 1
			particleemitter.LightInfluence = 1
			particleemitter.Rate = 400
			particleemitter.RotSpeed = NumberRange.new(6, 12)
			particleemitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.75, 0.3),
				NumberSequenceKeypoint.new(1, 0.75, 0.3)
			})
			particleemitter.Parent = part

			local oldAmbient = lightingService.Ambient
			local oldDiffuse = lightingService.EnvironmentDiffuseScale
			local oldSpecular = lightingService.EnvironmentSpecularScale
			local oldFogEnd = lightingService.FogEnd
			lightingService.Ambient = Color3.fromRGB(0, 242, 255)
			lightingService.EnvironmentDiffuseScale = 0
			lightingService.EnvironmentSpecularScale = 0
			lightingService.FogEnd = 900

			GameTheme:Clean(part)
			GameTheme:Clean(runService.RenderStepped:Connect(function()
				if entitylib.isAlive then
					local character = entitylib.character
					local rootPart = character and character.RootPart
					if rootPart then
						part.CFrame = CFrame.new(rootPart.Position)
					end
				end
			end))
			GameTheme:Clean(function()
				lightingService.Ambient = oldAmbient
				lightingService.EnvironmentDiffuseScale = oldDiffuse
				lightingService.EnvironmentSpecularScale = oldSpecular
				lightingService.FogEnd = oldFogEnd
			end)
		end
	end
}

GameTheme = vape.Legit:CreateModule({
	Name = 'GameTheme',
	Function = function(callback)
		if callback then
			Modes[Mode.Value]()
		end
	end,
	Tooltip = 'funny'
})
Mode = GameTheme:CreateDropdown({
	Name = 'Mode',
	List = {'Winter'},
	Function = function()
		if SnowParticle then
			SnowParticle.Object.Visible = Mode.Value == 'Winter'
		end

		if GameTheme.Enabled then
			GameTheme:Toggle()
			GameTheme:Toggle()
		end
	end
})
SnowParticle = GameTheme:CreateToggle({
	Name = 'SnowParticle',
	Default = true,
	Visible = Mode.Value == 'Winter',
	Function = function()
		if GameTheme.Enabled then
			GameTheme:Toggle()
			GameTheme:Toggle()
		end
	end
})
