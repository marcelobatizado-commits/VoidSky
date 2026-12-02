-- FIXUS BOT v21 | made by fickus
-- kill aura | sem equip spam | mobile smooth | titulo mode | lista arrastavel | loading 3s

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera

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

local modes = {
	{ name = "Battle", color = C.battle, range = 150, handleSize = 120 },
	{ name = "KILL DANGER", color = C.red, range = 99999999, handleSize = 2000 },
}
local modeIdx = 1
local running = false
local targets = {}
local killLoop = nil
local expanded = {}
local lastEquip = 0
local stats = { ws = 90, jp = 80 }
local curTarget = nil
local headBillboard = nil
local particleParts = {}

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

pcall(function()
	player.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
end)

pcall(function() workspace.FallenPartsDestroyHeight = -math.huge end)
RunService.Heartbeat:Connect(function()
	if not running then return end
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if root and root.Position.Y < -40 then
		pcall(function()
			root.CFrame = CFrame.new(root.Position.X, 12, root.Position.Z)
			root.AssemblyLinearVelocity = Vector3.zero
		end)
	end
end)

local function updateHeadTitle()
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
		f.BorderSizePixel = 0
		f.Parent = bb
		corner(f, 10)
		stroke(f, modes[modeIdx].color, 1.8, 0.1)
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = modes[modeIdx].name
		t.Font = Enum.Font.GothamBlack
		t.TextSize = 14
		t.TextColor3 = modes[modeIdx].color
		t.Parent = f
		headBillboard = bb
	end)
end

local function clearHeadTitle()
	pcall(function()
		if headBillboard then headBillboard:Destroy() headBillboard = nil end
		local ch = player.Character
		if ch then
			local head = ch:FindFirstChild("Head")
			if head then
				local bb = head:FindFirstChild("FixusModeTitle")
				if bb then bb:Destroy() end
			end
		end
	end)
end

player.CharacterAdded:Connect(function()
	task.wait(0.6)
	if running then updateHeadTitle() end
end)

local function findTool()
	local names = {"SledgeHammer","Sledgehammer","Sledge","KatanaGroup","Katana","LightSword","AzureSword"}
	local ch = player.Character
	local function bag(c)
		if not c then return nil end
		for _, n in ipairs(names) do
			local t = c:FindFirstChild(n)
			if t and t:IsA("Tool") then return t end
		end
	end
	local t = bag(ch) or bag(player.Backpack)
	if t then return t end
	if ch then
		local e = ch:FindFirstChildOfClass("Tool")
		if e then return e end
	end
	for _, x in ipairs(player.Backpack:GetChildren()) do
		if x:IsA("Tool") then return x end
	end
end

local function equipOnce()
	local ch = player.Character
	if not ch then return end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local already = ch:FindFirstChildOfClass("Tool")
	if already then return already end
	if tick() - lastEquip < 1.0 then return end
	lastEquip = tick()
	local tool = findTool()
	if tool then
		pcall(function() hum:EquipTool(tool) end)
		return tool
	end
end

local function expandHandle(tool)
	if not tool then return end
	local h = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not h then return end
	if not expanded[h] then expanded[h] = h.Size end
	local r = modes[modeIdx].handleSize
	h.Size = Vector3.new(r, r, r)
	h.Transparency = 0.92
	h.CanCollide = false
	pcall(function() h.Massless = true end)
end

local function attack(tool, tChar, tRoot)
	if not tool or not tChar or not tRoot then return end
	local h = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if h and firetouchinterest then
		pcall(function()
			firetouchinterest(h, tRoot, 0)
			firetouchinterest(h, tRoot, 1)
			local torso = tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso")
			if torso then
				firetouchinterest(h, torso, 0)
				firetouchinterest(h, torso, 1)
			end
		end)
	end
	pcall(function() tool:Activate() end)
end

local function validTargets()
	local list = {}
	for _, p in ipairs(targets) do
		if p and p.Parent and p ~= player then
			local ch = p.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0
				and hum:GetState() ~= Enum.HumanoidStateType.Dead
				and not ch:FindFirstChildOfClass("ForceField") then
				list[#list + 1] = p
			end
		end
	end
	return list
end

local function stopKill()
	if killLoop then task.cancel(killLoop) killLoop = nil end
	curTarget = nil
end

local function startKill()
	stopKill()
	killLoop = task.spawn(function()
		local stuck = {}
		while running do
			local list = validTargets()
			if #list == 0 then
				curTarget = nil
				task.wait(0.25)
			else
				local ch = player.Character
				local root = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					curTarget = list[1]
					local tc = curTarget.Character
					local tr = tc and tc:FindFirstChild("HumanoidRootPart")
					local th = tc and tc:FindFirstChildOfClass("Humanoid")
					if tr and th and th.Health > 0 then
						local dist = (tr.Position - root.Position).Magnitude
						local tool = equipOnce()
						if tool then expandHandle(tool) end
						if dist > 6 then
							hum.WalkSpeed = stats.ws
							hum:MoveTo(tr.Position)
						else
							hum.WalkSpeed = 28
						end
						hum.JumpPower = stats.jp
						if dist > 3 and dist < 80 then
							pcall(function()
								root.CFrame = CFrame.new(root.Position, Vector3.new(tr.Position.X, root.Position.Y, tr.Position.Z))
							end)
						end
						if dist <= modes[modeIdx].range and tool then
							attack(tool, tc, tr)
						end
						local n = curTarget.Name
						stuck[n] = stuck[n] or tick()
						if tick() - stuck[n] > 5 and #list > 1 then
							for i, p in ipairs(targets) do
								if p == curTarget then
									table.remove(targets, i)
									table.insert(targets, p)
									break
								end
							end
							stuck[n] = nil
						end
					end
				end
				task.wait(0.08)
			end
		end
		killLoop = nil
	end)
end

local function spawnParticles(parent, count)
	for i = 1, count do
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(math.random(3, 7), math.random(3, 7))
		p.Position = UDim2.new(math.random(), 0, math.random(), 0)
		p.BackgroundColor3 = C.neon
		p.BackgroundTransparency = 0.2
		p.BorderSizePixel = 0
		p.ZIndex = 8
		p.Parent = parent
		corner(p, 99)
		table.insert(particleParts, p)
