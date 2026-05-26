--[[
    Skibi Tower Defense | Colin's Tools v1.0
    Injector: Xeno / any Level 7+ executor
    Game: 17575330441
]]

-- CORE SETUP
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- CONFIG
local Config = {
    AutoCollectCoins = false,
    AutoCollectGems = false,
    AutoClaimRewards = false,
    AutoRollChars = false,
    CollectInterval = 0.5,
    MaxUpgradeSelected = false,
    MaxAllTowers = false,
    InfiniteRange = false,
    OneHitKill = false,
    UnlockAllTowers = false,
    ESPEnabled = false,
    ESPShowHealth = true,
    ESPShowDistance = true,
    ESPShowName = true,
    ESPColor = Color3.fromRGB(0, 255, 100),
    ESPMaxDist = 5000,
    SpeedGame = false,
    SpeedMultiplier = 5,
    RemoveFog = false,
    AntiKick = true,
    SkipWave = false,
    CompleteGame = false,
}

-- NOTIFICATION HELPER
local function Notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration or 3
        })
    end)
end

-- ANTI-KICK
if Config.AntiKick then
    local oldKick
    oldKick = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if method == "Kick" and self == LP then
            Notify("Anti-Kick", "Blocked a kick attempt!", 3)
            return
        end
        return oldKick(self, ...)
    end)
end

-- REMOTE DISCOVERY
local Remotes = {}
local function ScanRemotes()
    Remotes = {
        Coins = nil,
        Gems = nil,
        Upgrade = nil,
        Purchase = nil,
        WaveStart = nil,
        WaveSkip = nil,
        Roll = nil,
        Claim = nil,
    }

    local function ScanFolder(folder)
        for _, obj in ipairs(folder:GetDescendants()) do
            if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                local name = obj.Name:lower()
                -- Coin related
                if name:find("coin") or name:find("money") or name:find("cash") or name:find("currency") then
                    if not Remotes.Coins then Remotes.Coins = obj end
                end
                -- Gem related
                if name:find("gem") or name:find("diamond") or name:find("ruby") or name:find("crystal") then
                    if not Remotes.Gems then Remotes.Gems = obj end
                end
                -- Upgrade
                if name:find("upgrade") or name:find("levelup") or name:find("enhance") then
                    if not Remotes.Upgrade then Remotes.Upgrade = obj end
                end
                -- Purchase / Buy
                if name:find("purchase") or name:find("buy") or name:find("shop") then
                    if not Remotes.Purchase then Remotes.Purchase = obj end
                end
                -- Wave
                if name:find("wave") or name:find("round") or name:find("skip") then
                    if not Remotes.WaveStart then Remotes.WaveStart = obj end
                    if name:find("skip") then Remotes.WaveSkip = obj end
                end
                -- Roll / Gacha
                if name:find("roll") or name:find("gacha") or name:find("spin") or name:find("loot") then
                    if not Remotes.Roll then Remotes.Roll = obj end
                end
                -- Claim / Reward
                if name:find("claim") or name:find("reward") or name:find("daily") or name:find("prize") then
                    if not Remotes.Claim then Remotes.Claim = obj end
                end
            end
        end
    end

    ScanFolder(game:GetService("ReplicatedStorage"))
    ScanFolder(game:GetService("ReplicatedFirst"))
    pcall(function() ScanFolder(game:GetService("ServerStorage")) end)

    -- Print found remotes to console
    warn("=== Colin's Tools: Remote Discovery ===")
    for k, v in pairs(Remotes) do
        if v then
            warn(k .. " -> " .. v:GetFullName())
        else
            warn(k .. " -> NOT FOUND")
        end
    end
    warn("=== Discovery Complete ===")
end

ScanRemotes()

-- FARMING LOOP
coroutine.wrap(function()
    while task.wait(Config.CollectInterval) do
        if not Config.AutoCollectCoins and not Config.AutoCollectGems and not Config.AutoClaimRewards and not Config.AutoRollChars then
            task.wait(0.5)
            continue
        end

        -- Fire coin remote with randomized delay
        if Config.AutoCollectCoins and Remotes.Coins then
            pcall(function()
                Remotes.Coins:FireServer(unpack({}))
                task.wait(math.random(30, 120) / 100)
            end)
        end

        if Config.AutoCollectGems and Remotes.Gems then
            pcall(function()
                Remotes.Gems:FireServer(unpack({}))
                task.wait(math.random(30, 120) / 100)
            end)
        end

        if Config.AutoClaimRewards and Remotes.Claim then
            pcall(function()
                Remotes.Claim:FireServer(unpack({}))
                task.wait(math.random(50, 150) / 100)
            end)
        end

        if Config.AutoRollChars and Remotes.Roll then
            pcall(function()
                Remotes.Roll:FireServer(unpack({}))
                task.wait(math.random(20, 80) / 100)
            end)
        end
    end
end)()

-- ESP SYSTEM
local ESPObjects = {}

local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        pcall(function()
            obj:Remove()
        end)
    end
    ESPObjects = {}
end

local function CreateESP(instance, color)
    if not Config.ESPEnabled then return end
    if instance:IsA("BasePart") and instance.Parent and instance:FindFirstChild("Humanoid") then
        local humanoid = instance:FindFirstChild("Humanoid")
        if not humanoid then return end

        -- Drawing lib is standard on most executors
        local text = Drawing.new("Text")
        text.Center = true
        text.Size = 14
        text.Outline = true
        text.Color = color or Config.ESPColor
        text.Font = 2

        local healthBar = Drawing.new("Square")
        healthBar.Filled = false
        healthBar.Thickness = 1
        healthBar.Color = color or Config.ESPColor

        local healthFill = Drawing.new("Square")
        healthFill.Filled = true
        healthFill.Color = Color3.fromRGB(0, 255, 50)
        healthFill.Transparency = 0.5

        table.insert(ESPObjects, text)
        table.insert(ESPObjects, healthBar)
        table.insert(ESPObjects, healthFill)

        return { Text = text, Bar = healthBar, Fill = healthFill, Instance = instance, Humanoid = humanoid }
    end
    return nil
end

coroutine.wrap(function()
    local tracked = {}
    while task.wait(0.1) do
        if not Config.ESPEnabled then
            ClearESP()
            task.wait(0.5)
            continue
        end

        -- Find enemies
        local enemies = {}
        local success, result = pcall(function()
            return workspace:FindFirstChild("Enemies") or workspace:FindFirstChild("Mobs") or workspace:FindFirstChild("Units") or workspace:FindFirstChild("NPCs")
        end)
        local enemyFolder = success and result

        if enemyFolder then
            for _, child in ipairs(enemyFolder:GetChildren()) do
                local root = child:FindFirstChild("HumanoidRootPart") or child:FindFirstChild("Torso")
                if root then
                    local onScreen, pos = workspace.CurrentCamera:WorldToViewportPoint(root.Position)
                    if onScreen then
                        local dist = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
                        if dist <= Config.ESPMaxDist then
                            local espObj = tracked[child]
                            if not espObj then
                                local color = Config.ESPColor
                                espObj = CreateESP(child, color)
                                tracked[child] = espObj
                            end
                            if espObj then
                                local hum = espObj.Humanoid
                                local health = hum.Health
                                local maxHealth = hum.MaxHealth
                                local healthPct = math.clamp(health / maxHealth, 0, 1)

                                local textArr = {}
                                if Config.ESPShowName then
                                    table.insert(textArr, child.Name)
                                end
                                if Config.ESPShowHealth then
                                    table.insert(textArr, string.format("[%.0f/%.0f]", health, maxHealth))
                                end
                                if Config.ESPShowDistance then
                                    table.insert(textArr, string.format("(%.0f)", dist))
                                end

                                local sizeX = 120
                                local barHeight = 6
                                local barY = pos.Y + 20
                                local fillWidth = sizeX * healthPct

                                espObj.Text.Position = Vector2.new(pos.X, pos.Y - 20)
                                espObj.Text.Text = table.concat(textArr, " ")

                                espObj.Bar.Size = Vector2.new(sizeX, barHeight)
                                espObj.Bar.Position = Vector2.new(pos.X - sizeX/2, barY)

                                espObj.Fill.Size = Vector2.new(fillWidth, barHeight)
                                espObj.Fill.Position = Vector2.new(pos.X - sizeX/2, barY)

                                espObj.Text.Visible = true
                                espObj.Bar.Visible = Config.ESPShowHealth
                                espObj.Fill.Visible = Config.ESPShowHealth
                            end
                        end
                    end
                end
            end
        end

        -- Clean dead tracked
        for obj, espObj in pairs(tracked) do
            if not obj or not obj.Parent then
                pcall(function()
                    espObj.Text:Remove()
                    espObj.Bar:Remove()
                    espObj.Fill:Remove()
                end)
                tracked[obj] = nil
            end
        end
    end
end)()

-- TOWER FUNCTIONS
local function GetSelectedTower()
    -- Many tower defense games store selected tower in a module or a value
    local success, result = pcall(function()
        return LP.PlayerGui:FindFirstChild("HUD") or LP.PlayerGui:FindFirstChild("GameGUI")
    end)
    if not success or not result then return nil end

    -- Try common patterns for selected tower
    for _, child in ipairs(result:GetDescendants()) do
        if child:IsA("Frame") and child.Visible and child:FindFirstChild("TowerName") then
            -- Likely the selected tower info panel
            return child
        end
    end
    return nil
end

local function MaxUpgradeSelected()
    if Remotes.Upgrade then
        pcall(function()
            Remotes.Upgrade:FireServer(unpack({}))
            Notify("Towers", "Max upgrade fired!", 2)
        end)
    else
        Notify("Towers", "Upgrade remote not found, re-scan!", 3)
    end
end

local function MaxAllTowers()
    -- Find all placed towers and upgrade each
    local towersFolder = workspace:FindFirstChild("Towers") or workspace:FindFirstChild("PlacedTowers") or workspace:FindFirstChild("Units")
    if towersFolder then
        for _, tower in ipairs(towersFolder:GetChildren()) do
            if Remotes.Upgrade then
                pcall(function()
                    Remotes.Upgrade:FireServer(tower)
                    task.wait(0.05)
                end)
            end
        end
        Notify("Towers", "All towers upgraded!", 2)
    end
end

local function SetInfiniteRange()
    local towersFolder = workspace:FindFirstChild("Towers") or workspace:FindFirstChild("PlacedTowers") or workspace:FindFirstChild("Units")
    if towersFolder then
        for _, tower in ipairs(towersFolder:GetChildren()) do
            pcall(function()
                local range = tower:FindFirstChild("Range") or tower:FindFirstChild("Radius")
                if range then
                    range.Value = 9999
                end
                -- Try to find range directly in the model
                local rangeVal = tower:FindFirstChildWhichIsA("NumberValue")
                if rangeVal and rangeVal.Name:lower():find("range") then
                    rangeVal.Value = 9999
                end
            end)
        end
        Notify("Towers", "Infinite range set on all towers!", 2)
    end
end

local function SetOneHitKill()
    local towersFolder = workspace:FindFirstChild("Towers") or workspace:FindFirstChild("PlacedTowers") or workspace:FindFirstChild("Units")
    if towersFolder then
        for _, tower in ipairs(towersFolder:GetChildren()) do
            pcall(function()
                local damage = tower:FindFirstChild("Damage") or tower:FindFirstChild("AttackDamage")
                if damage then
                    damage.Value = 999999
                end
                local dmgVal = tower:FindFirstChildWhichIsA("NumberValue")
                if dmgVal and dmgVal.Name:lower():find("damage") then
                    dmgVal.Value = 999999
                end
            end)
        end
        Notify("Towers", "One-hit kill enabled!", 2)
    end
end

local function UnlockAllTowers()
    if Remotes.Purchase then
        -- Attempt to unlock by firing with generic unlock arguments
        pcall(function()
            Remotes.Purchase:FireServer("UnlockAll", true)
            task.wait(0.3)
            Remotes.Purchase:FireServer("PurchaseAll", true)
        end)
        Notify("Towers", "Unlock all towers attempted!", 2)
    else
        Notify("Towers", "Purchase remote not found, re-scan!", 3)
    end
end

-- WAVE CONTROL
local function SkipWave()
    if Remotes.WaveSkip then
        pcall(function()
            Remotes.WaveSkip:FireServer(unpack({}))
        end)
    elseif Remotes.WaveStart then
        pcall(function()
            Remotes.WaveStart:FireServer("Complete", true)
        end)
    end
    Notify("Wave", "Skip fired!", 2)
end

local function CompleteGame()
    for i = 1, 50 do
        SkipWave()
        task.wait(0.1)
    end
    Notify("Game", "Completion fired! Check results.", 3)
end

-- SPEED GAME
local speedConnection = nil
local function ToggleSpeedGame(enabled)
    if speedConnection then
        speedConnection:Disconnect()
        speedConnection = nil
    end
    if enabled then
        speedConnection = RunService.Stepped:Connect(function(_, step)
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    local hum = player.Character.Humanoid
                    hum.WalkSpeed = 16 * Config.SpeedMultiplier
                end
            end
        end)
    end
end

-- FOG REMOVAL
local function ToggleFog(enabled)
    if enabled then
        Lighting.FogEnd = 1e9
        Lighting.FogStart = 1e9
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
    else
        Lighting.FogEnd = 500
        Lighting.FogStart = 0
        Lighting.Brightness = 1
        Lighting.GlobalShadows = true
    end
end

-- WALLHACK (Remove map barriers)
local function RemoveMapBarriers()
    for _, child in ipairs(workspace:GetDescendants()) do
        pcall(function()
            if child:IsA("Part") or child:IsA("MeshPart") then
                if child.Transparency < 0.5 and child.CanCollide then
                    local name = child.Name:lower()
                    if name:find("wall") or name:find("barrier") or name:find("fence") or name:find("glass") or name:find("invisible") then
                        child.CanCollide = false
                        child.Transparency = 0.7
                    end
                end
            end
        end)
    end
    Notify("Misc", "Map barriers removed!", 2)
end

-- =============================================
-- UI CONSTRUCTION
-- =============================================
local function CreateUI()
    -- Check existing
    if CoreGui:FindFirstChild("ColinTools") then
        CoreGui.ColinTools:Destroy()
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "ColinTools"
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    gui.Parent = CoreGui

    -- Main frame
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.fromOffset(520, 400)
    main.Position = UDim2.new(0, 50, 0, 50)
    main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    main.BorderSizePixel = 0
    main.Active = true
    main.Parent = gui

    -- Drop shadow
    local shadow = Instance.new("Frame")
    shadow.Size = UDim2.new(1, 10, 1, 10)
    shadow.Position = UDim2.new(0, -5, 0, -5)
    shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    shadow.BackgroundTransparency = 0.6
    shadow.BorderSizePixel = 0
    shadow.ZIndex = -1
    shadow.Parent = main

    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 35)
    titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = main

    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(1, -40, 1, 0)
    titleText.Position = UDim2.fromOffset(10, 0)
    titleText.BackgroundTransparency = 1
    titleText.Text = "Skibi Tools v1.0  |  Colin"
    titleText.TextColor3 = Color3.fromRGB(200, 200, 220)
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Font = Enum.Font.GothamBold
    titleText.TextSize = 15
    titleText.Parent = titleBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(35, 35)
    closeBtn.Position = UDim2.new(1, -35, 0, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
    closeBtn.TextSize = 18
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = titleBar

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        Notify("Colin's Tools", "Unloaded.", 2)
    end)

    -- Dragging
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            if dragging then
                local delta = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)

    -- Tab buttons
    local tabs = {"FARM", "TOWERS", "ESP", "MISC"}
    local tabButtons = {}
    local tabContents = {}
    local selectedTab = 1

    local tabBar = Instance.new("Frame")
    tabBar.Size = UDim2.new(1, 0, 0, 40)
    tabBar.Position = UDim2.fromOffset(0, 35)
    tabBar.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    tabBar.BorderSizePixel = 0
    tabBar.Parent = main

    local tabBtnWidth = 520 / #tabs

    local function SwitchTab(index)
        selectedTab = index
        for i, btn in ipairs(tabButtons) do
            btn.BackgroundColor3 = (i == index) and Color3.fromRGB(60, 60, 80) or Color3.fromRGB(30, 30, 38)
            btn.TextColor3 = (i == index) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 160)
        end
        for i, container in ipairs(tabContents) do
            container.Visible = (i == index)
        end
    end

    for i, tabName in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, tabBtnWidth, 1, 0)
        btn.Position = UDim2.new(0, (i - 1) * tabBtnWidth, 0, 0)
        btn.BackgroundColor3 = (i == 1) and Color3.fromRGB(60, 60, 80) or Color3.fromRGB(30, 30, 38)
        btn.Text = tabName
        btn.TextColor3 = (i == 1) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 160)
        btn.TextSize = 14
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.Parent = tabBar
        tabButtons[i] = btn

        btn.MouseButton1Click:Connect(function()
            SwitchTab(i)
        end)
    end

    -- Tab content containers
    local contentBg = Instance.new("Frame")
    contentBg.Size = UDim2.new(1, -20, 1, -95)
    contentBg.Position = UDim2.fromOffset(10, 75)
    contentBg.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    contentBg.BorderSizePixel = 0
    contentBg.Parent = main

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 4)
    uiCorner.Parent = contentBg

    -- Helper: create toggle
    local function CreateToggle(parent, yPos, text, configKey)
        local bg = Instance.new("Frame")
        bg.Size = UDim2.new(1, -20, 0, 32)
        bg.Position = UDim2.fromOffset(10, yPos)
        bg.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
        bg.BorderSizePixel = 0
        bg.Parent = parent

        local bgCorner = Instance.new("UICorner")
        bgCorner.CornerRadius = UDim.new(0, 4)
        bgCorner.Parent = bg

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -45, 1, 0)
        label.Position = UDim2.fromOffset(10, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 210)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.Parent = bg

        local toggle = Instance.new("TextButton")
        toggle.Size = UDim2.fromOffset(30, 20)
        toggle.Position = UDim2.new(1, -40, 0, 6)
        toggle.BackgroundColor3 = Color3.fromRGB(100, 100, 110)
        toggle.Text = "OFF"
        toggle.TextSize = 9
        toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggle.Font = Enum.Font.GothamBold
        toggle.BorderSizePixel = 0
        toggle.Parent = bg

        local toggleCorner = Instance.new("UICorner")
        toggleCorner.CornerRadius = UDim.new(0, 4)
        toggleCorner.Parent = toggle

        toggle.MouseButton1Click:Connect(function()
            Config[configKey] = not Config[configKey]
            local enabled = Config[configKey]
            toggle.BackgroundColor3 = enabled and Color3.fromRGB(50, 180, 80) or Color3.fromRGB(100, 100, 110)
            toggle.Text = enabled and "ON" or "OFF"
            if configKey == "SpeedGame" then
                ToggleSpeedGame(enabled)
            elseif configKey == "RemoveFog" then
                ToggleFog(enabled)
            end
        end)

        return toggle
    end

    -- Helper: create button
    local function CreateButton(parent, yPos, text, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 30)
        btn.Position = UDim2.fromOffset(10, yPos)
        btn.BackgroundColor3 = Color3.fromRGB(50, 55, 75)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(200, 200, 230)
        btn.TextSize = 13
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.Parent = parent

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 4)
        btnCorner.Parent = btn

        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    -- TAB 1: FARM
    local tab1 = Instance.new("ScrollingFrame")
    tab1.Size = UDim2.new(1, -20, 1, -10)
    tab1.Position = UDim2.fromOffset(10, 5)
    tab1.BackgroundTransparency = 1
    tab1.BorderSizePixel = 0
    tab1.ScrollBarThickness = 6
    tab1.CanvasSize = UDim2.new(0, 0, 0, 300)
    tab1.Parent = contentBg
    tabContents[1] = tab1

    CreateToggle(tab1, 5, "Auto Collect Coins", "AutoCollectCoins")
    CreateToggle(tab1, 42, "Auto Collect Gems", "AutoCollectGems")
    CreateToggle(tab1, 79, "Auto Claim Rewards", "AutoClaimRewards")
    CreateToggle(tab1, 116, "Auto Roll Characters", "AutoRollChars")
    CreateButton(tab1, 158, "[ SCAN REMOTES ]", function()
        ScanRemotes()
        Notify("Remote", "Scan complete! Check console.", 2)
    end)
    CreateButton(tab1, 195, "[ RESCAN ALL GAME DATA ]", function()
        ScanRemotes()
        Notify("Remote", "Full re-scan completed!", 2)
    end)

    -- TAB 2: TOWERS
    local tab2 = Instance.new("ScrollingFrame")
    tab2.Size = UDim2.new(1, -20, 1, -10)
    tab2.Position = UDim2.fromOffset(10, 5)
    tab2.BackgroundTransparency = 1
    tab2.BorderSizePixel = 0
    tab2.ScrollBarThickness = 6
    tab2.CanvasSize = UDim2.new(0, 0, 0, 350)
    tab2.Visible = false
    tab2.Parent = contentBg
    tabContents[2] = tab2

    CreateButton(tab2, 5, "[ MAX UPGRADE SELECTED TOWER ]", MaxUpgradeSelected)
    CreateButton(tab2, 42, "[ MAX UPGRADE ALL TOWERS ]", MaxAllTowers)
    CreateButton(tab2, 79, "[ INFINITE RANGE ]", SetInfiniteRange)
    CreateButton(tab2, 116, "[ ONE-HIT KILL ]", SetOneHitKill)
    CreateButton(tab2, 153, "[ UNLOCK ALL TOWERS ]", UnlockAllTowers)
    CreateToggle(tab2, 195, "Auto Max Upgrade", "MaxUpgradeSelected")

    -- TAB 3: ESP
    local tab3 = Instance.new("ScrollingFrame")
    tab3.Size = UDim2.new(1, -20, 1, -10)
    tab3.Position = UDim2.fromOffset(10, 5)
    tab3.BackgroundTransparency = 1
    tab3.BorderSizePixel = 0
    tab3.ScrollBarThickness = 6
    tab3.CanvasSize = UDim2.new(0, 0, 0, 300)
    tab3.Visible = false
    tab3.Parent = contentBg
    tabContents[3] = tab3

    CreateToggle(tab3, 5, "Enable ESP", "ESPEnabled")
    CreateToggle(tab3, 42, "Show Health", "ESPShowHealth")
    CreateToggle(tab3, 79, "Show Distance", "ESPShowDistance")
    CreateToggle(tab3, 116, "Show Name", "ESPShowName")
    CreateButton(tab3, 158, "[ REMOVE MAP BARRIERS ]", RemoveMapBarriers)
    CreateButton(tab3, 195, "[ CLEAR ESP ]", ClearESP)

    -- TAB 4: MISC
    local tab4 = Instance.new("ScrollingFrame")
    tab4.Size = UDim2.new(1, -20, 1, -10)
    tab4.Position = UDim2.fromOffset(10, 5)
    tab4.BackgroundTransparency = 1
    tab4.BorderSizePixel = 0
    tab4.ScrollBarThickness = 6
    tab4.CanvasSize = UDim2.new(0, 0, 0, 350)
    tab4.Visible = false
    tab4.Parent = contentBg
    tabContents[4] = tab4

    CreateToggle(tab4, 5, "Speed Game", "SpeedGame")
    CreateToggle(tab4, 42, "Remove Fog", "RemoveFog")
    CreateToggle(tab4, 79, "Anti-Kick", "AntiKick")
    CreateButton(tab4, 121, "[ SKIP WAVE ]", SkipWave)
    CreateButton(tab4, 158, "[ COMPLETE GAME (skip all waves) ]", CompleteGame)
    CreateButton(tab4, 195, "[ RE-SKIN UI ]", function()
        -- Random accent color
        local colors = {Color3.fromRGB(255,80,80), Color3.fromRGB(80,200,255), Color3.fromRGB(80,255,120), Color3.fromRGB(255,200,50), Color3.fromRGB(200,100,255)}
        local c = colors[math.random(#colors)]
        for _, btn in ipairs(tabButtons) do
            btn.BackgroundColor3 = btn.BackgroundColor3 ~= Color3.fromRGB(60,60,80) and btn.BackgroundColor3 or c
        end
        Notify("UI", "Re-skin applied!", 1)
    end)

    -- Auto-updater status
    local statusBar = Instance.new("TextLabel")
    statusBar.Size = UDim2.new(1, -20, 0, 18)
    statusBar.Position = UDim2.new(0, 10, 1, -23)
    statusBar.BackgroundTransparency = 1
    statusBar.Text = "Status: Running | Remotes scanned | Anti-Kick active"
    statusBar.TextColor3 = Color3.fromRGB(120, 120, 130)
    statusBar.TextSize = 11
    statusBar.Font = Enum.Font.Gotham
    statusBar.TextXAlignment = Enum.TextXAlignment.Left
    statusBar.Parent = main

    Notify("Colin's Tools", "Loaded successfully! " .. #tabs .. " tabs ready.", 3)
end

-- INIT
CreateUI()
Notify("Skibi Tools", "Injected. Toggle features in the GUI.", 3)
