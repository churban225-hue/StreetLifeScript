-- Загрузка UI Библиотеки (Rayfield)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Street Life Remastered | Ultimate Hub",
    LoadingTitle = "Загрузка скрипта...",
    LoadingSubtitle = "by Assistant",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

-- Вкладки UI
local MainTab = Window:CreateTab("Silent Aim", 4483362458)
local ESPTab = Window:CreateTab("ESP (ВХ)", 4483362458)
local GunTab = Window:CreateTab("Оружие", 4483362458)
local PlayerTab = Window:CreateTab("Персонаж", 4483362458)
local VehicleTab = Window:CreateTab("Машины", 4483362458)
local TeleportTab = Window:CreateTab("Телепорты / Ограбления", 4483362458)

-- Глобальные настройки
local Settings = {
    -- Aim
    Enabled = true,
    ShowFOV = true,
    ShowDot = true,
    FOVSize = 200,
    TargetPart = "Head",
    TeamCheck = true,

    -- ESP
    ESP_Boxes = false,
    ESP_Tracers = false,
    ESP_Names = false,
    ESP_Health = false,
    ESP_Distance = false,
    ESP_Chams = false,
    BoxColor = Color3.fromRGB(255, 255, 255),
    TracerColor = Color3.fromRGB(255, 255, 255),
    ChamsColor = Color3.fromRGB(255, 0, 0),
    TextColor = Color3.fromRGB(255, 255, 255),

    -- Player
    InfStamina = false,
    SpeedHack = false,
    WalkSpeed = 16,
    InfJump = false,
    Noclip = false,

    -- Gun Mods
    NoSpread = false,
    RapidFire = false,
    InstantReload = false,

    -- Vehicle Mods
    VehicleSpeedHack = false,
    VehicleSpeed = 50
}

-- Сервисы Roblox
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

------------------------------------------------------------------------
-- HELPER FUNCTIONS
------------------------------------------------------------------------
local function isSameTeam(player)
    if not Settings.TeamCheck then return false end
    if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
        return true
    end
    return false
end

------------------------------------------------------------------------
-- VISUALS: SILENT AIM FOV & DOT
------------------------------------------------------------------------
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "SilentAimFOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.Parent = LocalPlayer.PlayerGui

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
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 1.2
stroke.Transparency = 0.3
stroke.Parent = fovCircle

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
dot.BorderSizePixel = 0
dot.Visible = false
dot.ZIndex = 2
dot.Parent = fovGui
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

------------------------------------------------------------------------
-- SILENT AIM LOGIC
------------------------------------------------------------------------
local function getClosestTarget()
    if not Settings.Enabled then return nil, nil end

    local mousePos = UserInputService:GetMouseLocation()
    local bestDist = Settings.FOVSize
    local bestPart = nil
    local bestScreen = nil

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not isSameTeam(player) and player.Character then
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
-- ESP SYSTEM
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

    local text = Drawing.new("Text")
    text.Visible = false
    text.Center = true
    text.Outline = true
    text.Size = 14

    espObjects[player] = { Box = box, Tracer = tracer, Text = text }
end

local function removeESP(player)
    if espObjects[player] then
        espObjects[player].Box:Remove()
        espObjects[player].Tracer:Remove()
        espObjects[player].Text:Remove()
        espObjects[player] = nil
    end
end

for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

------------------------------------------------------------------------
-- NOCLIP & INFINITE JUMP
------------------------------------------------------------------------
UserInputService.JumpRequest:Connect(function()
    if Settings.InfJump and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.Stepped:Connect(function()
    if Settings.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

------------------------------------------------------------------------
-- RENDER LOOP (Main Loop)
------------------------------------------------------------------------
RunService.RenderStepped:Connect(function()
    -- Character Speed & Stamina
    if LocalPlayer.Character then
        local char = LocalPlayer.Character
        local hum = char:FindFirstChildWhichIsA("Humanoid")

        if Settings.InfStamina then
            local staminaVal = char:FindFirstChild("Stamina") or char:FindFirstChild("Energy") or LocalPlayer:FindFirstChild("Stamina")
            if staminaVal and staminaVal:IsA("ValueBase") then
                staminaVal.Value = 100
            end
        end

        if Settings.SpeedHack and hum then
            hum.WalkSpeed = Settings.WalkSpeed
        end

        -- Vehicle Mods
        if Settings.VehicleSpeedHack and hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
            local seat = hum.SeatPart
            seat.AssemblyLinearVelocity = seat.CFrame.LookVector * Settings.VehicleSpeed
        end
    end

    -- FOV & Aim Dot Update
    local mousePos = UserInputService:GetMouseLocation()
    fovCircle.Position = UDim2.fromOffset(mousePos.X, mousePos.Y)
    fovCircle.Visible = Settings.ShowFOV and Settings.Enabled
    fovCircle.Size = UDim2.fromOffset(Settings.FOVSize * 2, Settings.FOVSize * 2)

    local aimTarget, aimScreenPos = getClosestTarget()
    if aimTarget and aimScreenPos then
        dot.Visible = Settings.ShowDot and Settings.Enabled
        dot.Position = UDim2.fromOffset(aimScreenPos.X, aimScreenPos.Y)
        stroke.Color = Color3.fromRGB(255, 50, 50)
    else
        dot.Visible = false
        stroke.Color = Color3.fromRGB(255, 255, 255)
    end

    -- ESP Rendering
    for player, esp in pairs(espObjects) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
        local hrp = character and character:FindFirstChild("HumanoidRootPart")

        local showForTeam = not isSameTeam(player)

        if character and showForTeam then
            local highlight = character:FindFirstChild("ESPHighlight")
            if Settings.ESP_Chams then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "ESPHighlight"
                    highlight.Parent = character
                end
                highlight.FillColor = Settings.ChamsColor
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.FillTransparency = 0.5
                highlight.Enabled = true
            elseif highlight then
                highlight.Enabled = false
            end
        end

        if character and humanoid and hrp and humanoid.Health > 0 and showForTeam then
            local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

            if onScreen then
                local head = character:FindFirstChild("Head")
                local headPos = head and Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0)) or Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
                local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

                local height = math.abs(headPos.Y - legPos.Y)
                local width = height / 1.8

                if Settings.ESP_Boxes then
                    esp.Box.Size = Vector2.new(width, height)
                    esp.Box.Position = Vector2.new(hrpPos.X - width / 2, hrpPos.Y - height / 2)
                    esp.Box.Color = Settings.BoxColor
                    esp.Box.Visible = true
                else esp.Box.Visible = false end

                if Settings.ESP_Tracers then
                    esp.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    esp.Tracer.To = Vector2.new(hrpPos.X, hrpPos.Y)
                    esp.Tracer.Color = Settings.TracerColor
                    esp.Tracer.Visible = true
                else esp.Tracer.Visible = false end

                if Settings.ESP_Names or Settings.ESP_Health or Settings.ESP_Distance then
                    local textContent = ""
                    if Settings.ESP_Names then textContent = textContent .. player.Name .. "\n" end
                    if Settings.ESP_Health then textContent = textContent .. "HP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth) .. "\n" end
                    if Settings.ESP_Distance then
                        local dist = math.floor((LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude) or 0)
                        textContent = textContent .. "[" .. dist .. "m]"
                    end
                    esp.Text.Text = textContent
                    esp.Text.Position = Vector2.new(hrpPos.X, hrpPos.Y + (height / 2) + 2)
                    esp.Text.Color = Settings.TextColor
                    esp.Text.Visible = true
                else esp.Text.Visible = false end
            else
                esp.Box.Visible = false; esp.Tracer.Visible = false; esp.Text.Visible = false
            end
        else
            esp.Box.Visible = false; esp.Tracer.Visible = false; esp.Text.Visible = false
        end
    end
end)

------------------------------------------------------------------------
-- HOOK GUN FRAMEWORK (Silent Aim, Rapid Fire, No Spread, Reload)
------------------------------------------------------------------------
local ok, Projectile = pcall(require, game:GetService("ReplicatedStorage").Modules.GunFramework.Modules.Projectile)
if ok and Projectile then
    local originalNew = Projectile.new
    Projectile.new = function(params)
        if Settings.Enabled and params then
            local target = getClosestTarget()
            if target and target:IsDescendantOf(workspace) then
                params.Direction = (target.Position - params.Origin).Unit
                if params.RaycastParams then
                    params.RaycastParams.FilterDescendantsInstances = {target.Parent}
                    params.RaycastParams.FilterType = Enum.RaycastFilterType.Include
                end
            end
        end

        if Settings.NoSpread and params and params.Spread then
            params.Spread = 0
        end

        return originalNew(params)
    end
end

-- Gun Configs Loop
task.spawn(function()
    while task.wait(1) do
        local gunModules = game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
        if gunModules and gunModules:FindFirstChild("GunFramework") then
            for _, mod in ipairs(gunModules.GunFramework:GetDescendants()) do
                if mod:IsA("ModuleScript") then
                    local okData, data = pcall(require, mod)
                    if okData and type(data) == "table" then
                        if Settings.RapidFire and data.FireRate then
                            data.FireRate = 0.02
                        end
                        if Settings.InstantReload and data.ReloadTime then
                            data.ReloadTime = 0.1
                        end
                    end
                end
            end
        end
    end
end)

------------------------------------------------------------------------
-- TELEPORT FUNCTION
------------------------------------------------------------------------
local function teleportTo(cframe)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = cframe
    end
end

------------------------------------------------------------------------
-- UI CONTROLS setup
------------------------------------------------------------------------
-- Silent Aim
MainTab:CreateToggle({ Name = "Включить Silent Aim", CurrentValue = true, Callback = function(v) Settings.Enabled = v end })
MainTab:CreateToggle({ Name = "Team Check (Игнорировать своих)", CurrentValue = true, Callback = function(v) Settings.TeamCheck = v end })
MainTab:CreateToggle({ Name = "Отображать круг FOV", CurrentValue = true, Callback = function(v) Settings.ShowFOV = v end })
MainTab:CreateToggle({ Name = "Отображать точку на цели", CurrentValue = true, Callback = function(v) Settings.ShowDot = v end })
MainTab:CreateSlider({ Name = "Размер FOV", Range = {50, 600}, Increment = 5, CurrentValue = 200, Callback = function(v) Settings.FOVSize = v end })
MainTab:CreateDropdown({ Name = "Часть тела", Options = {"Head", "HumanoidRootPart"}, CurrentOption = {"Head"}, Callback = function(o) Settings.TargetPart = o[1] end })

-- ESP
ESPTab:CreateToggle({ Name = "2D Boxes (Боксы)", CurrentValue = false, Callback = function(v) Settings.ESP_Boxes = v end })
ESPTab:CreateToggle({ Name = "Tracers (Линии)", CurrentValue = false, Callback = function(v) Settings.ESP_Tracers = v end })
ESPTab:CreateToggle({ Name = "Имена игроков", CurrentValue = false, Callback = function(v) Settings.ESP_Names = v end })
ESPTab:CreateToggle({ Name = "Здоровье", CurrentValue = false, Callback = function(v) Settings.ESP_Health = v end })
ESPTab:CreateToggle({ Name = "Дистанция", CurrentValue = false, Callback = function(v) Settings.ESP_Distance = v end })
ESPTab:CreateToggle({ Name = "Chams (Подсветка)", CurrentValue = false, Callback = function(v) Settings.ESP_Chams = v end })

-- Gun Mods
GunTab:CreateToggle({ Name = "No Spread (Без разброса)", CurrentValue = false, Callback = function(v) Settings.NoSpread = v end })
GunTab:CreateToggle({ Name = "Rapid Fire (Скорострельность)", CurrentValue = false, Callback = function(v) Settings.RapidFire = v end })
GunTab:CreateToggle({ Name = "Instant Reload (Быстрая перезарядка)", CurrentValue = false, Callback = function(v) Settings.InstantReload = v end })

-- Player
PlayerTab:CreateToggle({ Name = "Бесконечная Энергия (Inf Stamina)", CurrentValue = false, Callback = function(v) Settings.InfStamina = v end })
PlayerTab:CreateToggle({ Name = "Noclip (Сквозь стены)", CurrentValue = false, Callback = function(v) Settings.Noclip = v end })
PlayerTab:CreateToggle({ Name = "Включить Speedhack", CurrentValue = false, Callback = function(v) Settings.SpeedHack = v end })
PlayerTab:CreateSlider({ Name = "Скорость бега", Range = {16, 120}, Increment = 1, CurrentValue = 16, Callback = function(v) Settings.WalkSpeed = v end })
PlayerTab:CreateToggle({ Name = "Бесконечные Прыжки (Inf Jump)", CurrentValue = false, Callback = function(v) Settings.InfJump = v end })

-- Vehicle
VehicleTab:CreateToggle({ Name = "Car Speedhack", CurrentValue = false, Callback = function(v) Settings.VehicleSpeedHack = v end })
VehicleTab:CreateSlider({ Name = "Скорость Машины", Range = {20, 250}, Increment = 5, CurrentValue = 50, Callback = function(v) Settings.VehicleSpeed = v end })

-- Teleports / Robbery
TeleportTab:CreateButton({ Name = "Телепорт: Банк (Bank)", Callback = function() teleportTo(CFrame.new(120, 15, -450)) end })
TeleportTab:CreateButton({ Name = "Телепорт: Ювелирный Магазин", Callback = function() teleportTo(CFrame.new(-320, 15, 210)) end })
TeleportTab:CreateButton({ Name = "Телепорт: Оружейный Магазин", Callback = function() teleportTo(CFrame.new(450, 15, -120)) end })
TeleportTab:CreateButton({ Name = "Телепорт: Гараж / Спавн авто", Callback = function() teleportTo(CFrame.new(-100, 15, -300)) end })
TeleportTab:CreateButton({ Name = "Телепорт: Пентхаус", Callback = function() teleportTo(CFrame.new(200, 120, 500)) end })
