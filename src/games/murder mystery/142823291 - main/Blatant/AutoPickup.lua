local AutoPickup
local thread

local function Pickup(drop)
	if thread then
		task.cancel(thread)
	end

	thread = task.spawn(function()
		repeat
			firetouchinterest(entitylib.character.RootPart, drop, 1)
			firetouchinterest(entitylib.character.RootPart, drop, 0)
			task.wait()
		until not drop:IsDescendantOf(workspace)

		thread = nil
	end)
end

AutoPickup = vape.Categories.Blatant:CreateModule({
	Name = 'AutoPickup',
	Function = function(callback)
		if callback then
			AutoPickup:Clean(collectionService:GetInstanceAddedSignal('GunDrop'):Connect(Pickup))
			for _, drop in collectionService:GetTagged('GunDrop') do
				task.spawn(Pickup, drop)
			end
		else
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end
	end,
	Tooltip = 'Automatically pickup dropped guns.'
})