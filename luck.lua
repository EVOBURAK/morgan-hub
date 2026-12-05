--[[
    🔥 METIO HUB v1.1 - DELTA EDITION 🔥
    🔥 Steal a Brainrot - Delta Executor Uyumlu 🔥
    🔥 Mobil + PC Destekli Amk! 🔥
]]

-- Delta uyumlu service'ler amk!
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ═══════════════════════════════════════════
-- DELTA UYUMLULUK KONTROLÜ AMK!
-- ═══════════════════════════════════════════
local isDelta = true -- Delta kullanıyorsun orospu evladı!
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- Delta'da olmayabilecek fonksiyonlar için güvenli wrapper'lar
local function SafeFireTouchInterest(part1, part2, toggle)
    if firetouchinterest then
        pcall(function()
            firetouchinterest(part1, part2, toggle)
        end)
    elseif part1 and part2 then
        -- Fallback: CFrame ile dokun
        pcall(function()
            local oldCFrame = part1.CFrame
            part1.CFrame = part2.CFrame
            wait(0.1)
            part1.CFrame = oldCFrame
        end)
    end
end

local function SafeSetClipboard(text)
    if setclipboard then
        pcall(function()
            setclipboard(text)
        end)
    end
end

local function SafeHttpGet(url)
    if syn and syn.request then
        return syn.request({Url = url, Method = "GET"}).Body
    elseif http_request then
        return http_request({Url = url, Method = "GET"}).Body
    elseif request then
        return request({Url = url, Method = "GET"}).Body
    else
        return game:HttpGet(url)
    end
end

-- ═══════════════════════════════════════════
-- DEĞİŞKENLER
-- ═══════════════════════════════════════════
local MetioHub = {}
MetioHub.Settings = {
    AutoSteal = false,
    AutoCollect = false,
    AutoSell = false,
    SpeedHack = false,
    JumpHack = false,
    NoClip = false,
    Fly = false,
    ESP = false,
    AntiAFK = true,
    AutoSpawn = false,
    AutoLock = false,
    WalkSpeed = 100,
    JumpPower = 150,
    StealDelay = 0.1,
    SpawnBrainrot = "Best",
    SpawnAmount = 10,
    SpawnDelay = 3,
    FarmMode = "Aggressive",
    TargetPlayer = nil,
    SelectedBrainrot = "All",
    GodMode = false,
    AutoRejoin = false,
}

-- ═══════════════════════════════════════════
-- REMOTE'LARI BUL
-- ═══════════════════════════════════════════
local Remotes = {}
local BrainrotRemote = nil
local SellRemote = nil
local SpawnRemote = nil
local StealRemote = nil

local function ScanRemotes()
    Remotes = {}
    local allRemoteNames = {}
    
    -- ReplicatedStorage'ı tara
    for _, v in pairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            table.insert(Remotes, v)
            table.insert(allRemoteNames, v.Name)
        end
    end
    
    -- Workspace'i tara
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            table.insert(Remotes, v)
            table.insert(allRemoteNames, v.Name)
        end
    end
    
    -- Remote'ları isimlerine göre ayır
    for _, remote in pairs(Remotes) do
        local name = string.lower(remote.Name)
        
        if string.find(name, "steal") or string.find(name, "brainrot") then
            if not StealRemote then StealRemote = remote end
        end
        
        if string.find(name, "sell") or string.find(name, "cash") or string.find(name, "money") then
            if not SellRemote then SellRemote = remote end
        end
        
        if string.find(name, "spawn") or string.find(name, "buy") or string.find(name, "purchase") then
            if not SpawnRemote then SpawnRemote = remote end
        end
    end
    
    -- Genel brainrot remote'u
    if not BrainrotRemote then
        for _, remote in pairs(Remotes) do
            local name = string.lower(remote.Name)
            if string.find(name, "brainrot") or string.find(name, "take") or string.find(name, "collect") then
                BrainrotRemote = remote
                break
            end
        end
    end
    
    -- Hiçbiri bulunamazsa ilk remote'u kullan
    if not BrainrotRemote and #Remotes > 0 then
        BrainrotRemote = Remotes[1]
    end
    if not StealRemote then StealRemote = BrainrotRemote end
    if not SellRemote then SellRemote = BrainrotRemote end
    if not SpawnRemote then SpawnRemote = BrainrotRemote end
    
    return allRemoteNames
end

local RemoteNames = ScanRemotes()

-- ═══════════════════════════════════════════
-- DELTA UYUMLU GUI SİSTEMİ
-- ═══════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MetioHubDelta_" .. tostring(math.random(1000, 9999))
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Mobil için boyutları ayarla
local guiWidth = isMobile and 400 or 550
local guiHeight = isMobile and 320 or 400

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, guiWidth, 0, guiHeight)
MainFrame.Position = UDim2.new(0.5, -guiWidth/2, 0.5, -guiHeight/2)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner_Main = Instance.new("UICorner")
UICorner_Main.CornerRadius = UDim.new(0, 12)
UICorner_Main.Parent = MainFrame

local UIStroke_Main = Instance.new("UIStroke")
UIStroke_Main.Color = Color3.fromRGB(255, 0, 85)
UIStroke_Main.Thickness = 2
UIStroke_Main.Parent = MainFrame

-- Gradient efekti
local UIGradient_Main = Instance.new("UIGradient")
UIGradient_Main.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 20))
}
UIGradient_Main.Parent = MainFrame

-- Başlık
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 45)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local UICorner_Title = Instance.new("UICorner")
UICorner_Title.CornerRadius = UDim.new(0, 12)
UICorner_Title.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -70, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🔥 METIO HUB - DELTA EDITION 🔥"
TitleText.TextColor3 = Color3.fromRGB(255, 0, 85)
TitleText.TextSize = isMobile and 14 or 16
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- Minimize butonu (mobilde önemli amk!)
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.Position = UDim2.new(1, -70, 0, 7)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
MinimizeButton.Text = "—"
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.TextSize = 14
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Parent = TitleBar

local UICorner_Min = Instance.new("UICorner")
UICorner_Min.CornerRadius = UDim.new(0, 6)
UICorner_Min.Parent = MinimizeButton

-- Kapat butonu
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 7)
CloseButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 14
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar

local UICorner_Close = Instance.new("UICorner")
UICorner_Close.CornerRadius = UDim.new(0, 6)
UICorner_Close.Parent = CloseButton

-- Minimize/Open fonksiyonları
local isMinimized = false
local ContentHolder = nil

MinimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainFrame.Size = UDim2.new(0, guiWidth, 0, 45)
        ContentHolder.Visible = false
        MinimizeButton.Text = "+"
    else
        MainFrame.Size = UDim2.new(0, guiWidth, 0, guiHeight)
        ContentHolder.Visible = true
        MinimizeButton.Text = "—"
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- ═══════════════════════════════════════════
-- SEKME SİSTEMİ
-- ═══════════════════════════════════════════
ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, 0, 1, -45)
ContentHolder.Position = UDim2.new(0, 0, 0, 45)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame

-- Tab butonları için üst bar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -10, 0, 35)
TabBar.Position = UDim2.new(0, 5, 0, 5)
TabBar.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
TabBar.BorderSizePixel = 0
TabBar.Parent = ContentHolder

local UICorner_TabBar = Instance.new("UICorner")
UICorner_TabBar.CornerRadius = UDim.new(0, 8)
UICorner_TabBar.Parent = TabBar

local ScrollingTabs = Instance.new("ScrollingFrame")
ScrollingTabs.Size = UDim2.new(1, -10, 1, -10)
ScrollingTabs.Position = UDim2.new(0, 5, 0, 5)
ScrollingTabs.BackgroundTransparency = 1
ScrollingTabs.ScrollBarThickness = 3
ScrollingTabs.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollingTabs.AutomaticCanvasSize = Enum.AutomaticSize.X
ScrollingTabs.Parent = TabBar

local UIListLayout_Tabs = Instance.new("UIListLayout")
UIListLayout_Tabs.FillDirection = Enum.FillDirection.Horizontal
UIListLayout_Tabs.Padding = UDim.new(0, 5)
UIListLayout_Tabs.Parent = ScrollingTabs

-- İçerik alanı
local ContentArea = Instance.new("ScrollingFrame")
ContentArea.Size = UDim2.new(1, -10, 1, -50)
ContentArea.Position = UDim2.new(0, 5, 0, 48)
ContentArea.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
ContentArea.BorderSizePixel = 0
ContentArea.ScrollBarThickness = 4
ContentArea.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentArea.Parent = ContentHolder

local UICorner_Content = Instance.new("UICorner")
UICorner_Content.CornerRadius = UDim.new(0, 8)
UICorner_Content.Parent = ContentArea

-- ═══════════════════════════════════════════
-- GUI ELEMENT OLUŞTURMA FONKSİYONLARI
-- ═══════════════════════════════════════════
local AllTabs = {}
local AllContent = {}

local function CreateTab(Name, Icon)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = Name
    TabButton.Size = UDim2.new(0, isMobile and 80 or 100, 1, 0)
    TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    TabButton.Text = (Icon or "") .. " " .. Name
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = isMobile and 10 or 12
    TabButton.Font = Enum.Font.Gotham
    TabButton.Parent = ScrollingTabs
    
    local UICorner_TabBtn = Instance.new("UICorner")
    UICorner_TabBtn.CornerRadius = UDim.new(0, 6)
    UICorner_TabBtn.Parent = TabButton
    
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Name = Name .. "_Content"
    ContentFrame.Size = UDim2.new(1, -10, 0, 0)
    ContentFrame.Position = UDim2.new(0, 5, 0, 5)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.AutomaticSize = Enum.AutomaticSize.Y
    ContentFrame.Visible = false
    ContentFrame.Parent = ContentArea
    
    local UIListLayout_Content = Instance.new("UIListLayout")
    UIListLayout_Content.Padding = UDim.new(0, 8)
    UIListLayout_Content.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout_Content.Parent = ContentFrame
    
    AllTabs[Name] = TabButton
    AllContent[Name] = ContentFrame
    
    TabButton.MouseButton1Click:Connect(function()
        for _, content in pairs(AllContent) do
            content.Visible = false
        end
        for _, tab in pairs(AllTabs) do
            tab.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        end
        ContentFrame.Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(255, 0, 85)
    end)
    
    return ContentFrame
end

-- Toggle oluşturma
local function CreateToggle(parent, Text, Default, Callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(1, 0, 0, 40)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    ToggleFrame.BorderSizePixel = 0
    ToggleFrame.Parent = parent
    
    local UICorner_Toggle = Instance.new("UICorner")
    UICorner_Toggle.CornerRadius = UDim.new(0, 8)
    UICorner_Toggle.Parent = ToggleFrame
    
    local ToggleLabel = Instance.new("TextLabel")
    ToggleLabel.Size = UDim2.new(1, -70, 1, 0)
    ToggleLabel.Position = UDim2.new(0, 12, 0, 0)
    ToggleLabel.BackgroundTransparency = 1
    ToggleLabel.Text = Text
    ToggleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    ToggleLabel.TextSize = isMobile and 11 or 13
    ToggleLabel.Font = Enum.Font.Gotham
    ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    ToggleLabel.Parent = ToggleFrame
    
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(0, 45, 0, 22)
    ToggleButton.Position = UDim2.new(1, -55, 0.5, -11)
    ToggleButton.BackgroundColor3 = Default and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(50, 50, 55)
    ToggleButton.Text = Default and "ON" or "OFF"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.TextSize = 10
    ToggleButton.Font = Enum.Font.GothamBold
    ToggleButton.Parent = ToggleFrame
    
    local UICorner_ToggleBtn = Instance.new("UICorner")
    UICorner_ToggleBtn.CornerRadius = UDim.new(0, 6)
    UICorner_ToggleBtn.Parent = ToggleButton
    
    local isEnabled = Default or false
    
    ToggleButton.MouseButton1Click:Connect(function()
        isEnabled = not isEnabled
        ToggleButton.Text = isEnabled and "ON" or "OFF"
        ToggleButton.BackgroundColor3 = isEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(50, 50, 55)
        if Callback then
            Callback(isEnabled)
        end
    end)
    
    return ToggleFrame
end

-- Button oluşturma
local function CreateButton(parent, Text, Callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 40)
    Btn.BackgroundColor3 = Color3.fromRGB(255, 0, 85)
    Btn.Text = Text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = isMobile and 12 or 14
    Btn.Font = Enum.Font.GothamBold
    Btn.Parent = parent
    
    local UICorner_Btn = Instance.new("UICorner")
    UICorner_Btn.CornerRadius = UDim.new(0, 8)
    UICorner_Btn.Parent = Btn
    
    Btn.MouseButton1Click:Connect(function()
        if Callback then Callback() end
    end)
    
    return Btn
end

-- Dropdown oluşturma (Delta uyumlu basit versiyon)
local function CreateDropdown(parent, Text, Options, Callback)
    local DropFrame = Instance.new("Frame")
    DropFrame.Size = UDim2.new(1, 0, 0, 40)
    DropFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    DropFrame.BorderSizePixel = 0
    DropFrame.Parent = parent
    
    local UICorner_Drop = Instance.new("UICorner")
    UICorner_Drop.CornerRadius = UDim.new(0, 8)
    UICorner_Drop.Parent = DropFrame
    
    local DropLabel = Instance.new("TextLabel")
    DropLabel.Size = UDim2.new(1, -20, 1, 0)
    DropLabel.Position = UDim2.new(0, 12, 0, 0)
    DropLabel.BackgroundTransparency = 1
    DropLabel.Text = Text .. ": " .. Options[1]
    DropLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    DropLabel.TextSize = isMobile and 10 or 12
    DropLabel.Font = Enum.Font.Gotham
    DropLabel.TextXAlignment = Enum.TextXAlignment.Left
    DropLabel.Parent = DropFrame
    
    local DropBtn = Instance.new("TextButton")
    DropBtn.Size = UDim2.new(0, 30, 0, 30)
    DropBtn.Position = UDim2.new(1, -35, 0.5, -15)
    DropBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    DropBtn.Text = "▼"
    DropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DropBtn.TextSize = 12
    DropBtn.Font = Enum.Font.GothamBold
    DropBtn.Parent = DropFrame
    
    local UICorner_DropBtn = Instance.new("UICorner")
    UICorner_DropBtn.CornerRadius = UDim.new(0, 6)
    UICorner_DropBtn.Parent = DropBtn
    
    local currentOption = Options[1]
    
    DropBtn.MouseButton1Click:Connect(function()
        -- Mevcut indeksi bul
        local currentIndex = 1
        for i, opt in pairs(Options) do
            if opt == currentOption then
                currentIndex = i
                break
            end
        end
        
        -- Sonraki seçeneğe geç
        currentIndex = currentIndex % #Options + 1
        currentOption = Options[currentIndex]
        DropLabel.Text = Text .. ": " .. currentOption
        
        if Callback then Callback(currentOption) end
    end)
    
    return DropFrame
end

-- Slider (Basit Delta uyumlu - +/- butonları)
local function CreateSlider(parent, Text, Min, Max, Default, Step, Callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(1, 0, 0, 45)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    SliderFrame.BorderSizePixel = 0
    SliderFrame.Parent = parent
    
    local UICorner_Slider = Instance.new("UICorner")
    UICorner_Slider.CornerRadius = UDim.new(0, 8)
    UICorner_Slider.Parent = SliderFrame
    
    local SliderLabel = Instance.new("TextLabel")
    SliderLabel.Size = UDim2.new(1, -100, 1, 0)
    SliderLabel.Position = UDim2.new(0, 12, 0, 0)
    SliderLabel.BackgroundTransparency = 1
    SliderLabel.Text = Text .. ": " .. tostring(Default)
    SliderLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    SliderLabel.TextSize = isMobile and 10 or 12
    SliderLabel.Font = Enum.Font.Gotham
    SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    SliderLabel.Parent = SliderFrame
    
    local currentValue = Default
    
    local MinusBtn = Instance.new("TextButton")
    MinusBtn.Size = UDim2.new(0, 35, 0, 30)
    MinusBtn.Position = UDim2.new(1, -80, 0.5, -15)
    MinusBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    MinusBtn.Text = "−"
    MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinusBtn.TextSize = 16
    MinusBtn.Font = Enum.Font.GothamBold
    MinusBtn.Parent = SliderFrame
    
    local UICorner_Minus = Instance.new("UICorner")
    UICorner_Minus.CornerRadius = UDim.new(0, 6)
    UICorner_Minus.Parent = MinusBtn
    
    local PlusBtn = Instance.new("TextButton")
    PlusBtn.Size = UDim2.new(0, 35, 0, 30)
    PlusBtn.Position = UDim2.new(1, -40, 0.5, -15)
    PlusBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    PlusBtn.Text = "+"
    PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    PlusBtn.TextSize = 16
    PlusBtn.Font = Enum.Font.GothamBold
    PlusBtn.Parent = SliderFrame
    
    local UICorner_Plus = Instance.new("UICorner")
    UICorner_Plus.CornerRadius = UDim.new(0, 6)
    UICorner_Plus.Parent = PlusBtn
    
    MinusBtn.MouseButton1Click:Connect(function()
        currentValue = math.max(Min, currentValue - Step)
        SliderLabel.Text = Text .. ": " .. tostring(currentValue)
        if Callback then Callback(currentValue) end
    end)
    
    PlusBtn.MouseButton1Click:Connect(function()
        currentValue = math.min(Max, currentValue + Step)
        SliderLabel.Text = Text .. ": " .. tostring(currentValue)
        if Callback then Callback(currentValue) end
    end)
    
    return SliderFrame
end

-- Label oluşturma
local function CreateLabel(parent, Text)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 25)
    Label.BackgroundTransparency = 1
    Label.Text = Text
    Label.TextColor3 = Color3.fromRGB(150, 150, 160)
    Label.TextSize = isMobile and 10 or 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = parent
    return Label
end

-- ═══════════════════════════════════════════
-- SEKMELERİ OLUŞTUR
-- ═══════════════════════════════════════════

-- 1. ANA SEKME
local MainTab = CreateTab("Ana", "🏠")

CreateLabel(MainTab, "── BRAINROT ÇALMA ──")

CreateToggle(MainTab, "🔥 Auto Steal Brainrot", false, function(state)
    MetioHub.Settings.AutoSteal = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSteal do
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer then
                        -- Oyuncunun brainrot'larını bul
                        for _, obj in pairs(Workspace:GetChildren()) do
                            if string.find(string.lower(obj.Name), string.lower(player.Name)) then
                                for _, brainrot in pairs(obj:GetChildren()) do
                                    if string.find(string.lower(brainrot.Name), "brainrot") then
                                        pcall(function()
                                            StealRemote:FireServer("StealBrainrot", {
                                                Target = player.Name,
                                                BrainrotId = brainrot.Name,
                                                Player = LocalPlayer
                                            })
                                        end)
                                        wait(MetioHub.Settings.StealDelay)
                                    end
                                end
                            end
                        end
                    end
                end
                wait(0.2)
            end
        end)
    end
end)

CreateToggle(MainTab, "💰 Auto Collect", false, function(state)
    MetioHub.Settings.AutoCollect = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoCollect do
                for _, obj in pairs(Workspace:GetChildren()) do
                    if string.find(string.lower(obj.Name), "brainrot") then
                        local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                        if part and LocalPlayer.Character then
                            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrp then
                                hrp.CFrame = part.CFrame + Vector3.new(0, 3, 0)
                                wait(0.05)
                                SafeFireTouchInterest(hrp, part, 0)
                                wait(0.05)
                                SafeFireTouchInterest(hrp, part, 1)
                            end
                        end
                    end
                end
                wait(0.5)
            end
        end)
    end
end)

CreateToggle(MainTab, "💵 Auto Sell", false, function(state)
    MetioHub.Settings.AutoSell = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSell do
                pcall(function()
                    SellRemote:FireServer("SellAllBrainrots", {Player = LocalPlayer})
                end)
                wait(2)
            end
        end)
    end
end)

CreateLabel(MainTab, "── HAREKET ──")

CreateToggle(MainTab, "🏃 Speed Hack", false, function(state)
    MetioHub.Settings.SpeedHack = state
    if state then
        spawn(function()
            while MetioHub.Settings.SpeedHack do
                pcall(function()
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("Humanoid") then
                        char.Humanoid.WalkSpeed = MetioHub.Settings.WalkSpeed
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

CreateToggle(MainTab, "🦘 Jump Hack", false, function(state)
    MetioHub.Settings.JumpHack = state
    if state then
        spawn(function()
            while MetioHub.Settings.JumpHack do
                pcall(function()
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("Humanoid") then
                        char.Humanoid.JumpPower = MetioHub.Settings.JumpPower
                        char.Humanoid.UseJumpPower = true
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

CreateToggle(MainTab, "👻 No Clip", false, function(state)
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
    else
        pcall(function()
            for _, part in pairs(LocalPlayer.Character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end)
    end
end)

CreateToggle(MainTab, "🚁 Fly (WASD + Space/Shift)", false, function(state)
    MetioHub.Settings.Fly = state
    if state then
        spawn(function()
            local speed = 60
            while MetioHub.Settings.Fly do
                pcall(function()
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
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
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
            end
        end)
    end
end)

CreateLabel(MainTab, "── AYARLAR ──")

CreateSlider(MainTab, "Hız", 16, 500, 100, 10, function(value)
    MetioHub.Settings.WalkSpeed = value
end)

CreateSlider(MainTab, "Zıplama", 50, 1000, 150, 25, function(value)
    MetioHub.Settings.JumpPower = value
end)

CreateSlider(MainTab, "Çalma Gecikmesi", 1, 50, 5, 1, function(value)
    MetioHub.Settings.StealDelay = value / 10
end)

-- 2. SPAWN SEKMESİ
local SpawnTab = CreateTab("Spawn", "🥚")

CreateLabel(SpawnTab, "── BRAINROT SPAWNLAMA ──")

CreateToggle(SpawnTab, "🥚 Auto Spawn Brainrot", false, function(state)
    MetioHub.Settings.AutoSpawn = state
    if state then
        spawn(function()
            while MetioHub.Settings.AutoSpawn do
                pcall(function()
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        SpawnRemote:FireServer("SpawnBrainrot", {
                            Type = MetioHub.Settings.SpawnBrainrot,
                            Amount = MetioHub.Settings.SpawnAmount,
                            Player = LocalPlayer,
                            Position = hrp.Position
                        })
                    end
                end)
                wait(MetioHub.Settings.SpawnDelay)
            end
        end)
    end
end)

CreateDropdown(SpawnTab, "Rarity", {
    "Best", "Legendary", "Mythic", "Godly", 
    "Secret", "Epic", "Rare", "Common", "All"
}, function(option)
    MetioHub.Settings.SpawnBrainrot = option
end)

CreateSlider(SpawnTab, "Spawn Miktarı", 1, 50, 10, 1, function(value)
    MetioHub.Settings.SpawnAmount = value
end)

CreateSlider(SpawnTab, "Spawn Gecikmesi (sn)", 1, 30, 5, 1, function(value)
    MetioHub.Settings.SpawnDelay = value
end)

CreateButton(SpawnTab, "💥 TÜM RARITYLERI SPAWNLA!", function()
    local rarities = {"Common", "Rare", "Epic", "Legendary", "Mythic", "Godly", "Secret", "Best"}
    for _, rarity in pairs(rarities) do
        pcall(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for i = 1, 3 do
                    SpawnRemote:FireServer("SpawnBrainrot", {
                        Type = rarity,
                        Amount = 3,
                        Player = LocalPlayer,
                        Position = hrp.Position
                    })
                end
            end
        end)
        wait(0.3)
    end
end)

CreateButton(SpawnTab, "🔥 50 BRAINROT BIRDEN!", function()
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            for i = 1, 50 do
                SpawnRemote:FireServer("SpawnBrainrot", {
                    Type = "Best",
                    Amount = 1,
                    Player = LocalPlayer,
                    Position = hrp.Position + Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
                })
            end
        end
    end)
end)

-- 3. GÖRÜNÜM SEKMESİ
local VisualTab = CreateTab("Görünüm", "👁️")

CreateToggle(VisualTab, "👁️ Player ESP", false, function(state)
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
                            Billboard.StudsOffset = Vector3.new(0, 3, 0)
                            Billboard.AlwaysOnTop = true
                            Billboard.Parent = head
                            
                            local NameLabel = Instance.new("TextLabel")
                            NameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                            NameLabel.BackgroundTransparency = 1
                            NameLabel.Text = player.Name
                            NameLabel.TextColor3 = Color3.fromRGB(255, 0, 85)
                            NameLabel.TextSize = 14
                            NameLabel.Font = Enum.Font.GothamBold
                            NameLabel.TextStrokeTransparency = 0
                            NameLabel.Parent = Billboard
                            
                            local DistLabel = Instance.new("TextLabel")
                            DistLabel.Size = UDim2.new(1, 0, 0.5, 0)
                            DistLabel.Position = UDim2.new(0, 0, 0.5, 0)
                            DistLabel.BackgroundTransparency = 1
                            DistLabel.Text = "0m"
                            DistLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                            DistLabel.TextSize = 12
                            DistLabel.Font = Enum.Font.Gotham
                            DistLabel.TextStrokeTransparency = 0
                            DistLabel.Parent = Billboard
                            
                            spawn(function()
                                while Billboard.Parent do
                                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                        local dist = (LocalPlayer.Character.HumanoidRootPart.Position - head.Position).Magnitude
                                        DistLabel.Text = math.floor(dist) .. "m"
                                    end
                                    wait(0.2)
                                end
                            end)
                        end
                    end
                end
                wait(1)
            end
            -- ESP'leri temizle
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

CreateToggle(VisualTab, "🌈 Rainbow Character", false, function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    local char = LocalPlayer.Character
                    if char then
                        for _, part in pairs(char:GetChildren()) do
                            if part:IsA("BasePart") then
                                part.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
                            end
                        end
                    end
                end)
                wait(0.05)
            end
        end)
    else
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "Head" then
                        part.Color = Color3.fromRGB(204, 204, 204)
                    end
                end
            end
        end)
    end
end)

CreateToggle(VisualTab, "☀️ Full Bright (Gündüz Modu)", false, function(state)
    if state then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogEnd = 10000
        Lighting.GlobalShadows = true
        Lighting.Ambient = Color3.fromRGB(0, 0, 0)
    end
end)

-- 4. TELEPORT SEKMESİ
local TeleportTab = CreateTab("Işınlan", "⚡")

local function TeleportTo(obj)
    if obj and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local pos = obj:FindFirstChildWhichIsA("BasePart") or obj
        if pos then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(pos.Position + Vector3.new(0, 10, 0))
        end
    end
end

CreateButton(TeleportTab, "🏠 Base'ime Git", function()
    local base = nil
    for _, obj in pairs(Workspace:GetChildren()) do
        local name = string.lower(obj.Name)
        if string.find(name, string.lower(LocalPlayer.Name)) then
            base = obj
            break
        end
    end
    if base then TeleportTo(base) end
end)

CreateButton(TeleportTab, "🥚 Spawn Alanına Git", function()
    local spawnArea = nil
    for _, obj in pairs(Workspace:GetChildren()) do
        local name = string.lower(obj.Name)
        if string.find(name, "spawn") or string.find(name, "conveyor") then
            spawnArea = obj
            break
        end
    end
    if spawnArea then TeleportTo(spawnArea) end
end)

CreateButton(TeleportTab, "💰 Satış Alanına Git", function()
    local sellArea = nil
    for _, obj in pairs(Workspace:GetChildren()) do
        local name = string.lower(obj.Name)
        if string.find(name, "sell") or string.find(name, "shop") or string.find(name, "cash") then
            sellArea = obj
            break
        end
    end
    if sellArea then TeleportTo(sellArea) end
end)

CreateButton(TeleportTab, "👤 En Yakın Oyuncuya Git", function()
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

CreateButton(TeleportTab, "🌀 Rastgele Yere Işınlan", function()
    pcall(function()
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(
            math.random(-500, 500),
            50,
            math.random(-500, 500)
        )
    end)
end)

-- 5. OYUNCULAR SEKMESİ
local PlayerTab = CreateTab("Oyuncular", "👥")

CreateButton(PlayerTab, "🔥 TÜM Brainrotları Çal!", function()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            pcall(function()
                StealRemote:FireServer("StealAllBrainrots", {
                    Target = player.Name,
                    Player = LocalPlayer
                })
            end)
            wait(0.2)
        end
    end
end)

CreateButton(PlayerTab, "🎯 En Yakın Oyuncunun Brainrotlarını Çal", function()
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
    if nearest then
        pcall(function()
            StealRemote:FireServer("StealAllBrainrots", {
                Target = nearest.Name,
                Player = LocalPlayer
            })
        end)
    end
end)

CreateToggle(PlayerTab, "🔄 Auto Target En Yakın", false, function(state)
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

-- 6. FARM SEKMESİ
local FarmTab = CreateTab("Farm", "🚜")

CreateDropdown(FarmTab, "Farm Modu", {
    "Aggressive", "Passive", "Smart", "Turbo"
}, function(option)
    MetioHub.Settings.FarmMode = option
end)

CreateToggle(FarmTab, "🚜 Auto Farm", false, function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    local mode = MetioHub.Settings.FarmMode
                    local maxDist = 999999
                    if mode == "Passive" then maxDist = 50 end
                    if mode == "Smart" then maxDist = 200 end
                    
                    for _, obj in pairs(Workspace:GetChildren()) do
                        if string.find(string.lower(obj.Name), "brainrot") then
                            local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                            if part and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                local dist = (LocalPlayer.Character.HumanoidRootPart.Position - part.Position).Magnitude
                                if dist < maxDist then
                                    LocalPlayer.Character.HumanoidRootPart.CFrame = part.CFrame + Vector3.new(0, 3, 0)
                                    if mode ~= "Turbo" then
                                        wait(0.1)
                                    end
                                    SafeFireTouchInterest(LocalPlayer.Character.HumanoidRootPart, part, 0)
                                    if mode ~= "Turbo" then
                                        wait(0.1)
                                    end
                                    SafeFireTouchInterest(LocalPlayer.Character.HumanoidRootPart, part, 1)
                                end
                            end
                        end
                    end
                end)
                wait(mode == "Turbo" and 0.05 or 0.5)
            end
        end)
    end
end)

CreateToggle(FarmTab, "💰 Auto Cash Farm", false, function(state)
    if state then
        spawn(function()
            while state do
                pcall(function()
                    SellRemote:FireServer("SellAllBrainrots", {Player = LocalPlayer})
                    wait(1)
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        SpawnRemote:FireServer("SpawnBrainrot", {
                            Type = "Best",
                            Amount = 5,
                            Player = LocalPlayer,
                            Position = hrp.Position
                        })
                    end
                end)
                wait(2)
            end
        end)
    end
end)

-- 7. SUNUCU SEKMESİ
local ServerTab = CreateTab("Sunucu", "🌐")

CreateButton(ServerTab, "🔄 Server Hop", function()
    pcall(function()
        TeleportService:Teleport(game.PlaceId)
    end)
end)

CreateButton(ServerTab, "🔁 Rejoin", function()
    pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end)

CreateToggle(ServerTab, "⏰ Anti-AFK", true, function(state)
    MetioHub.Settings.AntiAFK = state
    if state then
        LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

-- 8. DİĞER SEKMESİ
local MiscTab = CreateTab("Diğer", "⚙️")

CreateButton(MiscTab, "📋 Remote'ları Göster (Console)", function()
    local info = "📊 METIO HUB - REMOTE LISTESI 📊\n\n"
    info = info .. "Toplam Remote: " .. #Remotes .. "\n\n"
    for i, name in pairs(RemoteNames) do
        if i <= 50 then
            info = info .. i .. ". " .. name .. "\n"
        end
    end
    print(info)
    SafeSetClipboard(info)
end)

CreateButton(MiscTab, "🎮 Oyun Bilgisi", function()
    local info = "🎮 OYUN BİLGİSİ 🎮\n"
    info = info .. "Oyun: " .. game.Name .. "\n"
    info = info .. "Place ID: " .. game.PlaceId .. "\n"
    info = info .. "Job ID: " .. game.JobId .. "\n"
    info = info .. "Oyuncu: " .. #Players:GetPlayers() .. "\n"
    print(info)
end)

CreateButton(MiscTab, "🧹 Tüm GUI'leri Kapat (Metio Hariç)", function()
    for _, gui in pairs(PlayerGui:GetChildren()) do
        if gui ~= ScreenGui and gui:IsA("ScreenGui") then
            gui:Destroy()
        end
    end
end)

CreateButton(MiscTab, "📊 FPS Göster", function()
    local FPSLabel = Instance.new("TextLabel")
    FPSLabel.Size = UDim2.new(0, 100, 0, 30)
    FPSLabel.Position = UDim2.new(0, 10, 0, 10)
    FPSLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    FPSLabel.BackgroundTransparency = 0.5
    FPSLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    FPSLabel.TextSize = 14
    FPSLabel.Font = Enum.Font.GothamBold
    FPSLabel.Text = "FPS: 0"
    FPSLabel.Parent = ScreenGui
    
    spawn(function()
        while FPSLabel.Parent do
            FPSLabel.Text = "FPS: " .. math.floor(1 / RunService.RenderStepped:Wait())
            wait(0.5)
        end
    end)
end)

-- 9. BİLGİ SEKMESİ
local InfoTab = CreateTab("Bilgi", "ℹ️")

local InfoText = Instance.new("TextLabel")
InfoText.Size = UDim2.new(1, 0, 0, 300)
InfoText.BackgroundTransparency = 1
InfoText.Text = [[
🔥 METIO HUB - DELTA EDITION 🔥
━━━━━━━━━━━━━━━━━━━━━━━━

📱 Executor: Delta
🎮 Oyun: Steal a Brainrot
👤 Yapımcı: Metio
📅 Sürüm: 1.1.0

📋 KULLANIM:
1. Delta'yı aç
2. Steal a Brainrot oyununa gir
3. Bu script'i yapıştır
4. Execute'a bas
5. GUI otomatik açılır

⚠️ NOTLAR:
- Bu script remote'ları otomatik bulur
- Oyun güncellenirse remote isimleri değişebilir
- Çalışmazsa "Diğer > Remote'ları Göster" ile kontrol et
- Ban riski vardır, dikkatli kullan

💡 İPUÇLARI:
- Minimize butonu ile GUI'yi küçültebilirsin
- Sekmeler arasında geçiş yapabilirsin
- Slider'ları + ve - butonları ile ayarla
]]
InfoText.TextColor3 = Color3.fromRGB(200, 200, 200)
InfoText.TextSize = isMobile and 10 or 12
InfoText.Font = Enum.Font.Gotham
InfoText.TextXAlignment = Enum.TextXAlignment.Left
InfoText.TextYAlignment = Enum.TextYAlignment.Top
InfoText.Parent = InfoTab

-- ═══════════════════════════════════════════
-- BİLDİRİM SİSTEMİ
-- ═══════════════════════════════════════════
local function Notify(title, text, duration)
    local NotifyFrame = Instance.new("Frame")
    NotifyFrame.Size = UDim2.new(0, 220, 0, 55)
    NotifyFrame.Position = UDim2.new(1, -230, 0, 50)
    NotifyFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    NotifyFrame.BorderSizePixel = 0
    NotifyFrame.Parent = ScreenGui
    
    local UICorner_N = Instance.new("UICorner")
    UICorner_N.CornerRadius = UDim.new(0, 8)
    UICorner_N.Parent = NotifyFrame
    
    local UIStroke_N = Instance.new("UIStroke")
    UIStroke_N.Color = Color3.fromRGB(255, 0, 85)
    UIStroke_N.Thickness = 2
    UIStroke_N.Parent = NotifyFrame
    
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -10, 0, 22)
    TitleLabel.Position = UDim2.new(0, 5, 0, 5)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 0, 85)
    TitleLabel.TextSize = 13
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Parent = NotifyFrame
    
    local BodyLabel = Instance.new("TextLabel")
    BodyLabel.Size = UDim2.new(1, -10, 0, 22)
    BodyLabel.Position = UDim2.new(0, 5, 0, 28)
    BodyLabel.BackgroundTransparency = 1
    BodyLabel.Text = text
    BodyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    BodyLabel.TextSize = 11
    BodyLabel.Font = Enum.Font.Gotham
    BodyLabel.TextWrapped = true
    BodyLabel.Parent = NotifyFrame
    
    -- Tween ile giriş
    NotifyFrame.Position = UDim2.new(1, 0, 0, 50)
    local tween = TweenService:Create(NotifyFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -230, 0, 50)
    })
    tween:Play()
    
    -- Süre sonra yok et
    task.delay(duration or 3, function()
        local tweenOut = TweenService:Create(NotifyFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 0, 0, 50),
            BackgroundTransparency = 1
        })
        tweenOut:Play()
        wait(0.3)
        if NotifyFrame then NotifyFrame:Destroy() end
    end)
end

-- ═══════════════════════════════════════════
-- ANTI-AFK (Sürekli aktif)
-- ═══════════════════════════════════════════
spawn(function()
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- ═══════════════════════════════════════════
-- YENI BRAINROT BILDIRIMI
-- ═══════════════════════════════════════════
spawn(function()
    Workspace.ChildAdded:Connect(function(child)
        if string.find(string.lower(child.Name), "brainrot") then
            Notify("🥚 Yeni Brainrot!", child.Name, 3)
        end
    end)
end)

-- Oyuncu katılma/ayrılma bildirimi
spawn(function()
    Players.PlayerAdded:Connect(function(player)
        Notify("👤 Katıldı", player.Name, 2)
    end)
    
    Players.PlayerRemoving:Connect(function(player)
        Notify("👤 Ayrıldı", player.Name, 2)
    end)
end)

-- ═══════════════════════════════════════════
-- KARAKTER YENIDEN DOGARSA GUI'YI KORU
-- ═══════════════════════════════════════════
LocalPlayer.CharacterAdded:Connect(function()
    wait(1)
    -- GUI zaten korunuyor (ResetOnSpawn = false)
    -- Speed ve Jump hack'i yeniden uygula
    if MetioHub.Settings.SpeedHack then
        pcall(function()
            LocalPlayer.Character:WaitForChild("Humanoid").WalkSpeed = MetioHub.Settings.WalkSpeed
        end)
    end
    if MetioHub.Settings.JumpHack then
        pcall(function()
            LocalPlayer.Character:WaitForChild("Humanoid").JumpPower = MetioHub.Settings.JumpPower
        end)
    end
end)

-- ═══════════════════════════════════════════
-- BAŞLANGIÇ BİLDİRİMİ
-- ═══════════════════════════════════════════
Notify("🔥 Metio Hub 🔥", "Delta Edition yüklendi! İyi oyunlar piç!", 5)

print("╔══════════════════════════════════════════╗")
print("║  🔥 METIO HUB v1.1 - DELTA EDITION 🔥   ║")
print("║  👤 Oyuncu: " .. LocalPlayer.Name .. (" "):rep(25 - #LocalPlayer.Name) .. "║")
print("║  🎮 Oyun: Steal a Brainrot               ║")
print("║  📊 Remote Sayısı: " .. #Remotes .. (" "):rep(20 - #tostring(#Remotes)) .. "║")
print("║  📱 Executor: Delta                      ║")
print("╚══════════════════════════════════════════╝")
