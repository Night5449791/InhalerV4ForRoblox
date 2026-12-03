local GameTheme
local Mode
local SnowParticle
local SnowMap

local lightingService = cloneref(game:GetService('Lighting'))
local originals = setmetatable({}, {
	__mode = 'k'
})
local created = {}
local snowColors = {
	[0x27462D] = true,
	[0x287F47] = true,
	[0x2C651D] = true,
	[0x3A7D15] = true,
	[0x4B974B] = true,
	[0x506D54] = true,
	[0x5B9A4C] = true,
	[0x7C9C6B] = true
}
local bulbColors = {
	Color3.fromRGB(65, 150, 255),
	Color3.fromRGB(65, 255, 120),
	Color3.fromRGB(255, 245, 220),
	Color3.fromRGB(255, 210, 70),
	Color3.fromRGB(255, 65, 65)
}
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

local function addBulbs(host, colors, count)
	for index = 1, count do
		local color = colors[math.random(1, #colors)]
		local direction = Vector3.new(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100))
		if direction.Magnitude == 0 then
			direction = Vector3.new(0, 1, 0)
		end

		local bulb = Instance.new('Part')
		bulb.Name = 'Bulb'
		bulb.Shape = Enum.PartType.Ball
		bulb.Material = Enum.Material.Neon
		bulb.Size = Vector3.new(0.75, 0.75, 0.75)
		bulb.Color = color
		bulb.Anchored = true
		bulb.CanCollide = false
		bulb.CanQuery = false
		bulb.CFrame = CFrame.new(host.CFrame.Position + direction.Unit * 5)

		local light = Instance.new('PointLight')
		light.Brightness = 1
		light.Range = 7
		light.Color = color
		light.Parent = bulb

		bulb.Parent = host
		table.insert(created, bulb)
	end
end

local function applySnowMap()
	for _, inst in workspace:QueryDescendants('BasePart, Model') do
		if inst:IsA('BasePart') then
			local material = inst.Material
			if material ~= Enum.Material.Snow then
				local color = inst.Color
				local key = math.floor(color.R * 255) * 65536 + math.floor(color.G * 255) * 256 + math.floor(color.B * 255)
				local snow = snowColors[key] and (material == Enum.Material.Grass or material == Enum.Material.SmoothPlastic or material == Enum.Material.Wood)

				if snow then
					originals[inst] = {
						Color = color,
						Material = material
					}

					inst.Material = Enum.Material.Snow
					inst.Color = (inst.Name == 'leaf' or (inst.Name == 'Part' and (inst:FindFirstAncestor('Tree') or inst:FindFirstAncestor('Prison_Trees')))) and Color3.fromRGB(175, 200, 185) or Color3.fromRGB(245, 245, 255)
				end
			end
		elseif inst:IsA('Model') then
			if inst.Name == 'tree_big_snow' or inst.Name == 'tree_med_snow' or inst.Name == 'criminalTree' then
				for _, leaf in inst:GetChildren() do
					if leaf.Name == 'leaf' and leaf:IsA('BasePart') and math.random(1, 3) == 1 then
						addBulbs(leaf, bulbColors, 3)
					end
				end
			elseif inst.Name == 'Tree' or inst.Name == 'Prison_Trees' then
				for _, part in inst:GetChildren() do
					if part:IsA('BasePart') then
						local partMaterial = part.Material
						if partMaterial == Enum.Material.Grass or partMaterial == Enum.Material.Snow then
							addBulbs(part, bulbColors, 4)
						end
					end
				end
			end
		end
	end
end

local function restoreSnowMap()
	for part, data in originals do
		if part.Parent then
			part.Color = data.Color
			part.Material = data.Material
		end
	end

	table.clear(originals)

	for _, bulb in created do
		bulb:Destroy()
	end

	table.clear(created)
end

GameTheme = vape.Legit:CreateModule({
	Name = 'GameTheme',
	Function = function(callback)
		if callback then
			Modes[Mode.Value]()

			if SnowMap.Enabled then
				applySnowMap()
				GameTheme:Clean(restoreSnowMap)
			end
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

		if SnowMap then
			SnowMap.Object.Visible = Mode.Value == 'Winter'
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
SnowMap = GameTheme:CreateToggle({
	Name = 'Snow Map',
	Visible = Mode.Value == 'Winter',
	Function = function()
		if GameTheme.Enabled then
			GameTheme:Toggle()
			GameTheme:Toggle()
		end
	end
})
