local AntiKick

AntiKick = vape.Categories.Utility:CreateModule({
	Name = 'AntiKick',
	Function = function(callback)
		if callback then
			if not setsimulationradius then
				AntiKick:Toggle()
				notif('AntiKick', 'missing setsimulationradius', 10, 'warning')
				return
			end

			repeat
				setsimulationradius(0)
				task.wait()
			until not AntiKick.Enabled
		end
	end,
	Tooltip = 'Prevent people from kicking you using the animation method.'
})