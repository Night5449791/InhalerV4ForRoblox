local GunDropESP
local FillColor
local OutlineColor
local FillTransparency
local OutlineTransparency
local Walls
local Reference = {}
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder
local Frame

local function Added(obj)
	if vape.ThreadFix then
		setthreadidentity(8)
	end

	local box = Instance.new('SphereHandleAdornment')
	box.AlwaysOnTop = Walls.Enabled
	box.Adornee = obj
	box.Radius = 1
	box.ZIndex = 0
	box.Transparency = FillTransparency.Value
	box.Color3 = Color3.fromHSV(FillColor.Hue, FillColor.Sat, FillColor.Value)
	box.Parent = Folder
	Reference[obj] = box
end

local function Removed(obj)
	if Reference[obj] then
		if vape.ThreadFix then
			setthreadidentity(8)
		end

		Reference[obj]:Destroy()
		Reference[obj] = nil
	end
end

GunDropESP = vape.Categories.Render:CreateModule({
	Name = 'GunDropESP',
	Function = function(callback)
		if callback then
			GunDropESP:Clean(collectionService:GetInstanceAddedSignal('GunDrop'):Connect(Added))
			GunDropESP:Clean(collectionService:GetInstanceRemovedSignal('GunDrop'):Connect(Removed))

			for _, obj in collectionService:GetTagged('GunDrop') do
				task.spawn(Added, obj)
			end
		else
			Folder:ClearAllChildren()
			table.clear(Reference)
		end
	end,
	Tooltip = 'Render gun drops through walls'
})
FillColor = GunDropESP:CreateColorSlider({
	Name = 'Color',
	Function = function(hue, sat, val)
		for _, entry in Reference do
			local color = Color3.fromHSV(hue, sat, val)
			entry.Color3 = color
		end
	end
})
FillTransparency = GunDropESP:CreateSlider({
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
Walls = GunDropESP:CreateToggle({
	Name = 'Render Walls',
	Function = function(callback)
		for _, entry in Reference do
			entry.AlwaysOnTop = callback
		end
	end,
	Default = true
})