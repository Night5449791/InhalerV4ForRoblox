local ActionModifications
local Instant
local NoMash
local NoWall
local old, oldindex
local await, awaitmash
local blacklist = {
	['Break In'] = true,
	['Place TNT'] = true
}

ActionModifications = vape.Categories.Utility:CreateModule({
	Name = 'ActionModifications',
	Function = function(callback)
		if callback then
			if Instant.Enabled or NoMash.Enabled then
				old = hookfunction(jb.CircleAction.Press, function(...)
					local action = jb.CircleAction.Spec
					if action then
						if Instant.Enabled and action.Timed and not (action.ReleaseCallback or action.ShouldArrest or action.ShouldBreakout or action.ShouldHotwire or blacklist[action.Name] or await) then
							action.Timed = false
							await = task.defer(function()
								action.Timed = true
								await = nil
							end)
						end

						if NoMash.Enabled and action.Mash and not awaitmash then
							action.Mash = false
							awaitmash = task.defer(function()
								action.Mash = true
								awaitmash = nil
							end)
						end
					end

					return old(...)
				end)
			end

			if NoWall.Enabled then
				oldindex = debug.getupvalue(jb.UI.CircleAction.UpdateLogic, 1)
				debug.setconstant(oldindex, 54, 'Part')
			end
		else
			if old then
				restorefunction(jb.CircleAction.Press)
				old = nil
			end

			if oldindex then
				debug.setconstant(oldindex, 54, 'NoRay')
				oldindex = nil
			end
		end
	end,
	Tooltip = 'Allows you to modify certain properties of actions.'
})
Instant = ActionModifications:CreateToggle({
	Name = 'Instant',
	Function = function()
		if ActionModifications.Enabled then
			ActionModifications:Toggle()
			ActionModifications:Toggle()
		end
	end,
	Tooltip = 'Allows you to instantly complete certain circle actions.',
	Default = true
})
NoMash = ActionModifications:CreateToggle({
	Name = 'No Mash',
	Function = function()
		if ActionModifications.Enabled then
			ActionModifications:Toggle()
			ActionModifications:Toggle()
		end
	end,
	Tooltip = 'Allows you to instantly complete mash based circle actions.',
	Default = true
})
NoWall = ActionModifications:CreateToggle({
	Name = 'No wallcheck',
	Function = function()
		if ActionModifications.Enabled then
			ActionModifications:Toggle()
			ActionModifications:Toggle()
		end
	end,
	Tooltip = 'Allows you to interact with all circle actions through walls.',
	Default = true
})