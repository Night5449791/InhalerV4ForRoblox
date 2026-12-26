local SilentAim
local old

local function Hook(...)
	local res = table.pack(old(...))
	local entity = entitylib.EntityPosition({
		Part = 'RootPart',
		Range = 25,
		Players = true,
		Origin = res[1]
	})

	if entity then
		local cmag, closest = 9999, entity.RootPart.Position
		for _, part in entity.Character:GetChildren() do
			if part:IsA('BasePart') then
				local pos = part:GetClosestPointOnSurface(res[1])
				local mag = (pos - res[1]).Magnitude
				if mag < cmag then
					closest, cmag = pos, mag
				end
			end
		end

		targetinfo.Targets[entity] = os.clock() + 1
		res[2] = CFrame.lookAt(res[1], closest).LookVector * res[2].Magnitude
	end

	return unpack(res, 1, res.n)
end

SilentAura = vape.Categories.Combat:CreateModule({
	Name = 'SilentAura',
	Function = function(callback)
		if callback then
			old = hookfunction(sg.CameraController.aim, function(...)
				return Hook(...)
			end)
		else
			if old then
				restorefunction(sg.CameraController.aim)
				old = nil
			end
		end
	end,
	Tooltip = 'silly'
})