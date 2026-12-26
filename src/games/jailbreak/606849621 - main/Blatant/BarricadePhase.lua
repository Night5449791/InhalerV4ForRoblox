local BarricadePhase

BarricadePhase = vape.Categories.Blatant:CreateModule({
	Name = 'BarricadePhase',
	Function = function(callback)
		if callback then
			BarricadePhase:Clean(workspace.ChildAdded:Connect(function(obj)
				if obj.Name == 'Barricades' then
					for _, part in obj:QueryDescendants('BasePart') do
						part.CanCollide = false
					end
				end
			end))
		end

		local barricades = workspace:FindFirstChild('Barricades')
		if barricades then
			for _, part in barricades:QueryDescendants('BasePart') do
				part.CanCollide = not callback
			end
		end
	end,
	Tooltip = 'Phase through getaway barriers during the dealership robbery.'
})