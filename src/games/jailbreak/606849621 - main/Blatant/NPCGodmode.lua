local NPCGodmode
local old

NPCGodmode = vape.Categories.Blatant:CreateModule({
	Name = 'NPCGodmode',
	Function = function(callback)
		if callback then
			old = hookfunction(jb.GunController.Shoot, function(...)
				local self = ...
				if self.SimulateLocal then
					return true
				end

				return old(...)
			end)
		else
			if old then
				restorefunction(jb.GunController.Shoot)
				old = nil
			end
		end
	end,
	Tooltip = 'Prevent NPC bullets from hitting you.'
})