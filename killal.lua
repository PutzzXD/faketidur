-- ╔══════════════════════════════════════════════╗
-- ║      PAINT AND SEEK! | PUTZZDEV (HP)         ║
-- ║  ESP + Auto Paint + Kill All + NoClip + Fly  ║
-- ╚══════════════════════════════════════════════╝

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

-- ================== STATE ==================
local espEnabled = false
local chamsEnabled = false
local autoPaintEnabled = false
local killAllEnabled = false
local noclipEnabled = false
local noclipConn = nil
local flyEnabled = false
local flyConn = nil
local flySpeed = 50
local tapCount = 0
local lastTapTime = 0

local ESPTable = {}
local chamsTable = {}
local chamsConnections = {}

local chamsColor = Color3.fromRGB(255, 0, 0)
local chamsTransparency = 0.2

-- ================== ESP SYSTEM (1 AJA) ==================
local function createESP(player)
    if player == LocalPlayer then return end
    
    -- BOX
    local box = Drawing.new("Square")
    box.Thickness = 2
    box.Filled = false
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Visible = false
    
    -- NAME + ROLE + DISTANCE (digabung jadi 1 text)
    local label = Drawing.new("Text")
    label.Size = 14
    label.Center = true
    label.Outline = true
    label.Color = Color3.fromRGB(255, 255, 255)
    label.Visible = false
    
    -- LINE (tracer)
    local line = Drawing.new("Line")
    line.Thickness = 1.5
    line.Color = Color3.fromRGB(255, 0, 0)
    line.Visible = false
    
    ESPTable[player] = {box, label, line}
end

local function createChams(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    
    local old = chamsTable[player]
    if old then pcall(function() old:Destroy() end) end
    
    local hl = Instance.new("Highlight")
    hl.FillColor = chamsColor
    hl.FillTransparency = chamsTransparency
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = char
    
    chamsTable[player] = hl
end

-- ================== AUTO PAINT ==================
local function getSurfaceColor(position)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
    rayParams.IgnoreWater = true
    
    local origin = position + Vector3.new(0, 2, 0)
    local rayResult = workspace:Raycast(origin, Vector3.new(0, -1, 0) * 5, rayParams)
    
    if rayResult then
        local hit = rayResult.Instance
        if hit:IsA("BasePart") and hit.BrickColor then
            return hit.Color
        end
    end
    
    return nil
end

local function applyPaintToSelf(color)
    if not LocalPlayer.Character then return end
    
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        local paintTool = nil
        for _, child in pairs(backpack:GetChildren()) do
            if child:IsA("Tool") and (child.Name:lower():find("paint") or child.Name:lower():find("brush")) then
                paintTool = child
                break
            end
        end
        
        if paintTool then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):EquipTool(paintTool)
            task.wait(0.1)
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
            task.wait(0.1)
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTool()
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if autoPaintEnabled and LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local color = getSurfaceColor(hrp.Position)
                if color then applyPaintToSelf(color) end
            end
        end
    end
end)

-- ================== KILL ALL (TAP 2x DI LAYAR) ==================
local function killAllPlayers()
    if not killAllEnabled then return end
    
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local weapon = nil
    
    if backpack then
        for _, child in pairs(backpack:GetChildren()) do
            if child:IsA("Tool") and (child.Name:lower():find("knife") or child.Name:lower():find("sword") or child.Name:lower():find("weapon")) then
                weapon = child
                break
            end
        end
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            
            if hrp and hum and hum.Health > 0 then
                if weapon then
                    LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):EquipTool(weapon)
                    task.wait(0.05)
                end
                
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = hrp.CFrame * CFrame.new(0, 2, 3)
                    task.wait(0.05)
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                    task.wait(0.1)
                end
                
                if weapon then
                    LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):UnequipTool()
                end
            end
        end
    end
end

-- DETEKSI TAP 2x DI LAYAR (HP)
UserInputService.TouchStarted:Connect(function()
    if not killAllEnabled then return end
    
    local currentTime = tick()
    if currentTime - lastTapTime < 0.5 then
        tapCount = tapCount + 1
        if tapCount >= 2 then
            tapCount = 0
            killAllPlayers()
            Rayfield:Notify({
                Title = "💀 KILL ALL",
                Content = "Semua player dieliminasi!",
                Duration = 2,
                Image = 4483362458,
            })
        end
    else
        tapCount = 1
    end
    lastTapTime = currentTime
end)

-- ================== FLY ==================
local function startFly()
    if flyConn then flyConn:Disconnect() end
    
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = true end
        
        -- HP: pake touch joystick (kiri/kanan buat gerak, geser ke atas/atas buat naik/turun)
        local moveDirection = Vector3.new()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:GetGamepadState(Enum.UserInputType.Touch)[1] then
            moveDirection = moveDirection + Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - Camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + Camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end
        
        if moveDirection.Magnitude > 0 then
            hrp.Velocity = moveDirection.Unit * flySpeed
        else
            hrp.Velocity = Vector3.new(0, 0, 0)
        end
    end)
end

local function stopFly()
    flyEnabled = false
    if flyConn then flyConn:Disconnect() flyConn = nil end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

-- ================== NOCLIP ==================
local function startNoclip()
    if noclipConn then noclipConn:Disconnect() end
    noclipConn = RunService.Stepped:Connect(function()
        if noclipEnabled and LocalPlayer.Character then
            for _, p in pairs(LocalPlayer.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end)
end

local function stopNoclip()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if LocalPlayer.Character then
        for _, p in pairs(LocalPlayer.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end

-- ================== RENDER LOOP ESP ==================
RunService.RenderStepped:Connect(function()
    local myChar = LocalPlayer.Character
    local myPos = myChar and myChar:FindFirstChild("HumanoidRootPart") and myChar.HumanoidRootPart.Position
    local screenCenter = Camera.ViewportSize / 2
    
    for player, esp in pairs(ESPTable) do
        local box, label, line = unpack(esp)
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Head") then
            local hrp = char.HumanoidRootPart
            local head = char.Head
            local pos, visible = Camera:WorldToViewportPoint(hrp.Position)
            local distance = myPos and (myPos - hrp.Position).Magnitude or 9999
            
            if visible and espEnabled then
                local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local bottom = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2, 0))
                local height = math.abs(top.Y - bottom.Y)
                local width = height / 2
                
                -- BOX
                box.Size = Vector2.new(width, height)
                box.Position = Vector2.new(pos.X - width/2, top.Y)
                box.Visible = true
                
                -- LABEL (Nama + Role + Jarak)
                local role = "🟢 HIDER"
                if player.Character and player.Character:FindFirstChild("Seeker") then
                    role = "🔴 SEEKER"
                end
                label.Position = Vector2.new(pos.X, top.Y - 16)
                label.Text = player.Name .. " " .. role .. " [" .. math.floor(distance) .. "m]"
                label.Visible = true
                
                -- LINE (tracer dari bawah layar)
                line.From = Vector2.new(screenCenter.X, screenCenter.Y + 100)
                line.To = Vector2.new(pos.X, pos.Y)
                line.Visible = true
            else
                box.Visible = false
                label.Visible = false
                line.Visible = false
            end
        end
    end
end)

-- ================== CHAMS + PLAYER INIT ==================
for _, p in pairs(Players:GetPlayers()) do
    createESP(p)
    if chamsEnabled then createChams(p) end
end

Players.PlayerAdded:Connect(function(p)
    createESP(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if chamsEnabled then createChams(p) end
    end)
    if chamsEnabled then
        task.wait(0.5)
        createChams(p)
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if ESPTable[p] then
        for _, d in pairs(ESPTable[p]) do
            pcall(function() d:Remove() end)
        end
        ESPTable[p] = nil
    end
    if chamsTable[p] then
        pcall(function() chamsTable[p]:Destroy() end)
        chamsTable[p] = nil
    end
end)

-- ================== RAYFIELD UI ==================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Paint & Seek! | Putzzdev",
    LoadingTitle = "Paint & Seek! Script",
    LoadingSubtitle = "by Putzzdev (HP Edition)",
    Theme = "Amethyst",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

-- ================== TAB MAIN ==================
local TabMain = Window:CreateTab("Main", "brush")

TabMain:CreateToggle({
    Name = "ESP Player",
    CurrentValue = false,
    Flag = "ESPPlayer",
    Callback = function(state)
        espEnabled = state
    end,
})

TabMain:CreateToggle({
    Name = "Chams Player (Tembus Dinding)",
    CurrentValue = false,
    Flag = "Chams",
    Callback = function(state)
        chamsEnabled = state
        if state then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then createChams(p) end
            end
        else
            for _, p in pairs(Players:GetPlayers()) do
                local hl = chamsTable[p]
                if hl then pcall(function() hl:Destroy() end) end
                chamsTable[p] = nil
            end
        end
    end,
})

TabMain:CreateDivider()

TabMain:CreateToggle({
    Name = "Auto Paint (Kamuflase)",
    CurrentValue = false,
    Flag = "AutoPaint",
    Callback = function(state)
        autoPaintEnabled = state
        Rayfield:Notify({
            Title = "Auto Paint",
            Content = state and "Auto Paint AKTIF" or "Auto Paint NONAKTIF",
            Duration = 2,
            Image = 4483362458,
        })
    end,
})

TabMain:CreateDivider()

TabMain:CreateToggle({
    Name = "NoClip (Tembus Tembok)",
    CurrentValue = false,
    Flag = "NoClip",
    Callback = function(state)
        noclipEnabled = state
        if state then startNoclip() else stopNoclip() end
    end,
})

TabMain:CreateToggle({
    Name = "Fly Mode (HP: pake joystick)",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(state)
        flyEnabled = state
        if state then startFly() else stopFly() end
    end,
})

TabMain:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 200},
    Increment = 5,
    Suffix = "",
    CurrentValue = flySpeed,
    Flag = "FlySpeed",
    Callback = function(val)
        flySpeed = val
    end,
})

-- ================== TAB KILL ==================
local TabKill = Window:CreateTab("Kill", "sword")

TabKill:CreateSection("⚔️ KILL ALL SYSTEM (HP)")

TabKill:CreateToggle({
    Name = "Kill All Mode",
    CurrentValue = false,
    Flag = "KillAll",
    Callback = function(state)
        killAllEnabled = state
        Rayfield:Notify({
            Title = "Kill All",
            Content = state and "Tap 2x di layar untuk kill semua!" or "Kill All NONAKTIF",
            Duration = 3,
            Image = 4483362458,
        })
    end,
})

TabKill:CreateButton({
    Name = "💀 KILL ALL SEKARANG!",
    Callback = function()
        if killAllEnabled then
            killAllPlayers()
            Rayfield:Notify({
                Title = "💀 KILL ALL",
                Content = "Semua player dieliminasi!",
                Duration = 2,
                Image = 4483362458,
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "Aktifkan Kill All Mode dulu!",
                Duration = 2,
                Image = 4483362458,
            })
        end
    end,
})

TabKill:CreateDivider()
TabKill:CreateSection("ℹ️ Info HP")

TabKill:CreateLabel("📱 Tap 2x di layar untuk kill semua")
TabKill:CreateLabel("Pastikan kamu punya weapon di inventory")
TabKill:CreateLabel("Fitur hanya berfungsi saat jadi Seeker")

-- ================== TAB INFO ==================
local TabInfo = Window:CreateTab("Info", "info")

TabInfo:CreateSection("Developer")
TabInfo:CreateLabel("Developer: Putzzdev")
TabInfo:CreateLabel("WhatsApp: 088976255131")

TabInfo:CreateDivider()
TabInfo:CreateSection("Fitur")

TabInfo:CreateLabel("✅ ESP Player (Nama + Role + Jarak)")
TabInfo:CreateLabel("✅ Chams Player (Tembus Dinding)")
TabInfo:CreateLabel("✅ Auto Paint (Kamuflase Otomatis)")
TabInfo:CreateLabel("✅ NoClip (Tembus Tembok)")
TabInfo:CreateLabel("✅ Fly Mode (Terbang)")

print("[Putzzdev] Paint and Seek! Script loaded (HP Edition)! 🎨")