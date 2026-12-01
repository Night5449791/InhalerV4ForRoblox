local HallOfMirrors
local Mode
local Texture
local Glass

local originals = setmetatable({}, {
	__mode = 'k'
})
local skyOriginals = setmetatable({}, {
	__mode = 'k'
})
local scanToken = 0
local skyFaces = {'SkyboxBk', 'SkyboxDn', 'SkyboxFt', 'SkyboxLf', 'SkyboxRt', 'SkyboxUp'}

local function getTextureId()
	local value = Texture.Value
	if value == '' or value:find('rbxasset') then return value end

	local success, asset = pcall(getcustomasset, value)
	return success and asset or value
end

local function store(part)
	if originals[part] then return end

	originals[part] = {
		MeshContent = part.MeshContent,
		Texture = part.Texture,
		Material = part.Material,
		Transparency = part.Transparency
	}
end

local function makeHomMesh(part)
	if originals[part] then return end

	local success, mesh = pcall(function()
		return assetService:CreateEditableMeshAsync(part.MeshContent, {
			FixedSize = false
		})
	end)

	if not success or not mesh then
		store(part)
		part.Texture = ''
		part.Material = Enum.Material.Glass
		return
	end

	local changed = false
	pcall(function()
		local color = mesh:AddColor(Color3.new(1, 1, 1), 0)
		for _, face in mesh:GetFaces() do
			for _, vertex in mesh:GetFaceVertices(face) do
				mesh:SetVertexFaceColor(vertex, face, color)
				changed = true
			end
		end
	end)

	if changed then
		local contentSuccess, content = pcall(function()
			return Content.fromObject(mesh)
		end)

		if contentSuccess and content then
			local meshSuccess, newMesh = pcall(function()
				return assetService:CreateMeshPartAsync(content)
			end)

			if meshSuccess and newMesh then
				store(part)
				pcall(part.ApplyMesh, part, newMesh)
			end
		end
	end

	pcall(mesh.Destroy, mesh)

	if originals[part] and Glass.Enabled then
		part.Material = Enum.Material.Glass
	end
end

local function replaceSkybox(texture)
	for _, name in skyFaces do
		local obj = lightingService:FindFirstChild(name)
		if obj and obj:IsA('Texture') then
			if not skyOriginals[obj] then
				skyOriginals[obj] = obj.Texture
			end

			obj.Texture = texture
		end
	end
end

local function restore()
	for part, data in originals do
		if part.Parent then
			if data.MeshContent ~= nil then
				pcall(function()
					part.MeshContent = data.MeshContent
				end)
			end

			part.Texture = data.Texture
			part.Material = data.Material
			part.Transparency = data.Transparency
		end
	end

	for obj, texture in skyOriginals do
		if obj.Parent then
			obj.Texture = texture
		end
	end

	table.clear(originals)
	table.clear(skyOriginals)
end

local function scan()
	scanToken = scanToken + 1
	local token = scanToken
	local texture = getTextureId()

	if Mode.Value == 'Meshes' or Mode.Value == 'Everything' then
		local parts
		local success, result = pcall(function()
			return workspace:QueryDescendants('MeshPart')
		end)

		if success and type(result) == 'table' then
			parts = result
		else
			parts = {}
			for _, obj in workspace:GetDescendants() do
				if obj:IsA('MeshPart') then
					parts[#parts + 1] = obj
				end
			end
		end

		for index = 1, #parts do
			if scanToken ~= token then return end

			makeHomMesh(parts[index])
			if index % 25 == 0 then
				task.wait()
			end
		end
	end

	if Mode.Value == 'Skybox' or Mode.Value == 'Everything' then
		replaceSkybox(texture)
	end
end

HallOfMirrors = vape.Categories.Render:CreateModule({
	Name = 'HallOfMirrors',
	Function = function(callback)
		if callback then
			HallOfMirrors:Clean(workspace.DescendantAdded:Connect(function(obj)
				if not HallOfMirrors.Enabled then return end

				if obj:IsA('MeshPart') and (Mode.Value == 'Meshes' or Mode.Value == 'Everything') then
					makeHomMesh(obj)
				elseif Mode.Value == 'Skybox' or Mode.Value == 'Everything' then
					for _, name in skyFaces do
						if obj.Name == name then
							replaceSkybox(getTextureId())
							break
						end
					end
				end
			end))

			scan()
		else
			scanToken = scanToken + 1
			restore()
		end
	end,
	Tooltip = 'Applies the hall of mirrors effect to MeshParts or replaces the skybox textures.'
})
Mode = HallOfMirrors:CreateDropdown({
	Name = 'Mode',
	List = {'Meshes', 'Skybox', 'Everything'},
	Function = function()
		if HallOfMirrors.Enabled then
			HallOfMirrors:Toggle()
			HallOfMirrors:Toggle()
		end
	end
})
Texture = HallOfMirrors:CreateTextBox({
	Name = 'Skybox Texture',
	Default = 'rbxassetid://0',
	Placeholder = 'rbxassetid or file path',
	Function = function()
		if HallOfMirrors.Enabled then
			HallOfMirrors:Toggle()
			HallOfMirrors:Toggle()
		end
	end
})
Glass = HallOfMirrors:CreateToggle({
	Name = 'Glass Material',
	Default = true,
	Tooltip = 'Uses Glass on converted MeshParts.',
	Function = function()
		if HallOfMirrors.Enabled then
			HallOfMirrors:Toggle()
			HallOfMirrors:Toggle()
		end
	end
})
HallOfMirrors:Clean(restore)
