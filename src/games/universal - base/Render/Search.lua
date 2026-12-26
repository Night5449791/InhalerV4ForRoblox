local Search
local List
local TagList
local Color
local FillTransparency
local Reference = {}
local Folder = Instance.new('Folder')
Folder.Parent = vape.holder

local function Add(obj, tag)
	if not (tag or table.find(List.ListEnabled, obj.Name)) then return end
	if obj:IsA('BasePart') or obj:IsA('Model') then
		local size = obj:IsA('Model') and obj:GetExtentsSize() or obj.Size
		local box = Instance.new('BoxHandleAdornment')
		box.AlwaysOnTop = true
		box.Adornee = obj
		box.Size = size.Magnitude > 0.4 and size or Vector3.one
		box.ZIndex = 0
		box.Transparency = FillTransparency.Value
		box.Color3 = Color3.fromHSV(Color.Hue, Color.Sat, Color.Value)
		box.Parent = Folder
		Reference[obj] = box
	end
end

Search = vape.Categories.Render:CreateModule({
	Name = 'Search',
	Function = function(callback)
		if callback then
			Search:Clean(workspace.DescendantAdded:Connect(Add))
			Search:Clean(workspace.DescendantRemoving:Connect(function(obj)
				if Reference[obj] then
					Reference[obj]:Destroy()
					Reference[obj] = nil
				end
			end))

			for _, obj in workspace:QueryDescendants('BasePart, Model') do
				Add(obj)
			end

			if #TagList.ListEnabled > 0 then
				for _, tag in TagList.ListEnabled do
					Search:Clean(collectionService:GetInstanceAddedSignal(tag):Connect(function(obj)
						Add(obj, true)
					end))

					Search:Clean(collectionService:GetInstanceRemovedSignal(tag):Connect(function(obj)
						if Reference[obj] then
							Reference[obj]:Destroy()
							Reference[obj] = nil
						end
					end))

					for _, obj in collectionService:GetTagged(tag) do
						Add(obj, true)
					end
				end
			end
		else
			Folder:ClearAllChildren()
			table.clear(Reference)
		end
	end,
	Tooltip = 'Draws box around selected parts\nAdd parts in Search frame'
})
List = Search:CreateTextList({
	Name = 'Parts',
	Function = function()
		if Search.Enabled then
			Search:Toggle()
			Search:Toggle()
		end
	end
})
TagList = Search:CreateTextList({
	Name = 'Tags',
	Function = function()
		if Search.Enabled then
			Search:Toggle()
			Search:Toggle()
		end
	end
})
Color = Search:CreateColorSlider({
	Name = 'Color',
	Function = function(hue, sat, val)
		for _, v in Reference do
			v.Color3 = Color3.fromHSV(hue, sat, val)
		end
	end
})
FillTransparency = Search:CreateSlider({
	Name = 'Transparency',
	Min = 0,
	Max = 1,
	Function = function(val)
		for _, v in Reference do
			v.Transparency = val
		end
	end,
	Decimal = 10
})