local Reach
local Expand
local current
local modified = {}

local function restore()
	for handle, size in modified do
		if handle.Parent then
			handle.Size = size
		end
	end
	table.clear(modified)
	current = nil
end

local function getHandle()
	local character = lplr.Character
	if not character then return end

	for _, tool in character:GetChildren() do
		if tool:IsA('Tool') then
			local handle = tool:FindFirstChild('Handle')
			if handle and handle:IsA('BasePart') then
				return handle
			end
		end
	end
end

Reach = vape.Categories.Combat:CreateModule({
	Name = 'Reach',
	Function = function(callback)
		if callback then
			repeat
				local handle = getHandle()
				if handle ~= current then
					restore()
					current = handle
				end
				if handle then
					if not modified[handle] then
						modified[handle] = handle.Size
					end
					local size = modified[handle] + Vector3.new(Expand.Value, Expand.Value, Expand.Value)
					if handle.Size ~= size then
						handle.Size = size
					end
				end
				task.wait(0.1)
			until not Reach.Enabled
		else
			restore()
		end
	end,
	Tooltip = 'Expands the equipped sword handle hitbox. Server-side swing validation may still reject long hits'
})
Expand = Reach:CreateSlider({
	Name = 'Expand',
	Min = 0,
	Max = 8,
	Default = 2,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end
})
Reach:Clean(restore)
