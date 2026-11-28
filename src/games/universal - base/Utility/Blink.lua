local Blink
local Type
local Fake
local AutoSend
local AutoSendLength
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder
local Anchor = Instance.new('Part')
Anchor.Name = 'BlinkFakeAnchor'
Anchor.Anchored = true
Anchor.CanCollide = false
Anchor.CanQuery = false
Anchor.CanTouch = false
Anchor.Transparency = 1
Anchor.Size = Vector3.new(1, 1, 1)
Anchor.Parent = Folder
local anchorParented = false
local oldphys, oldsend
local boxes = {}
local whitelist = {
	Head = true,
	Torso = true,
	UpperTorso = true,
	LowerTorso = true,
	['Left Arm'] = true,
	['Right Arm'] = true,
	['Left Leg'] = true,
	['Right Leg'] = true,
	LeftUpperArm = true,
	RightUpperArm = true,
	LeftLowerArm = true,
	RightLowerArm = true,
	LeftHand = true,
	RightHand = true,
	LeftUpperLeg = true,
	RightUpperLeg = true,
	LeftLowerLeg = true,
	RightLowerLeg = true,
	LeftFoot = true,
	RightFoot = true
}

local function clearBoxes()
	for name, box in boxes do
		box:Destroy()
		boxes[name] = nil
	end

	if anchorParented and Anchor.Parent then
		Anchor.Parent = nil
		anchorParented = false
	end
end

local function updateBoxes()
	if not (Fake.Enabled and Blink.Enabled and entitylib.isAlive) then
		clearBoxes()
		return
	end

	if not anchorParented then
		Anchor.Parent = Folder
		anchorParented = true
	end

	local character = entitylib.character.Character
	for _, part in character:GetChildren() do
		local partName = part.Name
		if part:IsA('BasePart') and whitelist[partName] then
			local box = boxes[partName]
			if not box then
				box = Instance.new(partName == 'Head' and 'SphereHandleAdornment' or 'BoxHandleAdornment')
				if partName == 'Head' then
					box.Radius = 0.75
				else
					box.Size = part.Size
				end

				box.AlwaysOnTop = true
				box.Adornee = Anchor
				box.ZIndex = 10
				box.Transparency = 0.5
				box.Parent = Folder
				boxes[partName] = box
			end

			box.CFrame = part.CFrame
		end
	end
end

Blink = vape.Categories.Utility:CreateModule({
	Name = 'Blink',
	Function = function(callback)
		if callback then
			updateBoxes()
			local teleported
			local timetaken = os.clock()
			Blink:Clean(lplr.OnTeleport:Connect(function()
				setfflag('PhysicsSenderMaxBandwidthBps', '38760')
				setfflag('DataSenderRate', '60')
				teleported = true
			end))

			repeat
				local clock = os.clock()
				local physicsrate, senderrate = '0', Type.Value == 'All' and '-1' or '60'
				if AutoSend.Enabled and (clock - timetaken) > AutoSendLength.Value then
					updateBoxes()
					physicsrate, senderrate = '38760', '60'
					timetaken = clock
				end

				if physicsrate ~= oldphys or senderrate ~= oldsend then
					setfflag('PhysicsSenderMaxBandwidthBps', physicsrate)
					setfflag('DataSenderRate', senderrate)
					oldphys, oldsend = physicsrate, senderrate
				end

				task.wait(physicsrate == '38760' and 0.1 or 0.03)
			until (not Blink.Enabled and not teleported)
		else
			if setfflag then
				setfflag('PhysicsSenderMaxBandwidthBps', '38760')
				setfflag('DataSenderRate', '60')
			end

			oldphys, oldsend = nil, nil
			clearBoxes()
		end
	end,
	Tooltip = 'Chokes packets until disabled.'
})
Type = Blink:CreateDropdown({
	Name = 'Type',
	List = {'Movement Only', 'All'},
	Tooltip = 'Movement Only - Only chokes movement packets\nAll - Chokes remotes & movement'
})
Fake = Blink:CreateToggle({
	Name = 'Spawn fake',
	Function = function(callback)
		if callback then
			updateBoxes()
			Fake.Connection = entitylib.Events.LocalAdded:Connect(updateBoxes)
			vape:Clean(Fake.Connection)
		else
			if Fake.Connection then
				Fake.Connection:Disconnect()
				Fake.Connection = nil
			end

			updateBoxes()
		end
	end,
	Tooltip = 'Spawns chams from where you started/are on the servers side.'
})
AutoSend = Blink:CreateToggle({
	Name = 'Auto send',
	Function = function(callback)
		AutoSendLength.Object.Visible = callback
	end,
	Tooltip = 'Automatically sends packets after the designated time limit has passed'
})
AutoSendLength = Blink:CreateSlider({
	Name = 'Send threshold',
	Min = 0,
	Max = 1,
	Decimal = 100,
	Darker = true,
	Visible = false,
	Tooltip = 'Allows you to choke your packets for a custom set time limit.\nAfter the time limit has passed, all packets will be sent.',
	Suffix = function(val)
		return val == 1 and 'second' or 'seconds'
	end
})