local Sprint

Sprint = vape.Categories.Combat:CreateModule({
	Name = 'Sprint',
	Function = function(callback)
		if callback then
			repeat
				if not debug.getupvalue(sg.Sprint.set, 3) then
					sg.Sprint.set('key', true)
				end

				task.wait(0.05)
			until not Sprint.Enabled
		end
	end,
	Tooltip = 'Sets your sprinting to true.'
})