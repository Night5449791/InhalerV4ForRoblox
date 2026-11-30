local AnticheatBypass

AnticheatBypass = vape.Categories.Utility:CreateModule({
	Name = 'Anticheat Bypass',
	Function = function(callback)
		if callback then
			if typeof(getactorthreads) ~= 'function' then return end
			local ok, threads = pcall(getactorthreads)
			if not ok or type(threads) ~= 'table' then return end

			for _, thread in threads do
				pcall(task.cancel, thread)
			end
		end
	end,
	Tooltip = 'Cancels the actor threads used by the game anticheat. Can crash the game and cannot be undone, use only if needed'
})
