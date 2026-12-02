-- FIXUS BOT v20 | sem equip spam | borda redonda
-- made by fickus
local Players=game:GetService("Players")
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("RunService")
local SS=game:GetService("SoundService")
local VU=game:GetService("VirtualUser")
local plr=Players.LocalPlayer
local pg=plr:WaitForChild("PlayerGui")
local cam=workspace.CurrentCamera

pcall(function() local o=pg:FindFirstChild("FixusBot") if o then o:Destroy() end end)

local gui=Instance.new("ScreenGui")
gui.Name="FixusBot" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=pg

local C={
	panel=Color3.fromRGB(14,10,22),panel2=Color3.fromRGB(20,14,32),
	purple=Color3.fromRGB(160,70,255),purple2=Color3.fromRGB(120,40,220),
	neon=Color3.fromRGB(200,120,255),white=Color3.fromRGB(240,235,255),
	muted=Color3.fromRGB(140,120,170),red=Color3.fromRGB(220,40,55),
	green=Color3.fromRGB(40,190,90),battle=Color3.fromRGB(170,60,255),
}
local modes={{name="Battle",color=C.battle},{name="KILL DANGER",color=C.red}}
local modeIdx,running,targets,killLoop=1,false,{},nil
local RANGE={150,99999999}
local range=RANGE[1]
local expanded,stats={}, {ws=120,jp=100}
local curTarget,nextTarget=nil,nil
local lastEquip=0

local function play(id,v)
	pcall(function()
		local s=Instance.new("Sound") s.SoundId="rbxassetid://"..id s.Volume=v or .3
		s.Parent=SS s:Play() s.Ended:Connect(function() s:Destroy() end)
		task.delay(2.5,function() if s and s.Parent then s:Destroy() end end)
	end)
end
local function corner(o,r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 14) c.Parent=o end
local function stroke(o,col,th,tr)
	local s=Instance.new("UIStroke") s.Color=col or C.purple s.Thickness=th or 1.5
	s.Transparency=tr or .2 s.Parent=o return s
end
local savedCam=nil
local function lockCam(on)
	if on then if not savedCam then savedCam=cam.CameraType cam.CameraType=Enum.CameraType.Scriptable end
	else if savedCam then cam.CameraType=savedCam savedCam=nil end end
end

pcall(function() plr.Idled:Connect(function() pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end) end) end)
pcall(function() workspace.FallenPartsDestroyHeight=-math.huge end)
RS.Heartbeat:Connect(function()
	if not running then return end
	local ch=plr.Character local root=ch and ch:FindFirstChild("HumanoidRootPart")
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	if root and hum and root.Position.Y<-50 then
		pcall(function()
			root.CFrame=CFrame.new(root.Position.X,10,root.Position.Z)
			root.AssemblyLinearVelocity=Vector3.zero
			hum.Health=math.max(hum.Health,hum.MaxHealth*.5)
		end)
	end
end)

local function findTool()
	local names={"SledgeHammer","Sledgehammer","Sledge","KatanaGroup","Katana","LightSword","AzureSword"}
	local ch=plr.Character
	local function bag(c)
		if not c then return end
		for _,n in ipairs(names) do local t=c:FindFirstChild(n) if t and t:IsA("Tool") then return t end end
	end
	local t=bag(ch) or bag(plr.Backpack)
	if t then return t end
	if ch then local e=ch:FindFirstChildOfClass("Tool") if e then return e end end
	for _,x in ipairs(plr.Backpack:GetChildren()) do if x:IsA("Tool") then return x end end
end

local function equipOnce()
	local ch=plr.Character if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid") if not hum then return end
	local already=ch:FindFirstChildOfClass("Tool") if already then return already end
	if tick()-lastEquip<.8 then return end
	lastEquip=tick()
	local tool=findTool()
	if tool then pcall(function() hum:EquipTool(tool) end) return tool end
end

local function expandHandle(tool)
	if not tool then return end
	local h=tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not h then return end
	if not expanded[h] then expanded[h]=h.Size end
	local r=(modeIdx==2) and 2000 or 150
	h.Size=Vector3.new(r,r,r) h.Transparency=.9 h.CanCollide=false
	pcall(function() h.Massless=true end)
end

local function attack(tool,tChar,tRoot)
	if not tool or not tChar or not tRoot then return end
	local h=tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if h and firetouchinterest then
		pcall(function()
			firetouchinterest(h,tRoot,0) firetouchinterest(h,tRoot,1)
			for _,p in ipairs(tChar:GetChildren()) do
				if p:IsA("BasePart") then firetouchinterest(h,p,0) firetouchinterest(h,p,1) end
			end
		end)
	end
	pcall(function() tool:Activate() end)
end

local function validTargets()
	local list={}
	for _,p in ipairs(targets) do
		if p and p.Parent and p~=plr then
			local ch=p.Character
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local root=ch and ch:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health>0 and hum:GetState()~=Enum.HumanoidStateType.Dead
				and not ch:FindFirstChildOfClass("ForceField") then
				list[#list+1]=p
			end
		end
	end
	return list
end

local function stopKill()
	if killLoop then task.cancel(killLoop) killLoop=nil end
	curTarget,nextTarget=nil,nil
end

local function startKill()
	stopKill()
	killLoop=task.spawn(function()
		local stuck={}
		while running do
			local list=validTargets()
			if #list==0 then curTarget,nextTarget=nil,nil task.wait(.2)
			else
				local ch=plr.Character
				local root=ch and ch:FindFirstChild("HumanoidRootPart")
				local hum=ch and ch:FindFirstChildOfClass("Humanoid")
				if root and hum then
					curTarget,nextTarget=list[1],list[2]
					local tc=curTarget.Character
					local tr=tc and tc:FindFirstChild("HumanoidRootPart")
					local th=tc and tc:FindFirstChildOfClass("Humanoid")
					if tr and th and th.Health>0 then
						local dist=(tr.Position-root.Position).Magnitude
						local tool=equipOnce()
						expandHandle(tool)
						hum.WalkSpeed=(dist>8) and stats.ws or 45
						hum.JumpPower=stats.jp
						if dist>5 then hum:MoveTo(tr.Position) end
						pcall(function()
							root.CFrame=CFrame.new(root.Position,Vector3.new(tr.Position.X,root.Position.Y,tr.Position.Z))
						end)
						if dist<=range then attack(tool,tc,tr) end
						local n=curTarget.Name
						stuck[n]=stuck[n] or tick()
						if tick()-stuck[n]>4 and #list>1 then
							for i,p in ipairs(targets) do
								if p==curTarget then table.remove(targets,i) table.insert(targets,p) break end
							end
							stuck[n]=nil
						end
					end
				end
				task.wait(.05)
			end
		end
		killLoop=nil
	end)
end

-- loading rapido
do
	local lf=Instance.new("Frame") lf.Size=UDim2.fromScale(1,1) lf.BackgroundColor3=Color3.fromRGB(8,6,14)
	lf.BorderSizePixel=0 lf.ZIndex=200 lf.Parent=gui
	local card=Instance.new("Frame") card.AnchorPoint=Vector2.new(.5,.5) card.Position=UDim2.fromScale(.5,.5)
	card.Size=UDim2.fromOffset(240,100) card.BackgroundColor3=C.panel card.BorderSizePixel=0 card.ZIndex=201 card.Parent=lf
	corner(card,20) stroke(card,C.neon,2,.15)
	local tl=Instance.new("TextLabel") tl.Size=UDim2.new(1,-16,0,36) tl.Position=UDim2.fromOffset(8,14)
