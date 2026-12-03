local GameTheme
local Mode
local SnowMap

local lightingService = cloneref(game:GetService('Lighting'))
local originals = setmetatable({}, {
	__mode = 'k'
})
local created = {}
local snowRoots = {
	Tree = true,
	TreeFolder = true,
	Prison_Trees = true,
	Prison_road = true,
	City_buildings = true,
	Town_stores = true
}
local snowNames = {
	leaf = true,
	trunk = true,
	Wedge = true,
	Floor = true,
	['Smooth Block Model'] = true,
	Grass = true,
	Ground = true,
	Wood = true
}
local Modes = {
	Winter = function()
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

		local oldSettings = {lightingService.Ambient, lightingService.EnvironmentDiffuseScale, lightingService.EnvironmentSpecularScale, lightingService.FogEnd}
		lightingService.Ambient = Color3.fromRGB(0, 242, 255)
		lightingService.EnvironmentDiffuseScale = 0
		lightingService.EnvironmentSpecularScale = 0
		lightingService.FogEnd = 900

		GameTheme:Clean(part)
		GameTheme:Clean(runService.RenderStepped:Connect(function()
			if entitylib.isAlive then
				part.CFrame = CFrame.new(entitylib.character.RootPart.Position)
			end
		end))

		GameTheme:Clean(function()
			lightingService.Ambient = oldSettings[1]
			lightingService.EnvironmentDiffuseScale = oldSettings[2]
			lightingService.EnvironmentSpecularScale = oldSettings[3]
			lightingService.FogEnd = oldSettings[4]
		end)
	end
}

local function addBulbs(host, colors)
	for index = 1, 4 do
		local color = colors[index]
		local bulb = Instance.new('Part')
		bulb.Name = 'Bulb'
		bulb.Material = Enum.Material.Neon
		bulb.Size = Vector3.new(0.75, 0.75, 0.75)
		bulb.Color = color
		bulb.CanCollide = false
		bulb.CanQuery = false
		bulb.CFrame = host.CFrame * CFrame.new(math.cos(index * math.pi / 2) * 5, index % 2 == 0 and 2 or -2, math.sin(index * math.pi / 2) * 5)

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
	local snowGreen = Color3.fromRGB(175, 200, 185)
	local snowWhite = Color3.fromRGB(245, 245, 255)
	local colors = {
		Color3.fromRGB(65, 150, 255),
		Color3.fromRGB(255, 245, 220),
		Color3.fromRGB(255, 65, 65),
		Color3.fromRGB(65, 255, 120)
	}

	for _, part in workspace:QueryDescendants('BasePart') do
		if part.Material ~= Enum.Material.Plastic and part.Material ~= Enum.Material.Snow then
			local node = part
			while node.Parent and node.Parent ~= workspace do
				node = node.Parent
			end

			local root = node.Name
			if snowRoots[root] and (snowNames[part.Name] or (part.Name == 'Part' and (root == 'Tree' or root == 'TreeFolder' or root == 'Prison_Trees'))) then
				local color = part.Color
				originals[part] = {
					Color = color,
					Material = part.Material
				}

				part.Material = Enum.Material.Snow
				part.Color = color.G > color.R and color.G > color.B and snowGreen or snowWhite
			end
		end
	end

	for _, container in {workspace.Tree, workspace.TreeFolder, workspace.Prison_Trees} do
		if container then
			for _, tree in container:GetChildren() do
				if tree:IsA('Model') then
					local host = tree:FindFirstChild('Part') or tree:FindFirstChild('leaf')
					if host and host:IsA('BasePart') then
						addBulbs(host, colors)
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
		if SnowMap then
			SnowMap.Object.Visible = Mode.Value == 'Winter'
		end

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
