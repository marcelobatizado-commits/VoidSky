modeBtn.TextColor3=C.white modeBtn.BorderSizePixel=0 modeBtn.Visible=false modeBtn.Parent=body corner(modeBtn,12)
local modeSt=stroke(modeBtn,C.neon,1.2,.25)
local selBtn=Instance.new("TextButton") selBtn.Size=UDim2.new(1,0,0,36) selBtn.Position=UDim2.fromOffset(0,136)
selBtn.BackgroundColor3=C.purple2 selBtn.Text="Selecionar alvos" selBtn.Font=Enum.Font.GothamBold selBtn.TextSize=13
selBtn.TextColor3=C.white selBtn.BorderSizePixel=0 selBtn.Visible=false selBtn.Parent=body corner(selBtn,12)
local credit=Instance.new("TextLabel") credit.Size=UDim2.new(1,0,0,20) credit.Position=UDim2.fromOffset(0,184)
credit.BackgroundTransparency=1 credit.Text="made by fickus" credit.Font=Enum.Font.GothamBold credit.TextSize=13
credit.TextColor3=C.neon credit.Parent=body

modeBtn.MouseButton1Click:Connect(function()
	modeIdx=modeIdx%#modes+1 range=RANGE[modeIdx]
	modeBtn.Text=modes[modeIdx].name modeBtn.BackgroundColor3=modes[modeIdx].color modeSt.Color=modes[modeIdx].color
	play(6895079853,.2)
end)

local listGui=nil
local function closeList() if listGui then listGui:Destroy() listGui=nil end end
local function openList()
	closeList()
	listGui=Instance.new("Frame") listGui.Size=UDim2.fromOffset(220,260) listGui.Position=UDim2.new(.5,160,.5,-130)
	listGui.BackgroundColor3=C.panel listGui.BorderSizePixel=0 listGui.Parent=gui corner(listGui,18) stroke(listGui,C.neon,1.8,.15)
	local lt=Instance.new("TextLabel") lt.Size=UDim2.new(1,-12,0,32) lt.Position=UDim2.fromOffset(8,6)
	lt.BackgroundTransparency=1 lt.Text="Alvos" lt.Font=Enum.Font.GothamBold lt.TextSize=14 lt.TextColor3=C.white
	lt.TextXAlignment=Enum.TextXAlignment.Left lt.Parent=listGui
	local sc=Instance.new("ScrollingFrame") sc.Size=UDim2.new(1,-16,1,-90) sc.Position=UDim2.fromOffset(8,40)
	sc.BackgroundTransparency=1 sc.BorderSizePixel=0 sc.ScrollBarThickness=4 sc.CanvasSize=UDim2.new(0,0,0,0) sc.Parent=listGui
	local lay=Instance.new("UIListLayout") lay.Padding=UDim.new(0,4) lay.Parent=sc
	local temp={} for _,p in ipairs(targets) do temp[p]=true end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=plr then
			local b=Instance.new("TextButton") b.Size=UDim2.new(1,-4,0,30)
			b.BackgroundColor3=temp[p] and C.green or C.panel2 b.Text=p.Name b.Font=Enum.Font.Gotham
			b.TextSize=12 b.TextColor3=C.white b.BorderSizePixel=0 b.Parent=sc corner(b,8)
			b.MouseButton1Click:Connect(function()
				if temp[p] then temp[p]=nil else temp[p]=true end
				b.BackgroundColor3=temp[p] and C.green or C.panel2 play(6895079853,.15)
			end)
		end
	end
	sc.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+8)
	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sc.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+8)
	end)
	local ok=Instance.new("TextButton") ok.Size=UDim2.new(1,-16,0,34) ok.Position=UDim2.new(0,8,1,-42)
	ok.BackgroundColor3=C.purple2 ok.Text="OK" ok.Font=Enum.Font.GothamBold ok.TextSize=14
	ok.TextColor3=C.white ok.BorderSizePixel=0 ok.Parent=listGui corner(ok,10)
	ok.MouseButton1Click:Connect(function()
		targets={} for p,_ in pairs(temp) do targets[#targets+1]=p end
		closeList() if running and #targets>0 then startKill() end play(6026981690,.3)
	end)
end
selBtn.MouseButton1Click:Connect(function() play(6895079853,.2) if listGui then closeList() else openList() end end)

local function setState(on,anim)
	running=on
	local tw=track.AbsoluteSize.X if tw<10 then tw=260 end
	local km=math.max(tw-48,10)
	if on then
		track.BackgroundColor3=C.red tLab.Text="<  PARAR" tLab.Position=UDim2.fromOffset(8,0) kIc.Text="<"
		status.Text="Ligado · sem equip spam" status.TextColor3=C.neon
		modeBtn.Visible=true selBtn.Visible=true play(6026981690,.32)
		if anim then TS:Create(knob,TweenInfo.new(.2),{Position=UDim2.fromOffset(km,4)}):Play()
		else knob.Position=UDim2.fromOffset(km,4) end
		openList()
	else
		track.BackgroundColor3=C.green tLab.Text="COMECAR  >" tLab.Position=UDim2.fromOffset(52,0) kIc.Text=">"
		status.Text="Desligado" status.TextColor3=C.muted
		modeBtn.Visible=false selBtn.Visible=false stopKill() closeList() targets={}
		play(6026984220,.25)
		if anim then TS:Create(knob,TweenInfo.new(.2),{Position=UDim2.fromOffset(4,4)}):Play()
		else knob.Position=UDim2.fromOffset(4,4) end
	end
end

do local drag,sx,sk
	local function begin(i) drag=true lockCam(true) sx=i.Position.X sk=knob.Position.X.Offset end
	local function finish()
		if not drag then return end drag=false lockCam(false)
		local tw=track.AbsoluteSize.X local km=math.max(tw-48,10)
		if knob.Position.X.Offset>=km*.5 then setState(true,true) else setState(false,true) end
	end
	knob.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then begin(i) end end)
	track.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then begin(i) end end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then finish() end end)
	UIS.InputChanged:Connect(function(i)
		if not drag then return end
		if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
			local tw=track.AbsoluteSize.X local km=math.max(tw-48,10)
			local nx=math.clamp(sk+(i.Position.X-sx),4,km)
			knob.Position=UDim2.fromOffset(nx,4)
			local t=(nx-4)/math.max(km-4,1)
			track.BackgroundColor3=C.green:Lerp(C.red,t)
		end
	end)
end

local rz=Instance.new("TextButton") rz.Size=UDim2.fromOffset(24,24) rz.Position=UDim2.new(1,-24,1,-24)
rz.BackgroundColor3=C.purple2 rz.BackgroundTransparency=.3 rz.Text="" rz.BorderSizePixel=0 rz.Parent=main corner(rz,8)
do local resz,sp,sw local aspect=BW/BH
	rz.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			resz=true lockCam(true) sp=i.Position sw=main.AbsoluteSize.X end end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			if resz then resz=false lockCam(false) end end end)
	UIS.InputChanged:Connect(function(i)
		if not resz then return end
		if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
			local d=((i.Position.X-sp.X)+(i.Position.Y-sp.Y))*.5
			local nw=math.clamp(sw+d,240,600)
			main.Size=UDim2.fromOffset(nw,nw/aspect)
		end
	end)
end

task.spawn(function()
	while main.Parent do
		TS:Create(mStroke,TweenInfo.new(1.2),{Transparency=.05}):Play() task.wait(1.2)
		TS:Create(mStroke,TweenInfo.new(1.2),{Transparency=.35}):Play() task.wait(1.2)
	end
end)

print("[FIXUS v20] sem equip spam | borda redonda | kill aura")
