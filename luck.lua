
-- NEXUS BRAINROT HUB
-- Client-side visual demo
-- GUI + Open/Close + Logo

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

pcall(function()
    CoreGui:FindFirstChild("NexusBrainrotHub"):Destroy()
end)

local gui = Instance.new("ScreenGui")
gui.Name = "NexusBrainrotHub"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(340, 390)
main.Position = UDim2.new(0.5, -170, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(15, 16, 21)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(190, 35, 50)
outline.Thickness = 1.5
outline.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 65)
header.BackgroundColor3 = Color3.fromRGB(25, 26, 33)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.fromOffset(45, 45)
logo.Position = UDim2.fromOffset(12, 10)
logo.BackgroundColor3 = Color3.fromRGB(175, 35, 48)
logo.Text = "N"
logo.TextColor3 = Color3.new(1, 1, 1)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 28
logo.Parent = header
Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(68, 10)
title.Size = UDim2.new(1, -115, 0, 25)
title.BackgroundTransparency = 1
title.Text = "NEXUS HUB"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Position = UDim2.fromOffset(68, 34)
sub.Size = UDim2.new(1, -115, 0, 17)
sub.BackgroundTransparency = 1
sub.Text = "BRAINROT SPAWNER DEMO"
sub.TextColor3 = Color3.fromRGB(220, 65, 75)
sub.Font = Enum.Font.GothamBold
sub.TextSize = 9
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = header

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

local selected = "Strawberry Elephant"

local names = {
    "Strawberry Elephant",
    "Dragon Cannelloni",
    "Nuclearo Dinossauro",
    "La Grande Combinasion",
    "Graipuss Medussi",
    "Tralaledon"
}

local info = Instance.new("TextLabel")
info.Position = UDim2.fromOffset(15, 85)
info.Size = UDim2.new(1, -30, 0, 25)
info.BackgroundTransparency = 1
info.Text = "SELECT BRAINROT"
info.TextColor3 = Color3.fromRGB(220, 220, 220)
info.Font = Enum.Font.GothamBold
info.TextSize = 12
info.TextXAlignment = Enum.TextXAlignment.Left
info.Parent = main

local dropdown = Instance.new("TextButton")
dropdown.Position = UDim2.fromOffset(15, 115)
dropdown.Size = UDim2.new(1, -30, 0, 40)
dropdown.BackgroundColor3 = Color3.fromRGB(35, 37, 45)
dropdown.Text = selected .. "  ▼"
dropdown.TextColor3 = Color3.new(1, 1, 1)
dropdown.Font = Enum.Font.Gotham
dropdown.TextSize = 12
dropdown.Parent = main
Instance.new("UICorner", dropdown).CornerRadius = UDim.new(0, 7)

local menu = Instance.new("Frame")
menu.Position = UDim2.fromOffset(15, 160)
menu.Size = UDim2.new(1, -30, 0, 0)
menu.BackgroundColor3 = Color3.fromRGB(29, 30, 38)
menu.ClipsDescendants = true
menu.Visible = false
menu.Parent = main
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 7)

local menuLayout = Instance.new("UIListLayout")
menuLayout.Parent = menu

for _, name in ipairs(names) do
    local option = Instance.new("TextButton")
    option.Size = UDim2.new(1, 0, 0, 32)
    option.BackgroundTransparency = 1
    option.Text = name
    option.TextColor3 = Color3.new(1, 1, 1)
    option.Font = Enum.Font.Gotham
    option.TextSize = 11
    option.Parent = menu

    option.MouseButton1Click:Connect(function()
        selected = name
        dropdown.Text = selected .. "  ▼"
        menu.Visible = false
        menu.Size = UDim2.new(1, -30, 0, 0)
    end)
end

dropdown.MouseButton1Click:Connect(function()
    menu.Visible = not menu.Visible
    menu.Size = menu.Visible
        and UDim2.new(1, -30, 0, 150)
        or UDim2.new(1, -30, 0, 0)
end)

local spawnButton = Instance.new("TextButton")
spawnButton.Position = UDim2.fromOffset(15, 215)
spawnButton.Size = UDim2.new(1, -30, 0, 45)
spawnButton.BackgroundColor3 = Color3.fromRGB(175, 35, 48)
spawnButton.Text = "SPAWN PREVIEW"
spawnButton.TextColor3 = Color3.new(1, 1, 1)
spawnButton.Font = Enum.Font.GothamBlack
spawnButton.TextSize = 13
spawnButton.Parent = main
Instance.new("UICorner", spawnButton).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(15, 275)
status.Size = UDim2.new(1, -30, 0, 45)
status.BackgroundColor3 = Color3.fromRGB(27, 29, 36)
status.Text = "Ready | Visual demo only"
status.TextColor3 = Color3.fromRGB(180, 185, 195)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = main
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

spawnButton.MouseButton1Click:Connect(function()
    status.Text = "Selected: " .. selected
    TweenService:Create(
        spawnButton,
        TweenInfo.new(0.12),
        {BackgroundColor3 = Color3.fromRGB(90, 145, 90)}
    ):Play()

    task.delay(0.4, function()
        if spawnButton.Parent then
            spawnButton.BackgroundColor3 = Color3.fromRGB(175, 35, 48)
        end
    end)
end)

-- Floating open button
local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(55, 55)
open.Position = UDim2.new(0, 20, 0.5, -27)
open.BackgroundColor3 = Color3.fromRGB(175, 35, 48)
open.Text = "N"
open.TextColor3 = Color3.new(1, 1, 1)
open.Font = Enum.Font.GothamBlack
open.TextSize = 27
open.Visible = false
open.Active = true
open.Draggable = true
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(0, 14)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    open.Visible = true
end)

open.MouseButton1Click:Connect(function()
    main.Visible = true
    open.Visible = false
end)
