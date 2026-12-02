-- FIXUS BOT v22 | made by fickus
-- anti-laser | ranges corretos | stats por modo | infjump | F com particulas | loading rapido

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera

-- LOADING IMEDIATO (aparece em ~0.1s)
pcall(function()
	local old = pg:FindFirstChild("FixusBot")
	if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "FixusBot"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pg

local C = {
	panel = Color3.fromRGB(12, 8, 20),
	panel2 = Color3.fromRGB(22, 14, 36),
	purple = Color3.fromRGB(160, 70, 255),
	purple2 = Color3.fromRGB(120, 40, 220),
	neon = Color3.fromRGB(200, 120, 255),
	white = Color3.fromRGB(245, 240, 255),
	muted = Color3.fromRGB(145, 125, 175),
	red = Color3.fromRGB(230, 45, 60),
	green = Color3.fromRGB(40, 200, 95),
	battle = Color3.fromRGB(170, 60, 255),
	dark = Color3.fromRGB(8, 5, 14),
}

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
do
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 22)
	c.Parent = card
	local s = Instance.new("UIStroke")
	s.Color = C.neon
	s.Thickness = 2.2
	s.Transparency = 0.12
	s.Parent = card
end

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
sl.Text = "Made by fickus  ·  v22"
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
do local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 5) c.Parent = bb end

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0, 0, 1, 0)
bar.BackgroundColor3 = C.neon
bar.BorderSizePixel = 0
bar.ZIndex = 203
bar.Parent = bb
do local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 5) c.Parent = bar end

task.spawn(function()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://6026981690"
		s.Volume = 0.28
		s.Parent = SoundService
		s:Play()
		s.Ended:Connect(function() s:Destroy() end)
	end)
	TweenService:Create(bar, TweenInfo.new(2.5, Enum.EasingStyle.Quad), { Size = UDim2.new(1, 0, 1, 0) }):Play()
	task.wait(2.8)
	TweenService:Create(lf, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
	task.wait(0.2)
	lf:Destroy()
end)

-- resto do script depois do loading visual iniciado
task.wait(0.05)

local modes = {
	{ name = "Battle", color = C.battle, range = 100, handleSize = 100, ws = 90, jp = 90 },
	{ name = "KILL DANGER", color = C.red, range = 99999999, handleSize = 2000, ws = 120, jp = 100 },
}
local modeIdx = 1
local running = false
local targets = {}
local killLoop = nil
local expanded = {}
local lastEquip = 0
local curTarget = nil
local headBillboard = nil
local particleParts = {}
local fParticles = {}

local function play(id, vol)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = vol or 0.28
		s.Parent = SoundService
		s:Play()
		s.Ended:Connect(function() s:Destroy() end)
		task.delay(3, function() if s and s.Parent then s:Destroy() end end)
	end)
end

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 14)
	c.Parent = o
end

local function stroke(o, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col or C.purple
	s.Thickness = th or 1.5
	s.Transparency = tr or 0.2
	s.Parent = o
	return s
end

local savedCam = nil
local function lockCam(on)
	if on then
		if not savedCam then
			savedCam = cam.CameraType
			cam.CameraType = Enum.CameraType.Scriptable
		end
	else
		if savedCam then
			cam.CameraType = savedCam
			savedCam = nil
		end
	end
end

-- ANTI AFK sempre
pcall(function()
	player.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
end)

-- ANTI VOID + ANTI LASER (cura dano enquanto bot ligado)
pcall(function() workspace.FallenPartsDestroyHeight = -math.huge end)

local function protectCharacter(ch)
	if not ch then return end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local root = ch:FindFirstChild("HumanoidRootPart")
	if not hum then return end

	-- anti laser / anti kill: restaura vida se tomar dano com bot ligado
	local conn
	conn = hum.HealthChanged:Connect(function(h)
		if not running then return end
		if h < hum.MaxHealth * 0.95 then
			pcall(function()
				hum.Health = hum.MaxHealth
			end)
		end
	end)

	hum.Died:Connect(function()
		if running then
			pcall(function()
			end)
		end
	end)
end

if player.Character then protectCharacter(player.Character) end
player.CharacterAdded:Connect(function(ch)
	task.wait(0.3)
	protectCharacter(ch)
	if running then
		task.wait(0.3)
		updateHeadTitle()
	end
end)

RunService.Heartbeat:Connect(function()
	if not running then return end
	local ch = player.Character
	if not ch then return end
	local root = ch:FindFirstChild("HumanoidRootPart")
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	-- anti void
	if root.Position.Y < -40 then
		pcall(function()
			root.CFrame = CFrame.new(root.Position.X, 15, root.Position.Z)
			root.AssemblyLinearVelocity = Vector3.zero
			hum.Health = hum.MaxHealth
		end)
	end

	-- anti laser continuo: vida cheia
	if hum.Health < hum.MaxHealth then
		pcall(function() hum.Health = hum.MaxHealth end)
	end

	-- stats do modo + infjump
	local m = modes[modeIdx]
	hum.WalkSpeed = m.ws
	hum.JumpPower = m.jp
	pcall(function()
		hum.JumpHeight = m.jp / 3
		hum.UseJumpPower = true
	end)
end)

-- INF JUMP sempre que bot ligado
UIS.JumpRequest:Connect(function()
	if not running then return end
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end)
	end
end)

function updateHeadTitle()
	pcall(function()
		local ch = player.Character
		if not ch then return end
		local head = ch:FindFirstChild("Head")
		if not head then return end
		if headBillboard and headBillboard.Parent then headBillboard:Destroy() end
		local bb = Instance.new("BillboardGui")
		bb.Name = "FixusModeTitle"
		bb.Size = UDim2.fromOffset(180, 36)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 120
		bb.Parent = head
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = C.panel
		f.BackgroundTransparency = 0.15
