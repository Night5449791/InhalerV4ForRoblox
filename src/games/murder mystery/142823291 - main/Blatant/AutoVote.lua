local AutoVote
local Maps
local Default

AutoVote = vape.Categories.Blatant:CreateModule({
	Name = 'AutoVote',
	Function = function(callback)
		if callback then
			local votename
			repeat
				local pads = workspace.Lobby.VotePads
				if entitylib.isAlive and entitylib.character.Humanoid.Health > 0 then
					if pads.VotePad2.VoteInfoGui.Enabled then
						local target = pads['VotePad'..Default.Value]
						for _, pad in pads:GetChildren() do
							if table.find(Maps.ListEnabled, pad.VoteInfoGui.Container.MapName.Text) then
								target = pad
								break
							end
						end

						if votename ~= target.VoteInfoGui.Container.MapName.Text then
							votename = target.VoteInfoGui.Container.MapName.Text
							notif('AutoVote', 'Voting for '..votename..'...', 20)
						end

						if (os.clock() - entitylib.character.SpawnTime) < 0.5 then
							entitylib.character.RootPart.CFrame = CFrame.new(target.Pad.Position) + Vector3.new(0, entitylib.character.HipHeight, 0)
							task.wait(0.15)
						end

						entitylib.character.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
					else
						votename = nil
					end
				end

				task.wait(0.016)
			until not AutoVote.Enabled
		end
	end,
	Tooltip = 'Automatically spam votes on certain maps'
})
Maps = AutoVote:CreateTextList({
	Name = 'Maps'
})
Default = AutoVote:CreateDropdown({
	Name = 'Default Pad',
	List = {'1', '2', '3'},
	Default = '2'
})