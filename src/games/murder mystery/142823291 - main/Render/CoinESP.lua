local CoinESP
local FillColor
local OutlineColor
local FillTransparency
local OutlineTransparency
local Walls
local CReference = {}
local Reference = {}
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder
local Frame

local function Added(obj)
	if vape.ThreadFix then
		setthreadidentity(8)
	end

	if obj:GetAttribute('Collected') then
		return
	end

	local box = Instance.new('BoxHandleAdornment')
	box.AlwaysOnTop = Walls.Enabled
	box.Adornee = obj
	box.Size = Vector3.new(0.2, 1.8, 1.8)
	box.ZIndex = 0
	box.Transparency = FillTransparency.Value
	box.Color3 = Color3.fromHSV(FillColor.Hue, FillColor.Sat, FillColor.Value)
	box.Parent = Folder

	CReference[obj] = obj:GetAttributeChangedSignal('Collected'):Once(function()
		Reference[obj]:Destroy()
		Reference[obj] = nil
		CReference[obj] = nil
	end)

	Reference[obj] = box
end

local function Removed(obj)
	if Reference[obj] then
		if vape.ThreadFix then
			setthreadidentity(8)
		end

		if CReference[obj] then
			CReference[obj]:Disconnect()
		end

		Reference[obj]:Destroy()
		Reference[obj] = nil
	end
end

CoinESP = vape.Categories.Render:CreateModule({
	Name = 'CoinESP',
	Function = function(callback)
		if callback then
			CoinESP:Clean(collectionService:GetInstanceAddedSignal('CoinVisual'):Connect(Added))
			CoinESP:Clean(collectionService:GetInstanceRemovedSignal('CoinVisual'):Connect(Removed))

			for _, obj in collectionService:GetTagged('CoinVisual') do
				task.spawn(Added, obj)
			end
		else
			Folder:ClearAllChildren()

			for _, connection in CReference do
				connection:Disconnect()
			end

			table.clear(Reference)
			table.clear(CReference)
		end
	end,
	Tooltip = 'Render coins through walls'
})
FillColor = CoinESP:CreateColorSlider({
	Name = 'Color',
	Function = function(hue, sat, val)
		for _, entry in Reference do
			local color = Color3.fromHSV(hue, sat, val)
			entry.Color3 = color
		end
	end
})
FillTransparency = CoinESP:CreateSlider({
	Name = 'Transparency',
	Min = 0,
	Max = 1,
	Default = 0.5,
	Function = function(val)
		for _, entry in Reference do
			entry.Transparency = val
		end
	end,
	Decimal = 10
})
Walls = CoinESP:CreateToggle({
	Name = 'Render Walls',
	Function = function(callback)
		for _, entry in Reference do
			entry.AlwaysOnTop = callback
		end
	end,
	Default = true
})