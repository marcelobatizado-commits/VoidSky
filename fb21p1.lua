		task.spawn(function()
			for _ = 1, 12 do
				if not p.Parent then break end
				p.Position = UDim2.new(
					math.clamp(p.Position.X.Scale + (math.random() - 0.5) * 0.08, 0, 1), 0,
					math.clamp(p.Position.Y.Scale - 0.04, -0.1, 1), 0
				)
				p.BackgroundTransparency = math.clamp(p.BackgroundTransparency + 0.06, 0, 1)
				task.wait(0.05)
			end
			if p and p.Parent then p:Destroy() end
		end)
	end
end

local function clearParticles()
	for _, p in ipairs(particleParts) do
		pcall(function() if p then p:Destroy() end end)
	end
	particleParts = {}
end

-- LOADING 3s
do
	local lf = Instance.new("Frame")
	lf.Size = UDim2.fromScale(1, 1)
	lf.BackgroundColor3 = C.dark
	lf.BorderSizePixel = 0
	lf.ZIndex = 200
	lf.Parent = gui
	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(260, 130)
	card.BackgroundColor3 = C.panel
	card.BorderSizePixel = 0
	card.ZIndex = 201
	card.Parent = lf
	corner(card, 22)
	stroke(card, C.neon, 2.2, 0.12)
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, -20, 0, 40)
	tl.Position = UDim2.fromOffset(10, 18)
	tl.BackgroundTransparency = 1
	tl.Text = "Fixus"
	tl.Font = Enum.Font.GothamBlack
	tl.TextSize = 34
	tl.TextColor3 = C.neon
	tl.ZIndex = 202
	tl.Parent = card
	local sl = Instance.new("TextLabel")
	sl.Size = UDim2.new(1, -20, 0, 18)
	sl.Position = UDim2.fromOffset(10, 58)
	sl.BackgroundTransparency = 1
	sl.Text = "Made by fickus  ·  v21"
	sl.Font = Enum.Font.Gotham
	sl.TextSize = 13
	sl.TextColor3 = C.muted
	sl.ZIndex = 202
	sl.Parent = card
	local bb = Instance.new("Frame")
	bb.Size = UDim2.new(1, -40, 0, 8)
	bb.Position = UDim2.fromOffset(20, 96)
	bb.BackgroundColor3 = C.panel2
	bb.BorderSizePixel = 0
	bb.ClipsDescendants = true
	bb.ZIndex = 202
	bb.Parent = card
	corner(bb, 5)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 0, 1, 0)
	bar.BackgroundColor3 = C.neon
	bar.BorderSizePixel = 0
	bar.ZIndex = 203
	bar.Parent = bb
	corner(bar, 5)
	play(6026981690, 0.28)
	TweenService:Create(bar, TweenInfo.new(2.7, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 1, 0) }):Play()
	task.wait(3.0)
	TweenService:Create(lf, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	task.wait(0.25)
	lf:Destroy()
end

local BW, BH = 310, 310
local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(BW, BH)
main.BackgroundColor3 = C.panel
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Parent = gui
corner(main, 28)
local mStroke = stroke(main, C.neon, 2.5, 0.08)
main.Size = UDim2.fromOffset(12, 12)
main.BackgroundTransparency = 1
TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
	Size = UDim2.fromOffset(BW, BH), BackgroundTransparency = 0,
}):Play()

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 44)
top.BackgroundColor3 = C.panel2
top.BorderSizePixel = 0
top.Active = true
top.Parent = main
corner(top, 28)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Text = "FIXUS BOT"
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = C.white
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local function winBtn(x, txt, col, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(28, 28)
	b.Position = UDim2.new(1, x, 0.5, -14)
	b.BackgroundColor3 = col
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = C.white
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = top
	corner(b, 9)
	b.MouseButton1Click:Connect(function() play(6895079853, 0.22) cb() end)
	return b
end

local minBox = Instance.new("Frame")
minBox.Size = UDim2.fromOffset(54, 54)
minBox.Position = UDim2.fromOffset(14, 110)
minBox.BackgroundColor3 = C.panel
minBox.BorderSizePixel = 0
minBox.Visible = false
minBox.Active = true
minBox.Parent = gui
corner(minBox, 16)
stroke(minBox, C.neon, 2, 0.12)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromScale(1, 1)
minBtn.BackgroundTransparency = 1
minBtn.Text = "F"
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 24
minBtn.TextColor3 = C.neon
minBtn.Parent = minBox

local minimized = false
local savedSize = UDim2.fromOffset(BW, BH)
local savedPos = main.Position
local lastMin = UDim2.fromOffset(14, 110)

local function minimize()
	if minimized then return end
	minimized = true
	savedSize = main.Size
	savedPos = main.Position
	TweenService:Create(main, TweenInfo.new(0.12), { Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 0.4 }):Play()
	task.wait(0.12)
	main.Visible = false
	minBox.Position = lastMin
	minBox.Visible = true
	minBox.Size = UDim2.fromOffset(8, 8)
	TweenService:Create(minBox, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(54, 54) }):Play()
end

local function restore()
	if not minimized then return end
	minimized = false
	lastMin = minBox.Position
	TweenService:Create(minBox, TweenInfo.new(0.1), { Size = UDim2.fromOffset(8, 8) }):Play()
	task.wait(0.1)
	minBox.Visible = false
	main.Size = UDim2.fromOffset(36, 36)
	main.Position = savedPos
	main.Visible = true
	TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Size = savedSize, BackgroundTransparency = 0 }):Play()
end

minBtn.MouseButton1Click:Connect(restore)
winBtn(-62, "-", Color3.fromRGB(55, 50, 85), minimize)
winBtn(-30, "X", C.red, function()
	running = false
	stopKill()
	clearHeadTitle()
	clearParticles()
	gui:Destroy()
end)

do
	local drag, st, org
	minBox.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true st = i.Position org = minBox.Position
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if drag then drag = false lastMin = minBox.Position end
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - st
			minBox.Position = UDim2.new(org.X.Scale, org.X.Offset + d.X, org.Y.Scale, org.Y.Offset + d.Y)
		end
	end)
end

do
	local drag, st, org
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true lockCam(true) st = i.Position org = main.Position
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if drag then drag = false lockCam(false) end
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - st
			main.Position = UDim2.new(org.X.Scale, org.X.Offset + d.X, org.Y.Scale, org.Y.Offset + d.Y)
		end
	end)
end

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -24, 1, -58)
body.Position = UDim2.fromOffset(12, 50)
body.BackgroundTransparency = 1
body.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 18)
status.BackgroundTransparency = 1
status.Text = "Desligado"
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextColor3 = C.muted
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = body

local track = Instance.new("Frame")
track.Size = UDim2.new(1, 0, 0, 54)
track.Position = UDim2.fromOffset(0, 28)
track.BackgroundColor3 = C.green
track.BorderSizePixel = 0
track.ClipsDescendants = true
track.Active = true
track.Parent = body
corner(track, 18)
stroke(track, C.neon, 1.5, 0.28)

local tLab = Instance.new("TextLabel")
tLab.Size = UDim2.new(1, -64, 1, 0)
tLab.Position = UDim2.fromOffset(54, 0)
tLab.BackgroundTransparency = 1
tLab.Text = "COMECAR  >"
tLab.Font = Enum.Font.GothamBold
tLab.TextSize = 14
tLab.TextColor3 = C.white
tLab.Parent = track

local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(46, 46)
knob.Position = UDim2.fromOffset(4, 4)
knob.BackgroundColor3 = C.white
knob.BorderSizePixel = 0
knob.Active = true
knob.ZIndex = 5
knob.Parent = track
corner(knob, 14)
stroke(knob, C.neon, 1.5, 0.15)

local kIc = Instance.new("TextLabel")
kIc.Size = UDim2.fromScale(1, 1)
kIc.BackgroundTransparency = 1
kIc.Text = ">"
kIc.Font = Enum.Font.GothamBlack
kIc.TextSize = 22
kIc.TextColor3 = C.purple2
kIc.ZIndex = 6
kIc.Parent = knob

local modeBtn = Instance.new("TextButton")
modeBtn.Size = UDim2.new(1, 0, 0, 38)
modeBtn.Position = UDim2.fromOffset(0, 96)
modeBtn.BackgroundColor3 = C.battle
modeBtn.Text = "Battle"
modeBtn.Font = Enum.Font.GothamBold
modeBtn.TextSize = 14
modeBtn.TextColor3 = C.white
modeBtn.BorderSizePixel = 0
modeBtn.Visible = false
modeBtn.Parent = body
