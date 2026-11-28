local PerfectCast
local Notify

local mouseButton1 = Enum.UserInputType.MouseButton1
local gamepad1 = Enum.UserInputType.Gamepad1

PerfectCast = vape.Categories.Utility:CreateModule({
	Name = 'PerfectCast',
	Function = function(callback)
		if callback then
			PerfectCast:Clean(inputService.InputBegan:Connect(function(input, processed)
				if processed then return end
				local inputType = input.UserInputType
				if inputType ~= mouseButton1 and inputType ~= gamepad1 then return end
				if not canCast() then return end

				castAndHold(0)

				if Notify.Enabled then
					notif('PerfectCast', 'Released at '..string.format('%.2f', perfectHold(0))..'s', 1)
				end
			end))
		end
	end,
	Tooltip = 'Releases your cast at the perfect meter position every time.'
})
Notify = PerfectCast:CreateToggle({
	Name = 'Notifications',
	Default = true
})
