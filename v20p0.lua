-- FIXUS BOT v20 | sem equip spam | borda redonda | kill aura
-- made by fickus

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
	local o = pg:FindFirstChild("FixusBot")
	if o then o:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "FixusBot"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pg

local C = {
	panel = Color3.fromRGB(14, 10, 22),
	panel2 = Color3.fromRGB(20, 14, 32),
	purple = Color3.fromRGB(160, 70, 255),
	purple2 = Color3.fromRGB(120, 40, 220),
	neon = Color3.fromRGB(200, 120, 255),
	white = Color3.fromRGB(240, 235, 255),
	muted = Color3.fromRGB(140, 120, 170),
	red = Color3.fromRGB(220, 40, 55),
	green = Color3.fromRGB(40, 190, 90),
	battle = Color3.fromRGB(170, 60, 255),
}

local MODE_TITLES = {
	{ name = "Battle", color = C.battle },
n	{ name = "KILL DANGER", color = C.red },
}
local currentMode = 1
local running = false
local selectedTargets = {}
local killLoop = nil
local AURA_RANGE_BATTLE = 150
local AURA_RANGE_DANGER = 99999999
local AURA_RANGE = AURA_RANGE_BATTLE
local expandedHitboxes = {}
local STATS = { WalkSpeed = 120, JumpPower = 100 }
local currentKillTarget, nextKillTarget = nil, nil

local function play(id, vol)
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = vol or 0.3
		s.Parent = SoundService
		s:Play()
		s.Ended:Connect(function() s:Destroy() end)
		task.delay(2.5, function() if s and s.Parent then s:Destroy() end end)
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

local savedCamType = nil
local function lockCam(on)
	if on then
		if not savedCamType then
			savedCamType = cam.CameraType
			cam.CameraType = Enum.CameraType.Scriptable
		end
	else
		if savedCamType then
			cam.CameraType = savedCamType
			savedCamType = nil
		end
	end
end

-- anti AFK sempre
pcall(function()
	player.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
end)

-- anti void simples
pcall(function() workspace.FallenPartsDestroyHeight = -math.huge end)
RunService.Heartbeat:Connect(function()
	if not running then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root and hum and root.Position.Y < -50 then
		pcall(function()
			root.CFrame = CFrame.new(root.Position.X, 10, root.Position.Z)
			root.AssemblyLinearVelocity = Vector3.zero
			hum.Health = math.max(hum.Health, hum.MaxHealth * 0.5)
		end)
	end
end)

local function findTool()
	local names = {"SledgeHammer", "Sledgehammer", "Sledge", "KatanaGroup", "Katana", "LightSword", "AzureSword"}
	local char = player.Character
	local function inBag(container)
		if not container then return nil end
		for _, n in ipairs(names) do
			local t = container:FindFirstChild(n)
			if t and t:IsA("Tool") then return t end
		end
		return nil
	end
	local t = inBag(char) or inBag(player.Backpack)
	if t then return t end
	if char then
		local eq = char:FindFirstChildOfClass("Tool")
		if eq then return eq end
	end
	for _, x in ipairs(player.Backpack:GetChildren()) do
		if x:IsA("Tool") then return x end
	end
	return nil
end

local lastEquipAttempt = 0
local function equipOnce()
	local char = player.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return nil end
	local already = char:FindFirstChildOfClass("Tool")
	if already then return already end
	if tick() - lastEquipAttempt < 0.8 then return nil end
	lastEquipAttempt = tick()
	local tool = findTool()
	if tool then
		pcall(function() hum:EquipTool(tool) end)
		return tool
	end
	return nil
end

local function expandHandle(tool)
	if not tool then return end
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not handle then return end
	if not expandedHitboxes[handle] then
		expandedHitboxes[handle] = handle.Size
	end
	local r = (currentMode == 2) and 2000 or 150
	handle.Size = Vector3.new(r, r, r)
	handle.Transparency = 0.9
	handle.CanCollide = false
	pcall(function() handle.Massless = true end)
end

local function attack(tool, tChar, tRoot)
	if not tool or not tChar or not tRoot then return end
	local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if handle and firetouchinterest then
		pcall(function()
			firetouchinterest(handle, tRoot, 0)
			firetouchinterest(handle, tRoot, 1)
			for _, p in ipairs(tChar:GetChildren()) do
				if p:IsA("BasePart") then
					firetouchinterest(handle, p, 0)
					firetouchinterest(handle, p, 1)
				end
			end
		end)
	end
	pcall(function() tool:Activate() end)
end

local function getValidTargets()
	local list = {}
	for _, plr in ipairs(selectedTargets) do
		if plr and plr.Parent and plr ~= player then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0
				and hum:GetState() ~= Enum.HumanoidStateType.Dead
				and not char:FindFirstChildOfClass("ForceField") then
				table.insert(list, plr)
			end
		end
	end
	return list
end

local function stopKill()
	if killLoop then
		task.cancel(killLoop)
		killLoop = nil
	end
	currentKillTarget = nil
	nextKillTarget = nil
end

local function startKill()
	stopKill()
	killLoop = task.spawn(function()
		local stuckSince = {}
		while running do
			local targets = getValidTargets()
			if #targets == 0 then
				currentKillTarget = nil
				nextKillTarget = nil
				task.wait(0.2)
			else
				local myChar = player.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				if myRoot and myHum then
					currentKillTarget = targets[1]
					nextKillTarget = targets[2]
					local tChar = currentKillTarget.Character
					local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
					local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
					if tRoot and tHum and tHum.Health > 0 then
						local dist = (tRoot.Position - myRoot.Position).Magnitude
						local tool = equipOnce()
						expandHandle(tool)
						myHum.WalkSpeed = (dist > 8) and STATS.WalkSpeed or 45
						myHum.JumpPower = STATS.JumpPower
						if dist > 5 then
							myHum:MoveTo(tRoot.Position)
						end
						pcall(function()
							myRoot.CFrame = CFrame.new(myRoot.Position, Vector3.new(tRoot.Position.X, myRoot.Position.Y, tRoot.Position.Z))
						end)
						if dist <= AURA_RANGE then
							attack(tool, tChar, tRoot)
						end
						local name = currentKillTarget.Name
						stuckSince[name] = stuckSince[name] or tick()
						if tick() - stuckSince[name] > 4 and #targets > 1 then
							for i, plr in ipairs(selectedTargets) do
								if plr == currentKillTarget then
									table.remove(selectedTargets, i)
									table.insert(selectedTargets, plr)
									break
								end
							end
							stuckSince[name] = nil
						end
					end
				end
				task.wait(0.05)
			end
		end
		killLoop = nil
	end)
end

-- ========== LOADING rapido ==========
do
	local loadFrame = Instance.new("Frame")
	loadFrame.Size = UDim2.fromScale(1, 1)
	loadFrame.BackgroundColor3 = Color3.fromRGB(8, 6, 14)
	loadFrame.BorderSizePixel = 0
	loadFrame.ZIndex = 200
	loadFrame.Parent = gui
	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(240, 110)
	card.BackgroundColor3 = C.panel
