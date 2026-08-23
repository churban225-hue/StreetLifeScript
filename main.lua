-- Сервисы Roblox
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Загрузка UI Библиотеки (Rayfield)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Street Life Remastered",
    LoadingTitle = "Загрузка скрипта...",
    LoadingSubtitle = "by kirki",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
    Theme = "Default"
})

-- Настройки по умолчанию
local Settings = {
    Enabled = true,
    ShowFOV = true,
    ShowDot = true,
    TargetDotColor = Color3.fromRGB(255, 50, 50),
    FOVSize = 150,
    TargetPart = "Head",

    ESP_Boxes = false,
    ESP_Tracers = false,
    ESP_Names = false,
    ESP_Health = false,
    ESP_HealthBar = false,
    ESP_Distance = false,
    ESP_Weapon = false,
    ESP_Chams = false,
    
    BoxColor = Color3.fromRGB(255, 255, 255),
    TracerColor = Color3.fromRGB(255, 255, 255),
    ChamsColor = Color3.fromRGB(255, 0, 0),
    TextColor = Color3.fromRGB(255, 255, 255),

    GodMode = false,
    NoClip = false,
    InfStamina = false,
    SpeedHack = false,
    WalkSpeed = 16,
    InfJump = false
}

-- Словари перевода
local Translations = {
    RU = {
        MainTab = "Silent Aim",
        ESPTab = "Визуализация (ESP)",
        PlayerTab = "Персонаж",
        SystemTab = "Система",
        
        AimSection = "Настройки Silent Aim",
        AimEnable = "Включить Silent Aim",
        ShowFOV = "Отображать круг FOV",
        ShowDot = "Отображать точку на цели",
        TargetDotColor = "Цвет точки на цели",
        FOVSize = "Размер FOV",
        TargetPart = "Часть тела",
        
        ESPSection = "Настройки ESP",
        ESPBoxes = "2D Boxes (Боксы)",
        ESPTracers = "Tracers (Линии)",
        ESPNames = "Имена игроков",
        ESPHealth = "Здоровье (Текст)",
        ESPHealthBar = "Полоска здоровья (Healthbar)",
        ESPDistance = "Дистанция",
        ESPWeapon = "Оружие в руках",
        ESPChams = "Chams (Подсветка)",
        
        BoxColor = "Цвет боксов",
        TracerColor = "Цвет линий",
        TextColor = "Цвет текста",
        ChamsColor = "Цвет Chams",
        
        PlayerSection = "Модификации персонажа",
        GodMode = "Год Мод (God Mode)",
        NoClip = "Прохождение сквозь стены (NoClip)",
        InfStamina = "Бесконечная выносливость",
        SpeedHack = "Speedhack (Скорость)",
        WalkSpeed = "Скорость бега",
        InfJump = "Бесконечный прыжок",
        
        SystemSection = "Настройки системы",
        LangDropdown = "Язык интерфейса / Language",
        RejoinBtn = "Переподключиться",
        ServerHopBtn = "Сменить сервер",
        UnloadBtn = "Выгрузить скрипт"
    }
}

-- Создание Вкладок UI
local MainTab = Window:CreateTab(Translations.RU.MainTab, 4483362458)
local ESPTab = Window:CreateTab(Translations.RU.ESPTab, 4483362458)
local PlayerTab = Window:CreateTab(Translations.RU.PlayerTab, 4483362458)
local SystemTab = Window:CreateTab(Translations.RU.SystemTab, 4483362458)

------------------------------------------------------------------------
-- WATERMARK SYSTEM
------------------------------------------------------------------------
local wmGui, wmFrame, wmText

local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos

    local function update(input)
        local delta = input.Position - dragStart
        gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

local function createWatermark()
    if CoreGui:FindFirstChild("KirkiHubWatermark") then
        CoreGui:FindFirstChild("KirkiHubWatermark"):Destroy()
    end

    wmGui = Instance.new("ScreenGui")
    wmGui.Name = "KirkiHubWatermark"
    wmGui.ResetOnSpawn = false
    wmGui.DisplayOrder = 999
    
    local success = pcall(function() wmGui.Parent = CoreGui end)
    if not success then wmGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    wmFrame = Instance.new("Frame")
    wmFrame.Name = "Main"
    wmFrame.Size = UDim2.fromOffset(260, 32)
    wmFrame.Position = UDim2.new(0.5, -130, 0, 15)
    wmFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    wmFrame.BorderSizePixel = 0
    wmFrame.Active = true
    wmFrame.Visible = true
    wmFrame.Parent = wmGui

    makeDraggable(wmFrame)

    local wmCorner = Instance.new("UICorner")
    wmCorner.CornerRadius = UDim.new(0, 8)
    wmCorner.Parent = wmFrame

    local wmStroke = Instance.new("UIStroke")
    wmStroke.Color = Color3.fromRGB(35, 35, 42)
    wmStroke.Thickness = 1
    wmStroke.Parent = wmFrame

    wmText = Instance.new("TextLabel")
    wmText.Size = UDim2.new(1, 0, 1, 0)
    wmText.BackgroundTransparency = 1
    wmText.Font = Enum.Font.GothamBold
    wmText.TextSize = 13
    wmText.TextColor3 = Color3.fromRGB(255, 255, 255)
    wmText.Text = "  ⚡ kirki hub  |  0 ms  -  0 FPS"
    wmText.Parent = wmFrame
end

createWatermark()

------------------------------------------------------------------------
-- LOGIC: CHARACTER MODIFICATIONS
------------------------------------------------------------------------
RunService.Stepped:Connect(function()
    if Settings.NoClip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then
            if Settings.SpeedHack then
                hum.WalkSpeed = Settings.WalkSpeed
            end
            if Settings.GodMode then
                hum.Health = hum.MaxHealth
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if Settings.InfStamina and LocalPlayer.Character then
            local char = LocalPlayer.Character
            for _, attr in pairs({"Stamina", "Energy", "Sprint", "SprintStamina"}) do
                if char:GetAttribute(attr) ~= nil then char:SetAttribute(attr, 100) end
                if LocalPlayer:GetAttribute(attr) ~= nil then LocalPlayer:SetAttribute(attr, 100) end
            end
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("ValueBase") and (obj.Name:lower():find("stamina") or obj.Name:lower():find("energy")) then
                    obj.Value = 100
                end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

------------------------------------------------------------------------
-- VISUALS: FOV & DOT
------------------------------------------------------------------------
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "SilentAimFOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local fovCircle = Instance.new("Frame")
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Size = UDim2.fromOffset(Settings.FOVSize * 2, Settings.FOVSize * 2)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Parent = fovGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = fovCircle

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.5
stroke.Transparency = 0.1
stroke.Parent = fovCircle

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.BackgroundColor3 = Settings.TargetDotColor
dot.BorderSizePixel = 0
dot.Visible = false
dot.ZIndex = 2
dot.Parent = fovGui
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

------------------------------------------------------------------------
-- TARGET FINDER
------------------------------------------------------------------------
local function getClosestTarget()
    if not Settings.Enabled then return nil, nil end

    local mousePos = UserInputService:GetMouseLocation()
    local bestDist = Settings.FOVSize
    local bestPart = nil
    local bestScreen = nil

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetPart = player.Character:FindFirstChild(Settings.TargetPart)
            local humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")
            
            if targetPart and humanoid and humanoid.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        bestPart = targetPart
                        bestScreen = Vector2.new(screenPos.X, screenPos.Y)
                    end
                end
            end
        end
    end
    return bestPart, bestScreen
end

------------------------------------------------------------------------
-- SILENT AIM HOOKS
------------------------------------------------------------------------
local rawmt = getrawmetatable(game)
local oldIndex = rawmt.__index
setreadonly(rawmt, false)

rawmt.__index = newcclosure(function(self, idx)
    if not checkcaller() and Settings.Enabled and self == Mouse then
        local targetPart = getClosestTarget()
        if targetPart then
            if idx == "Hit" then return targetPart.CFrame
            elseif idx == "Target" then return targetPart end
        end
    end
    return oldIndex(self, idx)
end)

local oldRaycast
oldRaycast = hookfunction(workspace.Raycast, newcclosure(function(self, origin, direction, params)
    if not checkcaller() and Settings.Enabled and self == workspace then
        local targetPart = getClosestTarget()
        if targetPart then
            local newDirection = (targetPart.Position - origin).Unit * direction.Magnitude
            return oldRaycast(self, origin, newDirection, params)
        end
    end
    return oldRaycast(self, origin, direction, params)
end))

local oldFindPartOnRay
oldFindPartOnRay = hookfunction(workspace.FindPartOnRayWithIgnoreList, newcclosure(function(self, ray, ignoreList, ...)
    if not checkcaller() and Settings.Enabled and self == workspace then
        local targetPart = getClosestTarget()
        if targetPart then
            local newRay = Ray.new(ray.Origin, (targetPart.Position - ray.Origin).Unit * ray.Direction.Magnitude)
            return oldFindPartOnRay(self, newRay, ignoreList, ...)
        end
    end
    return oldFindPartOnRay(self, ray, ignoreList, ...)
end))

setreadonly(rawmt, true)

------------------------------------------------------------------------
-- ESP SYSTEM (ИМЯ СВЕРХУ, ХП СЛЕВА, ДИСТАНЦИЯ СНИЗУ, ОРУЖИЕ СВЕРХУ)
------------------------------------------------------------------------
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end

    local box = Drawing.new("Square")
    box.Visible = false
    box.Thickness = 1
    box.Filled = false

    local tracer = Drawing.new("Line")
    tracer.Visible = false
    tracer.Thickness = 1

    -- Имя сверху
    local nameText = Drawing.new("Text")
    nameText.Visible = false
    nameText.Center = true
    nameText.Outline = true
    nameText.Size = 14

    -- Оружие сверху (над именем)
    local weaponText = Drawing.new("Text")
    weaponText.Visible = false
    weaponText.Center = true
    weaponText.Outline = true
    weaponText.Size = 13

    -- Дистанция снизу
    local distanceText = Drawing.new("Text")
    distanceText.Visible = false
    distanceText.Center = true
    distanceText.Outline = true
    distanceText.Size = 13

    -- Здоровье (Текст процента или цифр под полоской слева, если нужно, но здесь сделан HealthBar слева)
    local healthBarOutline = Drawing.new("Square")
    healthBarOutline.Visible = false
    healthBarOutline.Thickness = 1
    healthBarOutline.Filled = true
    healthBarOutline.Color = Color3.fromRGB(0, 0, 0)

    local healthBar = Drawing.new("Square")
    healthBar.Visible = false
    healthBar.Thickness = 1
    healthBar.Filled = true

    espObjects[player] = {
        Box = box,
        Tracer = tracer,
        NameText = nameText,
        WeaponText = weaponText,
        DistanceText = distanceText,
        HealthBarOutline = healthBarOutline,
        HealthBar = healthBar
    }
end

local function removeESP(player)
    if espObjects[player] then
        pcall(function()
            espObjects[player].Box:Remove()
            espObjects[player].Tracer:Remove()
            espObjects[player].NameText:Remove()
            espObjects[player].WeaponText:Remove()
            espObjects[player].DistanceText:Remove()
            espObjects[player].HealthBarOutline:Remove()
            espObjects[player].HealthBar:Remove()
        end)
        espObjects[player] = nil
    end

    if player.Character and player.Character:FindFirstChild("ESPHighlight") then
        player.Character.ESPHighlight:Destroy()
    end
end

for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

------------------------------------------------------------------------
-- RENDER LOOP
------------------------------------------------------------------------
local frameCount = 0
local lastFpsCheck = tick()
local currentFps = 0

RunService.RenderStepped:Connect(function()
    if not wmGui or not wmGui.Parent then createWatermark() end

    frameCount = frameCount + 1
    if tick() - lastFpsCheck >= 1 then
        currentFps = math.floor(frameCount / (tick() - lastFpsCheck))
        frameCount = 0
        lastFpsCheck = tick()
    end
    
    local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
    
    wmFrame.Visible = true
    wmText.RichText = true
    wmText.Text = string.format("<font color=\"#B02884\"><b>kirki hub</b></font>  |  %d ms  -  %d FPS", ping, currentFps)

    local hue = (tick() % 3) / 3
    stroke.Color = Color3.fromHSV(hue, 1, 1)

    local mousePos = UserInputService:GetMouseLocation()
    fovCircle.Position = UDim2.fromOffset(mousePos.X, mousePos.Y)
    fovCircle.Visible = Settings.ShowFOV and Settings.Enabled
    fovCircle.Size = UDim2.fromOffset(Settings.FOVSize * 2, Settings.FOVSize * 2)

    local aimTarget, aimScreenPos = getClosestTarget()
    if aimTarget and aimScreenPos then
        dot.Visible = Settings.ShowDot and Settings.Enabled
        dot.Position = UDim2.fromOffset(aimScreenPos.X, aimScreenPos.Y)
        dot.BackgroundColor3 = Settings.TargetDotColor
    else
        dot.Visible = false
    end

    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    for player, esp in pairs(espObjects) do
        local success = pcall(function()
            local character = player.Character
            local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
            local hrp = character and character:FindFirstChild("HumanoidRootPart")

            if not character or not humanoid or not hrp or humanoid.Health <= 0 then
                esp.Box.Visible = false
                esp.Tracer.Visible = false
                esp.NameText.Visible = false
                esp.WeaponText.Visible = false
                esp.DistanceText.Visible = false
                esp.HealthBarOutline.Visible = false
                esp.HealthBar.Visible = false
                if character and character:FindFirstChild("ESPHighlight") then
                    character.ESPHighlight.Enabled = false
                end
                return
            end

            local worldDist = myHRP and (myHRP.Position - hrp.Position).Magnitude or 0

            -- Chams
            local highlight = character:FindFirstChild("ESPHighlight")
            if Settings.ESP_Chams then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "ESPHighlight"
                    highlight.Parent = character
                end
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.FillColor = Settings.ChamsColor
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Enabled = true
            elseif highlight then
                highlight.Enabled = false
            end

            -- Screen calculations
            local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

            if onScreen then
                local head = character:FindFirstChild("Head")
                local headPos = head and Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0)) or Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
                local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

                local height = math.abs(headPos.Y - legPos.Y)
                local width = height / 1.8
                local boxX = hrpPos.X - width / 2
                local boxY = hrpPos.Y - height / 2

                -- Boxes
                if Settings.ESP_Boxes then
                    esp.Box.Size = Vector2.new(width, height)
                    esp.Box.Position = Vector2.new(boxX, boxY)
                    esp.Box.Color = Settings.BoxColor
                    esp.Box.Visible = true
                else
                    esp.Box.Visible = false
                end

                -- Tracers
                if Settings.ESP_Tracers then
                    esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    esp.Tracer.To = Vector2.new(hrpPos.X, hrpPos.Y)
                    esp.Tracer.Color = Settings.TracerColor
                    esp.Tracer.Visible = true
                else
                    esp.Tracer.Visible = false
                end

                -- Имя сверху
                if Settings.ESP_Names then
                    esp.NameText.Text = player.Name
                    esp.NameText.Position = Vector2.new(hrpPos.X, boxY - 18)
                    esp.NameText.Color = Settings.TextColor
                    esp.NameText.Visible = true
                else
                    esp.NameText.Visible = false
                end

                -- Оружие сверху (над именем)
                if Settings.ESP_Weapon then
                    local tool = character:FindFirstChildWhichIsA("Tool")
                    local weaponName = tool and tool.Name or "Hands"
                    esp.WeaponText.Text = "[" .. weaponName .. "]"
                    esp.WeaponText.Position = Vector2.new(hrpPos.X, boxY - 33)
                    esp.WeaponText.Color = Settings.TextColor
                    esp.WeaponText.Visible = true
                else
                    esp.WeaponText.Visible = false
                end

                -- Дистанция снизу
                if Settings.ESP_Distance then
                    esp.DistanceText.Text = math.floor(worldDist) .. "m"
                    esp.DistanceText.Position = Vector2.new(hrpPos.X, boxY + height + 4)
                    esp.DistanceText.Color = Settings.TextColor
                    esp.DistanceText.Visible = true
                else
                    esp.DistanceText.Visible = false
                end

                -- Полоска здоровья (Healthbar) слева
                if Settings.ESP_HealthBar then
                    local healthPercent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                    local barWidth = 4
                    local barX = boxX - barWidth - 4
                    local barHeight = height * healthPercent

                    esp.HealthBarOutline.Size = Vector2.new(barWidth, height)
                    esp.HealthBarOutline.Position = Vector2.new(barX, boxY)
                    esp.HealthBarOutline.Visible = true

                    esp.HealthBar.Size = Vector2.new(barWidth - 2, barHeight - 2)
                    esp.HealthBar.Position = Vector2.new(barX + 1, boxY + (height - barHeight) + 1)
                    esp.HealthBar.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), healthPercent)
                    esp.HealthBar.Visible = true
                else
                    esp.HealthBarOutline.Visible = false
                    esp.HealthBar.Visible = false
                end
            else
                esp.Box.Visible = false
                esp.Tracer.Visible = false
                esp.NameText.Visible = false
                esp.WeaponText.Visible = false
                esp.DistanceText.Visible = false
                esp.HealthBarOutline.Visible = false
                esp.HealthBar.Visible = false
            end
        end)

        if not success then
            esp.Box.Visible = false
            esp.Tracer.Visible = false
            esp.NameText.Visible = false
            esp.WeaponText.Visible = false
            esp.DistanceText.Visible = false
            esp.HealthBarOutline.Visible = false
            esp.HealthBar.Visible = false
        end
    end
end)

------------------------------------------------------------------------
-- UI CONTROLS & ELEMENTS
------------------------------------------------------------------------

-- 1. Silent Aim Tab
MainTab:CreateSection(Translations.RU.AimSection)
MainTab:CreateToggle({ Name = Translations.RU.AimEnable, CurrentValue = true, Callback = function(v) Settings.Enabled = v end })
MainTab:CreateToggle({ Name = Translations.RU.ShowFOV, CurrentValue = true, Callback = function(v) Settings.ShowFOV = v end })
MainTab:CreateToggle({ Name = Translations.RU.ShowDot, CurrentValue = true, Callback = function(v) Settings.ShowDot = v end })
MainTab:CreateColorPicker({ Name = Translations.RU.TargetDotColor, Color = Color3.fromRGB(255, 50, 50), Callback = function(v) Settings.TargetDotColor = v end })
MainTab:CreateSlider({ Name = Translations.RU.FOVSize, Range = {30, 300}, Increment = 5, CurrentValue = 150, Callback = function(v) Settings.FOVSize = v end })
MainTab:CreateDropdown({ Name = Translations.RU.TargetPart, Options = {"Head", "HumanoidRootPart"}, CurrentOption = {"Head"}, Callback = function(v) Settings.TargetPart = v[1] end })

-- 2. ESP Tab
ESPTab:CreateSection(Translations.RU.ESPSection)
ESPTab:CreateToggle({ Name = Translations.RU.ESPBoxes, CurrentValue = false, Callback = function(v) Settings.ESP_Boxes = v end })
ESPTab:CreateColorPicker({ Name = Translations.RU.BoxColor, Color = Color3.fromRGB(255, 255, 255), Callback = function(v) Settings.BoxColor = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPTracers, CurrentValue = false, Callback = function(v) Settings.ESP_Tracers = v end })
ESPTab:CreateColorPicker({ Name = Translations.RU.TracerColor, Color = Color3.fromRGB(255, 255, 255), Callback = function(v) Settings.TracerColor = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPNames, CurrentValue = false, Callback = function(v) Settings.ESP_Names = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPWeapon, CurrentValue = false, Callback = function(v) Settings.ESP_Weapon = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPHealthBar, CurrentValue = false, Callback = function(v) Settings.ESP_HealthBar = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPDistance, CurrentValue = false, Callback = function(v) Settings.ESP_Distance = v end })
ESPTab:CreateColorPicker({ Name = Translations.RU.TextColor, Color = Color3.fromRGB(255, 255, 255), Callback = function(v) Settings.TextColor = v end })
ESPTab:CreateToggle({ Name = Translations.RU.ESPChams, CurrentValue = false, Callback = function(v) Settings.ESP_Chams = v end })
ESPTab:CreateColorPicker({ Name = Translations.RU.ChamsColor, Color = Color3.fromRGB(255, 0, 0), Callback = function(v) Settings.ChamsColor = v end })

-- 3. Player Tab
PlayerTab:CreateSection(Translations.RU.PlayerSection)
PlayerTab:CreateToggle({ Name = Translations.RU.SpeedHack, CurrentValue = false, Callback = function(v) 
    Settings.SpeedHack = v 
    if not v and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid") then
        LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid").WalkSpeed = 16
    end
end })
PlayerTab:CreateSlider({ Name = Translations.RU.WalkSpeed, Range = {16, 120}, Increment = 1, CurrentValue = 16, Callback = function(v) Settings.WalkSpeed = v end })
PlayerTab:CreateToggle({ Name = Translations.RU.InfStamina, CurrentValue = false, Callback = function(v) Settings.InfStamina = v end })
PlayerTab:CreateToggle({ Name = Translations.RU.InfJump, CurrentValue = false, Callback = function(v) Settings.InfJump = v end })
PlayerTab:CreateToggle({ Name = Translations.RU.NoClip, CurrentValue = false, Callback = function(v) Settings.NoClip = v end })
PlayerTab:CreateToggle({ Name = Translations.RU.GodMode, CurrentValue = false, Callback = function(v) Settings.GodMode = v end })

-- 4. System Tab
SystemTab:CreateSection(Translations.RU.SystemSection)

SystemTab:CreateDropdown({
    Name = Translations.RU.LangDropdown,
    Options = {"Русский", "English"},
    CurrentOption = {"Русский"},
    Callback = function(v)
        Rayfield:Notify({
            Title = "Language / Язык",
            Content = (v[1] == "English") and "Language set to English." or "Выбран русский язык.",
            Duration = 3,
            Image = 4483362458
        })
    end
})

SystemTab:CreateButton({ Name = Translations.RU.RejoinBtn, Callback = function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end })

SystemTab:CreateButton({ Name = Translations.RU.ServerHopBtn, Callback = function()
    TeleportService:Teleport(game.PlaceId)
end })

SystemTab:CreateButton({ Name = Translations.RU.UnloadBtn, Callback = function()
    Rayfield:Destroy()
    if CoreGui:FindFirstChild("KirkiHubWatermark") then CoreGui.KirkiHubWatermark:Destroy() end
    if fovGui then fovGui:Destroy() end
    for _, plr in ipairs(Players:GetPlayers()) do removeESP(plr) end
end })
