-- Standalone Vape user detector. Does not require Inhaler or shared.vape.
-- Vape encodes its handshake in an AnimationId that Roblox replicates to every client.

local playersService = game:GetService('Players')
local starterGui = game:GetService('StarterGui')
local debris = game:GetService('Debris')
local localPlayer = playersService.LocalPlayer

local vapePrefix = 'http=507770677|vape|'
local identified = {}

local function showNotification(text)
	local ok = pcall(function()
		starterGui:SetCore('SendNotification', {
			Title = 'Vape Detector',
			Text = text,
			Duration = 5
		})
	end)
	if ok then return end

	local playerGui = localPlayer and localPlayer:FindFirstChild('PlayerGui')
	if not playerGui then
		local okWait, found = pcall(function()
			return localPlayer:WaitForChild('PlayerGui', 5)
		end)
		if not okWait or not found then return end
		playerGui = found
	end

	local screenGui = Instance.new('ScreenGui')
	screenGui.Name = 'VapeDetectorNotification'
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 2147483647
	screenGui.Parent = playerGui

	local label = Instance.new('TextLabel')
	label.BackgroundColor3 = Color3.new(0, 0, 0)
	label.BackgroundTransparency = 0.3
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBold
	label.Position = UDim2.new(0.5, -160, 0, 20)
	label.Size = UDim2.new(0, 320, 0, 44)
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = 16
	label.TextWrapped = true
	label.Active = false
	label.Selectable = false
	label.Parent = screenGui

	debris:AddItem(screenGui, 5)
end

local function watchCharacter(player, character)
	if not character then return end
	if player == localPlayer or identified[player.UserId] then return end

	local humanoid = character:FindFirstChildOfClass('Humanoid') or character:WaitForChild('Humanoid', 10)
	if not humanoid then return end

	local animator = humanoid:FindFirstChildOfClass('Animator')
		or humanoid:WaitForChild('Animator', workspace.StreamingEnabled and math.huge or 10)
	if not animator then return end

	animator.AnimationPlayed:Connect(function(track)
		local animation = track.Animation
		local id = animation and animation.AnimationId or ''
		if id:sub(1, #vapePrefix) ~= vapePrefix then return end

		local data = id:sub(#vapePrefix + 1, #id):split('|')
		if data[1] ~= 'using' or identified[player.UserId] then return end

		identified[player.UserId] = true
		showNotification(player.Name..' is using Vape')
	end)
end

local function watchPlayer(player)
	if player == localPlayer then return end

	player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

for _, player in playersService:GetPlayers() do
	watchPlayer(player)
end
playersService.PlayerAdded:Connect(watchPlayer)

while true do
	task.wait(1)
end
