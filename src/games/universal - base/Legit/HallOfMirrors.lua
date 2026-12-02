local HallOfMirrors
local Mode
local Texture
local Material

local homMesh = 'rbxassetid://77792558956573'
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
local viewRange = 1200
local rebuildRange = 300
local chunkSize = 300
local originals = setmetatable({}, {
	__mode = 'k'
})
local skyOriginals = setmetatable({}, {
	__mode = 'k'
})
local candidates = {}
local cursor = 1
local camPosition
local homSource
local textureCache
local ghosting
local thread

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

local function supportsGhosting()
	if ghosting ~= nil then return ghosting end

	local success, technology = pcall(function()
		return lightingService.Technology
	end)
	ghosting = success and technology ~= Enum.Technology.Legacy
	return ghosting
end

local function getAlpha()
	return supportsGhosting() and 0.011 or 0
end

local function store(target, obj, properties)
	if target[obj] then return end

	local data = {}
	for _, property in properties do
		data[property] = obj[property]
	end
	target[obj] = data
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

local function getHomSource()
	if homSource then return homSource end

	local success, source = pcall(function()
		return assetService:CreateMeshPartAsync(homMesh)
	end)

	if success and source then
		homSource = source
	end

	return homSource
end

local function applyMaterial(obj)
	local glass = Material.Value == 'Glass'
	obj.Material = glass and Enum.Material.Glass or Enum.Material.ForceField
	obj.Transparency = getAlpha()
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

local function processPart(part, texture)
	pcall(makeObject, part, texture)

	for _, child in part:GetChildren() do
		if child:IsA('SpecialMesh') or child:IsA('Decal') or child:IsA('Texture') or child:IsA('SurfaceAppearance') then
			pcall(makeObject, child, texture)
		end
	end
end

local function inView(position)
	local point = gameCamera:WorldToViewportPoint(position)
	if point.Z <= 0 then return false end

	local size = gameCamera.ViewportSize
	return point.X > -80 and point.X < size.X + 80 and point.Y > -80 and point.Y < size.Y + 80
end

local function applySky(sky, texture)
	store(skyOriginals, sky, skyProperties)
	sky.CelestialBodiesShown = false

	for _, face in skyFaces do
		sky[face] = texture
	end
end

local function restoreSky()
	for sky, data in skyOriginals do
		for property, value in data do
			pcall(function()
				sky[property] = value
			end)
		end
	end

	table.clear(skyOriginals)
end

local function scanSky()
	local texture = getTextureId()
	local skies = query(lightingService, 'Sky')
	if not skies then return end

	for index = 1, #skies do
		pcall(applySky, skies[index], texture)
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

	table.clear(originals)
	restoreSky()
end

local function rebuild()
	local position = gameCamera.CFrame.Position
	camPosition = position

	local parts = query(workspace, 'BasePart')
	if not parts then return end

	local list = {}
	for index = 1, #parts do
		local part = parts[index]
		if not part:IsA('Terrain') and (part.Position - position).Magnitude <= viewRange then
			table.insert(list, part)
		end
	end

	table.sort(list, function(a, b)
		return (a.Position - position).Magnitude < (b.Position - position).Magnitude
	end)

	candidates = list
	cursor = 1
end

local function looper()
	if vape.ThreadFix then
		setthreadidentity(8)
	end

	while HallOfMirrors.Enabled do
		local position = gameCamera.CFrame.Position
		if not camPosition or (position - camPosition).Magnitude > rebuildRange then
			rebuild()
		end

		if cursor > #candidates then
			cursor = 1
		end

		local texture = getTextureId()
		local checked = 0
		while cursor <= #candidates and checked < chunkSize do
			local part = candidates[cursor]
			cursor = cursor + 1
			checked = checked + 1

			if not originals[part] and (part.Position - camPosition).Magnitude <= viewRange and inView(part.Position) then
				pcall(processPart, part, texture)
			end
		end

		task.wait(0.1)
	end
end

local function stop()
	if thread then
		if coroutine.status(thread) ~= 'dead' then
			pcall(task.cancel, thread)
		end
		thread = nil
	end

	candidates = {}
	cursor = 1
	camPosition = nil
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
			local mode = Mode.Value

			if mode == 'Skybox' or mode == 'Everything' then
				scanSky()
			end

			HallOfMirrors:Clean(workspace.DescendantAdded:Connect(function(obj)
				if not HallOfMirrors.Enabled then return end
				if not obj:IsA('BasePart') then return end
				if Mode.Value == 'Skybox' then return end
				if not inView(obj.Position) then return end

				if vape.ThreadFix then
					setthreadidentity(8)
				end

				pcall(processPart, obj, getTextureId())
			end))

			HallOfMirrors:Clean(lightingService.DescendantAdded:Connect(function(obj)
				if not HallOfMirrors.Enabled then return end
				if not obj:IsA('Sky') then return end
				if Mode.Value == 'Meshes' then return end

				pcall(applySky, obj, getTextureId())
			end))

			if mode ~= 'Skybox' then
				thread = task.spawn(looper)
			end
		else
			stop()
		end
	end,
	Tooltip = 'Applies the hall of mirrors, ghosting, or unlit effect to whatever enters your view and optionally replaces the skybox.'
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
