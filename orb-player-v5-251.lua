--[[ Orb Player Only v5-251 | made by fickus
  FIXES vs v5-250:
  - Anti-fling / anti-teleport do jogador local (proteção de distância + repulsão)
  - Chasing nunca mais fica infinito (timeout forçado + limpeza garantida)
  - Auto-click mais confiável
  - Sweep mais leve e seguro
  - 250 orbs | stick 10s | CanCollide true | animação preservada
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
if not player then
	warn("[OrbPlayer] no LocalPlayer")
	return
end

local COUNT = 250
local DELAY = 0.008
local BATCH = 20
local SIZE = Vector3.new(0.85, 0.85, 0.85)
local STICK_TIME = 10.0
local CHASE_SPEED = 320
local SAFE_DIST = 14 -- distância mínima do seu personagem para evitar fling

local orbes = {}
local stickConn = nil
local addedConn = nil
local sizeConn = nil
local loopAtivo = false
local alvo = nil
local dragging = false
local dragStart = nil
local startPos = nil

local function sound(id, vol)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. tostring(id)
	s.Volume = vol or 0.4
	s.Parent = workspace
	s:Play()
	Debris:AddItem(s, 2)
end

local function getTool()
	local function check(container)
		if not container then return nil end
		for _, v in ipairs(container:GetChildren()) do
			if v:IsA("Tool") and v:FindFirstChild("StartCharge") then
				return v
			end
		end
		return nil
	end
	return check(player.Character) or check(player.Backpack)
end

local function equipTool()
	local tool = getTool()
	if not tool then return nil end
	for _ = 1, 6 do
		if tool and tool.Parent == player.Backpack then
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum:EquipTool(tool)
				end)
				task.wait(0.12)
			end
		end
		tool = getTool()
		if tool and tool.Parent ~= player.Backpack then
			return tool
		end
		task.wait(0.08)
	end
	return getTool()
end

local function getTorso(plr)
	if not plr then return nil end
	local char = plr.Character
	if not char then return nil end
	return char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("LowerTorso")
end

local function getLocalHRP()
	local char = player.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
end

local function clearTrack()
	if addedConn then
		addedConn:Disconnect()
		addedConn = nil
	end
	if sizeConn then
		sizeConn:Disconnect()
		sizeConn = nil
	end
end

local function stopStick()
	if stickConn then
		stickConn:Disconnect()
		stickConn = nil
	end
end

local function isValidOrb(obj)
	if not obj or not obj.Parent then return false end
	if not obj:IsA("BasePart") then return false end
	if obj.Shape ~= Enum.PartType.Ball then return false end
	local c = obj.Color
	return c.R < 0.25 and c.G < 0.25 and c.B < 0.25
end

local function claimOrb(obj)
	if not isValidOrb(obj) then return end
	-- nunca claim partes do próprio personagem
	if player.Character and obj:IsDescendantOf(player.Character) then return end

	pcall(function()
		obj.Size = SIZE
		obj.CanCollide = true
		obj.Massless = true
		obj.Anchored = false
	end)
	pcall(function()
		obj:SetNetworkOwner(player)
	end)
	pcall(function()
		if sethiddenproperty then
			sethiddenproperty(obj, "NetworkIsSleeping", false)
		end
	end)
	pcall(function()
		if alvo then
			local t = getTorso(alvo)
			if t then
				local dir = (t.Position - obj.Position)
				if dir.Magnitude > 0.01 then
					obj.AssemblyLinearVelocity = dir.Unit * 160 + Vector3.new(0, 35, 0)
				else
					obj.AssemblyLinearVelocity = Vector3.new(0, 35, 0)
				end
			end
		end
	end)
end

local function startTrack()
	clearTrack()
	orbes = {}
	addedConn = workspace.DescendantAdded:Connect(function(obj)
		if isValidOrb(obj) then
			claimOrb(obj)
			table.insert(orbes, obj)
		end
	end)
	sizeConn = RunService.Heartbeat:Connect(function()
		for i = #orbes, 1, -1 do
			local o = orbes[i]
			if o and o.Parent and isValidOrb(o) then
				if o.Size ~= SIZE then
					pcall(function()
						o.Size = SIZE
					end)
				end
			else
				table.remove(orbes, i)
			end
		end
	end)
end

local function autoClick()
	pcall(function()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(500, 500)
		local x, y = vp.X * 0.5, vp.Y * 0.55
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
		task.wait(0.025)
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
	end)
end

local function autoRelease(tool)
	if not tool then return end
	-- mais tentativas curtas e limpas
	for _ = 1, 8 do
		pcall(function()
			tool:Activate()
		end)
		autoClick()
		task.wait(0.04)
	end
	pcall(function()
		tool:Deactivate()
	end)
	task.wait(0.03)
	for _ = 1, 4 do
		pcall(function()
			tool:Activate()
		end)
		autoClick()
		task.wait(0.035)
	end
end

local function sweepOrbs()
	-- sweep mais leve: só filhos diretos + alguns containers comuns
	local function scan(container)
		if not container then return end
		for _, obj in ipairs(container:GetChildren()) do
			if isValidOrb(obj) then
				local found = false
				for _, o in ipairs(orbes) do
					if o == obj then found = true break end
				end
				if not found then
					claimOrb(obj)
					table.insert(orbes, obj)
				else
					claimOrb(obj)
				end
			end
		end
	end
	scan(workspace)
	pcall(function()
		local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("map")
		if map then scan(map) end
	end)
end

local function startStick(target)
	stopStick()
	stickConn = RunService.Heartbeat:Connect(function()
		if not loopAtivo then return end
		if not target or not target.Parent then return end
		local torso = getTorso(target)
		if not torso then return end

		local pos = torso.Position
		local tVel = Vector3.zero
		pcall(function() tVel = torso.AssemblyLinearVelocity end)

		local localHRP = getLocalHRP()
		local localPos = localHRP and localHRP.Position or nil

		for i = #orbes, 1, -1 do
			local o = orbes[i]
			if o and o.Parent and isValidOrb(o) then
				pcall(function()
					o:SetNetworkOwner(player)
					o.Anchored = false
					o.CanCollide = true
					o.Massless = true

					local op = o.Position
					local delta = pos - op
					local dist = delta.Magnitude

					-- PROTEÇÃO ANTI-FLING / ANTI-TELEPORT
					-- se o orbe estiver muito perto de VOCÊ, empurra ele pra longe
					if localPos then
						local dLocal = (op - localPos).Magnitude
						if dLocal < SAFE_DIST then
							local away = (op - localPos)
							if away.Magnitude > 0.01 then
								o.AssemblyLinearVelocity = away.Unit * 90 + Vector3.new(0, 25, 0)
								-- não aplica CFrame agressivo perto de você
								return
							end
						end
					end

					local ox = (math.random() - 0.5) * 0.55
					local oy = (math.random() - 0.5) * 0.30
					local oz = (math.random() - 0.5) * 0.55
					local goal = pos + Vector3.new(ox, 0.12 + oy, oz)
					local vel = o.AssemblyLinearVelocity

					if op.Y < pos.Y - 1.8 or (vel and vel.Y < -10) then
						-- anti-ground
						o.CFrame = CFrame.new(op:Lerp(goal, 0.50))
						local upDir = (goal - op)
						if upDir.Magnitude > 0.01 then
							o.AssemblyLinearVelocity = upDir.Unit * math.clamp(dist * 3.2, 220, 2200) + Vector3.new(0, 28, 0)
						end
					elseif dist > 180 then
						local pull = pos + (op - pos).Unit * 35
						o.CFrame = CFrame.new(op:Lerp(pull, 0.30))
						local dir = (goal - op)
						if dir.Magnitude > 0.01 then
							o.AssemblyLinearVelocity = dir.Unit * math.min(dist * 3.8, 2600) + tVel
						end
					elseif dist > 9 then
						local lead = tVel * math.clamp(dist / CHASE_SPEED, 0, 0.32)
						local dir = (goal + lead - op)
						local speed = math.clamp(dist * 2.6, CHASE_SPEED, 2000)
						if dir.Magnitude > 0.01 then
							o.AssemblyLinearVelocity = dir.Unit * speed + tVel
						end
					elseif dist > 1.6 then
						o.AssemblyLinearVelocity = delta.Unit * (CHASE_SPEED * 1.15) + tVel
						o.CFrame = CFrame.new(op:Lerp(goal, 0.40))
					else
						-- grudado
						o.CFrame = CFrame.new(goal)
						o.AssemblyLinearVelocity = tVel
						o.AssemblyAngularVelocity = Vector3.zero
					end
				end)
			else
				table.remove(orbes, i)
			end
		end
	end)
end

-- GUI
local oldGui = player.PlayerGui:FindFirstChild("OrbPlayerOnly")
if oldGui then oldGui:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "OrbPlayerOnly"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder = 999
sg.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 260, 0, 200)
frame.Position = UDim2.new(0.5, -130, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(22, 12, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(90, 40, 140)
stroke.Thickness = 1.5

local bar = Instance.new("Frame")
bar.Name = "TitleBar"
bar.Size = UDim2.new(1, 0, 0, 36)
bar.BackgroundColor3 = Color3.fromRGB(42, 22, 58)
bar.BorderSizePixel = 0
bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 14)
local barFix = Instance.new("Frame")
barFix.Size = UDim2.new(1, 0, 0, 12)
barFix.Position = UDim2.new(0, 0, 1, -12)
barFix.BackgroundColor3 = Color3.fromRGB(42, 22, 58)
barFix.BorderSizePixel = 0
barFix.Parent = bar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Orb Player v5-251"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = bar

local btnClose = Instance.new("TextButton")
btnClose.Size = UDim2.new(0, 28, 0, 28)
btnClose.Position = UDim2.new(1, -32, 0.5, -14)
btnClose.BackgroundColor3 = Color3.fromRGB(210, 45, 45)
btnClose.Text = "X"
btnClose.TextColor3 = Color3.fromRGB(255, 255, 255)
btnClose.Font = Enum.Font.GothamBold
btnClose.TextSize = 13
btnClose.Parent = bar
Instance.new("UICorner", btnClose).CornerRadius = UDim.new(0, 7)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.new(0, 10, 0, 44)
status.BackgroundTransparency = 1
status.Text = "Select a player"
status.TextColor3 = Color3.fromRGB(160, 160, 175)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.Parent = frame

local btnPick = Instance.new("TextButton")
btnPick.Name = "BtnPick"
btnPick.Size = UDim2.new(0.9, 0, 0, 36)
btnPick.Position = UDim2.new(0.05, 0, 0, 72)
btnPick.BackgroundColor3 = Color3.fromRGB(90, 50, 140)
btnPick.Text = "Choose Player"
btnPick.TextColor3 = Color3.fromRGB(255, 255, 255)
btnPick.Font = Enum.Font.GothamBold
btnPick.TextSize = 14
btnPick.Parent = frame
Instance.new("UICorner", btnPick).CornerRadius = UDim.new(0, 9)

local btnStart = Instance.new("TextButton")
btnStart.Name = "BtnStart"
btnStart.Size = UDim2.new(0.9, 0, 0, 40)
btnStart.Position = UDim2.new(0.05, 0, 0, 118)
btnStart.BackgroundColor3 = Color3.fromRGB(143, 43, 238)
btnStart.Text = "Start"
btnStart.TextColor3 = Color3.fromRGB(255, 255, 255)
btnStart.Font = Enum.Font.GothamBold
btnStart.TextSize = 15
btnStart.Parent = frame
Instance.new("UICorner", btnStart).CornerRadius = UDim.new(0, 9)

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(1, 0, 0, 16)
credit.Position = UDim2.new(0, 0, 1, -20)
credit.BackgroundTransparency = 1
credit.Text = "made by fickus | v5-251 | anti-fling"
credit.TextColor3 = Color3.fromRGB(90, 90, 110)
credit.Font = Enum.Font.Gotham
credit.TextSize = 11
credit.Parent = frame

-- Player list
local listF = Instance.new("Frame")
listF.Name = "PlayerList"
listF.Size = UDim2.new(0, 0, 0, 0)
listF.Position = UDim2.new(0.5, 0, 0.5, 0)
listF.AnchorPoint = Vector2.new(0.5, 0.5)
listF.BackgroundColor3 = Color3.fromRGB(28, 16, 40)
listF.BorderSizePixel = 0
listF.Visible = false
listF.Parent = sg
Instance.new("UICorner", listF).CornerRadius = UDim.new(0, 14)
local listStroke = Instance.new("UIStroke", listF)
listStroke.Color = Color3.fromRGB(110, 50, 170)
listStroke.Thickness = 1.5

local listTitle = Instance.new("TextLabel")
listTitle.Size = UDim2.new(1, -16, 0, 28)
listTitle.Position = UDim2.new(0, 8, 0, 8)
listTitle.BackgroundTransparency = 1
listTitle.Text = "Select Player"
listTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
listTitle.Font = Enum.Font.GothamBold
listTitle.TextSize = 15
listTitle.TextXAlignment = Enum.TextXAlignment.Left
listTitle.Parent = listF

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 0, 220)
scroll.Position = UDim2.new(0, 8, 0, 40)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = listF
local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local btnConfirm = Instance.new("TextButton")
btnConfirm.Size = UDim2.new(0.42, 0, 0, 32)
btnConfirm.Position = UDim2.new(0.05, 0, 1, -42)
btnConfirm.BackgroundColor3 = Color3.fromRGB(40, 180, 90)
btnConfirm.Text = "Confirm"
btnConfirm.TextColor3 = Color3.fromRGB(255, 255, 255)
btnConfirm.Font = Enum.Font.GothamBold
btnConfirm.TextSize = 13
btnConfirm.Parent = listF
Instance.new("UICorner", btnConfirm).CornerRadius = UDim.new(0, 8)

local btnCancel = Instance.new("TextButton")
btnCancel.Size = UDim2.new(0.42, 0, 0, 32)
btnCancel.Position = UDim2.new(0.53, 0, 1, -42)
btnCancel.BackgroundColor3 = Color3.fromRGB(210, 45, 45)
btnCancel.Text = "Cancel"
btnCancel.TextColor3 = Color3.fromRGB(255, 255, 255)
btnCancel.Font = Enum.Font.GothamBold
btnCancel.TextSize = 13
btnCancel.Parent = listF
Instance.new("UICorner", btnCancel).CornerRadius = UDim.new(0, 8)

local tempPick = nil

local function rebuildList()
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	local list = Players:GetPlayers()
	table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
	local n = 0
	for i, plr in ipairs(list) do
		if plr ~= player then
			n = n + 1
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -6, 0, 34)
			b.BackgroundColor3 = (tempPick == plr) and Color3.fromRGB(120, 50, 200) or Color3.fromRGB(55, 30, 80)
			b.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.LayoutOrder = i
			b.Parent = scroll
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
			b.MouseButton1Click:Connect(function()
				tempPick = plr
				for _, x in ipairs(scroll:GetChildren()) do
					if x:IsA("TextButton") then x.BackgroundColor3 = Color3.fromRGB(55, 30, 80) end
				end
				b.BackgroundColor3 = Color3.fromRGB(120, 50, 200)
			end)
		end
	end
	scroll.CanvasSize = UDim2.new(0, 0, 0, n * 39)
end

local function openList()
	tempPick = alvo
	rebuildList()
	listF.Visible = true
	listF.Size = UDim2.new(0, 0, 0, 0)
	TweenService:Create(listF, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Size = UDim2.new(0, 260, 0, 320) }):Play()
	task.spawn(function()
		while listF.Visible do
			task.wait(1.2)
			if listF.Visible then rebuildList() end
		end
	end)
end

local function closeList()
	local t = TweenService:Create(listF, TweenInfo.new(0.15), { Size = UDim2.new(0, 0, 0, 0) })
	t:Play()
	t.Completed:Connect(function() listF.Visible = false end)
end

local function oneWave(target)
	local tool = equipTool()
	if not tool then
		status.Text = "Tool not found!"
		status.TextColor3 = Color3.fromRGB(255, 70, 70)
		return false
	end
	local sc = tool:FindFirstChild("StartCharge")
	if not sc then
		status.Text = "StartCharge missing"
		status.TextColor3 = Color3.fromRGB(255, 70, 70)
		return false
	end

	startTrack()
	startStick(target)

	status.Text = "Charging " .. tostring(COUNT) .. "..."
	status.TextColor3 = Color3.fromRGB(255, 200, 60)

	for i = 1, COUNT do
		if not loopAtivo then
			stopStick()
			clearTrack()
			return false
		end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			status.Text = "Respawn..."
			task.wait(0.35)
			tool = equipTool()
			sc = tool and tool:FindFirstChild("StartCharge")
			if not sc then
				stopStick()
				clearTrack()
				return false
			end
		end
		pcall(function() sc:FireServer() end)
		if i % BATCH == 0 then
			status.Text = "Charging " .. tostring(i) .. "/" .. tostring(COUNT)
			task.wait(DELAY)
		end
	end
	task.wait(0.04)

	if not loopAtivo then
		stopStick()
		clearTrack()
		return false
	end

	status.Text = "Releasing (auto-click)..."
	status.TextColor3 = Color3.fromRGB(255, 200, 60)
	task.wait(0.04)
	autoRelease(tool)
	task.wait(0.20)
	sweepOrbs()
	task.wait(0.12)
	sweepOrbs()

	if not loopAtivo then
		stopStick()
		clearTrack()
		return false
	end

	status.Text = "Chasing " .. (target.DisplayName or target.Name)
	status.TextColor3 = Color3.fromRGB(200, 120, 255)

	local t0 = os.clock()
	local lastSweep = 0
	while loopAtivo and (os.clock() - t0) < STICK_TIME do
		-- checagens de segurança a cada ciclo
		if not target or not target.Parent then
			break
		end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health <= 0 then
			status.Text = "Died — waiting respawn..."
		end
		if os.clock() - lastSweep > 1.4 then
			sweepOrbs()
			lastSweep = os.clock()
		end
		task.wait(0.12)
	end

	-- LIMPEZA FORÇADA (nunca deixa chasing infinito)
	stopStick()
	clearTrack()
	for _, o in ipairs(orbes) do
		pcall(function()
			if o and o.Parent then
				o:Destroy()
			end
		end)
	end
	orbes = {}
	return true
end

local function stopLoop()
	loopAtivo = false
	stopStick()
	clearTrack()
	orbes = {}
	status.Text = "Stopped by user"
	status.TextColor3 = Color3.fromRGB(255, 160, 50)
	btnStart.Text = "Start"
	btnPick.Text = "Choose Player"
	btnPick.BackgroundColor3 = Color3.fromRGB(90, 50, 140)
end

local function startLoop()
	if not alvo or not alvo.Parent then
		status.Text = "Select a player first"
		status.TextColor3 = Color3.fromRGB(255, 160, 50)
		return
	end
	if loopAtivo then return end
	loopAtivo = true
	btnStart.Text = "Running..."
	btnPick.Text = "Stop"
	btnPick.BackgroundColor3 = Color3.fromRGB(210, 45, 45)

	task.spawn(function()
		while loopAtivo do
			if not alvo or not alvo.Parent then
				status.Text = "Target left"
				status.TextColor3 = Color3.fromRGB(255, 70, 70)
				break
			end

			if not getTool() then
				status.Text = "Waiting tool..."
				for _ = 1, 25 do
					if getTool() or not loopAtivo then break end
					task.wait(0.2)
				end
			end

			local ok = oneWave(alvo)
			if not loopAtivo then break end

			if not ok then
				status.Text = "Retry after death..."
				task.wait(0.55)
				equipTool()
			else
				status.Text = "Next wave..."
				status.TextColor3 = Color3.fromRGB(160, 160, 175)
				task.wait(0.22)
			end
		end

		loopAtivo = false
		stopStick()
		clearTrack()
		btnStart.Text = "Start"
		btnPick.Text = "Choose Player"
		btnPick.BackgroundColor3 = Color3.fromRGB(90, 50, 140)
		if not string.find(tostring(status.Text), "Target left") and not string.find(tostring(status.Text), "Stopped") then
			status.Text = "Stopped"
			status.TextColor3 = Color3.fromRGB(255, 160, 50)
		end
	end)
end

local function hookCharacter(char)
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 8)
	if not hum then return end
	hum.Died:Connect(function()
		if loopAtivo then
			status.Text = "Died — respawn auto..."
			status.TextColor3 = Color3.fromRGB(255, 160, 50)
		end
	end)
	task.delay(0.45, function()
		if loopAtivo then equipTool() end
	end)
end

if player.Character then hookCharacter(player.Character) end
player.CharacterAdded:Connect(function(char)
	hookCharacter(char)
	if loopAtivo then
		task.wait(0.7)
		equipTool()
		status.Text = "Respawned — continuing"
		status.TextColor3 = Color3.fromRGB(120, 255, 140)
	end
end)

btnPick.MouseButton1Click:Connect(function()
	sound(6895079853, 0.35)
	if loopAtivo then stopLoop() else openList() end
end)

btnStart.MouseButton1Click:Connect(function()
	sound(6895079853, 0.35)
	if loopAtivo then return end
	startLoop()
end)

btnConfirm.MouseButton1Click:Connect(function()
	if not tempPick then return end
	alvo = tempPick
	closeList()
	status.Text = "Target: " .. (alvo.DisplayName or alvo.Name)
	status.TextColor3 = Color3.fromRGB(200, 140, 255)
	sound(6026984224, 0.4)
end)

btnCancel.MouseButton1Click:Connect(function()
	sound(6895079853, 0.3)
	closeList()
end)

btnClose.MouseButton1Click:Connect(function()
	stopLoop()
	sg:Destroy()
end)

bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)
bar.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

print("[Orb Player Only v5-251] loaded | 250 orbs | anti-fling | no infinite chase")
