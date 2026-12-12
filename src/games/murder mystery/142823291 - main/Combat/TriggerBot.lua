local TriggerBot
local Targets
local rayCheck = RaycastParams.new()

local function getTriggerBotTarget()
	rayCheck.FilterDescendantsInstances = {lplr.Character, gameCamera}
	local pos = inputService:GetMouseLocation()
	local nray = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
	local ray = workspace:Raycast(nray.Origin, nray.Direction * 300, rayCheck)

	if ray and ray.Instance then
		for _, entity in entitylib.List do
			if entity.Targetable and entity.Character and (Targets.Players.Enabled and entity.Player or Targets.NPCs.Enabled and entity.NPC) then
				if ray.Instance:IsDescendantOf(entity.Character) then
					return entitylib.isVulnerable(entity) and entity
				end
			end
		end
	end
end

TriggerBot = vape.Categories.Combat:CreateModule({
	Name = 'TriggerBot',
	Function = function(callback)
		if callback then
			repeat
				local tool = getTool()
				if tool and tool.Name == 'Gun' and getTriggerBotTarget() then
					tool:Activate()
					task.wait(0.03)
				end

				task.wait()
			until not TriggerBot.Enabled
		end
	end,
	Tooltip = 'Shoots people that enter your crosshair'
})
Targets = TriggerBot:CreateTargets({
	Players = true,
	NPCs = true
})