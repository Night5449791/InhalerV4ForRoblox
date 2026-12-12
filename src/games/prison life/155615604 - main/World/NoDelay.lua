local NoDelay
local Following
local Target
local WheelTP
local rootPart
local repRootPart
local repHandle
local originalRepPart
local originalRepRef
local appliedRoot
local appliedPart
local appliedRef
local cachedValue
local cachedRoot
local platformHumanoid
local previousPlatformStand
local setHidden = getgenv().sethiddenproperty
local getHidden = getgenv().gethiddenproperty
local handleLibrary = getgenv().InstanceHandle or (getrenv and getrenv().InstanceHandle)

local function readHidden(part, property)
	if typeof(getHidden) ~= 'function' then return end

	local ok, value = pcall(getHidden, part, property)
	return ok and value or nil
end

local function restorePlatformStand()
	if platformHumanoid and platformHumanoid.Parent then
		platformHumanoid.PlatformStand = previousPlatformStand
	end

	platformHumanoid = nil
	previousPlatformStand = nil
end

local function enforcePlatformStand()
	if not NoDelay.Enabled or not Following or not Following.Enabled or not entitylib or not entitylib.isAlive then
		restorePlatformStand()
		return
	end

	local character = entitylib.character
	local humanoid = character and character.Humanoid
	if not humanoid or not humanoid.Parent then return end

	if platformHumanoid ~= humanoid then
		restorePlatformStand()
		platformHumanoid = humanoid
		previousPlatformStand = humanoid.PlatformStand
	end

	if not humanoid.PlatformStand then
		humanoid.PlatformStand = true
	end
end

local function restoreRoot()
	if rootPart and typeof(setHidden) == 'function' then
		pcall(setHidden, rootPart, 'PhysicsRepRootRef', originalRepRef)
		pcall(setHidden, rootPart, 'PhysicsRepRootPart', originalRepPart)
	end

	rootPart = nil
	repRootPart = nil
	repHandle = nil
	originalRepPart = nil
	originalRepRef = nil
	appliedRoot = nil
	appliedPart = nil
	appliedRef = nil
end

local function getTargetList()
	local list = {}

	for _, player in playersService:GetPlayers() do
		if player ~= lplr then
			list[#list + 1] = player.DisplayName..' (@'..player.Name..')'
		end
	end

	table.sort(list, function(a, b)
		return a:lower() < b:lower()
	end)
	table.insert(list, 1, 'None')

	return list
end

local function refreshTargets()
	if Target then
		Target:Change(getTargetList())
	end
end

local function resolveTargetRoot()
	if not Target then return end

	local value = Target.Value
	if not value then
		cachedValue = nil
		cachedRoot = nil
		return
	end

	if value == cachedValue then
		if cachedRoot and cachedRoot.Parent and cachedRoot:IsDescendantOf(workspace) then
			return cachedRoot
		end
		cachedRoot = nil
	end

	cachedValue = value

	local name = value:match('@(.+)%)$')
	if not name then return end

	local player = playersService:FindFirstChild(name)
	if not player or player == lplr then return end

	local character = player.Character
	local targetRoot = character and character:FindFirstChild('HumanoidRootPart')

	if targetRoot and targetRoot:IsA('BasePart') and targetRoot:IsDescendantOf(workspace) then
		cachedRoot = targetRoot
		return targetRoot
	end
end

local function syncRepRoot()
	if typeof(setHidden) ~= 'function' or not entitylib or not entitylib.isAlive then
		if rootPart then restoreRoot() end
		return
	end

	local character = entitylib.character
	local root = character and character.RootPart
	if not root or not root.Parent then
		if rootPart then restoreRoot() end
		return
	end

	local targetRoot = resolveTargetRoot()
	if not targetRoot then
		if rootPart then restoreRoot() end
		return
	end

	if rootPart ~= root then
		restoreRoot()
		rootPart = root
		originalRepPart = readHidden(root, 'PhysicsRepRootPart')
		originalRepRef = readHidden(root, 'PhysicsRepRootRef')
	end

	local hasHandleLibrary = typeof(handleLibrary) == 'table' and typeof(handleLibrary.new) == 'function'

	if repRootPart ~= targetRoot or (hasHandleLibrary and repHandle == nil) then
		local handle

		if hasHandleLibrary then
			local ok, value = pcall(handleLibrary.new, targetRoot)
			if ok and value then handle = value end
		end

		repHandle = handle
		repRootPart = (repHandle or not hasHandleLibrary) and targetRoot or nil
		appliedRef = nil
		appliedPart = nil
	end

	if repHandle and (appliedRoot ~= root or appliedRef ~= repHandle) then
		local ok = pcall(setHidden, root, 'PhysicsRepRootRef', repHandle)
		if ok then appliedRef = repHandle end
	end

	if appliedRoot ~= root or appliedPart ~= targetRoot then
		local ok = pcall(setHidden, root, 'PhysicsRepRootPart', targetRoot)
		if ok then appliedPart = targetRoot end
	end

	appliedRoot = root
end

local function teleport()
	enforcePlatformStand()

	if not entitylib or not entitylib.isAlive then return end

	local character = entitylib.character
	local root = character and character.RootPart
	if not root or not root.Parent then return end

	local targetRoot = resolveTargetRoot()
	if not targetRoot then return end

	root.CFrame = targetRoot.CFrame
	root.AssemblyLinearVelocity = Vector3.zero
end

local wheelParts = {}
local wheelFolder
local wheelScanTime = 0
local wheelAppliedRoot
local wheelOriginals = {}

local function applyWheelRep(part, root)
	if typeof(setHidden) ~= 'function' then return end

	local original = wheelOriginals[part]
	if not original then
		original = {
			Part = readHidden(part, 'PhysicsRepRootPart'),
			Ref = readHidden(part, 'PhysicsRepRootRef')
		}
		wheelOriginals[part] = original
	end

	pcall(setHidden, part, 'PhysicsRepRootPart', root)

	if typeof(handleLibrary) == 'table' and typeof(handleLibrary.new) == 'function' then
		local ok, ref = pcall(handleLibrary.new, root)
		if ok and ref then
			pcall(setHidden, part, 'PhysicsRepRootRef', ref)
		end
	end
end

local function restoreWheels()
	for part, original in wheelOriginals do
		if part.Parent and typeof(setHidden) == 'function' then
			pcall(setHidden, part, 'PhysicsRepRootPart', original.Part)
			pcall(setHidden, part, 'PhysicsRepRootRef', original.Ref)
		end
	end

	table.clear(wheelOriginals)
	table.clear(wheelParts)
	wheelFolder = nil
	wheelAppliedRoot = nil
	wheelScanTime = 0
end

local function scanWheels(root)
	wheelScanTime = os.clock() + 1

	local container = workspace:FindFirstChild('CarContainer')
	if not container then return end

	local nearest, nearestDistance

	for _, car in container:GetChildren() do
		if car:IsA('Model') then
			local wheels = car:FindFirstChild('Wheels')
			if wheels then
				local distance = (car:GetPivot().Position - root.Position).Magnitude
				if not nearestDistance or distance < nearestDistance then
					nearest, nearestDistance = wheels, distance
				end
			end
		end
	end

	table.clear(wheelParts)
	if nearest then
		for _, part in nearest:GetDescendants() do
			if part:IsA('BasePart') then
				wheelParts[#wheelParts + 1] = part
			end
		end
	end

	wheelFolder = nearest
	wheelAppliedRoot = nil
end

local function teleportWheels()
	if not WheelTP.Enabled or not NoDelay.Enabled or not entitylib or not entitylib.isAlive then return end

	local character = entitylib.character
	local root = character and character.RootPart
	if not root or not root.Parent then
		if wheelFolder then restoreWheels() end
		return
	end

	if os.clock() >= wheelScanTime or not (wheelFolder and wheelFolder.Parent) then
		scanWheels(root)
	end

	if wheelAppliedRoot ~= root then
		for _, part in wheelParts do
			applyWheelRep(part, root)
		end

		wheelAppliedRoot = root
	end

	for _, part in wheelParts do
		if part.Parent then
			part.CFrame = root.CFrame
			part.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

NoDelay = vape.Categories.World:CreateModule({
	Name = 'NoDelay',
	Function = function(callback)
		if callback then
			setHidden = getgenv().sethiddenproperty
			getHidden = getgenv().gethiddenproperty
			handleLibrary = getgenv().InstanceHandle or (getrenv and getrenv().InstanceHandle)
			refreshTargets()
			enforcePlatformStand()
			NoDelay:Clean(restorePlatformStand)
			NoDelay:Clean(playersService.PlayerAdded:Connect(refreshTargets))
			NoDelay:Clean(playersService.PlayerRemoving:Connect(refreshTargets))
			NoDelay:Clean(runService.Stepped:Connect(syncRepRoot))
			NoDelay:Clean(runService.Heartbeat:Connect(teleportWheels))
			NoDelay:Clean(runService.PreSimulation:Connect(teleport))
			NoDelay:Clean(runService.RenderStepped:Connect(teleport))
		else
			restorePlatformStand()
			restoreRoot()
			restoreWheels()
		end
	end,
	Tooltip = 'no delay tp to one selected player'
})
Following = NoDelay:CreateToggle({
	Name = 'Following',
	Function = function(callback)
		if not callback then
			restorePlatformStand()
		end
	end,
	Tooltip = 'follows someone without a delay'
})
Target = NoDelay:CreateDropdown({
	Name = 'Target',
	List = getTargetList(),
	Function = function()
		cachedValue = nil
		cachedRoot = nil
	end,
	Tooltip = 'Select one player to teleport to.',
	Darker = true
})
WheelTP = NoDelay:CreateToggle({
	Name = 'Wheels',
	Function = function(callback)
		if not callback then
			restoreWheels()
		end
	end,
	Tooltip = 'tp wheels to ur rootpart'
})