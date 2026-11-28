local CheatDetector
local AddTarget
local Teleport
local PingLimit
local positions = {}
local overlap = OverlapParams.new()
overlap.CollisionGroup = 'Players'
overlap.FilterDescendantsInstances = {workspace.CarContainer, workspace.Doors}
overlap.FilterType = Enum.RaycastFilterType.Exclude
local carOverlap = OverlapParams.new()
carOverlap.FilterDescendantsInstances = {workspace.CarContainer}
carOverlap.FilterType = Enum.RaycastFilterType.Include
carOverlap.MaxParts = 1

local stats = cloneref(game:GetService('Stats'))
local pingItem = stats.Network.ServerStatsItem['Data Ping']

local function isWhitelisted(plr)
	return select(1, whitelist:get(plr)) ~= 0
		or table.find(vape.Categories.Friends.ListEnabled, plr.Name) ~= nil
end

local function isExcluded(plr)
	local module = vape.Modules and vape.Modules.CheaterDetector
	if not (module and module.IsExcluded) then return false end
	return module:IsExcluded(plr)
end

local function isIgnored(plr)
	return isWhitelisted(plr) or isExcluded(plr)
end

local pingValue, pingTime = 0, 0
local function getPing()
	local now = os.clock()
	if now - pingTime < 1 then
		return pingValue
	end

	pingTime = now
	local success, value = pcall(pingItem.GetValue, pingItem)
	pingValue = success and tonumber(value) or 0
	return pingValue
end

local whiteliststates = {
	[Enum.HumanoidStateType.Running] = true,
	[Enum.HumanoidStateType.Jumping] = true,
	[Enum.HumanoidStateType.Freefall] = true,
	[Enum.HumanoidStateType.Landed] = true,
	[Enum.HumanoidStateType.FallingDown] = true,
	[Enum.HumanoidStateType.GettingUp] = true,
	[Enum.HumanoidStateType.Climbing] = true,
	[Enum.HumanoidStateType.Seated] = true,
	[Enum.HumanoidStateType.Ragdoll] = true,
	[Enum.HumanoidStateType.Dead] = true,
	[Enum.HumanoidStateType.None] = true
}

CheatDetector = vape.Categories.Utility:CreateModule({
	Name = 'CheatDetector',
	Function = function(callback)
		if callback then
			CheatDetector:Clean(vapeEvents.CheatFlagged.Event:Connect(function(plr, flagType)
				if isIgnored(plr) then return end

				notif('CheatDetector', 'This player may be cheating! ('..flagType..'): '..plr.Name, 15, 'warning')
				if AddTarget.Enabled then
					tempTargets[plr.Name] = true
				end

				local entity = entitylib.getEntity(plr)
				if entity then
					entitylib.Events.EntityUpdated:Fire(entity)
					if AddTarget.Enabled then
						entity.Target = true
					end
				end
			end))

			CheatDetector:Clean(entitylib.Events.EntityRemoved:Connect(function(entity)
				positions[entity] = nil
			end))

			repeat
				local clock = os.clock()
				local movement = getPing() <= PingLimit.Value

				for _, entity in entitylib.List do
					local player = entity.Player
					if entity.Health > 0 and player and not isIgnored(player) and not Cheats.Flagged[player.UserId] then
						local root = entity.RootPart
						local humanoid = entity.Humanoid
						local playerPos = root.Position

						local state = humanoid:GetState()
						if not whiteliststates[state] then
							Cheats:Flag(player, 'invalid state '..state.Name, 1)
						end

						if not humanoid.SeatPart then
							local last = positions[entity]

							if movement then
								local clearPath = #workspace:GetPartBoundsInRadius(playerPos, 30, carOverlap) <= 0
								if not checkPoint(entity.Head.Position, overlap) then
									Cheats:Flag(player, 'phase/noclip', 20)
								end

								local velo = root.AssemblyLinearVelocity
								if (velo * flatMask).Magnitude > 26 and clearPath then
									Cheats:Flag(player, 'speed', 20)
								end

								if last and Teleport.Enabled and ((playerPos - last[1]) * flatMask).Magnitude > 50 and clearPath then
									if player.Team ~= teams.Inmates or (clock - entity.SpawnTime) > 0.1 then
										Cheats:Flag(player, 'teleport', 1)
									end
								end

								if velo.Y > 50 then
									Cheats:Flag(player, 'highjump', 20)
								end
							end

							if not last or (clock - last[2]) > 0.2 then
								positions[entity] = {playerPos, clock}
							end
						else
							positions[entity] = {playerPos, clock}
						end
					end
				end

				task.wait(0.05)
			until not CheatDetector.Enabled
		else
			table.clear(positions)
			Cheats:Clear()
		end
	end,
	Tooltip = 'Sends alerts for any possible cheaters.'
})
AddTarget = CheatDetector:CreateToggle({
	Name = 'Temporary Target',
	Tooltip = 'Add temporary combat module priority for cheaters.',
	Default = true
})
Teleport = CheatDetector:CreateToggle({
	Name = 'Teleport',
	Tooltip = 'Detect people teleporting (EXPERIMENTAL)',
	Default = true
})
PingLimit = CheatDetector:CreateSlider({
	Name = 'Ping Limit',
	Min = 100,
	Max = 500,
	Default = 100,
	Suffix = 'ms',
	Tooltip = 'Stops the movement checks (speed, teleport, highjump, noclip) while your ping is over this, high ping makes them flag innocent players.\nHumanoid state and invalid animation detection keep running.'
})
