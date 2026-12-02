local HallOfMirrors
local Mode
local Texture
local Material

local originals = setmetatable({}, {
	__mode = 'k'
})
local skyOriginals = setmetatable({}, {
	__mode = 'k'
})
local homContent
local homContentGhost
local ghosting
local scanToken = 0
local skyFaces = {'SkyboxBk', 'SkyboxDn', 'SkyboxFt', 'SkyboxLf', 'SkyboxRt', 'SkyboxUp'}
local homMesh = 'rbxassetid://77792558956573'

local function getTextureId()
	local value = Texture.Value
	if value == '' or value:find('rbxasset') then return value end

	local success, asset = pcall(getcustomasset, value)
	return success and asset or value
end

local function bakeHomContent(alpha)
	local source = assetService:CreateMeshPartAsync(homMesh)
	local mesh = assetService:CreateEditableMeshAsync(source.MeshContent, {
		FixedSize = false
	})
	source:Destroy()

	for _, face in mesh:GetFaces() do
		local color = mesh:AddColor(Color3.new(255, 255, 255), alpha)
		for _, vertex in mesh:GetFaceVertices(face) do
			mesh:SetVertexFaceColor(vertex, face, color)
		end
	end

	local _, content = assetService:CreateDataModelContentAsync(Content.fromObject(mesh))
	mesh:Destroy()
	return content
end

local function supportsGhosting()
	if ghosting ~= nil then return ghosting end

	local success, technology = pcall(function()
		return lightingService.Technology
	end)
	ghosting = success and technology ~= Enum.Technology.Legacy
	return ghosting
end

local function getHomContent()
	local alpha = supportsGhosting() and 0 or 0.5

	if alpha == 0 then
		if homContentGhost == nil then
			local success, content = pcall(bakeHomContent, 0)
			homContentGhost = success and content or false
		end
		return homContentGhost
	end

	if homContent == nil then
		local success, content = pcall(bakeHomContent, 0.5)
		homContent = success and content or false
	end
	return homContent
end

local function store(part)
	if originals[part] then return end

	originals[part] = {
		MeshId = part.MeshId,
		TextureID = part.TextureID,
		Material = part.Material,
		Transparency = part.Transparency,
		Reflectance = part.Reflectance
	}
end

local function makeHomMesh(part)
	local content = getHomContent()

	local success, source = pcall(function()
		return assetService:CreateMeshPartAsync(content or homMesh)
	end)

	if not success or not source then return end
	if tostring(part.MeshContent) == tostring(source.MeshContent) then
		source:Destroy()
		return
	end

	store(part)
	pcall(function()
		part:ApplyMesh(source)
	end)
	source:Destroy()

	pcall(function()
		local glass = Material.Value == 'Glass'
		part.Material = glass and Enum.Material.Glass or Enum.Material.ForceField
		part.Transparency = supportsGhosting() and 0.011 or 0
		part.Reflectance = glass and 1 or 0
	end)
end

local function storeSky(sky)
	if skyOriginals[sky] then return end

	skyOriginals[sky] = {
		CelestialBodiesShown = sky.CelestialBodiesShown,
		SkyboxBk = sky.SkyboxBk,
		SkyboxDn = sky.SkyboxDn,
		SkyboxFt = sky.SkyboxFt,
		SkyboxLf = sky.SkyboxLf,
		SkyboxRt = sky.SkyboxRt,
		SkyboxUp = sky.SkyboxUp
	}
end

local function applySky(sky, texture)
	storeSky(sky)
	sky.CelestialBodiesShown = false

	for _, face in skyFaces do
		sky[face] = texture
	end
end

local function restore()
	for obj, data in originals do
		if obj.Parent then
			for property, value in data do
				pcall(function()
					obj[property] = value
				end)
			end
		end
	end

	for sky, data in skyOriginals do
		if sky.Parent then
			for property, value in data do
				pcall(function()
					sky[property] = value
				end)
			end
		end
	end

	table.clear(originals)
	table.clear(skyOriginals)
end

local function makeObject(obj, texture)
	if obj:IsA('MeshPart') then
		makeHomMesh(obj)
	elseif obj:IsA('SpecialMesh') then
		if not originals[obj] then
			originals[obj] = {
				MeshId = obj.MeshId,
				TextureId = obj.TextureId
			}
		end
		pcall(function()
			obj.MeshId = homMesh
			obj.TextureId = texture
		end)
	elseif obj:IsA('Decal') or obj:IsA('Texture') then
		if not originals[obj] then
			originals[obj] = {
				Texture = obj.Texture
			}
		end
		pcall(function()
			obj.Texture = texture
		end)
	elseif obj:IsA('SurfaceAppearance') then
		if not originals[obj] then
			originals[obj] = {
				ColorMap = obj.ColorMap
			}
		end
		pcall(function()
			obj.ColorMap = texture
		end)
	elseif obj:IsA('BasePart') then
		if not originals[obj] then
			originals[obj] = {
				Material = obj.Material,
				Transparency = obj.Transparency,
				Reflectance = obj.Reflectance
			}
		end

		pcall(function()
			local glass = Material.Value == 'Glass'
			obj.Material = glass and Enum.Material.Glass or Enum.Material.ForceField
			obj.Transparency = supportsGhosting() and 0.011 or 0
			obj.Reflectance = glass and 1 or 0
		end)
	end
end

local function scan()
	scanToken = scanToken + 1
	local token = scanToken
	local texture = getTextureId()
	local meshes = Mode.Value == 'Meshes' or Mode.Value == 'Everything'
	local sky = Mode.Value == 'Skybox' or Mode.Value == 'Everything'

	if meshes then
		local success, objects = pcall(function()
			return workspace:QueryDescendants('MeshPart, SpecialMesh, Decal, Texture, SurfaceAppearance, BasePart')
		end)

		if not success or type(objects) ~= 'table' then
			success, objects = pcall(workspace.GetDescendants, workspace)
		end

		if success and type(objects) == 'table' then
			for index = 1, #objects do
				if scanToken ~= token then return end

				pcall(makeObject, objects[index], texture)
				if index % 25 == 0 then
					task.wait()
				end
			end
		end
	end

	if sky then
		local success, skies = pcall(function()
			return lightingService:QueryDescendants('Sky')
		end)

		if not success or type(skies) ~= 'table' then
			success, skies = pcall(lightingService.GetDescendants, lightingService)
		end

		if success and type(skies) == 'table' then
			for _, obj in skies do
				if obj:IsA('Sky') then
					pcall(applySky, obj, texture)
				end
			end
		end
	end
end

local function refresh()
	if HallOfMirrors.Enabled then
		HallOfMirrors:Toggle()
		HallOfMirrors:Toggle()
	end
end

HallOfMirrors = vape.Legit:CreateModule({
	Name = 'HallOfMirrors',
	Function = function(callback)
		if callback then
			local function descendantAdded(obj)
				if not HallOfMirrors.Enabled then return end

				local mode = Mode.Value
				if obj:IsA('Sky') then
					if mode == 'Skybox' or mode == 'Everything' then
						pcall(applySky, obj, getTextureId())
					end
				elseif mode == 'Meshes' or mode == 'Everything' then
					pcall(makeObject, obj, getTextureId())
				end
			end

			HallOfMirrors:Clean(workspace.DescendantAdded:Connect(descendantAdded))
			HallOfMirrors:Clean(lightingService.DescendantAdded:Connect(descendantAdded))
			scan()
		else
			scanToken = scanToken + 1
			restore()
		end
	end,
	Tooltip = 'Applies the hall of mirrors, ghosting, or unlit effect to meshes or replaces the skybox textures.'
})
Mode = HallOfMirrors:CreateDropdown({
	Name = 'Mode',
	List = {'Meshes', 'Skybox', 'Everything'},
	Function = refresh
})
Texture = HallOfMirrors:CreateTextBox({
	Name = 'Skybox Texture',
	Default = 'rbxassetid://0',
	Placeholder = 'rbxassetid or file path',
	Function = function(enter)
		if enter then
			refresh()
		end
	end
})
Material = HallOfMirrors:CreateDropdown({
	Name = 'Material',
	List = {'Glass', 'ForceField'},
	Function = refresh
})
HallOfMirrors:Clean(restore)
