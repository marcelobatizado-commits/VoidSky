tton1 or input.UserInputType == Enum.UserInputType.Touch then
			if resizing then resizing = false lockCam(false) end
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not resizing then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = ((input.Position.X - startPos.X) + (input.Position.Y - startPos.Y)) * 0.5
			local nw = math.clamp(startW + delta, 240, 600)
			main.Size = UDim2.fromOffset(nw, nw / aspect)
		end
	end)
end

task.spawn(function()
	while main.Parent do
		TweenService:Create(mainStroke, TweenInfo.new(1.2), { Transparency = 0.05 }):Play()
		task.wait(1.2)
		TweenService:Create(mainStroke, TweenInfo.new(1.2), { Transparency = 0.35 }):Play()
		task.wait(1.2)
	end
end)

print("[FIXUS v19] sem equip spam | borda redonda | kill aura walk+handle")
