local AutoRejoin
local Sort

AutoRejoin = vape.Categories.Utility:CreateModule({
	Name = 'AutoRejoin',
	Function = function(callback)
		if callback then
			local rejoinCheck
			AutoRejoin:Clean(guiService.ErrorMessageChanged:Connect(function(kickStr)
				if (not rejoinCheck or guiService:GetErrorCode() ~= Enum.ConnectionError.DisconnectLuaKick) and guiService:GetErrorCode() ~= Enum.ConnectionError.DisconnectConnectionLost and not kickStr:lower():find('ban') then
					rejoinCheck = true
					serverHop(nil, Sort.Value)
				end
			end))
		end
	end,
	Tooltip = 'Automatically rejoins into a new server if you get disconnected / kicked.'
})
Sort = AutoRejoin:CreateDropdown({
	Name = 'Sort',
	List = {'Descending', 'Ascending', 'Best Ping'},
	Tooltip = 'Descending - Prefers full servers\nAscending - Prefers empty servers\nBest Ping - Prefers the lowest ping server'
})
AutoRejoin:CreateButton({
	Name = 'Rejoin Previous Server',
	Function = function()
		notif('AutoRejoin', shared.vapeserverhopprevious and 'Rejoining previous server...' or 'Cannot find previous server', 5)

		if shared.vapeserverhopprevious then
			teleportService:TeleportToPlaceInstance(game.PlaceId, shared.vapeserverhopprevious)
		end
	end
})
