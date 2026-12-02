local HallOfMirrors
local Mode
local Texture
local Material

local homMesh = 'rbxassetid://77792558956573'
local skyFaces = {'SkyboxBk', 'SkyboxDn', 'SkyboxFt', 'SkyboxLf', 'SkyboxRt', 'SkyboxUp'}
local viewRange = 900
local rebuildRange = 400
local maxClones = 700
local clones = setmetatable({}, {
	__mode = 'k'
})
local cloneCount = 0
local ghosting
local textureCache
local scanPosition
local scanToken = 0
local scanThread
local frame
local holder
local sky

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

local function applyMaterial(obj)
	local glass = Material.Value == 'Glass'
	obj.Material = glass and Enum.Material.Glass or Enum.Material.ForceField
	obj.Transparency = getAlpha()
	obj.Reflectance = glass and 1 or 0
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

local function removeClone(part)
	local clone = clones[part]
	if not clone then return end

	clones[part] = nil
	cloneCount = cloneCount - 1
	clone:Destroy()
end

local function prune(position, distance)
	for part in clones do
		if (part.Position - position).Magnitude > distance then
			removeClone(part)
		end
	end
end

local function trim(position)
	local distance = viewRange
	prune(position, distance)

	while cloneCount >= maxClones and distance > 100 do
		distance = distance * 0.75
		prune(position, distance)
	end
end

local function makeClone(part)
	if clones[part] or holder == nil then return end
	if cloneCount >= maxClones then return end
	if part:IsA('Terrain') then return end

	local clone
	if part:IsA('WedgePart') then
		clone = Instance.new('WedgePart')
	elseif part:IsA('CornerWedgePart') then
		clone = Instance.new('CornerWedgePart')
	else
		clone = Instance.new('Part')
		if part:IsA('Part') and part.Shape ~= Enum.PartType.Block then
			clone.Shape = part.Shape
		end
	end

	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.Size = part.Size
	clone.CFrame = part.CFrame
	applyMaterial(clone)

	if part:IsA('MeshPart') or part:FindFirstChildWhichIsA('SpecialMesh') then
		local mesh = Instance.new('SpecialMesh')
		mesh.MeshId = homMesh
		mesh.Parent = clone
	end

	clone.Parent = holder
	clones[part] = clone
	cloneCount = cloneCount + 1
end

local function applySky(texture)
	if not sky then
		sky = Instance.new('Sky')
		sky.Parent = frame
	end

	sky.CelestialBodiesShown = false
	for _, face in skyFaces do
		sky[face] = texture
	end
end

local function clearSky()
	if sky then
		sky:Destroy()
		sky = nil
	end
end

local function scan()
	scanToken = scanToken + 1
	local token = scanToken
	local mode = Mode.Value
	local position = gameCamera.CFrame.Position

	scanPosition = position
	trim(position)

	if mode == 'Skybox' or mode == 'Everything' then
		applySky(getTextureId())
	else
		clearSky()
	end

	if mode == 'Skybox' then return end

	scanThread = task.spawn(function()
		if vape.ThreadFix then
			setthreadidentity(8)
		end

		local parts = query(workspace, 'BasePart')
		if not parts then return end

		table.sort(parts, function(a, b)
			return (a.Position - position).Magnitude < (b.Position - position).Magnitude
		end)

		for index = 1, #parts do
			if scanToken ~= token then return end

			local part = parts[index]
			if (part.Position - position).Magnitude > viewRange then break end
			if cloneCount >= maxClones then break end

			if not clones[part] then
				pcall(makeClone, part)
			end

			if index % 25 == 0 then
				task.wait()
			end
		end
	end)
end

local function sync()
	if not frame then return end

	local alpha = getAlpha()
	for part, clone in clones do
		if part.Parent then
			clone.CFrame = part.CFrame
			if clone.Size ~= part.Size then
				clone.Size = part.Size
			end

			local transparency = alpha + part.LocalTransparencyModifier
			if clone.Transparency ~= transparency then
				clone.Transparency = transparency
			end
		else
			removeClone(part)
		end
	end

	if scanPosition and (gameCamera.CFrame.Position - scanPosition).Magnitude > rebuildRange then
		scan()
	end
end

local function stop()
	scanToken = scanToken + 1
	if scanThread then
		if coroutine.status(scanThread) ~= 'dead' then
			pcall(task.cancel, scanThread)
		end
		scanThread = nil
	end

	table.clear(clones)
	cloneCount = 0
	sky = nil
	holder = nil
	frame = nil
	scanPosition = nil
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
			if vape.ThreadFix then
				setthreadidentity(8)
			end

			frame = Instance.new('ViewportFrame')
			frame.Name = 'HallOfMirrors'
			frame.Ambient = Color3.fromRGB(255, 255, 255)
			frame.BackgroundTransparency = 1
			frame.CurrentCamera = gameCamera
			frame.Size = UDim2.fromScale(1, 1)
			frame.ZIndex = 0
			frame.Parent = vape.gui
			HallOfMirrors:Clean(frame)

			holder = Instance.new('WorldModel')
			holder.Parent = frame

			HallOfMirrors:Clean(workspace.DescendantAdded:Connect(function(obj)
				if not HallOfMirrors.Enabled then return end
				if not obj:IsA('BasePart') then return end
				if Mode.Value == 'Skybox' then return end
				if scanPosition and (obj.Position - scanPosition).Magnitude > viewRange then return end

				if vape.ThreadFix then
					setthreadidentity(8)
				end

				pcall(makeClone, obj)
			end))

			HallOfMirrors:Clean(runService.RenderStepped:Connect(sync))
			scan()
		else
			stop()
		end
	end,
	Tooltip = 'Renders the hall of mirrors, ghosting, or unlit effect through a viewport and optionally replaces the skybox.'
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
