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
local homSource
local homSourceGhost
local ghosting
local textureCache
local scanToken = 0
local scanThread
local skyFaces = {'SkyboxBk', 'SkyboxDn', 'SkyboxFt', 'SkyboxLf', 'SkyboxRt', 'SkyboxUp'}
local skyProperties = {
	'CelestialBodiesShown',
	'SkyboxBk',
	'SkyboxDn',
	'SkyboxFt',
	'SkyboxLf',
	'SkyboxRt',
	'SkyboxUp'
}
local meshProperties = {
	'MeshId',
	'TextureID',
	'Material',
	'Transparency',
	'Reflectance'
}
local specialMeshProperties = {'MeshId', 'TextureId'}
local decalProperties = {'Texture'}
local surfaceProperties = {'ColorMap'}
local partProperties = {'Material', 'Transparency', 'Reflectance'}
local homMesh = 'rbxassetid://77792558956573'

local function getTextureId()
	local value = Texture.Value
	if textureCache and textureCache.value == value then return textureCache.id end

	local id = value
	if value ~= '' and not value:find('rbxasset') and typeof(getcustomasset) == 'function' then
		local success, asset = pcall(getcustomasset, value)
		if success and asset then id = asset end
	end

	textureCache = {
		value = value,
		id = id
	}

	return id
end

local function bakeHomContent(alpha)
	local success, content = pcall(function()
		local source = assetService:CreateMeshPartAsync(homMesh)
		local mesh = assetService:CreateEditableMeshAsync(source.MeshContent, {
			FixedSize = false
		})
		source:Destroy()

		local color = mesh:AddColor(Color3.new(1, 1, 1), alpha)
		for _, face in mesh:GetFaces() do
			for _, vertex in mesh:GetFaceVertices(face) do
				mesh:SetVertexFaceColor(vertex, face, color)
			end
		end

		local _, content = assetService:CreateDataModelContentAsync(Content.fromObject(mesh))
		mesh:Destroy()
		return content
	end)

	if not success then return end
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

local function getHomSource()
	local ghost = supportsGhosting()
	local cached = ghost and homSourceGhost or homSource
	if cached then return cached end

	local content
	if ghost then
		if homContentGhost == nil then
			homContentGhost = bakeHomContent(0) or false
		end
		content = homContentGhost
	else
		if homContent == nil then
			homContent = bakeHomContent(0.5) or false
		end
		content = homContent
	end

	local success, source = pcall(function()
		return assetService:CreateMeshPartAsync(content or homMesh)
	end)

	if not success or not source then return end

	if ghost then
		homSourceGhost = source
	else
		homSource = source
	end

	return source
end

local function store(target, obj, properties)
	if target[obj] then return end

	local data = {}
	for _, property in properties do
		data[property] = obj[property]
	end
	target[obj] = data
end

local function applyMaterial(obj)
	local glass = Material.Value == 'Glass'
	obj.Material = glass and Enum.Material.Glass or Enum.Material.ForceField
	obj.Transparency = supportsGhosting() and 0.011 or 0
	obj.Reflectance = glass and 1 or 0
end

local function makeHomMesh(part)
	local source = getHomSource()
	if not source then return end
	if tostring(part.MeshContent) == tostring(source.MeshContent) then return end

	store(originals, part, meshProperties)
	if not pcall(function()
		part:ApplyMesh(source)
	end) then return end

	pcall(applyMaterial, part)
end

local function applySky(sky, texture)
	store(skyOriginals, sky, skyProperties)
	sky.CelestialBodiesShown = false

	for _, face in skyFaces do
		sky[face] = texture
	end
end

local function restore()
	for obj, data in originals do
		for property, value in data do
			pcall(function()
				obj[property] = value
			end)
		end
	end

	for sky, data in skyOriginals do
		for property, value in data do
			pcall(function()
				sky[property] = value
			end)
		end
	end

	table.clear(originals)
	table.clear(skyOriginals)
end

local function makeObject(obj, texture)
	if obj:IsA('MeshPart') then
		makeHomMesh(obj)
	elseif obj:IsA('SpecialMesh') then
		store(originals, obj, specialMeshProperties)
		pcall(function()
			obj.MeshId = homMesh
			obj.TextureId = texture
		end)
	elseif obj:IsA('Decal') or obj:IsA('Texture') then
		store(originals, obj, decalProperties)
		pcall(function()
			obj.Texture = texture
		end)
	elseif obj:IsA('SurfaceAppearance') then
		store(originals, obj, surfaceProperties)
		pcall(function()
			obj.ColorMap = texture
		end)
	elseif obj:IsA('BasePart') then
		store(originals, obj, partProperties)
		pcall(applyMaterial, obj)
	end
end

local function query(container, class)
	local success, objects = pcall(function()
		return container:QueryDescendants(class)
	end)

	if not success or type(objects) ~= 'table' then
		success, objects = pcall(container.GetDescendants, container)
	end

	if success and type(objects) == 'table' then return objects end
end

local function scan()
	scanToken = scanToken + 1
	local token = scanToken
	local mode = Mode.Value
	local texture = getTextureId()
	local meshes = mode == 'Meshes' or mode == 'Everything'
	local sky = mode == 'Skybox' or mode == 'Everything'

	scanThread = task.spawn(function()
		if meshes then
			local objects = query(workspace, 'MeshPart, SpecialMesh, Decal, Texture, SurfaceAppearance, BasePart')
			if objects then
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
			local skies = query(lightingService, 'Sky')
			if skies then
				for index = 1, #skies do
					if scanToken ~= token then return end

					local obj = skies[index]
					if obj:IsA('Sky') then
						pcall(applySky, obj, texture)
					end
					if index % 25 == 0 then
						task.wait()
					end
				end
			end
		end
	end)
end

local function stop()
	scanToken = scanToken + 1
	if scanThread then
		if coroutine.status(scanThread) ~= 'dead' then
			pcall(task.cancel, scanThread)
		end
		scanThread = nil
	end
	restore()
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
			stop()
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
HallOfMirrors:Clean(stop)
