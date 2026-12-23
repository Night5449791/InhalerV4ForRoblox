local AutoStomp

AutoStomp = vape.Categories.Blatant:CreateModule({
	Name = 'AutoStomp',
	Function = function(callback)
		if callback then
			repeat
				local root = sentence.root(lplr)

				if root then
					local range = 6
					local origin = root.Position

					for _, plr in playersService:GetPlayers() do
						if plr == lplr or not sentence.isDowned(plr) then continue end

						local other = sentence.root(plr)
						if other and (other.Position - origin).Magnitude <= range then
							sentence.fire('CarryStompEvent', 'EPress')
							break
						end
					end
				end

				task.wait(0.1)
			until not AutoStomp.Enabled or vape.Loaded == nil
		end
	end,
	Tooltip = 'Presses the stomp key on downed players in range'
})