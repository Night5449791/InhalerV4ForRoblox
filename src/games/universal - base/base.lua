local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		vape:CreateNotification('Vape', 'Failed to load : '..err, 30, 'alert')
	end
	return res
end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local function downloadFile(path, func)
	if not isfile(path) then
		local suc, res = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/Night5449791/InhalerCompiled/'..readfile('InhalerV4/profiles/commit.txt')..'/'..select(1, path:gsub('InhalerV4/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--This watermark is used to delete the file if its cached, remove it to make the file persist after inhaler updates.\n'..res
		end
		writefile(path, res)
	end
	return (func or readfile)(path)
end
local run = function(func)
	func()
end
local queue_on_teleport = queue_on_teleport or function() end
local cloneref = cloneref or function(obj)
	return obj
end

local playersService = cloneref(game:GetService('Players'))
local replicatedStorage = cloneref(game:GetService('ReplicatedStorage'))
local runService = cloneref(game:GetService('RunService'))
local inputService = cloneref(game:GetService('UserInputService'))
local tweenService = cloneref(game:GetService('TweenService'))
local lightingService = cloneref(game:GetService('Lighting'))
local marketplaceService = cloneref(game:GetService('MarketplaceService'))
local proxService = cloneref(game:GetService('ProximityPromptService'))
local teleportService = cloneref(game:GetService('TeleportService'))
local httpService = cloneref(game:GetService('HttpService'))
local guiService = cloneref(game:GetService('GuiService'))
local groupService = cloneref(game:GetService('GroupService'))
local textChatService = cloneref(game:GetService('TextChatService'))
local contextService = cloneref(game:GetService('ContextActionService'))
local collectionService = cloneref(game:GetService('CollectionService'))
local assetService = cloneref(game:GetService('AssetService'))
local coreGui = cloneref(game:GetService('CoreGui'))
local stats = cloneref(game:GetService('Stats'))

local gameCamera = cloneref(workspace.CurrentCamera or workspace:FindFirstChildWhichIsA('Camera') or Instance.new('Camera'))
local lplr = playersService.LocalPlayer

local vape = shared.vape
local tween = vape.Libraries.tween
local targetinfo = vape.Libraries.targetinfo
local getfontbounds = vape.Libraries.getfontbounds
local getvapeasset = vape.Libraries.getvapeasset

local TargetStrafeVector, SpiderShift, WaypointFolder
local Spider = {Enabled = false}
local Phase = {Enabled = false}

local function addBlur(parent)
	local blur = Instance.new('ImageLabel')
	blur.Name = 'Blur'
	blur.Size = UDim2.new(1, 89, 1, 52)
	blur.Position = UDim2.fromOffset(-48, -31)
	blur.BackgroundTransparency = 1
	blur.Image = getvapeasset('InhalerV4/assets/new/blur.png')
	blur.ScaleType = Enum.ScaleType.Slice
	blur.SliceCenter = Rect.new(52, 31, 261, 502)
	blur.Parent = parent
	return blur
end

local function calculateMoveVector(vec)
	local c, s
	local _, _, _, R00, R01, R02, _, _, R12, _, _, R22 = gameCamera.CFrame:GetComponents()
	if R12 < 1 and R12 > -1 then
		c = R22
		s = R02
	else
		c = R00
		s = -R01 * math.sign(R12)
	end
	vec = Vector3.new((c * vec.X + s * vec.Z), 0, (c * vec.Z - s * vec.X)) / math.sqrt(c * c + s * s)
	return vec.Unit == vec.Unit and vec.Unit or Vector3.zero
end

local function isFriend(plr, recolor)
	if vape.Categories.Friends.Options['Use friends'].Enabled then
		local friend = table.find(vape.Categories.Friends.ListEnabled, plr.Name) and true
		if recolor then
			friend = friend and vape.Categories.Friends.Options['Recolor visuals'].Enabled
		end
		return friend
	end
	return nil
end

local function isTarget(plr)
	return table.find(vape.Categories.Targets.ListEnabled, plr.Name) and true
end

local function canClick()
	local pos = (inputService:GetMouseLocation() - guiService:GetGuiInset())

	if gethui and gethui():IsA('BasePlayerGui') then
		for _, obj in gethui():GetGuiObjectsAtPosition(pos.X, pos.Y) do
			local holder = obj:FindFirstAncestorOfClass('ScreenGui')
			if obj.Active and obj.Visible and holder and holder.Enabled then
				return false
			end
		end
	end

	for _, obj in coreGui:GetGuiObjectsAtPosition(pos.X, pos.Y) do
		local holder = obj:FindFirstAncestorOfClass('ScreenGui')
		if obj.Active and obj.Visible and holder and holder.Enabled then
			return false
		end
	end

	for _, obj in lplr.PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y) do
		local holder = obj:FindFirstAncestorOfClass('ScreenGui')
		if obj.Active and obj.Visible and holder and holder.Enabled then
			return false
		end
	end

	return (not vape.gui.ScaledGui.ClickGui.Visible) and (not inputService:GetFocusedTextBox())
end

local function getTableSize(tab)
	local ind = 0
	for _ in tab do ind += 1 end
	return ind
end

local function getTool()
	return lplr.Character and lplr.Character:FindFirstChildWhichIsA('Tool', true) or nil
end

local function notif(...)
	return vape:CreateNotification(...)
end

local function removeTags(str)
	str = str:gsub('<br%s*/>', '\n')
	return (str:gsub('<[^<>]->', ''))
end

local visited, attempted, tpSwitch = {}, {}, false
local cacheExpire, cache = os.clock()
local function serverHop(pointer, filter)
	visited = shared.vapeserverhoplist and shared.vapeserverhoplist:split('/') or {}
	if not table.find(visited, game.JobId) then
		table.insert(visited, game.JobId)
	end

	if not pointer then
		notif('Inhaler', 'Searching for an available server.', 2)
	end

	if filter == 'Best Ping' then
		local best, bestPing, nextPointer = nil, nil, pointer

		for _ = 1, 5 do
			local success, httpdata = pcall(function()
				return game:HttpGet('https://games.roblox.com/v1/games/'..game.PlaceId..'/servers/Public?sortOrder=1&excludeFullGames=true&limit=100'..(nextPointer and '&cursor='..nextPointer or ''))
			end)

			local data = success and httpService:JSONDecode(httpdata) or nil
			if not data or not data.data then
				notif('Inhaler', 'Failed to grab servers. ('..(data and data.errors and data.errors[1] and data.errors[1].message or 'no data')..')', 5, 'warning')
				return
			end

			for _, v in data.data do
				local ping = tonumber(v.ping)
				if ping and (not bestPing or ping < bestPing) and tonumber(v.playing) < playersService.MaxPlayers and not table.find(visited, v.id) and not table.find(attempted, v.id) then
					best, bestPing = v.id, ping
				end
			end

			nextPointer = data.nextPageCursor
			if not nextPointer then break end
		end

		if best then
			table.insert(attempted, best)
			notif('Inhaler', 'Found! Teleporting to a '..bestPing..'ms server.', 5)
			teleportService:TeleportToPlaceInstance(game.PlaceId, best)
		else
			notif('Inhaler', 'Failed to find an available server.', 5, 'warning')
		end
		return
	end

	local success, httpdata = pcall(function()
		return cacheExpire < os.clock() and game:HttpGet('https://games.roblox.com/v1/games/'..game.PlaceId..'/servers/Public?sortOrder='..(filter == 'Ascending' and 1 or 2)..'&excludeFullGames=true&limit=100'..(pointer and '&cursor='..pointer or '')) or cache
	end)

	local data = success and httpService:JSONDecode(httpdata) or nil
	if data and data.data then
		for _, v in data.data do
			if tonumber(v.playing) < playersService.MaxPlayers and not table.find(visited, v.id) and not table.find(attempted, v.id) then
				cacheExpire, cache = os.clock() + 60, httpdata
				table.insert(attempted, v.id)

				notif('Inhaler', 'Found! Teleporting.', 5)
				teleportService:TeleportToPlaceInstance(game.PlaceId, v.id)
				return
			end
		end

		if data.nextPageCursor then
			serverHop(data.nextPageCursor, filter)
		else
			notif('Inhaler', 'Failed to find an available server.', 5, 'warning')
		end
	else
		notif('Inhaler', 'Failed to grab servers. ('..(data and data.errors[1].message or 'no data')..')', 5, 'warning')
	end
end

vape:Clean(lplr.OnTeleport:Connect(function()
	if not tpSwitch then
		tpSwitch = true
		queue_on_teleport("shared.vapeserverhoplist = '"..table.concat(visited, '/').."'\nshared.vapeserverhopprevious = '"..game.JobId.."'")
	end
end))

local frictionTable, oldfrict, entitylib = {}, {}
local function updateVelocity()
	if getTableSize(frictionTable) > 0 then
		if entitylib.isAlive then
			for _, part in entitylib.character.Character:GetChildren() do
				if part:IsA('BasePart') and part.Name ~= 'HumanoidRootPart' and not oldfrict[part] then
					oldfrict[part] = part.CustomPhysicalProperties or 'none'
					part.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0.2, 0.5, 1, 1)
				end
			end
		end
	else
		for part, data in oldfrict do
			part.CustomPhysicalProperties = data ~= 'none' and data or nil
		end

		table.clear(oldfrict)
	end
end

local function motorMove(target, cf)
	local part = Instance.new('Part')
	part.Anchored = true
	part.Parent = workspace
	local motor = Instance.new('Motor6D')
	motor.Part0 = target
	motor.Part1 = part
	motor.C1 = cf
	motor.Parent = part
	task.delay(0, part.Destroy, part)
end

local hash = loadstring(downloadFile('InhalerV4/libraries/hash.lua'), 'hash')()
local prediction = loadstring(downloadFile('InhalerV4/libraries/prediction.lua'), 'prediction')()
entitylib = loadstring(downloadFile('InhalerV4/libraries/entity.lua'), 'entitylibrary')()

local webhookLoaded, webhook = pcall(function()
	return loadstring(downloadFile('InhalerV4/libraries/webhook.lua'), 'webhook')()
end)

local whitelist = {
	alreadychecked = {},
	customtags = {},
	tagcallback = {},
	threads = {},
	mlist = {},
	vapeanimprefix = 'http=507770677|vape|',
	animprefix = 'http=464253784|inhaler|',
	data = {WhitelistedUsers = {}},
	announced = (function()
		local ok, value = pcall(readfile, 'InhalerV4/profiles/announcement.txt')
		return ok and type(value) == 'string' and value ~= '' and value or nil
	end)(),
	hashes = setmetatable({}, {
		__index = function(_, data)
			return hash and hash.sha512(data..'SelfReport') or ''
		end
	}),
	hooked = false,
	loaded = false,
	localprio = 0,
	said = {}
}
vape.Libraries.entity = entitylib
vape.Libraries.whitelist = whitelist
vape.Libraries.prediction = prediction
vape.Libraries.hash = hash
vape.Libraries.webhook = webhookLoaded and webhook or nil
vape.Libraries.auraanims = {
	Normal = {
		{CFrame = CFrame.new(-0.17, -0.14, -0.12) * CFrame.Angles(math.rad(-53), math.rad(50), math.rad(-64)), Time = 0.1},
		{CFrame = CFrame.new(-0.55, -0.59, -0.1) * CFrame.Angles(math.rad(-161), math.rad(54), math.rad(-6)), Time = 0.08},
		{CFrame = CFrame.new(-0.62, -0.68, -0.07) * CFrame.Angles(math.rad(-167), math.rad(47), math.rad(-1)), Time = 0.03},
		{CFrame = CFrame.new(-0.56, -0.86, 0.23) * CFrame.Angles(math.rad(-167), math.rad(49), math.rad(-1)), Time = 0.03}
	},
	Random = {},
	['Horizontal Spin'] = {
		{CFrame = CFrame.Angles(math.rad(-10), math.rad(-90), math.rad(-80)), Time = 0.12},
		{CFrame = CFrame.Angles(math.rad(-10), math.rad(180), math.rad(-80)), Time = 0.12},
		{CFrame = CFrame.Angles(math.rad(-10), math.rad(90), math.rad(-80)), Time = 0.12},
		{CFrame = CFrame.Angles(math.rad(-10), 0, math.rad(-80)), Time = 0.12}
	},
	['Vertical Spin'] = {
		{CFrame = CFrame.Angles(math.rad(-90), 0, math.rad(15)), Time = 0.12},
		{CFrame = CFrame.Angles(math.rad(180), 0, math.rad(15)), Time = 0.12},
		{CFrame = CFrame.Angles(math.rad(90), 0, math.rad(15)), Time = 0.12},
		{CFrame = CFrame.Angles(0, 0, math.rad(15)), Time = 0.12}
	},
	Exhibition = {
		{CFrame = CFrame.new(0.69, -0.7, 0.6) * CFrame.Angles(math.rad(-30), math.rad(50), math.rad(-90)), Time = 0.1},
		{CFrame = CFrame.new(0.7, -0.71, 0.59) * CFrame.Angles(math.rad(-84), math.rad(50), math.rad(-38)), Time = 0.2}
	},
	['Exhibition Old'] = {
		{CFrame = CFrame.new(0.69, -0.7, 0.6) * CFrame.Angles(math.rad(-30), math.rad(50), math.rad(-90)), Time = 0.15},
		{CFrame = CFrame.new(0.69, -0.7, 0.6) * CFrame.Angles(math.rad(-30), math.rad(50), math.rad(-90)), Time = 0.05},
		{CFrame = CFrame.new(0.7, -0.71, 0.59) * CFrame.Angles(math.rad(-84), math.rad(50), math.rad(-38)), Time = 0.1},
		{CFrame = CFrame.new(0.7, -0.71, 0.59) * CFrame.Angles(math.rad(-84), math.rad(50), math.rad(-38)), Time = 0.05},
		{CFrame = CFrame.new(0.63, -0.1, 1.37) * CFrame.Angles(math.rad(-84), math.rad(50), math.rad(-38)), Time = 0.15}
	}
}

local SpeedMethods
local SpeedMethodList = {'Velocity'}
SpeedMethods = {
	Velocity = function(options, moveDirection)
		local root = entitylib.character.RootPart
		root.AssemblyLinearVelocity = (moveDirection * options.Value.Value) + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
	end,
	Impulse = function(options, moveDirection)
		local root = entitylib.character.RootPart
		local diff = ((moveDirection * options.Value.Value) - root.AssemblyLinearVelocity) * Vector3.new(1, 0, 1)
		if diff.Magnitude > (moveDirection == Vector3.zero and 10 or 2) then
			root:ApplyImpulse(diff * root.AssemblyMass)
		end
	end,
	CFrame = function(options, moveDirection, dt)
		local root = entitylib.character.RootPart
		local dest = (moveDirection * math.max(options.Value.Value - entitylib.character.Humanoid.WalkSpeed, 0) * dt)
		if options.WallCheck.Enabled then
			options.rayCheck.FilterDescendantsInstances = {lplr.Character, gameCamera}
			options.rayCheck.CollisionGroup = root.CollisionGroup
			local ray = workspace:Raycast(root.Position, dest, options.rayCheck)
			if ray then
				dest = ((ray.Position + ray.Normal) - root.Position)
			end
		end
		root.CFrame += dest
	end,
	TP = function(options, moveDirection)
		if options.TPTiming < os.clock() then
			options.TPTiming = os.clock() + options.TPFrequency.Value
			SpeedMethods.CFrame(options, moveDirection, 1)
		end
	end,
	WalkSpeed = function(options)
		if not options.WalkSpeed then options.WalkSpeed = entitylib.character.Humanoid.WalkSpeed end
		entitylib.character.Humanoid.WalkSpeed = options.Value.Value
	end,
	Pulse = function(options, moveDirection)
		local root = entitylib.character.RootPart
		local dt = math.max(options.Value.Value - entitylib.character.Humanoid.WalkSpeed, 0)
		dt = dt * (1 - math.min((os.clock() % (options.PulseLength.Value + options.PulseDelay.Value)) / options.PulseLength.Value, 1))
		root.AssemblyLinearVelocity = (moveDirection * (entitylib.character.Humanoid.WalkSpeed + dt)) + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
	end
}

for name in SpeedMethods do
	if not table.find(SpeedMethodList, name) then
		table.insert(SpeedMethodList, name)
	end
end

run(function()
	entitylib.getUpdateConnections = function(entity)
		local hum = entity.Humanoid
		return {
			hum:GetPropertyChangedSignal('Health'),
			hum:GetPropertyChangedSignal('MaxHealth'),
			{
				Connect = function()
					entity.Friend = entity.Player and isFriend(entity.Player) or nil
					entity.Target = entity.Player and isTarget(entity.Player) or nil
					return {
						Disconnect = function() end
					}
				end
			}
		}
	end

	entitylib.targetCheck = function(entity)
		if entity.TeamCheck then
			return entity:TeamCheck()
		end
		if entity.NPC then return true end
		if isFriend(entity.Player) then return false end
		if not select(2, whitelist:get(entity.Player)) then return false end
		if vape.Settings.Modules.Options['Teams by server'].Enabled then
			if not lplr.Team then return true end
			if not entity.Player.Team then return true end
			if entity.Player.Team ~= lplr.Team then return true end
			return #entity.Player.Team:GetPlayers() == #playersService:GetPlayers()
		end
		return true
	end

	entitylib.getEntityColor = function(entity)
		entity = entity.Player
		if not (entity and vape.Settings.Modules.Options['Use team color'].Enabled) then return end
		if isFriend(entity, true) then
			return Color3.fromHSV(vape.Categories.Friends.Options['Friends color'].Hue, vape.Categories.Friends.Options['Friends color'].Sat, vape.Categories.Friends.Options['Friends color'].Value)
		end
		return tostring(entity.TeamColor) ~= 'White' and entity.TeamColor.Color or nil
	end

	vape:Clean(function()
		entitylib.kill()
		entitylib = nil
	end)
	vape:Clean(vape.Categories.Friends.Update.Event:Connect(function() entitylib.refresh() end))
	vape:Clean(vape.Categories.Targets.Update.Event:Connect(function() entitylib.refresh() end))
	vape:Clean(entitylib.Events.LocalAdded:Connect(updateVelocity))
	vape:Clean(workspace:GetPropertyChangedSignal('CurrentCamera'):Connect(function()
		gameCamera = cloneref(workspace.CurrentCamera or workspace:FindFirstChildWhichIsA('Camera') or Instance.new('Camera'))
	end))
end)

run(function()
	function whitelist:hashmatches(v, plrstr)
		if v.hash == plrstr then return true end

		local list = v.hashes
		if type(list) == 'table' then
			return table.find(list, plrstr) ~= nil
		end

		return list == plrstr
	end

	function whitelist:get(plr)
		local plrstr = self.hashes[plr.Name..plr.UserId]
		local index = self.hashIndex

		if not index then
			index = {}

			for _, v in self.data.WhitelistedUsers do
				if v.hash and index[v.hash] == nil then
					index[v.hash] = v
				end

				local list = v.hashes
				if type(list) == 'table' then
					for _, value in list do
						if value and index[value] == nil then
							index[value] = v
						end
					end
				elseif list and index[list] == nil then
					index[list] = v
				end
			end

			self.hashIndex = index
		end

		local entry = index[plrstr]

		if entry then
			return entry.level, entry.attackable or whitelist.localprio >= entry.level, entry.tags
		end

		return 0, true
	end

	function whitelist:isingame()
		for _, v in playersService:GetPlayers() do
			if self:get(v) ~= 0 then
				return true
			end
		end

		return false
	end

	function whitelist:tag(plr, text, rich)
		local plrtag, newtag = table.clone(select(3, self:get(plr)) or self.customtags[plr.Name] or {}), ''
		for _, v in self.tagcallback do
			v(plr, plrtag, rich)
		end

		if not text then
			return plrtag
		end

		for _, v in plrtag do
			newtag = newtag..(rich and v.color and '<font color="#'..v.color:ToHex()..'">['..v.text..']</font>' or '['..removeTags(v.text)..']')..' '
		end

		return newtag
	end

	function whitelist:getplayer(arg, plr)
		if arg == 'default' and self.localprio == 0 then
			return true
		end

		if arg == 'private' and self.localprio == 1 then
			return true
		end

		if (arg == 'all' or arg == 'others') and plr ~= lplr then
			return true
		end

		if arg and lplr.Name:lower():sub(1, arg:len()) == arg:lower() then
			return true
		end

		return false
	end

	local olduninject
	function whitelist:playeradded(v, joined)
		local cprio = self:get(v)
		if cprio ~= 0 then
			if self.alreadychecked[v.UserId] then return end
			self.alreadychecked[v.UserId] = true
			self:hook()

			if cprio > self.localprio then
				self:sendMessage('using', true)
			end
			--[[
			if self.localprio == 0 then
				olduninject = vape.Uninject
				vape.Uninject = function()
					notif('Inhaler', 'No escaping the private members :)', 10)
				end
			end
			]]
		end
	end

	function whitelist:process(msg, plr)
		if msg:sub(1, 1) == '.' then
			msg = ';'..msg:sub(2)
		end

		if self.localprio < self:get(plr) or plr == lplr then
			local args = msg:split(' ')
			table.remove(args, 1)

			if args[1] and args[1]:lower() == 'execute' and self.commands.execute then
				table.remove(args, 1)
				self.commands.execute(args, plr)
				return true
			end

			if self:getplayer(args[1], plr) then
				table.remove(args, 1)
				for cmd, func in self.commands do
					if msg:sub(1, cmd:len() + 1):lower() == ';'..cmd:lower() then
						func(args, plr)
						return true
					end
				end
			end
		end

		return false
	end

	function whitelist:newchat(obj, plr, skip)
		obj.PrefixText = self:tag(plr, true, true)..(obj.PrefixText or '')

		if not skip and self:process(obj.Text, plr) then
			if obj:IsA('TextChatMessageProperties') then
				obj.Text = ''
				obj.PrefixText = ''
			else
				obj.Visible = false
			end
		end
	end

	function whitelist:oldchat(func)
		local msgtable, oldchat = debug.getupvalue(func, 3)
		if typeof(msgtable) == 'table' and msgtable.CurrentChannel then
			self.oldchattable = msgtable
		end

		oldchat = hookfunction(func, function(...)
			local data = ...
			local plr = playersService:GetPlayerByUserId(data.SpeakerUserId)
			if plr then
				data.ExtraData.Tags = data.ExtraData.Tags or {}
				for _, v in self:tag(plr) do
					table.insert(data.ExtraData.Tags, {
						TagText = v.text,
						TagColor = v.color
					})
				end

				if data.Message and self:process(data.Message, plr) then
					data.Message = ''
				end
			end

			return oldchat(...)
		end)

		vape:Clean(function()
			hookfunction(func, oldchat)
		end)
	end

	function whitelist:addEntity(entity)
		if entity.Player and typeof(entity.Player) == 'Instance' then
			local plr = entity.Player
			if self.threads[entity.Character] then
				task.cancel(self.threads[entity.Character])
			end

			self.threads[entity.Character] = task.spawn(function()
				if typeof(entity.Humanoid) == 'Instance' then
					local animator = entity.Humanoid:WaitForChild('Animator', workspace.StreamingEnabled and math.huge or 10)

					if animator and animator:IsA('Animator') then
						table.insert(entity.Connections, animator.AnimationPlayed:Connect(function(track)
							local id = track.Animation.AnimationId

							local prefix = id:sub(1, #self.vapeanimprefix) == self.vapeanimprefix and self.vapeanimprefix
								or id:sub(1, #self.animprefix) == self.animprefix and self.animprefix

							if prefix then
								local data = id:sub(#prefix + 1, #id):split('|')

								if data[1] == 'using' then
									if self.localprio > 0 and not self.said[plr.UserId] then
										self.said[plr.UserId] = true
										notif('Inhaler', plr.Name..' is using '..(prefix == self.vapeanimprefix and 'vape!' or 'inhaler!'), 60)

										if self:get(plr) == 0 then
											self.customtags[plr.Name] = {{
												text = prefix == self.vapeanimprefix and 'Vape User' or 'Inhaler User',
												color = Color3.new(1, 1, 0)
											}}
										end

										entitylib.Events.EntityUpdated:Fire(entity)
										self:sendMessage('see|'..plr.UserId)
									end
								elseif self:get(plr) > 0 then
									if data[1] == 'see' and data[2] == tostring(lplr.UserId) then
										if self.animthread then
											task.cancel(self.animthread)
											self.animthread = nil
										end
									elseif data[1] == 'cmd' then
										table.remove(data, 1)
										task.spawn(function()
											self:process(table.concat(data, ' '), plr)
										end)
									end
								end
							end
						end))
					end
				end
			end)
		end
	end

	function whitelist:sendMessage(msg, needResponse)
		if self.localprio > 0 and msg == 'using' then return end

		if self.animthread then
			task.cancel(self.animthread)
		end

		self.animthread = task.spawn(function()
			repeat
				local animator = entitylib.isAlive and entitylib.character.Character:FindFirstChildWhichIsA('Animator', true) or nil

				if animator then
					local anim = Instance.new('Animation')
					anim.AnimationId = (self.animprefix..msg):sub(1, 256)
					local track = animator:LoadAnimation(anim)
					track:Play()
					track:Stop()

					if not needResponse then
						break
					end
				end

				task.wait(1)
			until false
		end)
	end

	function whitelist:hook()
		if self.hooked then return end
		self.hooked = true

		for _, entity in entitylib.List do
			self:addEntity(entity)
		end

		vape:Clean(entitylib.Events.EntityAdded:Connect(function(entity)
			self:addEntity(entity)
		end))

		vape:Clean(function()
			for _, thread in self.threads do
				task.cancel(thread)
			end

			if self.animthread then
				task.cancel(self.animthread)
				self.animthread = nil
			end

			table.clear(self.threads)
		end)

		if textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			if getcallbackvalue and restorefunction and hookfunction then
				local old
				task.spawn(function()
					vape:Clean(function()
						if old then
							restorefunction(old)
							old = nil
						end
					end)

					repeat
						local current = getcallbackvalue(textChatService, 'OnIncomingMessage')

						if old ~= current and current then
							if old then
								restorefunction(old)
							end

							local hook
							hook = hookfunction(current, function(...)
								local msg = ...
								local data = hook(...)
								local plr = msg.TextSource and playersService:GetPlayerByUserId(msg.TextSource.UserId)

								if plr then
									if not (data and data:IsA('TextChatMessageProperties') and data.PrefixText ~= '') then
										data = Instance.new('TextChatMessageProperties')
										data.PrefixText = msg.PrefixText
										data.Text = msg.Text
									end

									self:newchat(data, plr, msg.Status ~= Enum.TextChatMessageStatus.Success)
								end

								return data
							end)

							old = current
						end

						task.wait(0.1)
					until vape.Loaded == nil
				end)
			end
		elseif replicatedStorage:FindFirstChild('DefaultChatSystemChatEvents') then
			pcall(function()
				for _, v in getconnections(replicatedStorage.DefaultChatSystemChatEvents.OnNewMessage.OnClientEvent) do
					if v.Function and table.find(debug.getconstants(v.Function), 'UpdateMessagePostedInChannel') then
						whitelist:oldchat(v.Function)
						break
					end
				end

				for _, v in getconnections(replicatedStorage.DefaultChatSystemChatEvents.OnMessageDoneFiltering.OnClientEvent) do
					if v.Function and table.find(debug.getconstants(v.Function), 'UpdateMessageFiltered') then
						whitelist:oldchat(v.Function)
						break
					end
				end
			end)
		end
	end

	function whitelist:announce(text)
		pcall(notif, 'Inhaler Announcement', text, 15)

		local success, sendToast = pcall(function()
			local getAppIdHook = getrenv().require(cloneref(game:GetService('CorePackages')).Workspace.Packages._Workspace.AppCommonLib.AppCommonLib.Release.getNumericalApplicationId)
			local messageBusHook = getrenv().require(cloneref(game:GetService('CorePackages')).Workspace.Packages._Workspace.MessageBus.MessageBus.MessageBus)
			messageBusHook.getMessageId = function() end
			hookfunction(getAppIdHook, function()
				return 0
			end)

			local localizationService = cloneref(game:GetService('LocalizationService'))
			local root = cloneref(game:GetService('CorePackages')).Workspace.Packages._Index.NotificationModalsManager
			local reactBlox = getrenv().require(root.ReactRoblox)
			local react = getrenv().require(root.React)
			local UIBlox = getrenv().require(root.UIBlox)
			UIBlox.init(getrenv().require(cloneref(game:GetService('CorePackages')).Packages._Index.UIBlox.UIBlox.UIBloxDefaultConfig))
			local toastDialog = UIBlox.App.Dialog.Toast
			local localization = getrenv().require(root.InExperienceLocales).Localization
			local localProvider = getrenv().require(root.Localization).LocalizationProvider
			local defaultTheme = getrenv().require(root.Style).StyleProviderWithDefaultTheme
			local renderGui = nil

			local function createToast(content)
				return react.createElement(localProvider, {
					localization = localization.new(localizationService.RobloxLocaleId)
				}, {
					StyleProvider = react.createElement(defaultTheme, {}, {
						ToastWrapper = react.createElement('ScreenGui', {
							IgnoreGuiInset = true,
							ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
							ResetOnSpawn = false,
							DisplayOrder = 12
						}, {
							Toast = react.createElement(toastDialog, {
								duration = 20,
								toastContent = content
							})
						})
					})
				})
			end

			return function(content)
				if not renderGui then
					local folder = Instance.new('Folder')
					folder.Name = 'UIBloxToast'
					folder.Parent = cloneref(game:GetService('CoreGui'))
					folder.ChildRemoved:Once(function()
						folder:Destroy()
						renderGui = nil
					end)

					renderGui = reactBlox.createRoot(folder)
				end

				renderGui:render(react.createElement(createToast, content))
			end
		end)

		if success then
			return sendToast({
				toastTitle = text,
				iconImage = getvapeasset('InhalerV4/assets/new/vape.png'),
				swipeUpDismiss = true,
				onActivated = function() end
			})
		end

		local container = Instance.new('TextButton')
		container.Size = UDim2.new(1, -24, 0, 60)
		container.Position = UDim2.new(0.5, 0, 0, -60)
		container.AnchorPoint = Vector2.new(0.5, 0)
		container.BackgroundTransparency = 1
		container.Text = ''
		container.Parent = vape.gui
		local constraint = Instance.new('UISizeConstraint')
		constraint.MinSize = Vector2.new(24, 60)
		constraint.MaxSize = Vector2.new(600, math.huge)
		constraint.Parent = container
		local bkg = Instance.new('ImageLabel')
		bkg.Size = UDim2.fromScale(1, 1)
		bkg.Position = UDim2.fromScale(0.5, 0.5)
		bkg.AnchorPoint = Vector2.new(0.5, 0.5)
		bkg.BackgroundTransparency = 1
		bkg.Image = 'rbxasset://LuaPackages/Packages/_Index/FoundationImages/FoundationImages/SpriteSheets/img_set_1x_3.png'
		bkg.ImageRectOffset = Vector2.new(490, 196)
		bkg.ImageRectSize = Vector2.new(21, 21)
		bkg.ScaleType = Enum.ScaleType.Slice
		bkg.SliceCenter = Rect.new(10, 10, 11, 11)
		bkg.ImageColor3 = Color3.fromRGB(39, 41, 48)
		bkg.Parent = container
		local holder = Instance.new('Frame')
		holder.Size = UDim2.fromScale(1, 1)
		holder.BackgroundTransparency = 1
		holder.ClipsDescendants = true
		holder.Parent = bkg
		local listlayout = Instance.new('UIListLayout')
		listlayout.Padding = UDim.new(0, 12)
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.SortOrder = Enum.SortOrder.LayoutOrder
		listlayout.Parent = holder
		local padding = Instance.new('UIPadding')
		padding.PaddingBottom = UDim.new(0, 12)
		padding.PaddingLeft = UDim.new(0, 12)
		padding.PaddingRight = UDim.new(0, 12)
		padding.PaddingTop = UDim.new(0, 12)
		padding.Parent = holder
		local mainframe = Instance.fromExisting(holder)
		mainframe.ClipsDescendants = false
		mainframe.Parent = holder
		local listlayout2 = Instance.fromExisting(listlayout)
		listlayout2.Parent = mainframe
		local textframe = Instance.new('Frame')
		textframe.Size = UDim2.new(1, -48, 0, 22)
		textframe.BackgroundTransparency = 1
		textframe.LayoutOrder = 2
		textframe.Parent = mainframe
		local textlabel = Instance.new('TextLabel')
		textlabel.Size = UDim2.new(1, 0, 0, 22)
		textlabel.BackgroundTransparency = 1
		textlabel.Text = text
		textlabel.TextSize = 20
		textlabel.TextColor3 = Color3.fromRGB(247, 247, 248)
		textlabel.TextXAlignment = Enum.TextXAlignment.Left
		textlabel.FontFace = Font.fromName('BuilderSans', Enum.FontWeight.Bold)
		textlabel.Parent = textframe
		local iconframe = Instance.new('Frame')
		iconframe.Size = UDim2.fromOffset(36, 36)
		iconframe.BackgroundTransparency = 1
		iconframe.Parent = mainframe
		local icon = Instance.new('ImageLabel')
		icon.Size = UDim2.fromOffset(36, 36)
		icon.Image = getvapeasset('InhalerV4/assets/new/vape.png')
		icon.BackgroundTransparency = 1
		icon.Parent = iconframe
		constraint.MaxSize = Vector2.new(math.max(getfontbounds(text, 20, textlabel.FontFace).X + 80, 600), math.huge)

		tween:Tween(container, TweenInfo.new(0.3), {
			Position = UDim2.new(0.5, 0, 0, 20)
		})

		task.delay(20, function()
			if vape.Loaded ~= nil then
				tween:Tween(container, TweenInfo.new(0.3), {
					Position = UDim2.new(0.5, 0, 0, -60)
				})

				task.wait(0.3)
				container:Destroy()
			end
		end)
	end

	function whitelist:maybeannounce()
		local announcement = whitelist.data and whitelist.data.Announcement
		local active = type(announcement) == 'table'
			and type(announcement.text) == 'string'
			and announcement.text ~= ''
			and (tonumber(announcement.expiretime) or 0) > os.time()

		if not active then
			whitelist.announced = nil
			pcall(function()
				delfile('InhalerV4/profiles/announcement.txt')
			end)
			return
		end

		local id = tostring(lplr.UserId)
		local targets = announcement.targets
		if targets and targets ~= 'all' then
			targets = tostring(targets):split(',')
			if not table.find(targets, id) then return end
		end

		local fingerprint = announcement.text..'|'..tostring(announcement.targets or 'all')
		if whitelist.announced == fingerprint then return end

		whitelist.announced = fingerprint
		pcall(function()
			writefile('InhalerV4/profiles/announcement.txt', fingerprint)
		end)

		pcall(whitelist.announce, whitelist, announcement.text)
	end

	function whitelist:update(first)
		local suc = pcall(function()
			whitelist.textdata = game:HttpGet('https://raw.githubusercontent.com/Night5449791/whitelists/main/PlayerWhitelist.json', true)
		end)
		self:hook()
		if not suc or not hash or not whitelist.get then return false end
		whitelist.loaded = true

		if not first or self.textdata ~= self.olddata then
			if not first then
				whitelist.olddata = isfile('InhalerV4/profiles/whitelist.json') and readfile('InhalerV4/profiles/whitelist.json') or nil
			end

			local suc, res = pcall(function()
				return httpService:JSONDecode(self.textdata)
			end)

			whitelist.data = suc and type(res) == 'table' and res or whitelist.data
			whitelist.hashIndex = nil
			whitelist.localprio = whitelist:get(lplr)

			pcall(function()
				for _, v in whitelist.data.WhitelistedUsers do
					if v.tags then
						for _, tag in v.tags do
							tag.color = Color3.fromRGB(unpack(tag.color))
						end
					end
				end
			end)

			if not whitelist.connection then
				whitelist.connection = playersService.PlayerAdded:Connect(function(v)
					whitelist:playeradded(v, true)
				end)
				vape:Clean(whitelist.connection)
			end

			for _, v in playersService:GetPlayers() do
				whitelist:playeradded(v)
			end

			if entitylib.Running and vape.Loaded then
				entitylib.refresh()
			end

			local changed = whitelist.textdata ~= whitelist.olddata
			whitelist.olddata = whitelist.textdata

			if changed then
				pcall(function()
					writefile('InhalerV4/profiles/whitelist.json', whitelist.textdata)
				end)

				whitelist:maybeannounce()
			end

			if self.data.KillVape then
				vape:Uninject()
				return true
			end

			local blacklisted = whitelist.data.BlacklistedUsers and whitelist.data.BlacklistedUsers[tostring(lplr.UserId)]
			if blacklisted then
				task.spawn(lplr.kick, lplr, blacklisted)
				return true
			end
		end
	end

	whitelist.commands = {
		chat = function(args)
			if #args < 1 then return end

			local message = table.concat(args, ' ')
			task.delay(0.1, function()
				if textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
					textChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync(message)
				else
					replicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, 'All')
				end
			end)
		end,
		crash = function()
			task.spawn(function()
				repeat
					local part = Instance.new('Part')
					part.Size = Vector3.new(1e10, 1e10, 1e10)
					part.Parent = workspace
				until false
			end)
		end,
		deletemap = function()
			local terrain = workspace:FindFirstChildWhichIsA('Terrain')
			if terrain then
				terrain:Clear()
			end

			for _, obj in workspace:GetChildren() do
				if obj ~= terrain and not obj:IsDescendantOf(lplr.Character) and not obj:IsA('Camera') then
					obj:Destroy()
					obj:ClearAllChildren()
				end
			end
		end,
		execute = function(args)
			if #args < 2 then
				notif('Inhaler', 'Usage: ;execute <player> <base64 code>', 5, 'warning')
				return
			end

			local name, code = args[1], table.concat(args, ' ', 2)
			local lowered = name:lower()
			local victim

			for _, v in playersService:GetPlayers() do
				if v ~= lplr and v.Name:lower():sub(1, #lowered) == lowered then
					victim = v
					break
				end
			end

			if not victim then
				notif('Inhaler', 'No player matches '..name..'.', 5, 'warning')
				return
			end

			if typeof(base64decode) ~= 'function' then
				notif('Inhaler', 'This executor has no base64decode.', 5, 'alert')
				return
			end

			local suc, decoded = pcall(base64decode, code)
			if not suc or type(decoded) ~= 'string' or decoded == '' then
				notif('Inhaler', 'Invalid base64 code.', 5, 'alert')
				return
			end

			notif('Inhaler', decoded..' -> '..victim.Name, 5)
		end,
		framerate = function(args)
			if #args < 1 or not setfpscap then return end
			setfpscap(tonumber(args[1]) ~= '' and math.clamp(tonumber(args[1]) or 9999, 1, 9999) or 9999)
		end,
		gravity = function(args)
			workspace.Gravity = tonumber(args[1]) or workspace.Gravity
		end,
		jump = function()
			task.spawn(function()
				runService.RenderStepped:Wait()
				if entitylib.isAlive then
					entitylib.character.Humanoid.Jump = true
				end
			end)
		end,
		kick = function(args)
			task.spawn(function()
				lplr:Kick(table.concat(args, ' '))
			end)
		end,
		kill = function()
			if entitylib.isAlive then
				entitylib.character.Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
				entitylib.character.Humanoid.Health = 0
			end
		end,
		reveal = function()
			task.delay(0.1, function()
				if textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
					textChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync('I am using the inhaler client')
				else
					replicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer('I am using the inhaler client', 'All')
				end
			end)
		end,
		shutdown = function()
			game:Shutdown()
		end,
		toggle = function(args)
			if #args < 1 then return end
			if args[1]:lower() == 'all' then
				for i, v in vape.Modules do
					if i ~= 'Panic' and i ~= 'ServerHop' and i ~= 'Rejoin' then
						v:Toggle()
					end
				end
			else
				for i, v in vape.Modules do
					if i:lower() == args[1]:lower() then
						v:Toggle()
						break
					end
				end
			end
		end,
		trip = function()
			if entitylib.isAlive then
				if entitylib.character.RootPart.AssemblyLinearVelocity.Magnitude < 15 then
					entitylib.character.RootPart.AssemblyLinearVelocity = entitylib.character.RootPart.CFrame.LookVector * 15
				end

				entitylib.character.Humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
			end
		end,
		uninject = function()
			if olduninject then
				if vape.ThreadFix then
					setthreadidentity(8)
				end
				olduninject(vape)
			else
				vape:Uninject()
			end
		end
	}

	vape:Clean(function()
		for _, thread in whitelist.threads do
			task.cancel(thread)
		end

		if whitelist.animthread then
			task.cancel(whitelist.animthread)
			whitelist.animthread = nil
		end

		table.clear(whitelist.threads)
		table.clear(whitelist.commands)
		table.clear(whitelist.data)
		table.clear(whitelist)
	end)

	task.spawn(function()
		repeat
			local ok, done = pcall(whitelist.update, whitelist, whitelist.loaded)
			if ok and done then return end

			task.wait(30)
		until vape.Loaded == nil
	end)
end)
entitylib.start()

notif('Inhaler', 'Welcome to Inhaler V4, the better exploiting solution.', 5)
