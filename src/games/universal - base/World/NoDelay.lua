local NoDelay
local Target
local decoy
local boundRoot
local oldPart
local oldRef
local sethidden = getgenv().sethiddenproperty
local gethidden = getgenv().gethiddenproperty
local instanceHandle = getgenv().InstanceHandle

local function startDesync()
	local character = entitylib.character
	local root = character and character.RootPart
	if not root or typeof(sethidden) ~= 'function' then return end

	decoy = Instance.new('Part')
	decoy.Name = 'NoDelayRepRoot'
	decoy.Archivable = false
	decoy.Anchored = true
	decoy.CanCollide = false
	decoy.CanQuery = false
	decoy.CanTouch = false
	decoy.Transparency = 1
	decoy.Size = Vector3.new(0.1, 0.1, 0.1)
	decoy.CFrame = root.CFrame
	decoy.Parent = workspace

	boundRoot = root

	local ok, value = pcall(gethidden, root, 'PhysicsRepRootPart')
	oldPart = ok and value or nil
	ok, value = pcall(gethidden, root, 'PhysicsRepRootRef')
	oldRef = ok and value or nil

	pcall(sethidden, root, 'PhysicsRepRootPart', decoy)

	if typeof(instanceHandle) == 'table' and typeof(instanceHandle.new) == 'function' then
		pcall(sethidden, root, 'PhysicsRepRootRef', instanceHandle.new(decoy))
	end
end

local function stopDesync()
	if decoy then
		local root = boundRoot

		if root and typeof(sethidden) == 'function' then
			pcall(sethidden, root, 'PhysicsRepRootPart', oldPart or root)

			if typeof(instanceHandle) == 'table' and typeof(instanceHandle.new) == 'function' then
				pcall(sethidden, root, 'PhysicsRepRootRef', oldRef or instanceHandle.new(root))
			end
		end

		decoy:Destroy()
		decoy = nil
	end

	oldPart = nil
	oldRef = nil
	boundRoot = nil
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

local function getTarget()
	local name = Target.Value:match('@(.+)%)$')
	if not name then return end

	for _, entity in entitylib.List do
		if entity.Player and entity.Player.Name == name and entity.Health > 0 and entity.RootPart and entity.RootPart:IsDescendantOf(workspace) then
			return entity
		end
	end
end

NoDelay = vape.Categories.World:CreateModule({
	Name = 'NoDelay',
	Function = function(callback)
		if callback then
			refreshTargets()
			NoDelay:Clean(playersService.PlayerAdded:Connect(refreshTargets))
			NoDelay:Clean(playersService.PlayerRemoving:Connect(refreshTargets))

			repeat
				local character = entitylib.character
				local root = character and character.RootPart

				if boundRoot and root ~= boundRoot then
					stopDesync()
				end

				if root and not decoy then
					startDesync()
				end

				if root then
					local target = getTarget()

					if target then
						root.CFrame = target.RootPart.CFrame
						root.AssemblyLinearVelocity = Vector3.zero
					end
				end

				task.wait()
			until not NoDelay.Enabled
		else
			stopDesync()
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
