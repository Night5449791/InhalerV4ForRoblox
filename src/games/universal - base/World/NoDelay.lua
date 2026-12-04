local NoDelay
local Target
local rootPart
local repRootPart
local repHandle
local originalRepPart
local originalRepRef
local setHidden = getgenv().sethiddenproperty
local getHidden = getgenv().gethiddenproperty
local handleLibrary = getgenv().InstanceHandle or (getrenv and getrenv().InstanceHandle)

local function readHidden(part, property)
	if typeof(getHidden) ~= 'function' then return end

	local ok, value = pcall(getHidden, part, property)
	return ok and value or nil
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
	if not value then return end

	local name = value:match('@(.+)%)$')
	if not name then return end

	local player = playersService:FindFirstChild(name)
	if not player or player == lplr then return end

	local character = player.Character
	local targetRoot = character and character:FindFirstChild('HumanoidRootPart')

	if targetRoot and targetRoot:IsA('BasePart') and targetRoot:IsDescendantOf(workspace) then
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

	if repRootPart ~= targetRoot then
		repRootPart = targetRoot
		repHandle = nil

		if typeof(handleLibrary) == 'table' and typeof(handleLibrary.new) == 'function' then
			local ok, handle = pcall(handleLibrary.new, targetRoot)
			repHandle = ok and handle or nil
		end
	end

	if repHandle then
		pcall(setHidden, root, 'PhysicsRepRootRef', repHandle)
	end

	pcall(setHidden, root, 'PhysicsRepRootPart', targetRoot)
end

local function teleport()
	if not entitylib or not entitylib.isAlive then return end

	local character = entitylib.character
	local root = character and character.RootPart
	if not root or not root.Parent then return end

	local targetRoot = resolveTargetRoot()
	if not targetRoot then return end

	root.CFrame = targetRoot.CFrame
	root.AssemblyLinearVelocity = Vector3.zero
end

NoDelay = vape.Categories.World:CreateModule({
	Name = 'NoDelay',
	Function = function(callback)
		if callback then
			refreshTargets()
			NoDelay:Clean(playersService.PlayerAdded:Connect(refreshTargets))
			NoDelay:Clean(playersService.PlayerRemoving:Connect(refreshTargets))
			NoDelay:Clean(runService.Stepped:Connect(syncRepRoot))
			NoDelay:Clean(runService.PreSimulation:Connect(teleport))
			NoDelay:Clean(runService.RenderStepped:Connect(teleport))
		else
			restoreRoot()
		end
	end,
	Tooltip = 'no delay tp to one selected player'
})
Target = NoDelay:CreateDropdown({
	Name = 'Target',
	List = getTargetList(),
	Tooltip = 'Select one player to teleport to.',
	Darker = true
})
