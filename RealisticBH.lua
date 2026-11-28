-- Realistic BH v1.0
-- Brookhaven Troll GUI — V24.5
-- Delta Executor is the ideal executor
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")
local Lighting         = game:GetService("Lighting")
local Workspace        = game:GetService("Workspace")
local StarterGui       = game:GetService("StarterGui")

local LP     = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ═══════════════════════════════════════════════════
--  THEME  (Red Flow)
-- ═══════════════════════════════════════════════════
local T = {
    BG       = Color3.fromRGB(8,  6,  6),
    Surface  = Color3.fromRGB(16, 10, 10),
    Surface2 = Color3.fromRGB(24, 14, 14),
    Surface3 = Color3.fromRGB(34, 20, 20),
    Accent   = Color3.fromRGB(220, 38, 38),
    AccentBrt= Color3.fromRGB(255, 70, 70),
    AccentDim= Color3.fromRGB(100, 15, 15),
    AccentGlow=Color3.fromRGB(180, 20, 20),
    Text     = Color3.fromRGB(240, 230, 230),
    TextSub  = Color3.fromRGB(180, 155, 155),
    TextDim  = Color3.fromRGB(100, 75,  75),
    Border   = Color3.fromRGB(55,  25, 25),
    BorderBrt= Color3.fromRGB(90,  35, 35),
    Green    = Color3.fromRGB(46, 213, 115),
    GreenDim = Color3.fromRGB(12, 55,  30),
    Red      = Color3.fromRGB(255, 70,  70),
    RedDim   = Color3.fromRGB(55,  10, 10),
}

-- ═══════════════════════════════════════════════════
--  STATE
-- ═══════════════════════════════════════════════════
local State = {
    noclip=false, fly=false, speed=16, flySpeed=60,
    infinite=false, godmode=false, invisible=false,
    esp=false, fullbright=false,
    spamLoop=nil, spamMsg="",
    connections={}, espBoxes={},
    flyUp=false, flyDown=false,
    chatSpam=false, fakeAdmin=false,
    lagspikeActive=false,
    killAura=false, killAuraConn=nil,
    freezeAll=false,
    rainActive=false, rainConn=nil,
    soundId="", soundLoop=false,
    ambushActive=false,
}

-- ═══════════════════════════════════════════════════
--  UTILS
-- ═══════════════════════════════════════════════════
local function notify(title, text, dur)
    pcall(function()
        StarterGui:SetCore("SendNotification",{Title=title,Text=text,Duration=dur or 3})
    end)
end
local function getRootPart(p)
    local c = p.Character
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso"))
end
local function getHum(p)
    local c = p.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getPlayer(q)
    q = q:lower()
    if q == "me" then return LP end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #q) == q then return p end
    end
end
local function getPlayers(q)
    q = q:lower()
    if q == "all" then
        return Players:GetPlayers()
    elseif q == "others" then
        local t = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(t, p) end
        end
        return t
    end
    local p = getPlayer(q)
    return p and {p} or {}
end

-- ═══════════════════════════════════════════════════
--  CORE FEATURES
-- ═══════════════════════════════════════════════════

-- Noclip
local function setNoclip(e)
    State.noclip = e
    if e then
        State.connections.noclip = RunService.Stepped:Connect(function()
            if LP.Character then
                for _, p in ipairs(LP.Character:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    else
        if State.connections.noclip then State.connections.noclip:Disconnect(); State.connections.noclip = nil end
        if LP.Character then
            for _, p in ipairs(LP.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
    notify("Noclip", e and "Enabled" or "Disabled")
end

-- Fly
local function setFly(e)
    State.fly = e
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum  = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    if e then
        hum.PlatformStand = true
        local bv = Instance.new("BodyVelocity"); bv.Name="RBH_FV"; bv.MaxForce=Vector3.new(1e5,1e5,1e5); bv.Velocity=Vector3.zero; bv.Parent=root
        local bg = Instance.new("BodyGyro");     bg.Name="RBH_BG"; bg.MaxTorque=Vector3.new(1e5,1e5,1e5); bg.D=100; bg.Parent=root
        State.connections.fly = RunService.RenderStepped:Connect(function()
            if not State.fly then return end
            local d = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then d = d + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then d = d - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then d = d - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then d = d + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then d = d - Vector3.new(0,1,0) end
            if isMobile then
                if hum.MoveDirection.Magnitude > 0 then d = d + hum.MoveDirection.Unit end
                if State.flyUp   then d = d + Vector3.new(0,1,0) end
                if State.flyDown then d = d - Vector3.new(0,1,0) end
            end
            bv.Velocity = d.Magnitude > 0 and d.Unit * State.flySpeed or Vector3.zero
            bg.CFrame   = Camera.CFrame
        end)
    else
        if State.connections.fly then State.connections.fly:Disconnect(); State.connections.fly=nil end
        local bv = root:FindFirstChild("RBH_FV"); local bg = root:FindFirstChild("RBH_BG")
        if bv then bv:Destroy() end; if bg then bg:Destroy() end
        hum.PlatformStand = false
    end
    notify("Fly", e and "Enabled" or "Disabled")
end

local function setSpeed(v)
    State.speed = tonumber(v) or 16
    local h = getHum(LP); if h then h.WalkSpeed = State.speed end
    notify("Speed", "Set to " .. State.speed)
end
local function setJump(v)
    local h = getHum(LP); if h then h.JumpPower = tonumber(v) or 50 end
    notify("Jump", "Set to " .. (v or 50))
end
local function setGravity(v)
    Workspace.Gravity = tonumber(v) or 196.2
    notify("Gravity", "Set to " .. Workspace.Gravity)
end
local function setInfiniteJump(e)
    State.infinite = e
    if e then
        State.connections.ijump = UserInputService.JumpRequest:Connect(function()
            local h = getHum(LP); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    else
        if State.connections.ijump then State.connections.ijump:Disconnect(); State.connections.ijump=nil end
    end
    notify("Infinite Jump", e and "Enabled" or "Disabled")
end
local function setGodmode(e)
    State.godmode = e
    if e then
        State.connections.god = RunService.Heartbeat:Connect(function()
            local h = getHum(LP); if h then h.Health = h.MaxHealth end
        end)
    else
        if State.connections.god then State.connections.god:Disconnect(); State.connections.god=nil end
    end
    notify("Godmode", e and "Enabled" or "Disabled")
end
local function setInvisible(e)
    State.invisible = e
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.LocalTransparencyModifier = e and 1 or 0 end
        if p:IsA("Decal") then p.Transparency = e and 1 or 0 end
    end
    notify("Invisible", e and "Enabled" or "Disabled")
end
local function setFullbright(e)
    State.fullbright = e
    if e then
        Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(255,255,255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
        for _, x in ipairs(Lighting:GetChildren()) do if x:IsA("PostEffect") then x.Enabled = false end end
    else
        Lighting.Brightness = 1; Lighting.ClockTime = 14; Lighting.FogEnd = 100000
        Lighting.GlobalShadows = true
        Lighting.Ambient = Color3.fromRGB(127,127,127)
        Lighting.OutdoorAmbient = Color3.fromRGB(127,127,127)
        for _, x in ipairs(Lighting:GetChildren()) do if x:IsA("PostEffect") then x.Enabled = true end end
    end
    notify("Fullbright", e and "Enabled" or "Disabled")
end

-- ESP
local function clearESP()
    for _, v in pairs(State.espBoxes) do if v and v.Parent then v:Destroy() end end
    State.espBoxes = {}
end
local function buildESP(player)
    if player == LP then return end
    local bb = Instance.new("BillboardGui"); bb.Name="RBH_ESP"; bb.AlwaysOnTop=true; bb.Size=UDim2.new(0,0,0,0); bb.StudsOffset=Vector3.new(0,3,0)
    local fr = Instance.new("Frame",bb); fr.Size=UDim2.new(0,60,0,90); fr.Position=UDim2.new(0.5,-30,0,-45); fr.BackgroundTransparency=1
    local st = Instance.new("UIStroke",fr); st.Color=T.Accent; st.Thickness=1.5
    local lb = Instance.new("TextLabel",bb)
    lb.Size=UDim2.new(0,110,0,20); lb.Position=UDim2.new(0.5,-55,-0.65,0)
    lb.BackgroundTransparency=1; lb.TextColor3=T.AccentBrt
    lb.TextStrokeTransparency=0; lb.Font=Enum.Font.GothamBold; lb.TextSize=12; lb.Text=player.Name
    local function att() local r=getRootPart(player); if r then bb.Adornee=r; bb.Parent=CoreGui; State.espBoxes[player]=bb end end
    att(); player.CharacterAdded:Connect(function() task.wait(0.5); att() end)
end
local function setESP(e)
    State.esp = e; clearESP()
    if e then
        for _, p in ipairs(Players:GetPlayers()) do buildESP(p) end
        State.connections.esp = Players.PlayerAdded:Connect(buildESP)
    else
        if State.connections.esp then State.connections.esp:Disconnect(); State.connections.esp=nil end
    end
    notify("ESP", e and "Enabled" or "Disabled")
end

-- Teleport
local function tpTo(player)
    local r = getRootPart(LP); local t = getRootPart(player)
    if r and t then r.CFrame = t.CFrame + Vector3.new(0,3,0); notify("TP","→ "..player.Name) end
end
local function tpXYZ(x,y,z)
    local r = getRootPart(LP)
    if r then r.CFrame = CFrame.new(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0) end
end

-- Bring
local function bringPlayer(player)
    local r = getRootPart(LP); local t = getRootPart(player)
    if r and t then t.CFrame = r.CFrame + Vector3.new(2,0,0); notify("Bring", player.Name) end
end

-- Fling
local function flingPlayer(player)
    local t = getRootPart(player); if not t then return end
    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(math.random(-800,800), 1500, math.random(-800,800))
    bv.MaxForce = Vector3.new(1e6,1e6,1e6)
    bv.Parent = t
    game:GetService("Debris"):AddItem(bv, 0.08)
    notify("Fling", player.Name)
end

-- Freeze
local function freezePlayer(player, e)
    local t = getRootPart(player); if t then t.Anchored = e end
    notify(e and "Freeze" or "Unfreeze", player.Name)
end

-- Kill
local function killPlayer(player)
    local h = getHum(player); if h then h.Health = 0 end
    notify("Kill", player.Name)
end

-- Heal
local function healPlayer(player)
    local h = getHum(player); if h then h.Health = h.MaxHealth end
    notify("Heal", player.Name)
end

-- ══ BROOKHAVEN TROLL FEATURES ════════════════════════════════

-- Chat spam
local function startChatSpam(msg, interval)
    State.chatSpam = true
    State.spamMsg = msg or "hi"
    if State.spamLoop then task.cancel(State.spamLoop) end
    State.spamLoop = task.spawn(function()
        while State.chatSpam do
            pcall(function()
                local channel = game:GetService("TextChatService"):FindFirstChild("TextChannels")
                if channel then
                    local rblxGeneral = channel:FindFirstChild("RBXGeneral")
                    if rblxGeneral then rblxGeneral:SendAsync(State.spamMsg) end
                end
            end)
            -- legacy fallback
            pcall(function()
                game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
                    :FindFirstChild("SayMessageRequest"):FireServer(State.spamMsg, "All")
            end)
            task.wait(tonumber(interval) or 1)
        end
    end)
    notify("Chat Spam", "Started: " .. State.spamMsg)
end
local function stopChatSpam()
    State.chatSpam = false
    if State.spamLoop then task.cancel(State.spamLoop); State.spamLoop = nil end
    notify("Chat Spam", "Stopped")
end

-- Fake Admin
local function sendChat(msg)
    pcall(function()
        local tcs = game:GetService("TextChatService")
        local ch  = tcs:FindFirstChild("TextChannels")
        if ch then
            local gen = ch:FindFirstChild("RBXGeneral")
            if gen then gen:SendAsync(msg) end
        end
    end)
    pcall(function()
        game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
            :FindFirstChild("SayMessageRequest"):FireServer(msg, "All")
    end)
end

-- Kill Aura
local function setKillAura(e)
    State.killAura = e
    if e then
        State.killAuraConn = RunService.Heartbeat:Connect(function()
            if not State.killAura then return end
            local myRoot = getRootPart(LP)
            if not myRoot then return end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local t = getRootPart(p)
                    if t and (myRoot.Position - t.Position).Magnitude < 20 then
                        local h = getHum(p); if h then h.Health = 0 end
                    end
                end
            end
        end)
    else
        if State.killAuraConn then State.killAuraConn:Disconnect(); State.killAuraConn=nil end
    end
    notify("Kill Aura", e and "ON (20 stud radius)" or "Off")
end

-- Freeze All
local function setFreezeAll(e)
    State.freezeAll = e
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local t = getRootPart(p); if t then t.Anchored = e end
        end
    end
    notify("Freeze All", e and "Everyone frozen" or "Everyone unfrozen")
end

-- Fling All
local function flingAll()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then flingPlayer(p) end
    end
    notify("Fling All", "Everyone yeeted")
end

-- Sky change (Brookhaven atmosphere)
local function setNight()
    Lighting.ClockTime = 0
    Lighting.Brightness = 0
    Lighting.OutdoorAmbient = Color3.fromRGB(10,10,30)
    notify("Sky", "Night mode activated")
end
local function setApocalypse()
    Lighting.ClockTime = 12
    Lighting.Brightness = 0.3
    Lighting.FogColor = Color3.fromRGB(80,0,0)
    Lighting.FogEnd = 200
    Lighting.FogStart = 0
    Lighting.OutdoorAmbient = Color3.fromRGB(80,20,20)
    Lighting.Ambient = Color3.fromRGB(100,10,10)
    notify("Sky", "Apocalypse mode")
end
local function resetLighting()
    Lighting.Brightness = 1; Lighting.ClockTime = 14
    Lighting.FogEnd = 100000; Lighting.FogStart = 0
    Lighting.FogColor = Color3.fromRGB(192,192,192)
    Lighting.GlobalShadows = true
    Lighting.Ambient = Color3.fromRGB(127,127,127)
    Lighting.OutdoorAmbient = Color3.fromRGB(127,127,127)
    notify("Lighting", "Reset")
end

-- Car launch (fling any vehicle seat someone is in)
local function carLaunch(player)
    local char = player.Character; if not char then return end
    local hum  = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local seat = hum.SeatPart
    if seat then
        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.new(0, 2000, 0)
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Parent   = seat
        game:GetService("Debris"):AddItem(bv, 0.1)
        notify("Car Launch", player.Name .. " launched")
    else
        flingPlayer(player)
    end
end

-- Ambient sound spam (plays a sound through the camera)
local soundInst = nil
local function playSound(id, loop)
    if soundInst then soundInst:Destroy() end
    local snd = Instance.new("Sound", Camera)
    snd.SoundId = "rbxassetid://" .. (id or "")
    snd.Volume = 10
    snd.Looped = loop or false
    snd:Play()
    soundInst = snd
    notify("Sound", "Playing ID: " .. (id or ""))
end
local function stopSound()
    if soundInst then soundInst:Stop(); soundInst:Destroy(); soundInst = nil end
    notify("Sound", "Stopped")
end

-- Spin / tornado self
local function spinSelf(e)
    if e then
        State.connections.spin = RunService.RenderStepped:Connect(function()
            local root = getRootPart(LP)
            if root then
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(10), 0)
            end
        end)
        notify("Spin", "Activated")
    else
        if State.connections.spin then State.connections.spin:Disconnect(); State.connections.spin=nil end
        notify("Spin", "Off")
    end
end

-- Flood chat with fake messages
local fakeNames = {"xXDark_FoxXx","Robloxian2009","NoobSlayer69","ProGamer_YT","iHateCops","bloxfruit_God","BuilderBoy123","TrollerPro"}
local function fakeChatFlood()
    task.spawn(function()
        for i=1,8 do
            task.wait(0.4)
            sendChat(fakeNames[i] .. " joined the server!")
        end
    end)
    notify("Fake Chat", "Flooding...")
end

-- Rejoin / server hop
local function rejoin()
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end
local function serverHop()
    local TS = game:GetService("TeleportService")
    local ok, sv = pcall(function()
        return HttpService:JSONDecode(game:HttpGetAsync(
            ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)))
    end)
    if ok and sv and sv.data then
        for _, s in ipairs(sv.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                TS:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return
            end
        end
    end
    notify("Server Hop", "No servers found")
end

-- Infinite jump + speed combo "blitz"
local function blitzMode(e)
    setInfiniteJump(e)
    if e then
        setSpeed(100)
        setGravity(60)
        notify("Blitz", "Speed 100 | Gravity 60 | InfJump ON")
    else
        setSpeed(16)
        setGravity(196.2)
        notify("Blitz", "Reset")
    end
end

-- Respawn
local function respawnSelf()
    local c = LP.Character; if c then
        local h = c:FindFirstChildOfClass("Humanoid"); if h then h.Health = 0 end
    end
end

-- Remove hats/clothes
local function rmHats()
    local c = LP.Character; if c then
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Accessory") or v:IsA("Hat") then v:Destroy() end
        end
    end; notify("Hats", "Removed")
end
local function rmClothes()
    local c = LP.Character; if c then
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("Accessory") then v:Destroy() end
        end
    end; notify("Clothes", "Removed")
end

-- Ping
local function getPing() notify("Ping", math.floor(LP:GetNetworkPing()*1000).."ms") end

-- ══════════════════════════════════════════════════════════════
--  GUI BUILDER
-- ══════════════════════════════════════════════════════════════
local function corner(parent, r)
    local c = Instance.new("UICorner", parent); c.CornerRadius = UDim.new(0, r or 8); return c
end
local function stroke(parent, col, th)
    local s = Instance.new("UIStroke", parent)
    s.Color = col or T.Border; s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; return s
end
local function tw(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end
local function lbl(parent, txt, size, color, xa)
    local l = Instance.new("TextLabel", parent)
    l.BackgroundTransparency = 1; l.Text = txt; l.TextSize = size or 13
    l.TextColor3 = color or T.Text; l.Font = Enum.Font.GothamSemibold
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.TextTruncate = Enum.TextTruncate.AtEnd; return l
end
local function grad(parent, c0, c1, rot)
    local g = Instance.new("UIGradient", parent)
    g.Color = ColorSequence.new(c0, c1); g.Rotation = rot or 0; return g
end

-- ── ROOT GUI ─────────────────────────────────────────────────
local SG = Instance.new("ScreenGui")
SG.Name = "RBH_GUI"; SG.ResetOnSpawn = false
SG.DisplayOrder = 999; SG.IgnoreGuiInset = true; SG.Parent = CoreGui

-- ── FLOAT BUTTON ─────────────────────────────────────────────
local W = isMobile and 390 or 570
local H = isMobile and 560 or 600
local SideW = isMobile and 94 or 118
local BH = isMobile and 44 or 36
local TS = isMobile and 13 or 12

local FBtn = Instance.new("TextButton", SG)
FBtn.Size = UDim2.new(0,50,0,50); FBtn.Position = UDim2.new(0,12,0.44,0)
FBtn.BackgroundColor3 = T.Surface; FBtn.Text = ""; FBtn.AutoButtonColor = false
FBtn.ZIndex = 30; FBtn.BorderSizePixel = 0
corner(FBtn,14); stroke(FBtn,T.Accent,1.5)

-- glow behind button
local FGlow = Instance.new("Frame", SG)
FGlow.Size = UDim2.new(0,76,0,76); FGlow.Position = UDim2.new(0,-1,0.44,-13)
FGlow.BackgroundColor3 = T.Accent; FGlow.BackgroundTransparency = 0.86
FGlow.BorderSizePixel = 0; FGlow.ZIndex = 29; corner(FGlow,22)

local FIcon = lbl(FBtn,"💀",22,T.AccentBrt,Enum.TextXAlignment.Center)
FIcon.Size = UDim2.new(1,0,1,0); FIcon.Font = Enum.Font.GothamBold; FIcon.ZIndex = 31

-- drag float btn
do
    local drag,ds,sp = false,nil,nil
    FBtn.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true;ds=i.Position;sp=FBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and(i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-ds
            FBtn.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
            FGlow.Position=UDim2.new(FBtn.Position.X.Scale,FBtn.Position.X.Offset-13,FBtn.Position.Y.Scale,FBtn.Position.Y.Offset-13)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)
end

-- ── MAIN WINDOW ──────────────────────────────────────────────
local Main = Instance.new("Frame", SG)
Main.Name = "RBH_Main"; Main.Size = UDim2.new(0,W,0,H)
Main.Position = UDim2.new(0.5,-W/2,0.5,-H/2)
Main.BackgroundColor3 = T.BG; Main.BorderSizePixel = 0
Main.Visible = false; Main.ZIndex = 10
corner(Main,14); stroke(Main,T.BorderBrt,1.2)

-- outer glow
local OGlow = Instance.new("Frame", SG)
OGlow.Size = UDim2.new(0,W+44,0,H+44)
OGlow.Position = UDim2.new(0.5,-(W+44)/2,0.5,-(H+44)/2)
OGlow.BackgroundColor3 = T.Accent; OGlow.BackgroundTransparency = 1
OGlow.BorderSizePixel = 0; OGlow.Visible = false; OGlow.ZIndex = 9
corner(OGlow,22)

-- ── SIDEBAR ──────────────────────────────────────────────────
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0,SideW,1,0); Sidebar.BackgroundColor3 = T.Surface
Sidebar.BorderSizePixel = 0; Sidebar.ZIndex = 11; corner(Sidebar,14)
-- fill right edge
local SideR = Instance.new("Frame",Sidebar)
SideR.Size=UDim2.new(0,14,1,0);SideR.Position=UDim2.new(1,-14,0,0)
SideR.BackgroundColor3=T.Surface;SideR.BorderSizePixel=0;SideR.ZIndex=11

-- brand block
local Brand = Instance.new("Frame",Sidebar)
Brand.Size=UDim2.new(1,0,0,84);Brand.BackgroundColor3=T.Accent
Brand.BorderSizePixel=0;Brand.ZIndex=12;corner(Brand,14)
grad(Brand,Color3.fromRGB(255,60,60),Color3.fromRGB(140,10,10),140)
local BrandBtm=Instance.new("Frame",Brand)
BrandBtm.Size=UDim2.new(1,0,0,14);BrandBtm.Position=UDim2.new(0,0,1,-14)
BrandBtm.BackgroundColor3=T.Accent;BrandBtm.BorderSizePixel=0;BrandBtm.ZIndex=12
grad(BrandBtm,Color3.fromRGB(140,10,10),Color3.fromRGB(140,10,10),0)

local BrandIcon=lbl(Brand,"💀",isMobile and 26 or 30,Color3.new(1,1,1),Enum.TextXAlignment.Center)
BrandIcon.Size=UDim2.new(1,0,0,40);BrandIcon.Position=UDim2.new(0,0,0,6);BrandIcon.ZIndex=13;BrandIcon.Font=Enum.Font.GothamBold
local BrandTitle=lbl(Brand,"RBH",isMobile and 11 or 12,Color3.fromRGB(255,200,200),Enum.TextXAlignment.Center)
BrandTitle.Size=UDim2.new(1,0,0,18);BrandTitle.Position=UDim2.new(0,0,0,50);BrandTitle.ZIndex=13;BrandTitle.Font=Enum.Font.GothamBold;BrandTitle.LetterSpacing=4
local BrandVer=lbl(Brand,"v1.0",isMobile and 8 or 9,Color3.fromRGB(220,160,160),Enum.TextXAlignment.Center)
BrandVer.Size=UDim2.new(1,0,0,14);BrandVer.Position=UDim2.new(0,0,0,68);BrandVer.ZIndex=13

-- tab list
local TabList=Instance.new("Frame",Sidebar)
TabList.Size=UDim2.new(1,0,1,-94);TabList.Position=UDim2.new(0,0,0,90)
TabList.BackgroundTransparency=1;TabList.ZIndex=11
local TabLayout=Instance.new("UIListLayout",TabList)
TabLayout.Padding=UDim.new(0,3);TabLayout.SortOrder=Enum.SortOrder.LayoutOrder
local TabPad=Instance.new("UIPadding",TabList)
TabPad.PaddingLeft=UDim.new(0,8);TabPad.PaddingRight=UDim.new(0,8);TabPad.PaddingTop=UDim.new(0,4)

-- ── CONTENT PANEL ────────────────────────────────────────────
local Content=Instance.new("Frame",Main)
Content.Size=UDim2.new(1,-SideW,1,-44);Content.Position=UDim2.new(0,SideW,0,0)
Content.BackgroundTransparency=1;Content.ZIndex=11

local CHeader=Instance.new("Frame",Content)
CHeader.Size=UDim2.new(1,0,0,52);CHeader.BackgroundTransparency=1;CHeader.ZIndex=11

local CTitle=lbl(CHeader,"Troll",isMobile and 15 or 17,T.Text)
CTitle.Size=UDim2.new(1,-50,1,0);CTitle.Position=UDim2.new(0,18,0,0)
CTitle.ZIndex=12;CTitle.Font=Enum.Font.GothamBold

-- badge
local CBadge=Instance.new("Frame",CHeader)
CBadge.Size=UDim2.new(0,60,0,20);CBadge.Position=UDim2.new(0,CTitle.Position.X.Offset+120,0.5,-10)
CBadge.BackgroundColor3=T.AccentDim;CBadge.BorderSizePixel=0;CBadge.ZIndex=12;corner(CBadge,10)
stroke(CBadge,T.Accent,1)
local CBadgeLbl=lbl(CBadge,"TROLL",8,T.AccentBrt,Enum.TextXAlignment.Center)
CBadgeLbl.Size=UDim2.new(1,0,1,0);CBadgeLbl.Font=Enum.Font.GothamBold;CBadgeLbl.LetterSpacing=2;CBadgeLbl.ZIndex=13

-- close button
local CloseBtn=Instance.new("TextButton",CHeader)
CloseBtn.Size=UDim2.new(0,isMobile and 34 or 28,0,isMobile and 34 or 28)
CloseBtn.Position=UDim2.new(1,-(isMobile and 42 or 36),0.5,-(isMobile and 17 or 14))
CloseBtn.BackgroundColor3=T.RedDim;CloseBtn.Text="×";CloseBtn.TextColor3=T.Red
CloseBtn.Font=Enum.Font.GothamBold;CloseBtn.TextSize=isMobile and 18 or 16
CloseBtn.BorderSizePixel=0;CloseBtn.AutoButtonColor=false;CloseBtn.ZIndex=13
corner(CloseBtn,8);stroke(CloseBtn,T.Accent,1)

local Div=Instance.new("Frame",Content)
Div.Size=UDim2.new(1,-20,0,1);Div.Position=UDim2.new(0,10,0,52)
Div.BackgroundColor3=T.Border;Div.BorderSizePixel=0;Div.ZIndex=11

local Scroll=Instance.new("ScrollingFrame",Content)
Scroll.Size=UDim2.new(1,-12,1,-62);Scroll.Position=UDim2.new(0,6,0,56)
Scroll.BackgroundTransparency=1;Scroll.ScrollBarThickness=isMobile and 4 or 3
Scroll.ScrollBarImageColor3=T.AccentDim;Scroll.CanvasSize=UDim2.new(0,0,0,0)
Scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;Scroll.ScrollingDirection=Enum.ScrollingDirection.Y
Scroll.BorderSizePixel=0;Scroll.ZIndex=11
local SL=Instance.new("UIListLayout",Scroll)
SL.Padding=UDim.new(0,6);SL.SortOrder=Enum.SortOrder.LayoutOrder
local SP=Instance.new("UIPadding",Scroll)
SP.PaddingTop=UDim.new(0,4);SP.PaddingBottom=UDim.new(0,8)
SP.PaddingLeft=UDim.new(0,2);SP.PaddingRight=UDim.new(0,6)

-- cmd bar
local CmdBar=Instance.new("Frame",Main)
CmdBar.Size=UDim2.new(1,-SideW-16,0,isMobile and 36 or 30)
CmdBar.Position=UDim2.new(0,SideW+8,1,-(isMobile and 40 or 36))
CmdBar.BackgroundColor3=T.Surface2;CmdBar.BorderSizePixel=0;CmdBar.ZIndex=12
corner(CmdBar,8);stroke(CmdBar,T.Border,1)
local CmdPfx=lbl(CmdBar,";",isMobile and 12 or 10,T.Accent)
CmdPfx.Size=UDim2.new(0,18,1,0);CmdPfx.Position=UDim2.new(0,7,0,0);CmdPfx.ZIndex=13;CmdPfx.Font=Enum.Font.Code
local CmdBox=Instance.new("TextBox",CmdBar)
CmdBox.Size=UDim2.new(1,-26,1,0);CmdBox.Position=UDim2.new(0,22,0,0)
CmdBox.BackgroundTransparency=1;CmdBox.TextColor3=T.Text
CmdBox.PlaceholderText="command [args]";CmdBox.PlaceholderColor3=T.TextDim;CmdBox.Text=""
CmdBox.Font=Enum.Font.Code;CmdBox.TextSize=isMobile and 11 or 10
CmdBox.ClearTextOnFocus=false;CmdBox.BorderSizePixel=0;CmdBox.ZIndex=13
CmdBox.TextXAlignment=Enum.TextXAlignment.Left

-- ══════════════════════════════════════════════════════════════
--  CHAT COMMANDS
-- ══════════════════════════════════════════════════════════════
local PREFIX = ";"
local CMDS   = {}
local function reg(aliases, fn, desc)
    for _, a in ipairs(aliases) do CMDS[a:lower()]={fn=fn,desc=desc} end
end

reg({"fly","f"},           function(a) setFly(not State.fly) end,               "Toggle fly")
reg({"flyspeed","fs"},     function(a) State.flySpeed=tonumber(a[1])or 60 end,  "Fly speed [n]")
reg({"noclip","nc"},       function(a) setNoclip(not State.noclip) end,         "Toggle noclip")
reg({"speed","ws"},        function(a) setSpeed(a[1]) end,                      "Walkspeed [n]")
reg({"jump","jp"},         function(a) setJump(a[1]) end,                       "Jumppower [n]")
reg({"ij","infinitejump"}, function(a) setInfiniteJump(not State.infinite) end, "Toggle inf jump")
reg({"god","godmode"},     function(a) setGodmode(not State.godmode) end,       "Toggle godmode")
reg({"invis","invisible"}, function(a) setInvisible(not State.invisible) end,   "Toggle invisible")
reg({"esp"},               function(a) setESP(not State.esp) end,               "Toggle ESP")
reg({"fb","fullbright"},   function(a) setFullbright(not State.fullbright) end, "Toggle fullbright")
reg({"gravity","grav"},    function(a) setGravity(a[1]) end,                    "Gravity [n]")
reg({"tp","teleport"},     function(a)
    if #a>=3 then tpXYZ(a[1],a[2],a[3]) else
        for _,p in ipairs(getPlayers(a[1]or"")) do tpTo(p) end end
end, "Teleport [player/xyz]")
reg({"bring"},             function(a) for _,p in ipairs(getPlayers(a[1]or"")) do bringPlayer(p) end end, "Bring [player]")
reg({"fling"},             function(a) for _,p in ipairs(getPlayers(a[1]or"")) do flingPlayer(p) end end, "Fling [player]")
reg({"flingall","fa"},     function(a) flingAll() end,                          "Fling all")
reg({"freeze"},            function(a) for _,p in ipairs(getPlayers(a[1]or"")) do freezePlayer(p,true) end end,  "Freeze [player]")
reg({"unfreeze","thaw"},   function(a) for _,p in ipairs(getPlayers(a[1]or"")) do freezePlayer(p,false) end end, "Unfreeze [player]")
reg({"freezeall"},         function(a) setFreezeAll(not State.freezeAll) end,   "Toggle freeze all")
reg({"kill"},              function(a) for _,p in ipairs(getPlayers(a[1]or"")) do killPlayer(p) end end, "Kill [player]")
reg({"heal"},              function(a) for _,p in ipairs(getPlayers(a[1]or"")) do healPlayer(p) end end, "Heal [player]")
reg({"killaura","ka"},     function(a) setKillAura(not State.killAura) end,     "Toggle kill aura")
reg({"spin"},              function(a) State.spinOn=not State.spinOn;spinSelf(State.spinOn) end, "Toggle spin")
reg({"spam"},              function(a) if a[1] then startChatSpam(table.concat(a," "),1) else stopChatSpam() end end, "Spam [msg] | stop")
reg({"night"},             function(a) setNight() end,                          "Night sky")
reg({"apoc"},              function(a) setApocalypse() end,                     "Apocalypse sky")
reg({"rl","resetlighting"},function(a) resetLighting() end,                     "Reset lighting")
reg({"sound"},             function(a) if a[1] then playSound(a[1],true) else stopSound() end end, "Sound [assetId]")
reg({"blitz"},             function(a) State.blitzOn=not State.blitzOn;blitzMode(State.blitzOn) end, "Toggle blitz mode")
reg({"launch"},            function(a) for _,p in ipairs(getPlayers(a[1]or"")) do carLaunch(p) end end, "Car launch [player]")
reg({"rmhats"},            function(a) rmHats() end,                            "Remove hats")
reg({"naked"},             function(a) rmClothes() end,                         "Remove clothes")
reg({"respawn","re"},      function(a) respawnSelf() end,                       "Respawn")
reg({"rejoin","rj"},       function(a) rejoin() end,                            "Rejoin")
reg({"serverhop","sh"},    function(a) serverHop() end,                         "Server hop")
reg({"ping"},              function(a) getPing() end,                           "Show ping")
reg({"cmds","help"},       function(a)
    print("═══ Realistic BH Commands ═══")
    for name,d in pairs(CMDS) do print(("  ;%s — %s"):format(name,d.desc)) end
    notify("Commands","Printed to output (F9)",4)
end, "List commands")

-- chat listener
LP.Chatted:Connect(function(msg)
    if msg:sub(1,1) ~= PREFIX then return end
    local body = msg:sub(2)
    local parts = {}; for w in body:gmatch("%S+") do table.insert(parts,w) end
    local cmd = table.remove(parts,1)
    if cmd then cmd=cmd:lower(); if CMDS[cmd] then pcall(CMDS[cmd].fn,parts) end end
end)

-- cmd box
CmdBox.FocusLost:Connect(function(enter)
    if not enter then return end
    local input = CmdBox.Text; CmdBox.Text = ""
    if input == "" then return end
    if input:sub(1,1)==PREFIX then input=input:sub(2) end
    local parts={}; for w in input:gmatch("%S+") do table.insert(parts,w) end
    local cmd=table.remove(parts,1)
    if cmd then cmd=cmd:lower()
        if CMDS[cmd] then pcall(CMDS[cmd].fn,parts)
        else notify("RBH","Unknown: "..cmd) end
    end
end)

-- ══════════════════════════════════════════════════════════════
--  TAB SYSTEM
-- ══════════════════════════════════════════════════════════════
local tabs = {}
local activeTab = nil

local function createTab(name, icon)
    local TH = isMobile and 44 or 38
    local btn=Instance.new("TextButton",TabList)
    btn.Size=UDim2.new(1,0,0,TH);btn.BackgroundColor3=T.BG
    btn.Text="";btn.AutoButtonColor=false;btn.BorderSizePixel=0;btn.ZIndex=12
    corner(btn,8)
    local ind=Instance.new("Frame",btn)
    ind.Size=UDim2.new(0,3,0.6,0);ind.Position=UDim2.new(0,0,0.2,0)
    ind.BackgroundColor3=T.Accent;ind.BorderSizePixel=0;ind.Visible=false;ind.ZIndex=13;corner(ind,2)
    local iL=lbl(btn,icon,isMobile and 14 or 13,T.TextDim)
    iL.Size=UDim2.new(0,22,1,0);iL.Position=UDim2.new(0,10,0,0);iL.ZIndex=13
    local nL=lbl(btn,name,isMobile and 10 or 9,T.TextDim)
    nL.Size=UDim2.new(1,-34,1,0);nL.Position=UDim2.new(0,30,0,0);nL.ZIndex=13

    local page=Instance.new("Frame",Scroll)
    page.Size=UDim2.new(1,0,0,0);page.AutomaticSize=Enum.AutomaticSize.Y
    page.BackgroundTransparency=1;page.Visible=false;page.ZIndex=11
    local pgL=Instance.new("UIListLayout",page)
    pgL.Padding=UDim.new(0,6);pgL.SortOrder=Enum.SortOrder.LayoutOrder

    local tab={btn=btn,iL=iL,nL=nL,ind=ind,page=page,name=name}
    table.insert(tabs,tab)

    local function activate()
        if activeTab then
            tw(activeTab.btn,{BackgroundColor3=T.BG})
            activeTab.iL.TextColor3=T.TextDim;activeTab.nL.TextColor3=T.TextDim
            activeTab.ind.Visible=false;activeTab.page.Visible=false
        end
        activeTab=tab
        tw(btn,{BackgroundColor3=T.Surface2})
        iL.TextColor3=T.AccentBrt;nL.TextColor3=T.Text
        ind.Visible=true;page.Visible=true
        CTitle.Text=name;Scroll.CanvasPosition=Vector2.new(0,0)
    end
    btn.MouseButton1Click:Connect(activate);btn.TouchTap:Connect(activate)
    btn.MouseEnter:Connect(function() if activeTab~=tab then tw(btn,{BackgroundColor3=T.Surface}) end end)
    btn.MouseLeave:Connect(function() if activeTab~=tab then tw(btn,{BackgroundColor3=T.BG}) end end)
    return page,activate
end

-- ════════════════════════════════════════════════════
--  ELEMENT BUILDERS
-- ════════════════════════════════════════════════════
local function secHead(page,text)
    local row=Instance.new("Frame",page)
    row.Size=UDim2.new(1,0,0,26);row.BackgroundTransparency=1;row.ZIndex=11
    local l=lbl(row,text:upper(),isMobile and 9 or 8,T.TextDim)
    l.Size=UDim2.new(1,-8,1,0);l.Position=UDim2.new(0,4,0,0)
    l.Font=Enum.Font.GothamBold;l.LetterSpacing=3;l.ZIndex=12
    local line=Instance.new("Frame",row)
    line.Size=UDim2.new(1,-4,0,1);line.Position=UDim2.new(0,4,1,-1)
    line.BackgroundColor3=T.Border;line.BorderSizePixel=0;line.ZIndex=12
end

local function mkBtn(page,text,fn,color)
    color=color or T.Surface2
    local row=Instance.new("Frame",page)
    row.Size=UDim2.new(1,0,0,BH);row.BackgroundTransparency=1;row.ZIndex=11
    local btn=Instance.new("TextButton",row)
    btn.Size=UDim2.new(1,0,1,0);btn.BackgroundColor3=color
    btn.Text=text;btn.TextColor3=T.Text
    btn.Font=Enum.Font.GothamSemibold;btn.TextSize=TS
    btn.BorderSizePixel=0;btn.AutoButtonColor=false;btn.ZIndex=12
    corner(btn,8);stroke(btn,T.Border,0.8)
    local function act()
        tw(btn,{BackgroundColor3=T.AccentDim})
        task.delay(0.18,function() tw(btn,{BackgroundColor3=color}) end)
        fn()
    end
    btn.MouseButton1Click:Connect(act);btn.TouchTap:Connect(act)
    btn.MouseEnter:Connect(function() tw(btn,{BackgroundColor3=T.Surface3}) end)
    btn.MouseLeave:Connect(function() tw(btn,{BackgroundColor3=color}) end)
    return btn
end

local function mkToggle(page,text,icon,fn)
    local row=Instance.new("Frame",page)
    row.Size=UDim2.new(1,0,0,BH);row.BackgroundTransparency=1;row.ZIndex=11
    local btn=Instance.new("TextButton",row)
    btn.Size=UDim2.new(1,0,1,0);btn.BackgroundColor3=T.Surface2
    btn.Text="";btn.AutoButtonColor=false;btn.BorderSizePixel=0;btn.ZIndex=12
    corner(btn,8);stroke(btn,T.Border,0.8)
    local iL=lbl(btn,icon or"•",TS+1,T.TextDim)
    iL.Size=UDim2.new(0,26,1,0);iL.Position=UDim2.new(0,10,0,0);iL.ZIndex=13
    local lL=lbl(btn,text,TS,T.Text)
    lL.Size=UDim2.new(1,-90,1,0);lL.Position=UDim2.new(0,36,0,0);lL.ZIndex=13
    -- pill
    local pill=Instance.new("Frame",btn)
    pill.Size=UDim2.new(0,38,0,20);pill.Position=UDim2.new(1,-48,0.5,-10)
    pill.BackgroundColor3=T.Surface3;pill.BorderSizePixel=0;pill.ZIndex=13;corner(pill,10)
    stroke(pill,T.Border,0.8)
    local knob=Instance.new("Frame",pill)
    knob.Size=UDim2.new(0,16,0,16);knob.Position=UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3=T.TextDim;knob.BorderSizePixel=0;knob.ZIndex=14;corner(knob,8)
    local on=false
    local function toggle()
        on=not on
        if on then
            tw(pill,{BackgroundColor3=T.AccentDim});tw(knob,{Position=UDim2.new(1,-18,0.5,-8),BackgroundColor3=T.AccentBrt})
            tw(btn,{BackgroundColor3=Color3.fromRGB(30,8,8)});lL.TextColor3=T.AccentBrt;iL.TextColor3=T.AccentBrt
        else
            tw(pill,{BackgroundColor3=T.Surface3});tw(knob,{Position=UDim2.new(0,2,0.5,-8),BackgroundColor3=T.TextDim})
            tw(btn,{BackgroundColor3=T.Surface2});lL.TextColor3=T.Text;iL.TextColor3=T.TextDim
        end
        fn(on)
    end
    btn.MouseButton1Click:Connect(toggle);btn.TouchTap:Connect(toggle)
    return btn,function(state) if state~=on then toggle() end end
end

local function mkSlider(page,text,min_,max_,def_,fn)
    local SH=isMobile and 56 or 48
    local row=Instance.new("Frame",page)
    row.Size=UDim2.new(1,0,0,SH);row.BackgroundTransparency=1;row.ZIndex=11
    local card=Instance.new("Frame",row)
    card.Size=UDim2.new(1,0,1,0);card.BackgroundColor3=T.Surface2
    card.BorderSizePixel=0;card.ZIndex=12;corner(card,8);stroke(card,T.Border,0.8)
    local lLabel=lbl(card,text,isMobile and 11 or 10,T.TextSub)
    lLabel.Size=UDim2.new(0.6,0,0,20);lLabel.Position=UDim2.new(0,12,0,4);lLabel.ZIndex=13
    local vLabel=lbl(card,tostring(def_),isMobile and 11 or 10,T.AccentBrt,Enum.TextXAlignment.Right)
    vLabel.Size=UDim2.new(0.4,-12,0,20);vLabel.Position=UDim2.new(0.6,0,0,4);vLabel.ZIndex=13;vLabel.Font=Enum.Font.GothamBold
    local TH=isMobile and 9 or 6
    local track=Instance.new("Frame",card)
    track.Size=UDim2.new(1,-24,0,TH);track.Position=UDim2.new(0,12,0,SH-TH-10)
    track.BackgroundColor3=T.Surface3;track.BorderSizePixel=0;track.ZIndex=13;corner(track,TH)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new((def_-min_)/(max_-min_),0,1,0)
    fill.BackgroundColor3=T.Accent;fill.BorderSizePixel=0;fill.ZIndex=14;corner(fill,TH)
    grad(fill,Color3.fromRGB(255,80,80),Color3.fromRGB(160,10,10),0)
    local thumb=Instance.new("Frame",track)
    thumb.Size=UDim2.new(0,TH*2+2,0,TH*2+2);thumb.AnchorPoint=Vector2.new(0.5,0.5)
    thumb.Position=UDim2.new((def_-min_)/(max_-min_),0,0.5,0)
    thumb.BackgroundColor3=Color3.new(1,1,1);thumb.BorderSizePixel=0;thumb.ZIndex=15;corner(thumb,TH+2)
    local dragging=false
    local function apply(pos)
        local rel=math.clamp((pos.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        fill.Size=UDim2.new(rel,0,1,0);thumb.Position=UDim2.new(rel,0,0.5,0)
        local v=math.floor(min_+rel*(max_-min_))
        vLabel.Text=tostring(v);fn(v)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true;apply(i.Position)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then apply(i.Position) end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
end

-- text input row
local function mkInput(page,placeholder,btnText,fn)
    local row=Instance.new("Frame",page)
    row.Size=UDim2.new(1,0,0,BH);row.BackgroundTransparency=1;row.ZIndex=11
    local box=Instance.new("TextBox",row)
    box.Size=UDim2.new(0.65,0,1,0);box.BackgroundColor3=T.Surface2
    box.TextColor3=T.Text;box.PlaceholderText=placeholder
    box.PlaceholderColor3=T.TextDim;box.Text=""
    box.Font=Enum.Font.Gotham;box.TextSize=TS;box.BorderSizePixel=0
    box.ClearTextOnFocus=false;box.ZIndex=12
    corner(box,8);stroke(box,T.Border,0.8)
    local execBtn=Instance.new("TextButton",row)
    execBtn.Size=UDim2.new(0.33,0,1,0);execBtn.Position=UDim2.new(0.67,0,0,0)
    execBtn.BackgroundColor3=T.AccentDim;execBtn.Text=btnText or "Run"
    execBtn.TextColor3=T.AccentBrt;execBtn.Font=Enum.Font.GothamBold
    execBtn.TextSize=TS;execBtn.BorderSizePixel=0;execBtn.AutoButtonColor=false;execBtn.ZIndex=12
    corner(execBtn,8);stroke(execBtn,T.Accent,1)
    local function act()
        tw(execBtn,{BackgroundColor3=T.Accent})
        task.delay(0.18,function() tw(execBtn,{BackgroundColor3=T.AccentDim}) end)
        fn(box.Text)
    end
    execBtn.MouseButton1Click:Connect(act);execBtn.TouchTap:Connect(act)
    execBtn.MouseEnter:Connect(function() tw(execBtn,{BackgroundColor3=T.Accent}) end)
    execBtn.MouseLeave:Connect(function() tw(execBtn,{BackgroundColor3=T.AccentDim}) end)
    return box,execBtn
end

-- player dropdown
local function mkPlayerAction(page,text,icon,fn)
    local mainRow=Instance.new("Frame",page)
    mainRow.Size=UDim2.new(1,0,0,BH);mainRow.BackgroundTransparency=1;mainRow.ZIndex=11
    local mainBtn=Instance.new("TextButton",mainRow)
    mainBtn.Size=UDim2.new(1,0,1,0);mainBtn.BackgroundColor3=T.Surface2
    mainBtn.Text="";mainBtn.AutoButtonColor=false;mainBtn.BorderSizePixel=0;mainBtn.ZIndex=12
    corner(mainBtn,8);stroke(mainBtn,T.Border,0.8)
    local iL=lbl(mainBtn,icon or"👤",TS+1,T.TextDim)
    iL.Size=UDim2.new(0,26,1,0);iL.Position=UDim2.new(0,10,0,0);iL.ZIndex=13
    local lL=lbl(mainBtn,text,TS,T.Text)
    lL.Size=UDim2.new(1,-68,1,0);lL.Position=UDim2.new(0,36,0,0);lL.ZIndex=13
    local arr=lbl(mainBtn,"▾",TS+2,T.TextDim,Enum.TextXAlignment.Right)
    arr.Size=UDim2.new(0,28,1,0);arr.Position=UDim2.new(1,-32,0,0);arr.ZIndex=13

    local drop=Instance.new("Frame",page)
    drop.Size=UDim2.new(1,0,0,0);drop.BackgroundColor3=T.Surface
    drop.BorderSizePixel=0;drop.ClipsDescendants=true;drop.ZIndex=11
    corner(drop,8);stroke(drop,T.BorderBrt,1)
    local dL=Instance.new("UIListLayout",drop);dL.Padding=UDim.new(0,2)
    local dP=Instance.new("UIPadding",drop)
    dP.PaddingTop=UDim.new(0,4);dP.PaddingBottom=UDim.new(0,4)
    dP.PaddingLeft=UDim.new(0,6);dP.PaddingRight=UDim.new(0,6)

    local open=false
    local function refresh()
        for _,c in ipairs(drop:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        if not open then tw(drop,{Size=UDim2.new(1,0,0,0)});arr.Text="▾";return end
        arr.Text="▴"
        for _,p in ipairs(Players:GetPlayers()) do
            local pr=Instance.new("Frame",drop)
            pr.Size=UDim2.new(1,0,0,isMobile and 36 or 28);pr.BackgroundTransparency=1;pr.ZIndex=12
            local pb=Instance.new("TextButton",pr)
            pb.Size=UDim2.new(1,0,1,0);pb.BackgroundColor3=T.Surface2
            pb.Text="  "..p.Name;pb.TextColor3=T.Text
            pb.Font=Enum.Font.Gotham;pb.TextSize=TS-1
            pb.TextXAlignment=Enum.TextXAlignment.Left
            pb.AutoButtonColor=false;pb.BorderSizePixel=0;pb.ZIndex=13;corner(pb,6)
            local function act() fn(p);open=false;refresh() end
            pb.MouseButton1Click:Connect(act);pb.TouchTap:Connect(act)
            pb.MouseEnter:Connect(function() tw(pb,{BackgroundColor3=T.Surface3}) end)
            pb.MouseLeave:Connect(function() tw(pb,{BackgroundColor3=T.Surface2}) end)
        end
        task.wait();local h=dL.AbsoluteContentSize.Y+10;tw(drop,{Size=UDim2.new(1,0,0,h)})
    end
    local function tog() open=not open;refresh() end
    mainBtn.MouseButton1Click:Connect(tog);mainBtn.TouchTap:Connect(tog)
    mainBtn.MouseEnter:Connect(function() tw(mainBtn,{BackgroundColor3=T.Surface3}) end)
    mainBtn.MouseLeave:Connect(function() tw(mainBtn,{BackgroundColor3=T.Surface2}) end)
end

-- ══════════════════════════════════════════════════════════════
--  BUILD PAGES
-- ══════════════════════════════════════════════════════════════
local trollPage,  actTroll  = createTab("Troll",   "💀")
local movePage,   actMove   = createTab("Move",    "🏃")
local playerPage, actPlayer = createTab("Players", "👥")
local worldPage,  actWorld  = createTab("World",   "🌍")
local selfPage,   actSelf   = createTab("Self",    "🧍")
local miscPage,   actMisc   = createTab("Misc",    "⚙")

-- ── TROLL ────────────────────────────────────────────────────
secHead(trollPage,"Instant Troll")
mkBtn(trollPage,"💥 Fling All",         function() flingAll() end, T.Surface2)
mkBtn(trollPage,"🧊 Freeze All",        function() setFreezeAll(not State.freezeAll) end)
mkBtn(trollPage,"🔥 Unfreeze All",      function() setFreezeAll(false) end)
mkBtn(trollPage,"💬 Fake Chat Flood",   function() fakeChatFlood() end)
mkBtn(trollPage,"☠️ Kill All",          function() for _,p in ipairs(Players:GetPlayers()) do if p~=LP then killPlayer(p) end end end, T.RedDim)

secHead(trollPage,"Toggles")
mkToggle(trollPage,"Kill Aura","⚔️",    function(s) setKillAura(s) end)
mkToggle(trollPage,"ESP","🔴",          function(s) setESP(s) end)
mkToggle(trollPage,"Spin Self","🌀",    function(s) State.spinOn=s;spinSelf(s) end)
mkToggle(trollPage,"Blitz Mode","⚡",   function(s) State.blitzOn=s;blitzMode(s) end)

secHead(trollPage,"Chat Spam")
local spamBox,_ = mkInput(trollPage,"Enter message...","▶ Spam",function(txt)
    if txt and txt~="" then startChatSpam(txt,0.8) else stopChatSpam() end
end)
mkBtn(trollPage,"⏹ Stop Spam",          function() stopChatSpam() end)

secHead(trollPage,"Sound Troll")
local sndBox,_ = mkInput(trollPage,"Asset ID (numbers only)","▶ Play",function(id)
    playSound(id,true)
end)
mkBtn(trollPage,"⏹ Stop Sound",         function() stopSound() end)

-- ── MOVE ─────────────────────────────────────────────────────
secHead(movePage,"Toggles")
mkToggle(movePage,"Fly","🪂",            function(s) setFly(s) end)
mkToggle(movePage,"Noclip","👻",         function(s) setNoclip(s) end)
mkToggle(movePage,"Infinite Jump","🌀",  function(s) setInfiniteJump(s) end)
secHead(movePage,"Values")
mkSlider(movePage,"Walk Speed",0,300,16, function(v) setSpeed(v) end)
mkSlider(movePage,"Jump Power",0,500,50, function(v) setJump(v) end)
mkSlider(movePage,"Fly Speed", 0,500,60, function(v) State.flySpeed=v end)
mkSlider(movePage,"Gravity",   0,500,196,function(v) setGravity(v) end)
secHead(movePage,"Teleport")
local tpBox,_ = mkInput(movePage,"X Y Z (space separated)","TP",function(txt)
    local parts={}; for n in txt:gmatch("%S+") do table.insert(parts,n) end
    if #parts>=3 then tpXYZ(parts[1],parts[2],parts[3]) end
end)

-- ── PLAYERS ──────────────────────────────────────────────────
secHead(playerPage,"Select & Act")
mkPlayerAction(playerPage,"Teleport To","🚀",   function(p) tpTo(p) end)
mkPlayerAction(playerPage,"Bring Here","📌",    function(p) bringPlayer(p) end)
mkPlayerAction(playerPage,"Fling","💥",          function(p) flingPlayer(p) end)
mkPlayerAction(playerPage,"Car Launch","🚗",     function(p) carLaunch(p) end)
mkPlayerAction(playerPage,"Freeze","🧊",         function(p) freezePlayer(p,true) end)
mkPlayerAction(playerPage,"Unfreeze","🔥",       function(p) freezePlayer(p,false) end)
mkPlayerAction(playerPage,"Kill","☠️",           function(p) killPlayer(p) end)
mkPlayerAction(playerPage,"Heal","💊",           function(p) healPlayer(p) end)
secHead(playerPage,"All Players")
mkBtn(playerPage,"💥 Fling All",         function() flingAll() end)
mkBtn(playerPage,"🧊 Freeze All",        function() setFreezeAll(true) end)
mkBtn(playerPage,"🔥 Unfreeze All",      function() setFreezeAll(false) end)
mkBtn(playerPage,"☠️ Kill All",          function() for _,p in ipairs(Players:GetPlayers()) do if p~=LP then killPlayer(p) end end end, T.RedDim)
mkBtn(playerPage,"💊 Heal All",          function() for _,p in ipairs(Players:GetPlayers()) do healPlayer(p) end end)

-- ── WORLD ────────────────────────────────────────────────────
secHead(worldPage,"Lighting")
mkToggle(worldPage,"Fullbright","☀️",    function(s) setFullbright(s) end)
mkBtn(worldPage,"🌙 Night Mode",         function() setNight() end)
mkBtn(worldPage,"💀 Apocalypse",         function() setApocalypse() end)
mkBtn(worldPage,"↺ Reset Lighting",     function() resetLighting() end)
secHead(worldPage,"Atmosphere")
mkSlider(worldPage,"Time of Day",0,24,14,function(v) Lighting.ClockTime=v end)
mkSlider(worldPage,"Gravity",0,500,196,  function(v) Workspace.Gravity=v end)
mkBtn(worldPage,"🌫 Dense Fog",          function() Lighting.FogStart=0;Lighting.FogEnd=50;notify("Fog","Dense") end)
mkBtn(worldPage,"Clear Fog",             function() Lighting.FogEnd=1e6;notify("Fog","Cleared") end)
secHead(worldPage,"Chat Spy")
mkToggle(worldPage,"Chat Spy","💬",      function(s)
    if s then
        for _,p in ipairs(Players:GetPlayers()) do
            p.Chatted:Connect(function(m) notify("💬 "..p.Name,m,5) end)
        end
        State.connections.chatspy=Players.PlayerAdded:Connect(function(p)
            p.Chatted:Connect(function(m) notify("💬 "..p.Name,m,5) end)
        end)
    else
        if State.connections.chatspy then State.connections.chatspy:Disconnect();State.connections.chatspy=nil end
    end
    notify("Chat Spy",s and"ON"or"OFF")
end)

-- ── SELF ─────────────────────────────────────────────────────
secHead(selfPage,"Toggles")
mkToggle(selfPage,"Godmode","💚",        function(s) setGodmode(s) end)
mkToggle(selfPage,"Invisible","🫥",      function(s) setInvisible(s) end)
mkToggle(selfPage,"Spin","🌀",           function(s) State.spinOn=s;spinSelf(s) end)
secHead(selfPage,"Actions")
mkBtn(selfPage,"Heal Self",              function() healPlayer(LP) end)
mkBtn(selfPage,"Remove Hats",           function() rmHats() end)
mkBtn(selfPage,"Remove Clothes",        function() rmClothes() end)
mkBtn(selfPage,"Respawn",               function() respawnSelf() end)
secHead(selfPage,"Scale")
mkSlider(selfPage,"Character Size",0,5,1,function(v)
    local c=LP.Character; if c then
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("SpecialMesh") then p.Scale=Vector3.new(v,v,v) end end
        notify("Size","x"..v)
    end
end)

-- ── MISC ─────────────────────────────────────────────────────
secHead(miscPage,"Server")
mkBtn(miscPage,"Rejoin",                 function() rejoin() end)
mkBtn(miscPage,"Server Hop",            function() serverHop() end)
mkBtn(miscPage,"Get Ping",              function() getPing() end)
mkBtn(miscPage,"Print Commands",        function() CMDS.cmds.fn({}) end)
secHead(miscPage,"Danger")
mkBtn(miscPage,"Kill Myself",           function() killPlayer(LP) end, T.RedDim)

-- activate first tab
actTroll()

-- ══════════════════════════════════════════════════════════════
--  OPEN / CLOSE / TOGGLE
-- ══════════════════════════════════════════════════════════════
local function openPanel()
    Main.Size=UDim2.new(0,W,0,0);Main.Position=UDim2.new(0.5,-W/2,0.5,0)
    Main.Visible=true;OGlow.Visible=true;OGlow.BackgroundTransparency=1
    tw(Main,{Size=UDim2.new(0,W,0,H),Position=UDim2.new(0.5,-W/2,0.5,-H/2)})
    tw(OGlow,{BackgroundTransparency=0.88})
    tw(FIcon,{TextColor3=T.Green})
end
local function closePanel()
    tw(Main,{Size=UDim2.new(0,W,0,0),Position=UDim2.new(0.5,-W/2,0.5,0)})
    tw(OGlow,{BackgroundTransparency=1})
    task.delay(0.2,function()
        Main.Visible=false;OGlow.Visible=false
        Main.Size=UDim2.new(0,W,0,H);Main.Position=UDim2.new(0.5,-W/2,0.5,-H/2)
        tw(FIcon,{TextColor3=T.AccentBrt})
    end)
end
local function togglePanel()
    if Main.Visible then closePanel() else openPanel() end
end
CloseBtn.MouseButton1Click:Connect(closePanel);CloseBtn.TouchTap:Connect(closePanel)
CloseBtn.MouseEnter:Connect(function() tw(CloseBtn,{BackgroundColor3=T.Accent,TextColor3=Color3.new(1,1,1)}) end)
CloseBtn.MouseLeave:Connect(function() tw(CloseBtn,{BackgroundColor3=T.RedDim,TextColor3=T.Red}) end)
FBtn.MouseButton1Click:Connect(togglePanel);FBtn.TouchTap:Connect(togglePanel)
FBtn.MouseEnter:Connect(function() tw(FGlow,{BackgroundTransparency=0.72}) end)
FBtn.MouseLeave:Connect(function() tw(FGlow,{BackgroundTransparency=0.86}) end)

UserInputService.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if inp.KeyCode==Enum.KeyCode.RightShift then togglePanel() end
end)

-- ══════════════════════════════════════════════════════════════
--  DRAG MAIN WINDOW
-- ══════════════════════════════════════════════════════════════
do
    local drag,ds,sp=false,nil,nil
    local target=isMobile and Main or CHeader
    target.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or(not isMobile and i.UserInputType==Enum.UserInputType.MouseButton1) then
            drag=true;ds=i.Position;sp=Main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and(i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-ds
            Main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
            OGlow.Position=UDim2.new(Main.Position.X.Scale,Main.Position.X.Offset-22,Main.Position.Y.Scale,Main.Position.Y.Offset-22)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)
end

-- ══════════════════════════════════════════════════════════════
--  MOBILE FLY BUTTONS
-- ══════════════════════════════════════════════════════════════
if isMobile then
    local function flyBtn(txt,posY,upDown)
        local b=Instance.new("TextButton",SG)
        b.Size=UDim2.new(0,52,0,52);b.Position=UDim2.new(1,-64,1,posY)
        b.BackgroundColor3=T.Surface2;b.Text=txt;b.TextColor3=T.AccentBrt
        b.Font=Enum.Font.GothamBold;b.TextSize=20;b.BorderSizePixel=0;b.ZIndex=25;b.Visible=false
        corner(b,13);stroke(b,T.Accent,1.5)
        b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then upDown(true) end end)
        b.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then upDown(false) end end)
        RunService.Heartbeat:Connect(function() b.Visible=State.fly end)
        return b
    end
    flyBtn("▲",-124,function(v) State.flyUp=v end)
    flyBtn("▼",-64, function(v) State.flyDown=v end)
end

-- ══════════════════════════════════════════════════════════════
--  CHARACTER MAINTENANCE
-- ══════════════════════════════════════════════════════════════
LP.CharacterAdded:Connect(function(char)
    task.wait(1)
    if State.noclip  then setNoclip(true) end
    if State.fly     then setFly(true) end
    if State.godmode then setGodmode(true) end
    if State.infinite then setInfiniteJump(true) end
    local h=char:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed=State.speed end
end)

-- ══════════════════════════════════════════════════════════════
--  STARTUP
-- ══════════════════════════════════════════════════════════════
notify("Realistic BH v1.0", isMobile and "Tap 💀 to open" or "Right Shift or 💀 button | ;cmds for all commands", 6)
print("[Realistic BH v1.0] loaded | ;cmds — ;fly ;noclip ;fling ;flingall ;killaura ;spam ;kill ;tp ;bring ;blitz ...")
