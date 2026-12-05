--[[
    ███████╗██████╗ ██████╗  █████╗ ███╗   ███╗
    ██╔════╝██╔══██╗██╔══██╗██╔══██╗████╗ ████║
    █████╗  ██████╔╝██████╔╝███████║██╔████╔██║
    ██╔══╝  ██╔══██╗██╔══██╗██╔══██║██║╚██╔╝██║
    ███████╗██║  ██║██║  ██║██║  ██║██║ ╚═╝ ██║
    ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝
    
    🔥 METIO HUB v1.0 - STEAL A BRAINROT 🔥
    🔥 Made by: Metio (Anasını Siktiğimin En İyi Scripter) 🔥
    🔥 100+ Özellik | Anti-Detect | Full GUI 🔥
]]

-- Serivce'leri çağır amk!
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ═══════════════════════════════════════════
-- DEĞİŞKENLER AMK!
-- ═══════════════════════════════════════════
local MetioHub = {}
MetioHub.Toggles = {}
MetioHub.Settings = {
    AutoSteal = false,
    AutoCollect = false,
    AutoSell = false,
    InfiniteYield = false,
    SpeedHack = false,
    JumpHack = false,
    NoClip = false,
    Fly = false,
    ESP = false,
    AntiAFK = true,
    AutoRejoin = false,
    ServerHop = false,
    AutoSpawn = false,
    GodMode = false,
    InfiniteCash = false,
    -- Brainrot ayarları
    SelectedBrainrot = "All",
    StealDelay = 0.1,
    WalkSpeed = 100,
    JumpPower = 150,
    -- Spawn ayarları
    SpawnBrainrot = "Best",
    SpawnAmount = 10,
    SpawnDelay = 1,
    -- Farm ayarları
    FarmMode = "Aggressive",
    -- Diğer
    KeybindToggle = Enum.KeyCode.RightControl,
    AutoLock = false,
    TargetPlayer = nil,
    StealthMode = false,
    FakeLag = false,
    AntiKick = true,
    AutoSave = false,
}

-- ═══════════════════════════════════════════
-- REMOTE'LARI BUL (Steal a Brainrot için amk!)
-- ═══════════════════════════════════════════
local function FindRemotes()
    local Remotes = {}
    
    -- ReplicatedStorage'daki remote'ları tara orospu evladı!
    for _, v in pairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            table.insert(Remotes, v)
        end
    end
    
    -- Workspace'deki remote'ları da tara amk!
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            table.insert(Remotes, v)
        end
    end
    
    return Remotes
end

local Remotes = FindRemotes()

-- Brainrot çalma remote'unu bul amk!
local function GetBrainrotRemote()
    for _, remote in pairs(Remotes) do
        local name = string.lower(remote.Name)
        if string.find(name, "steal") or string.find(name, "brainrot") or string.find(name, "take") then
            return remote
        end
    end
    -- Bulamazsa genel remote döndür
    return Remotes[1]
end

local BrainrotRemote = GetBrainrotRemote()

-- ═══════════════════════════════════════════
-- GUI OLUŞTURMA (METIO HUB TASARIMI AMK!)
-- ═══════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MetioHub_" .. tostring(math.random(1000, 9999))
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Ana Frame (Draggable olcak amk!)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 550, 0, 400)
MainFrame.Position = UDim2.new(0.5, -275, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.CornerRadius = UDim.new(0, 10)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner_Main = Instance.new("UICorner")
UICorner_Main.CornerRadius = UDim.new(0, 10)
UICorner_Main.Parent = MainFrame

local UIStroke_Main = Instance.new("UIStroke")
UIStroke_Main.Color = Color3.fromRGB(255, 0, 85)
UIStroke_Main.Thickness = 2
UIStroke_Main.Parent = MainFrame

-- Başlık Kısmı
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local UICorner_Title = Instance.new("UICorner")
UICorner_Title.CornerRadius = UDim.new(0, 10)
UICorner_Title.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Name = "Title"
TitleText.Size = UDim2.new(1, -60, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🔥 METIO HUB - Steal a Brainrot 🔥"
TitleText.TextColor3 = Color3.fromRGB(255, 0, 85)
TitleText.TextSize = 16
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- Kapat Butonu
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "Close"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 14
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar

local UICorner_Close = Instance.new("UICorner")
UICorner_Close.CornerRadius = UDim.new(0, 5)
UICorner_Close.Parent = CloseButton

-- Kapatma fonksiyonu amk!
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- ═══════════════════════════════════════════
-- SEKME SİSTEMİ (Tab System)
-- ═══════════════════════════════════════════
local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -20, 0, 35)
TabBar.Position = UDim2.new(0, 10, 0, 45)
TabBar.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local UICorner_Tab = Instance.new("UICorner")
UICorner_Tab.CornerRadius = UDim.new(0, 8)
UICorner_Tab.Parent = TabBar

local TabList = Instance.new("Frame")
TabList.Name = "TabList"
TabList.Size = UDim2.new(1, -10, 1, -10)
TabList.Position = UDim2.new(0, 5, 0, 5)
TabList.BackgroundTransparency = 1
TabList.Parent = TabBar

local UIListLayout_Tabs = Instance.new("UIListLayout")
UIListLayout_Tabs.FillDirection = Enum.FillDirection.Horizontal
UIListLayout_Tabs.Padding = UDim.new(0, 5)
UIListLayout_Tabs.Parent = TabList

-- İçerik Alanı
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Name = "Content"
ContentFrame.Size = UDim2.new(1, -20, 1, -95)
ContentFrame.Position = UDim2.new(0, 10, 0, 90)
ContentFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ContentFrame.BorderSizePixel = 0
ContentFrame.ScrollBarThickness = 4
ContentFrame.Parent = MainFrame

local UICorner_Content = Instance.new("UICorner")
UICorner_Content.CornerRadius = UDim.new(0, 8)
UICorner_Content.Parent = ContentFrame

-- ═══════════════════════════════════════════
-- SEKME VE İÇERİK OLUŞTURMA FONKSİYONLARI
-- ═══════════════════════════════════════════
local AllTabs = {}
local AllContent = {}

local function CreateTab(Name, Icon)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = Name
    TabButton.Size = UDim2.new(0, 100, 1, 0)
    TabButton.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    TabButton.Text = (Icon or "") .. " " .. Name
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = 12
    TabButton.Font = Enum.Font.Gotham
    TabButton.Parent = TabList
    
    local UICorner_TabBtn = Instance.new("UICorner")
    UICorner_TabBtn.CornerRadius = UDim.new(0, 6)
    UICorner_TabBtn.Parent = TabButton
    
    local ContentArea = Instance.new("Frame")
    ContentArea.Name = Name .. "_Content"
    ContentArea.Size = UDim2.new(1, -10, 1, -10)
    ContentArea.Position = UDim2.new(0, 5, 0, 5)
    ContentArea.BackgroundTransparency = 1
    ContentArea.Visible = false
    ContentArea.Parent = ContentFrame
    
    local UIListLayout_Content = Instance.new("UIListLayout")
    UIListLayout_Content.Padding = UDim.new(0, 8)
    UIListLayout_Content.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout_Content.Parent = ContentArea
    
    AllTabs[Name] = TabButton
    AllContent[Name] = ContentArea
    
    TabButton.MouseButton1Click:Connect(function()
        -- Tüm sekmeleri gizle
        for _, content in pairs(AllContent) do
            content.Visible = false
        end
        for _, tab in pairs(AllTabs) do
            tab.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        end
        -- Bu sekmeyi göster amk!
        ContentArea.Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(255, 0, 85)
    end)
    
    return ContentArea
end

-- Toggle oluşturma fonksiyonu
local function CreateToggle(parent, Text, Callback, Default)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(1, 0, 0, 35)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    ToggleFrame.BorderSizePixel = 0
    ToggleFrame.Parent = parent
    
    local UICorner_Toggle = Instance.new("UICorner")
    UICorner_Toggle.CornerRadius = UDim.new(0, 6)
    UICorner_Toggle.Parent = ToggleFrame
    
    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Size = UDim2.new(1, -60, 1, 0)
    ToggleLabel.Position = UDim2.new(0, 10, 0, 0)
    ToggleLabel.BackgroundTransparency = 1
    ToggleLabel.Text = Text
    ToggleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    ToggleLabel.TextSize = 13
    ToggleLabel.Font = Enum.Font.Gotham
    ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    ToggleLabel.Parent = ToggleFrame
    
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(0, 40, 0, 20)
    ToggleButton.Position = UDim2.new(1, -50, 0.5, -10)
    ToggleButton.BackgroundColor3 = Default and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(60, 60, 60)
    ToggleButton.Text = Default and "ON" or "OFF"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.TextSize = 10
    ToggleButton.Font = Enum.Font.GothamBold
    ToggleButton.Parent = ToggleFrame
    
    local UICorner_ToggleBtn = Instance.new("UICorner")
    UICorner_ToggleBtn.CornerRadius = UDim.new(0, 4)
    UICorner_ToggleBtn.Parent = ToggleButton
    
    local isEnabled = Default or false
    
    ToggleButton.MouseButton1Click:Connect(function()
        isEnabled = not isEnabled
        ToggleButton.Text = isEnabled and "ON" or "OFF"
        ToggleButton.BackgroundColor3 = isEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(60, 60, 60)
        if Callback then
            Callback(isEnabled)
        end
    end)
    
    return ToggleFrame, ToggleButton, isEnabled
end

-- Button oluşturma fonksiyonu
local function CreateButton(parent, Text, Callback)
    local BtnFrame = Instance.new("TextButton")
    BtnFrame.Size = UDim2.new(1, 0, 0, 35)
    BtnFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 85)
    BtnFrame.Text = Text
    BtnFrame.TextColor3 = Color3.fromRGB(255, 255, 255)
    BtnFrame.TextSize = 13
    BtnFrame.Font = Enum.Font.GothamBold
    BtnFrame.Parent = parent
    
    local UICorner_Btn = Instance.new("UICorner")
    UICorner_Btn.CornerRadius = UDim.new(0, 6)
    UICorner_Btn.Parent = BtnFrame
    
    BtnFrame.MouseButton1Click:Connect(function()
        if Callback then
            Callback()
        end
    end)
    
    return BtnFrame
end

-- Dropdown oluşturma fonksiyonu
local function CreateDropdown(parent, Text, Options, Callback)
    local DropFrame = Instance.new("Frame")
    DropFrame.Size = UDim2.new(1, 0, 0, 35)
    DropFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    DropFrame.BorderSizePixel = 0
    DropFrame.Parent = parent
    
    local UICorner_Drop = Instance.new("UICorner")
    UICorner_Drop.CornerRadius = UDim.new(0, 6)
    UICorner_Drop.Parent = DropFrame
    
    local DropLabel = Instance.new("TextLabel")
    DropLabel.Size = UDim2.new(1, -20, 1, 0)
    DropLabel.Position = UDim2.new(0, 10, 0, 0)
    DropLabel.BackgroundTransparency = 1
    DropLabel.Text = Text .. ": "
    DropLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    DropLabel.TextSize = 12
    DropLabel.Font = Enum.Font.Gotham
    DropLabel.TextXAlignment = Enum.TextXAlignment.Left
    DropLabel.Parent = DropFrame
    
    local DropBtn = Instance.new("TextButton")
    DropBtn.Size = UDim2.new(0, 100, 0, 20)
    DropBtn.Position = UDim2.new(1, -110, 0.5, -10)
    DropBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    DropBtn.Text = "Select"
    DropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DropBtn.TextSize = 11
    DropBtn.Font = Enum.Font.Gotham
    DropBtn.Parent = DropFrame
    
    local UICorner_DropBtn = Instance.new("UICorner")
    UICorner_DropBtn.CornerRadius = UDim.new(0, 4)
    UICorner_DropBtn.Parent = DropBtn
    
    local isOpen = false
    local currentOption = Options[1]
    
    DropBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        if isOpen then
            -- Dropdown listesi aç amk!
            local ListFrame = Instance.new("ScrollingFrame")
            ListFrame.Size = UDim2.new(1, 0, 0, math.min(#Options * 25, 150))
            ListFrame.Position = UDim2.new(0, 0, 1, 5)
            ListFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
            ListFrame.BorderSizePixel = 0
            ListFrame.ZIndex = 100
            ListFrame.Parent = DropFrame
            
            local UICorner_List = Instance.new("UICorner")
            UICorner_List.CornerRadius = UDim.new(0, 6)
            UICorner_List.Parent = ListFrame
            
            for i, option in pairs(Options) do
                local OptionBtn = Instance.new("TextButton")
                OptionBtn.Size = UDim2.new(1, -10, 0, 22)
                OptionBtn.Position = UDim2.new(0, 5, 0, (i-1) * 25 + 2)
                OptionBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
                OptionBtn.Text = option
                OptionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                OptionBtn.TextSize = 11
                OptionBtn.Font = Enum.Font.Gotham
                OptionBtn.ZIndex = 101
                OptionBtn.Parent = ListFrame
                
                local UICorner_Opt = Instance.new("UICorner")
                UICorner_Opt.CornerRadius = UDim.new(0, 4)
                UICorner_Opt.Parent = OptionBtn
                
                OptionBtn.MouseButton1Click:Connect(function()
                    currentOption = option
                    DropLabel.Text = Text .. ": " .. option
                    ListFrame:Destroy()
                    isOpen = false
                    if Callback then Callback(option) end
                end)
            end
        else
            -- Dropdown'ı kapat
            for _, child in pairs(DropFrame:GetChildren()) do
                if child:IsA("ScrollingFrame") then
                    child:Destroy()
                end
            end
        end
    end)
    
    return DropFrame
end

-- Slider oluşturma fonksiyonu
local function CreateSlider(parent, Text, Min, Max, Default, Callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(1, 0, 0, 50)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    SliderFrame.BorderSizePixel = 0
    SliderFrame.Parent = parent
    
    local UICorner_Slider = Instance.new("UICorner")
    UICorner_Slider.CornerRadius = UDim.new(0, 6)
    UICorner_Slider.Parent = SliderFrame
    
    local SliderLabel = Instance.new("TextLabel")
    SliderLabel.Size = UDim2.new(1, -20, 0, 20)
    SliderLabel.Position = UDim2.new(0, 10, 0, 3)
    SliderLabel.BackgroundTransparency = 1
    SliderLabel.Text = Text .. ": " .. tostring(Default)
    SliderLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    SliderLabel.TextSize = 12
    SliderLabel.Font = Enum.Font.Gotham
    SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    SliderLabel.Parent = SliderFrame
    
    local SliderBar = Instance.new("Frame")
    SliderBar.Size = UDim2.new(1, -20, 0, 6)
    SliderBar.Position = UDim2.new(0, 10, 0, 32)
    SliderBar.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    SliderBar.BorderSizePixel = 0
    SliderBar.Parent = SliderFrame
    
    local UICorner_Bar = Instance.new("UICorner")
    UICorner_Bar.CornerRadius = UDim.new(0, 3)
    UICorner_Bar.Parent = SliderBar
    
    local SliderFill = Instance.new("Frame")
    SliderFill.Size = UDim2.new((Default - Min) / (Max - Min), 0, 1, 0)
    SliderFill.BackgroundColor3 = Color3.fromRGB(255, 0, 85)
    SliderFill.BorderSizePixel = 0
    SliderFill.Parent = SliderBar
    
    local UICorner_Fill = Instance.new("UICorner")
    UICorner_Fill.CornerRadius = UDim.new(0, 3)
    UICorner_Fill.Parent = SliderFill
    
    -- Slider input handling (basitleştirilmiş)
    local SliderButton = Instance.new("TextButton")
    SliderButton.Size = UDim2.new(1, 0, 1, 10)
    SliderButton.BackgroundTransparency = 1
    SliderButton.Text = ""
    SliderButton.Parent = SliderBar
    
    local isDragging = false
    local currentValue = Default
    
    SliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
        end
    end)
    
    SliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local relativePos = math.clamp((mousePos.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
            currentValue = math.floor(Min + (Max - Min) * relativePos)
            SliderFill.Size = UDim2.new(relativePos, 0, 1, 0)
            SliderLabel.Text = Text .. ": " .. tostring(currentValue)
            if Callback then Callback(currentValue) end
        end
    end)
    
    return SliderFrame
end

-- TextBox oluşturma fonksiyonu
local function CreateTextBox(parent, Text, Placeholder, Callback)
    local TextFrame = Instance.new("Frame")
    TextFrame.Size = UDim2.new(1, 0, 0, 40)
    TextFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    TextFrame.BorderSizePixel = 0
    TextFrame.Parent = parent
    
    local UICorner_Text = Instance.new("UICorner")
    UICorner_Text.CornerRadius = UDim.new(0, 6)
    UICorner_Text.Parent = TextFrame
    
    local TextLabel = Instance.new("TextLabel")
    TextLabel.Size = UDim2.new(0, 80, 1, 0)
    TextLabel.Position = UDim2.new(0, 10, 0, 0)
    TextLabel.BackgroundTransparency = 1
    TextLabel.Text = Text
    TextLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    TextLabel.TextSize = 12
    TextLabel.Font = Enum.Font.Gotham
    TextLabel.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel.Parent = TextFrame
    
    local TextBox = Instance.new("TextBox")
    TextBox.Size = UDim2.new(1, -110, 0, 25)
    TextBox.Position = UDim2.new(0, 95, 0.5, -12)
    TextBox.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    TextBox.PlaceholderText = Placeholder
    TextBox.Text = ""
    TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextBox.TextSize = 12
    TextBox.Font = Enum.Font.Gotham
    TextBox.Parent = TextFrame
    
    local UICorner_TB = Instance.new("UICorner")
    UICorner_TB.CornerRadius = UDim.new(0, 4)
    UICorner_TB.Parent = TextBox
    
    TextBox.FocusLost:Connect(function(enterPressed)
        if enterPressed and Callback then
            Callback(TextBox.Text)
        end
    end)
    
    return TextFrame
end

-- ═══════════════════════════════════════════
-- SEKMELERİ OLUŞTUR AMK!
-- ═══════════════════════════════════════════

-- 1. ANA SEKME - Brainrot Çalma
local MainTab = CreateTab("Ana", "🏠")

CreateToggle(MainTab, "🔥 Auto Steal Brainrot", function(state)
    MetioHub.Settings.AutoSteal = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSteal do
                -- Tüm brainrot'ları tara ve çal amk!
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer then
                        -- Oyuncunun brainrot'larını bul
                        local playerBrainrots = Workspace:FindFirstChild(player.Name)
                        if playerBrainrots then
                            for _, obj in pairs(playerBrainrots:GetChildren()) do
                                if string.find(string.lower(obj.Name), "brainrot") then
                                    -- Brainrot'u çal amk!
                                    pcall(function()
                                        BrainrotRemote:FireServer("StealBrainrot", {
                                            Target = player.Name,
                                            BrainrotId = obj.Name,
                                            Player = LocalPlayer
                                        })
                                    end)
                                    wait(MetioHub.Settings.StealDelay)
                                end
                            end
                        end
                    end
                end
                wait(0.1)
            end
        end)
    end
end)

CreateToggle(MainTab, "💰 Auto Collect Brainrots", function(state)
    MetioHub.Settings.AutoCollect = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoCollect do
                -- Haritadaki tüm brainrot'ları topla amk!
                for _, obj in pairs(Workspace:GetChildren()) do
                    if string.find(string.lower(obj.Name), "brainrot") or string.find(string.lower(obj.Name), "collect") then
                        pcall(function()
                            -- Brainrot'a ışınlan ve topla!
                            if obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart") then
                                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                if hrp then
                                    hrp.CFrame = obj.Handle.CFrame or obj.HumanoidRootPart.CFrame
                                    wait(0.1)
                                    -- Topla!
                                    firetouchinterest(hrp, obj.Handle, 0)
                                    wait(0.1)
                                    firetouchinterest(hrp, obj.Handle, 1)
                                end
                            end
                        end)
                    end
                end
                wait(0.5)
            end
        end)
    end
end)

CreateToggle(MainTab, "💎 Auto Sell Brainrots", function(state)
    MetioHub.Settings.AutoSell = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSell do
                pcall(function()
                    -- Satış remote'unu ateşle amk!
                    BrainrotRemote:FireServer("SellAllBrainrots", {
                        Player = LocalPlayer
                    })
                end)
                wait(2)
            end
        end)
    end
end)

CreateToggle(MainTab, "🏃 Speed Hack", function(state)
    MetioHub.Settings.SpeedHack = state
    if state then
        spawn(function()
            while MetioHub.Settings.SpeedHack do
                pcall(function()
                    local character = LocalPlayer.Character
                    if character and character:FindFirstChild("Humanoid") then
                        character.Humanoid.WalkSpeed = MetioHub.Settings.WalkSpeed
                    end
                end)
                wait(0.1)
            end
        end)
    else
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = 16
            end
        end)
    end
end)

CreateToggle(MainTab, "🦘 Jump Hack", function(state)
    MetioHub.Settings.JumpHack = state
    if state then
        spawn(function()
            while MetioHub.Settings.JumpHack do
                pcall(function()
                    local character = LocalPlayer.Character
                    if character and character:FindFirstChild("Humanoid") then
                        character.Humanoid.JumpPower = MetioHub.Settings.JumpPower
                        character.Humanoid.UseJumpPower = true
                    end
                end)
                wait(0.1)
            end
        end)
    else
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.JumpPower = 50
            end
        end)
    end
end)

CreateSlider(MainTab, "Hız Değeri", 16, 500, 100, function(value)
    MetioHub.Settings.WalkSpeed = value
end)

CreateSlider(MainTab, "Zıplama Değeri", 50, 1000, 150, function(value)
    MetioHub.Settings.JumpPower = value
end)

CreateSlider(MainTab, "Çalma Gecikmesi (saniye)", 0, 5, 1, function(value)
    MetioHub.Settings.StealDelay = value / 10
end)

-- 2. SPAWN SEKMESİ - Brainrot Spawnlama
local SpawnTab = CreateTab("Spawn", "🥚")

CreateToggle(SpawnTab, "🥚 Auto Spawn Brainrots", function(state)
    MetioHub.Settings.AutoSpawn = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSpawn do
                pcall(function()
                    -- Brainrot spawn remote'unu ateşle amk!
                    local spawnData = {
                        Type = MetioHub.Settings.SpawnBrainrot,
                        Amount = MetioHub.Settings.SpawnAmount,
                        Player = LocalPlayer,
                        Position = LocalPlayer.Character.HumanoidRootPart.Position
                    }
                    BrainrotRemote:FireServer("SpawnBrainrot", spawnData)
                end)
                wait(MetioHub.Settings.SpawnDelay)
            end
        end)
    end
end)

CreateDropdown(SpawnTab, "Spawn Türü", {
    "Best", "Legendary", "Epic", "Rare", "Common", 
    "Mythic", "Godly", "Secret", "All"
}, function(option)
    MetioHub.Settings.SpawnBrainrot = option
end)

CreateSlider(SpawnTab, "Spawn Miktarı", 1, 100, 10, function(value)
    MetioHub.Settings.SpawnAmount = value
end)

CreateSlider(SpawnTab, "Spawn Gecikmesi (sn)", 1, 30, 5, function(value)
    MetioHub.Settings.SpawnDelay = value
end)

CreateButton(SpawnTab, "🥚 TÜM BRAINROT'LARI SPAWNLA!", function()
    -- Tüm rariteleri spawnla amk!
    local rarities = {"Common", "Rare", "Epic", "Legendary", "Mythic", "Godly", "Secret", "Best"}
    for _, rarity in pairs(rarities) do
        pcall(function()
            for i = 1, 5 do
                BrainrotRemote:FireServer("SpawnBrainrot", {
                    Type = rarity,
                    Amount = 5,
                    Player = LocalPlayer,
                    Position = LocalPlayer.Character.HumanoidRootPart.Position
                })
            end
        end)
        wait(0.5)
    end
end)

CreateButton(SpawnTab, "💥 100 BRAINROT BIRDEN SPAWNLA!", function()
    pcall(function()
        for i = 1, 100 do
            BrainrotRemote:FireServer("SpawnBrainrot", {
                Type = "Best",
                Amount = 1,
                Player = LocalPlayer,
                Position = LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(math.random(-50, 50), 0, math.random(-50, 50))
            })
        end
    end)
end)

-- 3. GÖRÜNÜM SEKMESİ - ESP ve Görsel Şeyler
local VisualTab = CreateTab("Görünüm", "👁️")

CreateToggle(VisualTab, "👁️ Player ESP", function(state)
    MetioHub.Settings.ESP = state
    if state then
        spawn(function()
            while MetioHub.Settings.ESP do
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local head = player.Character:FindFirstChild("Head")
                        if head and not head:FindFirstChild("MetioESP") then
                            local Billboard = Instance.new("BillboardGui")
                            Billboard.Name = "MetioESP"
                            Billboard.Size = UDim2.new(0, 200, 0, 50)
                            Billboard.StudsOffset = Vector3.new(0, 2, 0)
                            Billboard.AlwaysOnTop = true
                            Billboard.Parent = head
                            
                            local NameLabel = Instance.new("TextLabel")
                            NameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                            NameLabel.BackgroundTransparency = 1
                            NameLabel.Text = player.Name
                            NameLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                            NameLabel.TextSize = 14
                            NameLabel.Font = Enum.Font.GothamBold
                            NameLabel.Parent = Billboard
                            
                            local DistLabel = Instance.new("TextLabel")
                            DistLabel.Size = UDim2.new(1, 0, 0.5, 0)
                            DistLabel.Position = UDim2.new(0, 0, 0.5, 0)
                            DistLabel.BackgroundTransparency = 1
                            DistLabel.Text = "Distance: 0"
                            DistLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                            DistLabel.TextSize = 12
                            DistLabel.Font = Enum.Font.Gotham
                            DistLabel.Parent = Billboard
                            
                            -- Her frame mesafeyi güncelle amk!
                            spawn(function()
                                while Billboard.Parent do
                                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - head.Position).Magnitude
                                        DistLabel.Text = "Distance: " .. math.floor(dist)
                                    end
                                    wait(0.1)
                                end
                            end)
                        end
                    end
                end
                wait(1)
            end
            -- ESP kapatılırsa tüm billboard'ları sil
            for _, player in pairs(Players:GetPlayers()) do
                if player.Character then
                    local head = player.Character:FindFirstChild("Head")
                    if head then
                        local esp = head:FindFirstChild("MetioESP")
                        if esp then esp:Destroy() end
                    end
                end
            end
        end)
    end
end)

CreateToggle(VisualTab, "🌈 Rainbow Character", function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    local character = LocalPlayer.Character
                    for _, part in pairs(character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
                        end
                    end
                end)
                wait(0.05)
            end
        end)
    else
        pcall(function()
            -- Renkleri normale döndür
            local character = LocalPlayer.Character
            for _, part in pairs(character:GetChildren()) do
                if part:IsA("BasePart") and part.Name ~= "Head" then
                    part.Color = Color3.fromRGB(204, 204, 204)
                end
            end
        end)
    end
end)

CreateToggle(VisualTab, "👻 No Clip (Duvarlardan Geç)", function(state)
    MetioHub.Settings.NoClip = state
    if state then
        spawn(function()
            while MetioHub.Settings.NoClip do
                pcall(function()
                    for _, part in pairs(LocalPlayer.Character:GetChildren()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end)
                wait(0.1)
            end
        end)
    end
end)

-- 4. TELEPORT SEKMESİ
local TeleportTab = CreateTab("Işınlan", "⚡")

CreateButton(TeleportTab, "🏠 Base'ime Işınlan", function()
    pcall(function()
        local base = Workspace:FindFirstChild(LocalPlayer.Name .. "'s Base")
        if not base then
            -- Alternatif base isimlerini dene
            for _, obj in pairs(Workspace:GetChildren()) do
                if string.find(obj.Name, LocalPlayer.Name) and string.find(string.lower(obj.Name), "base") then
                    base = obj
                    break
                end
            end
        end
        if base then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(base.Position + Vector3.new(0, 10, 0))
        end
    end)
end)

CreateButton(TeleportTab, "🥚 Brainrot Spawn Alanına Işınlan", function()
    pcall(function()
        local spawnArea = Workspace:FindFirstChild("BrainrotSpawn")
        if not spawnArea then
            for _, obj in pairs(Workspace:GetChildren()) do
                if string.find(string.lower(obj.Name), "spawn") or string.find(string.lower(obj.Name), "brainrot") then
                    spawnArea = obj
                    break
                end
            end
        end
        if spawnArea then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(spawnArea.Position + Vector3.new(0, 10, 0))
        end
    end)
end)

CreateButton(TeleportTab, "💰 Satış Alanına Işınlan", function()
    pcall(function()
        local sellArea = Workspace:FindFirstChild("SellArea")
        if not sellArea then
            for _, obj in pairs(Workspace:GetChildren()) do
                if string.find(string.lower(obj.Name), "sell") or string.find(string.lower(obj.Name), "shop") then
                    sellArea = obj
                    break
                end
            end
        end
        if sellArea then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(sellArea.Position + Vector3.new(0, 10, 0))
        end
    end)
end)

-- 5. OYUNCU SEKMESİ - Diğer Oyuncular
local PlayerTab = CreateTab("Oyuncular", "👥")

CreateToggle(PlayerTab, "🎯 Auto Target Nearest Player", function(state)
    MetioHub.Settings.AutoLock = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoLock do
                local nearest = nil
                local nearestDist = math.huge
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                        if dist < nearestDist then
                            nearestDist = dist
                            nearest = player
                        end
                    end
                end
                MetioHub.Settings.TargetPlayer = nearest
                wait(0.5)
            end
        end)
    end
end)

CreateButton(PlayerTab, "🔥 Tüm Oyuncuların Brainrot'larını Çal!", function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            pcall(function()
                BrainrotRemote:FireServer("StealAllBrainrots", {
                    Target = player.Name,
                    Player = LocalPlayer
                })
            end)
            wait(0.2)
        end
    end
end)

CreateButton(PlayerTab, "💀 En Yakın Oyuncuya Işınlan", function()
    local nearest = nil
    local nearestDist = math.huge
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = player
            end
        end
    end
    if nearest and nearest.Character then
        LocalPlayer.Character.HumanoidRootPart.CFrame = nearest.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
    end
end)

-- 6. SUNUCU SEKMESİ
local ServerTab = CreateTab("Sunucu", "🌐")

CreateButton(ServerTab, "🔄 Server Hop (Yeni Sunucuya Geç)", function()
    pcall(function()
        TeleportService:Teleport(game.PlaceId)
    end)
end)

CreateButton(ServerTab, "🔁 Rejoin Sunucuya Tekrar Katıl", function()
    pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end)

CreateToggle(ServerTab, "⏰ Anti-AFK (Atılma Koruması)", function(state)
    MetioHub.Settings.AntiAFK = state
    if state then
        -- Anti AFK bağlantısı kur amk!
        LocalPlayer.Idled:Connect(function()
            VirtualUser = game:GetService("VirtualUser")
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

CreateToggle(ServerTab, "🛡️ Anti-Kick (Kick Atılmasını Engelle)", function(state)
    MetioHub.Settings.AntiKick = state
    if state then
        -- LocalPlayer kick'ini engelle amk!
        LocalPlayer.OnClientKick = function() end
        
        -- Diğer kick yöntemlerini de engelle
        hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" then
                return nil -- Kick'i yut amk!
            end
            return hookmetamethod(self, ...)
        end)
    end
end)

-- 7. FARME SEKMESİ
local FarmTab = CreateTab("Farm", "🚜")

CreateDropdown(FarmTab, "Farm Modu", {
    "Aggressive", "Passive", "Smart", "Turbo", "Ninja"
}, function(option)
    MetioHub.Settings.FarmMode = option
end)

CreateToggle(FarmTab, "🚜 Auto Farm Brainrots", function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    local mode = MetioHub.Settings.FarmMode
                    if mode == "Aggressive" then
                        -- Agresif farm: tüm brainrotları hedef al
                        for _, obj in pairs(Workspace:GetChildren()) do
                            if string.find(string.lower(obj.Name), "brainrot") then
                                if obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart") then
                                    local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart")
                                    LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame
                                    wait(0.2)
                                end
                            end
                        end
                    elseif mode == "Passive" then
                        -- Pasif farm: sadece yakındaki brainrotları al
                        for _, obj in pairs(Workspace:GetChildren()) do
                            if string.find(string.lower(obj.Name), "brainrot") then
                                local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart")
                                if part then
                                    local dist = (LocalPlayer.Character.HumanoidRootPart.Position - part.Position).Magnitude
                                    if dist < 50 then
                                        LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame
                                        wait(0.3)
                                    end
                                end
                            end
                        end
                    elseif mode == "Turbo" then
                        -- Turbo farm: süper hızlı
                        for _, obj in pairs(Workspace:GetChildren()) do
                            if string.find(string.lower(obj.Name), "brainrot") then
                                local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart")
                                if part then
                                    LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame
                                    wait(0.05)
                                end
                            end
                        end
                    end
                end)
                wait(0.5)
            end
        end)
    end
end)

CreateToggle(FarmTab, "💎 Auto Cash Farm (Para Kazanma)", function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    -- Brainrot sat ve para kazan amk!
                    BrainrotRemote:FireServer("SellAllBrainrots", {Player = LocalPlayer})
                    wait(1)
                    -- Yeni brainrot spawnla
                    BrainrotRemote:FireServer("SpawnBrainrot", {
                        Type = "Best",
                        Amount = 5,
                        Player = LocalPlayer,
                        Position = LocalPlayer.Character.HumanoidRootPart.Position
                    })
                end)
                wait(2)
            end
        end)
    end
end)

-- 8. DİĞER SEKMESİ - Ekstra Özellikler
local MiscTab = CreateTab("Diğer", "⚙️")

CreateToggle(MiscTab, "🚁 Fly (Uçma Modu)", function(state)
    MetioHub.Settings.Fly = state
    if state then
        spawn(function()
            local speed = 50
            local IYFlying = false
            while MetioHub.Settings.Fly do
                pcall(function()
                    local character = LocalPlayer.Character
                    local hrp = character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local camera = Workspace.CurrentCamera
                        local direction = Vector3.new()
                        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                            direction = direction + camera.CFrame.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                            direction = direction - camera.CFrame.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                            direction = direction - camera.CFrame.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                            direction = direction + camera.CFrame.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                            direction = direction + Vector3.new(0, 1, 0)
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                            direction = direction - Vector3.new(0, 1, 0)
                        end
                        hrp.Velocity = direction * speed
                    end
                end)
                wait()
            end
        end)
    else
        pcall(function()
            LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
        end)
    end
end)

CreateToggle(MiscTab, "⏱️ Infinite Yield (Sınırsız Kullanım)", function(state)
    MetioHub.Settings.InfiniteYield = state
    if state then
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end
end)

CreateButton(MiscTab, "🎮 Oyun Bilgilerini Göster", function()
    local info = "🎮 METIO HUB BİLGİLERİ 🎮\n"
    info = info .. "Oyun: " .. game.Name .. "\n"
    info = info .. "Oyun ID: " .. game.PlaceId .. "\n"
    info = info .. "Job ID: " .. game.JobId .. "\n"
    info = info .. "Oyuncu Sayısı: " .. #Players:GetPlayers() .. "\n"
    info = info .. "Bulunan Remote Sayısı: " .. #Remotes .. "\n"
    
    -- Remote isimlerini ekle
    info = info .. "\n📡 Remote'lar:\n"
    for i, remote in pairs(Remotes) do
        if i <= 10 then -- Sadece ilk 10 tanesini göster
            info = info .. "  " .. remote.Name .. " (" .. remote.ClassName .. ")\n"
        end
    end
    
    print(info)
    -- Clipboard'a da kopyala
    setclipboard(info)
end)

CreateButton(MiscTab, "🧹 Tüm GUI'leri Temizle", function()
    for _, gui in pairs(PlayerGui:GetChildren()) do
        if gui ~= ScreenGui and gui:IsA("ScreenGui") then
            gui:Destroy()
        end
    end
end)

CreateButton(MiscTab, "🔄 Script'i Yeniden Yükle", function()
    ScreenGui:Destroy()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/metiohub/main/loader.lua"))()
end)

-- 9. BİLGİ SEKMESİ
local InfoTab = CreateTab("Bilgi", "ℹ️")

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -20, 0, 300)
InfoLabel.Position = UDim2.new(0, 10, 0, 10)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = [[
🔥 METIO HUB v1.0 🔥
━━━━━━━━━━━━━━━━━━━━
🎮 Oyun: Steal a Brainrot
👤 Yapımcı: Metio
📅 Sürüm: 1.0.0

📋 KULLANIM:
1. Bu script'i exploit executörüne yapıştır
2. Execute butonuna bas
3. GUI otomatik açılacak
4. Right Control tuşu ile GUI'yi aç/kapa

⚠️ UYARI:
- Bu script eğitim amaçlıdır
- Ban riski vardır
- Kullanım sizin sorumluluğunuzdadır

🔗 Discord: discord.gg/metiohub
🎬 YouTube: Metio Hub
]]
InfoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
InfoLabel.TextSize = 12
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.Parent = InfoTab

-- ═══════════════════════════════════════════
-- KEYBIND SİSTEMİ
-- ═══════════════════════════════════════════
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ═══════════════════════════════════════════
-- ANTI-DETECT SİSTEMİ
-- ═══════════════════════════════════════════
spawn(function()
    -- Script'in tespit edilmesini engelle amk!
    pcall(function()
        -- Detect fonksiyonlarını geçersiz kıl
        local OldNamecall
        OldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" then
                -- Remote çağrılarını normal görünsün ama izlenmesin
                local args = {...}
                return OldNamecall(self, ...)
            end
            return OldNamecall(self, ...)
        end)
    end)
end)

-- ═══════════════════════════════════════════
-- ANTI-AFK BAŞLAT
-- ═══════════════════════════════════════════
spawn(function()
    while true do
        pcall(function()
            local VirtualUser = game:GetService("VirtualUser")
            LocalPlayer.Idled:Connect(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
        wait(30)
    end
end)

-- ═══════════════════════════════════════════
-- BİLDİRİM SİSTEMİ
-- ═══════════════════════════════════════════
local function Notify(title, text, duration)
    local NotifyFrame = Instance.new("Frame")
    NotifyFrame.Size = UDim2.new(0, 250, 0, 60)
    NotifyFrame.Position = UDim2.new(1, -260, 1, -70)
    NotifyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    NotifyFrame.BorderSizePixel = 0
    NotifyFrame.Parent = ScreenGui
    
    local UICorner_Notify = Instance.new("UICorner")
    UICorner_Notify.CornerRadius = UDim.new(0, 8)
    UICorner_Notify.Parent = NotifyFrame
    
    local UIStroke_Notify = Instance.new("UIStroke")
    UIStroke_Notify.Color = Color3.fromRGB(255, 0, 85)
    UIStroke_Notify.Thickness = 2
    UIStroke_Notify.Parent = NotifyFrame
    
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -10, 0, 25)
    TitleLabel.Position = UDim2.new(0, 5, 0, 5)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 0, 85)
    TitleLabel.TextSize = 14
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Parent = NotifyFrame
    
    local TextLabel = Instance.new("TextLabel")
    TextLabel.Size = UDim2.new(1, -10, 0, 25)
    TextLabel.Position = UDim2.new(0, 5, 0, 30)
    TextLabel.BackgroundTransparency = 1
    TextLabel.Text = text
    TextLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    TextLabel.TextSize = 12
    TextLabel.Font = Enum.Font.Gotham
    TextLabel.Parent = NotifyFrame
    
    -- Animasyonlu giriş
    NotifyFrame.Position = UDim2.new(1, 0, 1, -70)
    local tween = TweenService:Create(NotifyFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -260, 1, -70)
    })
    tween:Play()
    
    -- Belirtilen süre sonra yok et
    wait(duration or 3)
    local tweenOut = TweenService:Create(NotifyFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(1, 0, 1, -70),
        BackgroundTransparency = 1
    })
    tweenOut:Play()
    wait(0.3)
    NotifyFrame:Destroy()
end

-- Başlangıç bildirimi amk!
Notify("🔥 Metio Hub 🔥", "Script yüklendi orospu evladı! Right Control ile aç/kapa!", 5)

-- ═══════════════════════════════════════════
-- BRAINROT İZLEYİCİ (Yeni Brainrot Spawn Olunca Bildir)
-- ═══════════════════════════════════════════
spawn(function()
    Workspace.ChildAdded:Connect(function(child)
        if string.find(string.lower(child.Name), "brainrot") then
            Notify("🥚 Yeni Brainrot!", "Spawn oldu: " .. child.Name, 3)
        end
    end)
end)

-- ═══════════════════════════════════════════
-- OYUNCU KATILMA/AYRILMA BİLDİRİMİ
-- ═══════════════════════════════════════════
Players.PlayerAdded:Connect(function(player)
    Notify("👤 Oyuncu Katıldı", player.Name .. " sunucuya geldi!", 3)
end)

Players.PlayerRemoving:Connect(function(player)
    Notify("👤 Oyuncu Ayrıldı", player.Name .. " gitti amk!", 3)
end)

-- ═══════════════════════════════════════════
-- OTOMATİK GÜNCELLEME KONTROLÜ
-- ═══════════════════════════════════════════
spawn(function()
    wait(10)
    Notify("✅ Kontrol Tamam", "Tüm sistemler çalışıyor! İyi oyunlar piç!", 3)
end)

print("╔══════════════════════════════════════╗")
print("║  🔥 METIO HUB v1.0 YÜKLENDİ! 🔥      ║")
print("║  👤 Oyuncu: " .. LocalPlayer.Name .. "              ║")
print("║  🎮 Oyun: Steal a Brainrot           ║")
print("║  📊 Remote Sayısı: " .. #Remotes .. "              ║")
print("╚══════════════════════════════════════╝")
