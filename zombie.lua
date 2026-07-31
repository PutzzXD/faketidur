-- ================== FIELD TRIP Z - EXPLOIT HUB ==================
-- ================== BY PUTZZDEV ==================
-- ================== RAYFIELD UI ==================

-- ================== LOAD SERVICES ==================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- ================== VARIABEL ==================
local ESPEnabled = false
local ESPObjects = {}
local InfiniteHealth = false
local KillAllZombies = false
local NoclipEnabled = false
local NoclipConnection = nil
local SpeedEnabled = false
local NormalSpeed = 16
local FastSpeed = 100
local TeleportToItem = false
local TargetItem = nil

-- ================== FUNGSI DETEKSI ZOMBIE ==================
local function getZombies()
    local zombies = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        -- Deteksi zombie berdasarkan nama atau model
        if obj:IsA("Model") and (
            obj.Name:lower():find("zombie") or
            obj.Name:lower():find("infected") or
            obj.Name:lower():find("zomb") or
            obj:FindFirstChild("Humanoid")
        ) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                table.insert(zombies, obj)
            end
        end
    end
    return zombies
end

-- ================== KILL ALL ZOMBIES ==================
local function killAllZombies()
    local zombies = getZombies()
    for _, zombie in pairs(zombies) do
        pcall(function()
            local hum = zombie:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Health = 0
                -- Efek ledakan
                local hrp = zombie:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local effect = Instance.new("Part")
                    effect.Size = Vector3.new(8, 8, 8)
                    effect.Position = hrp.Position
                    effect.Anchored = true
                    effect.CanCollide = false
                    effect.Material = Enum.Material.Neon
                    effect.BrickColor = BrickColor.new("Bright red")
                    effect.Transparency = 0.3
                    effect.Parent = Workspace
                    Debris:AddItem(effect, 1)
                    TweenService:Create(effect, TweenInfo.new(0.6), {Transparency = 1, Size = Vector3.new(15, 15, 15)}):Play()
                end
            end
        end)
    end
    return #zombies
end

-- ================== INFINITE HEALTH ==================
local function toggleInfiniteHealth(state)
    InfiniteHealth = state
    if state then
        RunService.Heartbeat:Connect(function()
            if InfiniteHealth and LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    hum.Health = hum.MaxHealth
                end
            end
        end)
    end
end

-- ================== NOCLIP ==================
local function toggleNoclip(state)
    NoclipEnabled = state
    if NoclipConnection then NoclipConnection:Disconnect() end
    if state then
        NoclipConnection = RunService.Stepped:Connect(function()
            if NoclipEnabled and LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end

-- ================== SPEED BOOST ==================
local function toggleSpeed(state)
    SpeedEnabled = state
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = state and FastSpeed or NormalSpeed
    end
end

-- ================== TELEPORT TO ITEM ==================
local function teleportToNearestItem(itemName)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local bestItem = nil
    local bestDist = math.huge

    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find(itemName:lower()) then
            local dist = (hrp.Position - obj.Position).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestItem = obj
            end
        end
    end

    if bestItem then
        hrp.CFrame = bestItem.CFrame * CFrame.new(0, 3, 0)
        return true
    end
    return false
end

-- ================== ESP SYSTEM ==================
local function createESP()
    -- Hapus ESP lama
    for _, esp in pairs(ESPObjects) do
        pcall(function() esp:Remove() end)
    end
    ESPObjects = {}

    if not ESPEnabled then return end

    -- ESP untuk zombie
    for _, zombie in pairs(getZombies()) do
        local hl = Instance.new("Highlight")
        hl.Parent = zombie
        hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.FillTransparency = 0.3
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        table.insert(ESPObjects, hl)
    end

    -- ESP untuk item penting
    local itemNames = {"Antidote", "Blue Key", "Yellow Key", "Burger", "Fish", "Slingshot", "Secret Plan", "Homework"}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            for _, name in pairs(itemNames) do
                if obj.Name:lower():find(name:lower()) then
                    local hl = Instance.new("Highlight")
                    hl.Parent = obj.Parent or obj
                    hl.FillColor = Color3.fromRGB(0, 255, 0)
                    hl.FillTransparency = 0.2
                    hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    table.insert(ESPObjects, hl)
                    break
                end
            end
        end
    end
end

-- ================== FULL BRIGHT ==================
local function toggleFullBright(state)
    if state then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 12
        Lighting.Ambient = Color3.fromRGB(127, 127, 127)
        Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
        Lighting.GlobalShadows = true
        Lighting.FogEnd = 1000
    end
end

-- ================== INGAME SCRIPT INJECTOR ==================
local function injectScript(scriptName)
    local scripts = {
        ["Auto Complete Tasks"] = [[
            -- Auto complete tugas (menutup jendela, dll)
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and obj.Name:lower():find("window") then
                    for _, child in pairs(obj:GetDescendants()) do
                        if child:IsA("BasePart") and child.Name:lower():find("handle") then
                            -- Simulasi interaksi
                            game:GetService("ReplicatedStorage"):FindFirstChild("Interact"):FireServer(child)
                        end
                    end
                end
            end
        ]],
        ["Auto Collect Items"] = [[
            -- Auto ambil item di sekitar
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("pickup") then
                    game:GetService("ReplicatedStorage"):FindFirstChild("Collect"):FireServer(obj)
                end
            end
        ]],
        ["Skip Cutscene"] = [[
            -- Skip cutscene (jika ada)
            for _, v in pairs(game:GetDescendants()) do
                if v:IsA("ScreenGui") or v:IsA("Frame") then
                    if v:FindFirstChild("SkipButton") then
                        v.SkipButton:FireServer()
                    end
                end
            end
        ]]
    }

    local code = scripts[scriptName]
    if code then
        pcall(function() loadstring(code)() end)
        return true
    end
    return false
end

-- ================== UI RAYFIELD ==================
local function createUI()
    -- Load Rayfield
    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

    local Window = Rayfield:CreateWindow({
        Name = "Field Trip Z - Exploit",
        LoadingTitle = "Loading Exploit...",
        LoadingSubtitle = "By Putzzdev",
        Theme = "Amethyst",
        DisableRayfieldPrompts = true,
        DisableBuildWarnings = true,
        ConfigurationSaving = {
            Enabled = false,
        },
        KeySystem = false,
    })

    -- ================== TAB MAIN ==================
    local TabMain = Window:CreateTab("Main", "zap")

    TabMain:CreateDivider()
    TabMain:CreateSection("🔰 Player")

    TabMain:CreateToggle({
        Name = "Infinite Health",
        CurrentValue = false,
        Flag = "InfiniteHealth",
        Callback = function(state)
            toggleInfiniteHealth(state)
            Rayfield:Notify({
                Title = "Infinite Health",
                Content = state and "ON" or "OFF",
                Duration = 2,
                Image = 4483362458
            })
        end,
    })

    TabMain:CreateToggle({
        Name = "NoClip",
        CurrentValue = false,
        Flag = "NoClip",
        Callback = function(state)
            toggleNoclip(state)
            Rayfield:Notify({
                Title = "NoClip",
                Content = state and "ON" or "OFF",
                Duration = 2,
                Image = 4483362458
            })
        end,
    })

    TabMain:CreateToggle({
        Name = "Speed Boost",
        CurrentValue = false,
        Flag = "SpeedBoost",
        Callback = function(state)
            toggleSpeed(state)
            Rayfield:Notify({
                Title = "Speed Boost",
                Content = state and "ON" or "OFF",
                Duration = 2,
                Image = 4483362458
            })
        end,
    })

    TabMain:CreateSlider({
        Name = "Walk Speed",
        Range = {16, 500},
        Increment = 1,
        Suffix = "",
        CurrentValue = FastSpeed,
        Flag = "WalkSpeed",
        Callback = function(val)
            FastSpeed = val
            if SpeedEnabled then
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = val end
            end
        end,
    })

    TabMain:CreateDivider()
    TabMain:CreateSection("⚔️ Combat")

    TabMain:CreateButton({
        Name = "Kill All Zombies",
        Callback = function()
            local count = killAllZombies()
            Rayfield:Notify({
                Title = "Zombies Eliminated",
                Content = count .. " zombie terbunuh!",
                Duration = 3,
                Image = 4483362458
            })
        end,
    })

    -- ================== TAB ESP ==================
    local TabESP = Window:CreateTab("ESP", "eye")

    TabESP:CreateToggle({
        Name = "ESP Zombie & Items",
        CurrentValue = false,
        Flag = "ESP",
        Callback = function(state)
            ESPEnabled = state
            createESP()
            Rayfield:Notify({
                Title = "ESP",
                Content = state and "ON" or "OFF",
                Duration = 2,
                Image = 4483362458
            })
        end,
    })

    TabESP:CreateButton({
        Name = "Refresh ESP",
        Callback = function()
            if ESPEnabled then
                createESP()
                Rayfield:Notify({
                    Title = "ESP",
                    Content = "ESP direfresh!",
                    Duration = 2,
                    Image = 4483362458
                })
            end
        end,
    })

    -- ================== TAB ITEMS ==================
    local TabItems = Window:CreateTab("Items", "cube")

    local itemList = {"Antidote", "Blue Key", "Yellow Key", "Burger", "Fish", "Slingshot", "Secret Plan", "Homework"}

    for _, item in pairs(itemList) do
        TabItems:CreateButton({
            Name = "Teleport to " .. item,
            Callback = function()
                local success = teleportToNearestItem(item)
                if success then
                    Rayfield:Notify({
                        Title = "Teleport",
                        Content = "Berhasil teleport ke " .. item,
                        Duration = 2,
                        Image = 4483362458
                    })
                else
                    Rayfield:Notify({
                        Title = "Teleport",
                        Content = item .. " tidak ditemukan!",
                        Duration = 2,
                        Image = 4483362458
                    })
                end
            end,
        })
    end

    -- ================== TAB UTILITY ==================
    local TabUtil = Window:CreateTab("Utility", "settings")

    TabUtil:CreateToggle({
        Name = "Full Bright",
        CurrentValue = false,
        Flag = "FullBright",
        Callback = function(state)
            toggleFullBright(state)
            Rayfield:Notify({
                Title = "Full Bright",
                Content = state and "ON" or "OFF",
                Duration = 2,
                Image = 4483362458
            })
        end,
    })

    TabUtil:CreateDivider()
    TabUtil:CreateSection("🤖 Auto Script")

    local scriptNames = {"Auto Complete Tasks", "Auto Collect Items", "Skip Cutscene"}
    for _, name in pairs(scriptNames) do
        TabUtil:CreateButton({
            Name = name,
            Callback = function()
                local success = injectScript(name)
                if success then
                    Rayfield:Notify({
                        Title = "Script",
                        Content = name .. " dijalankan!",
                        Duration = 2,
                        Image = 4483362458
                    })
                else
                    Rayfield:Notify({
                        Title = "Script",
                        Content = "Gagal menjalankan " .. name,
                        Duration = 2,
                        Image = 4483362458
                    })
                end
            end,
        })
    end

    -- ================== TAB INFO ==================
    local TabInfo = Window:CreateTab("Info", "info")

    TabInfo:CreateSection("👤 Player")
    TabInfo:CreateLabel("Nama: " .. LocalPlayer.Name)
    TabInfo:CreateLabel("Display: " .. LocalPlayer.DisplayName)
    TabInfo:CreateLabel("User ID: " .. tostring(LocalPlayer.UserId))

    TabInfo:CreateDivider()
    TabInfo:CreateSection("ℹ️ Informasi")
    TabInfo:CreateLabel("Game: Field Trip Z")
    TabInfo:CreateLabel("Developer: Splitting Point Studios")
    TabInfo:CreateLabel("Exploit By: Putzzdev")
    TabInfo:CreateLabel("Version: 1.0")

    TabInfo:CreateDivider()
    TabInfo:CreateSection("💜 Support")
    TabInfo:CreateLabel("WhatsApp: 088976255131")
    TabInfo:CreateLabel("Telegram: @putzzdev")

    return Window
end

-- ================== AUTO UPDATE ESP ==================
task.spawn(function()
    while true do
        task.wait(2)
        if ESPEnabled then
            createESP()
        end
    end
end)

-- ================== DETECT PLAYER CHARACTER ==================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if SpeedEnabled then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = FastSpeed end
    end
    if NoclipEnabled then
        toggleNoclip(true)
    end
end)

-- ================== START ==================
createUI()

print("🔥 FIELD TRIP Z EXPLOIT BY PUTZZDEV LOADED!")
print("📊 Fitur: Infinite Health, NoClip, Kill All Zombies, ESP, Teleport Items, Auto Scripts")