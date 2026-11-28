local AutoRejoin

AutoRejoin = vape.Categories.Utility:CreateModule({
	Name = 'AutoRejoin',
	Function = function(callback)
		if callback then
			local rejoinCheck
			AutoRejoin:Clean(guiService.ErrorMessageChanged:Connect(function(str)
				local lowered = str:lower()
				local errorCode = guiService:GetErrorCode()
				if (lowered:find('anomalous behavior detected') or not rejoinCheck or errorCode ~= Enum.ConnectionError.DisconnectLuaKick) and errorCode ~= Enum.ConnectionError.DisconnectConnectionLost and not lowered:find('ban') then
					rejoinCheck = true

					if playersService.NumPlayers > 1 then
						teleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId)
					else
						teleportService:Teleport(game.PlaceId)
					end
				end
			end))
		end
	end,
	Tooltip = 'Force rejoins the same server if you get disconnected / kicked'
})
