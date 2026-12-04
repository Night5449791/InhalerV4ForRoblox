local NoDelay
local Target
local boundRoot
local oldPart
local oldRef
local sethidden = getgenv().sethiddenproperty
local gethidden = getgenv().gethiddenproperty
local instanceHandle = getgenv().InstanceHandle or (getrenv and getrenv().InstanceHandle)

local function clearDesync()
	if boundRoot and typeof(sethidden) == 'function' then
		pcall(sethidden, boundRoot, 'PhysicsRepRootPart', oldPart or boundRoot)

		if typeof(instanceHandle) == 'table' and typeof(instanceHandle.new) == 'function' then
			pcall(sethidden, boundRoot, 'PhysicsRepRootRef', oldRef or instanceHandle.new(boundRoot))
		end
	end

	boundRoot = nil
	oldPart = nil
	oldRef = nil
end

local function getTargetList()
	local list = {'None'}

	for _, plr in playersService:GetPlayers() do
		if plr ~= lplr then
			table.insert(list, plr.DisplayName..' (@'..plr.Name..')')
		end
	end

	return list
end

local function refreshTargets()
	Target:Change(getTargetList())
end

local function getTargetRoot()
	local name = Target.Value:match('@(.+)%)$')
	if not name then return end

	local player = playersService:FindFirstChild(name)
	local character = player and player.Character
	return character and character:FindFirstChild('HumanoidRootPart')
end

local function setRepRoot()
	local character = entitylib.character
	local root = character and character.RootPart
	local targetRoot = getTargetRoot()

	if not root or not targetRoot or typeof(sethidden) ~= 'function' then
		if boundRoot then clearDesync() end
		return
	end

	if boundRoot ~= root then
		clearDesync()
		boundRoot = root

		local ok, value = pcall(gethidden, root, 'PhysicsRepRootPart')
		oldPart = ok and value or nil
		ok, value = pcall(gethidden, root, 'PhysicsRepRootRef')
		oldRef = ok and value or nil
	end

	pcall(sethidden, root, 'PhysicsRepRootPart', targetRoot)

	if typeof(instanceHandle) == 'table' and typeof(instanceHandle.new) == 'function' then
		pcall(sethidden, root, 'PhysicsRepRootRef', instanceHandle.new(targetRoot))
	end
end

local function teleport()
	local character = entitylib.character
	local root = character and character.RootPart
	local targetRoot = getTargetRoot()

	if root and targetRoot then
		root.CFrame = targetRoot.CFrame
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

NoDelay = vape.Categories.World:CreateModule({
	Name = 'NoDelay',
	Function = function(callback)
		if callback then
			refreshTargets()
			NoDelay:Clean(playersService.PlayerAdded:Connect(refreshTargets))
			NoDelay:Clean(playersService.PlayerRemoving:Connect(refreshTargets))
			NoDelay:Clean(runService.Stepped:Connect(setRepRoot))
			NoDelay:Clean(runService.PreSimulation:Connect(teleport))
			NoDelay:Clean(runService.RenderStepped:Connect(teleport))
		else
			clearDesync()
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
