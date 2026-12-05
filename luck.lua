
--[[
    NEXUS BRAINROT HUB v3
    Single LocalScript
    Local visual spawning only
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- Cleanup
pcall(function()
    CoreGui:FindFirstChild("NexusBrainrotV3"):Destroy()
end)

local gui = Instance.new("ScreenGui")
gui.Name = "NexusBrainrotV3"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = CoreGui

local selected = nil
local spawned = {}
local models = {}

-- Main window
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(360, 420)
main.Position = UDim2.new(0.5, -180, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local border = Instance.new("UIStroke", main)
border.Color = Color3.fromRGB(190, 40, 55)
border.Thickness = 1.5

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 65)
header.BackgroundColor3 = Color3.fromRGB(27, 28, 35)
header.BorderSizePixel = 0
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.fromOffset(43, 43)
logo.Position = UDim2.fromOffset(12, 10)
logo.BackgroundColor3 = Color3.fromRGB(180, 35, 48)
logo.Text = "N"
logo.TextColor3 = Color3.new(1, 1, 1)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 27
logo.Parent = header

Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(65, 9)
title.Size = UDim2.new(1, -120, 0, 27)
title.BackgroundTransparency = 1
title.Text = "NEXUS BRAINROT"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Position = UDim2.fromOffset(66, 35)
subtitle.Size = UDim2.new(1, -120, 0, 17)
subtitle.BackgroundTransparency = 1
subtitle.Text = "KEYLESS  •  LOCAL SPAWNER"
subtitle.TextColor3 = Color3.fromRGB(220, 65, 75)
subtitle.Font = Enum.Font.GothamBold
subtitle.TextSize = 9
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -40, 0, 17)
close.BackgroundColor3 = Color3.fromRGB(170, 35, 45)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 22
close.Parent = header

Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

-- Open button
local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(55, 55)
open.Position = UDim2.new(0, 20, 0.5, -27)
open.BackgroundColor3 = Color3.fromRGB(180, 35, 48)
open.Text = "N"
open.TextColor3 = Color3.new(1, 1, 1)
open.Font = Enum.Font.GothamBlack
open.TextSize = 27
open.Visible = false
open.Active = true
open.Draggable = true
open.Parent = gui

Instance.new("UICorner", open).CornerRadius = UDim.new(0, 13)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    open.Visible = true
end)

open.MouseButton1Click:Connect(function()
    main.Visible = true
    open.Visible = false
end)

-- Status
local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(15, 78)
status.Size = UDim2.new(1, -30, 0, 30)
status.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
status.Text = "Searching ReplicatedStorage..."
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = main

Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

-- Model selector
local label = Instance.new("TextLabel")
label.Position = UDim2.fromOffset(15, 120)
label.Size = UDim2.new(1, -30, 0, 22)
label.BackgroundTransparency = 1
label.Text = "AVAILABLE BRAINROTS"
label.TextColor3 = Color3.fromRGB(220, 65, 75)
label.Font = Enum.Font.GothamBold
label.TextSize = 12
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = main

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(15, 150)
list.Size = UDim2.new(1, -30, 0, 165)
list.BackgroundColor3 = Color3.fromRGB(24, 26, 33)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.Parent = main

Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = list

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingLeft = UDim.new(0, 6)
padding.PaddingRight = UDim.new(0, 6)
padding.Parent = list

local function refreshModels()
    models = {}

    local folder = ReplicatedStorage:FindFirstChild("Brainrots")

    if not folder then
        status.Text = "Brainrots folder not found"
        return
    end

    for _, obj in ipairs(folder:GetChildren()) do
        if obj:IsA("Model") then
            table.insert(models, obj)
        end
    end

    status.Text = #models .. " models found"

    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, model in ipairs(models) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -5, 0, 32)
        button.BackgroundColor3 = Color3.fromRGB(38, 40, 49)
        button.Text = model.Name
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.Gotham
        button.TextSize = 11
        button.Parent = list

        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)

        button.MouseButton1Click:Connect(function()
            selected = model
            status.Text = "Selected: " .. model.Name
        end)
    end

    list.CanvasSize = UDim2.fromOffset(0, #models * 37 + 12)
end

-- Spawn button
local spawnButton = Instance.new("TextButton")
spawnButton.Position = UDim2.fromOffset(15, 330)
spawnButton.Size = UDim2.new(1, -30, 0, 40)
spawnButton.BackgroundColor3 = Color3.fromRGB(180, 35, 48)
spawnButton.Text = "SPAWN LOCAL PREVIEW"
spawnButton.TextColor3 = Color3.new(1, 1, 1)
spawnButton.Font = Enum.Font.GothamBlack
spawnButton.TextSize = 12
spawnButton.Parent = main

Instance.new("UICorner", spawnButton).CornerRadius = UDim.new(0, 8)

local clearButton = Instance.new("TextButton")
clearButton.Position = UDim2.fromOffset(15, 377)
clearButton.Size = UDim2.new(1, -30, 0, 30)
clearButton.BackgroundColor3 = Color3.fromRGB(40, 42, 50)
clearButton.Text = "CLEAR LOCAL PREVIEWS"
clearButton.TextColor3 = Color3.new(1, 1, 1)
clearButton.Font = Enum.Font.GothamBold
clearButton.TextSize = 10
clearButton.Parent = main

Instance.new("UICorner", clearButton).CornerRadius = UDim.new(0, 7)

spawnButton.MouseButton1Click:Connect(function()
    if not selected then
        status.Text = "Select a Brainrot first!"
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        status.Text = "Character not found"
        return
    end

    local clone = selected:Clone()
    clone.Parent = workspace

    local position = root.Position + root.CFrame.LookVector * 10
    clone:PivotTo(CFrame.new(position))

    table.insert(spawned, clone)
    status.Text = "Local preview created: " .. selected.Name
end)

clearButton.MouseButton1Click:Connect(function()
    for _, model in ipairs(spawned) do
        if model and model.Parent then
            model:Destroy()
        end
    end

    table.clear(spawned)
    status.Text = "Local previews cleared"
end)

refreshModels()
