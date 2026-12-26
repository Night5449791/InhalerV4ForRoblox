local RobberyStatus
local FontOption
local TextSize
local BorderColor
local infoholder
local infolabel
local infostroke
local STATUS = {
	'<font color="#55ff55">Open</font>',
	'<font color="#ffff55">Robbing</font>',
	'<font color="#ff5555">Closed</font>'
}

local function removeTags(str)
	str = str:gsub('<br%s*/>', '\n')
	return (str:gsub('<[^<>]->', ''))
end

local function updateLabel()
	local robberies = {{}, {}, {}}
	local stuff = {}
	for index, name in jb.RobberyConsts.PRETTY_NAME do
		local state = replicatedStorage.RobberyState:FindFirstChild(index)
		if state and state.Value ~= 3 and robberies[state.Value] then
			table.insert(robberies[state.Value], name..': '..(STATUS[state.Value] or 'Unknown'))
		end
	end

	for _, robbery in robberies do
		table.sort(robbery, function(a, b)
			return a < b
		end)
	end

	for i = #robberies, 1, -1 do
		table.move(robberies[i], 1, #robberies[i], #stuff + 1, stuff)
	end

	infolabel.Text = table.concat(stuff, '\n')
	infolabel.FontFace = FontOption.Value
	infolabel.TextSize = TextSize.Value
	local size = getfontbounds(removeTags(infolabel.Text), infolabel.TextSize, infolabel.FontFace)
	infoholder.Size = UDim2.fromOffset(size.X + 16, size.Y + 16)
end

RobberyStatus = vape:CreateOverlay({
	Name = 'Robbery Status',
	Icon = getvapeasset('InhalerV4/assets/new/textgui.png'),
	Size = UDim2.fromOffset(16, 12),
	Position = UDim2.fromOffset(12, 14),
	Function = function(callback)
		if callback then
			for _, entry in replicatedStorage.RobberyState:GetChildren() do
				RobberyStatus:Clean(entry:GetPropertyChangedSignal('Value'):Connect(updateLabel))
			end

			updateLabel()
		end
	end
})
FontOption = RobberyStatus:CreateFont({
	Name = 'Font',
	Blacklist = 'Arial'
})
RobberyStatus:CreateColorSlider({
	Name = 'Background Color',
	DefaultValue = 0,
	DefaultOpacity = 0.5,
	Function = function(hue, sat, val, opacity)
		infoholder.BackgroundColor3 = Color3.fromHSV(hue, sat, val)
		infoholder.BackgroundTransparency = 1 - opacity
	end
})
BorderColor = RobberyStatus:CreateColorSlider({
	Name = 'Border Color',
	Function = function(hue, sat, val, opacity)
		infostroke.Color = Color3.fromHSV(hue, sat, val)
		infostroke.Transparency = 1 - opacity
	end,
	Darker = true,
	Visible = false
})
TextSize = RobberyStatus:CreateSlider({
	Name = 'Text Size',
	Min = 1,
	Max = 30,
	Default = 16
})
RobberyStatus:CreateToggle({
	Name = 'Border',
	Function = function(callback)
		infostroke.Enabled = callback
		BorderColor.Object.Visible = callback
	end
})
infoholder = Instance.new('Frame')
infoholder.BackgroundColor3 = Color3.new()
infoholder.BackgroundTransparency = 0.5
infoholder.Parent = RobberyStatus.Children
vape:Clean(RobberyStatus.Children:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
	if vape.ThreadFix then
		setthreadidentity(8)
	end
	local newside = RobberyStatus.Children.AbsolutePosition.X > (vape.gui.AbsoluteSize.X / 2)
	infoholder.Position = UDim2.fromScale(newside and 1 or 0, 0)
	infoholder.AnchorPoint = Vector2.new(newside and 1 or 0, 0)
end))
local infocorner = Instance.new('UICorner')
infocorner.CornerRadius = UDim.new(0, 5)
infocorner.Parent = infoholder
infolabel = Instance.new('TextLabel')
infolabel.BackgroundTransparency = 1
infolabel.Font = Enum.Font.Arial
infolabel.Position = UDim2.fromOffset(8, 8)
infolabel.RichText = true
infolabel.Size = UDim2.new(1, -16, 1, -16)
infolabel.TextXAlignment = Enum.TextXAlignment.Left
infolabel.TextYAlignment = Enum.TextYAlignment.Top
infolabel.TextSize = 16
infolabel.TextColor3 = Color3.new(1, 1, 1)
infolabel.TextStrokeColor3 = Color3.new()
infolabel.TextStrokeTransparency = 0.8
infolabel.Parent = infoholder
infostroke = Instance.new('UIStroke')
infostroke.Enabled = false
infostroke.Color = Color3.fromHSV(0.44, 1, 1)
infostroke.Parent = infoholder
addBlur(infoholder)