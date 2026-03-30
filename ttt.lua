repeat wait() until game:IsLoaded()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- STATE
local espEnabled = false
local followEnabled = false
local speedEnabled = false

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)

-- NÚT MỞ MENU
local toggleBtn = Instance.new("TextButton", gui)
toggleBtn.Size = UDim2.new(0,50,0,50)
toggleBtn.Position = UDim2.new(0.05,0,0.5,0)
toggleBtn.Text = "≡"
toggleBtn.BackgroundColor3 = Color3.fromRGB(0,170,255)
toggleBtn.TextColor3 = Color3.new(1,1,1)

Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1,0)

-- MAIN
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,260,0,220)
main.Position = UDim2.new(0.3,0,0.3,0)
main.BackgroundColor3 = Color3.fromRGB(20,20,20)
main.Visible = true
main.Active = true
main.Draggable = true

Instance.new("UICorner", main).CornerRadius = UDim.new(0,14)

-- TITLE
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,0,0,40)
title.Text = "TTT HUB PRO"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.TextScaled = true

-- TOGGLE FUNCTION (SWITCH)
local function createSwitch(text, posY, callback)
    local holder = Instance.new("Frame", main)
    holder.Size = UDim2.new(0.85,0,0,40)
    holder.Position = UDim2.new(0.075,0,posY,0)
    holder.BackgroundTransparency = 1

    local label = Instance.new("TextLabel", holder)
    label.Size = UDim2.new(0.6,0,1,0)
    label.Text = text
    label.TextColor3 = Color3.new(1,1,1)
    label.BackgroundTransparency = 1

    local switch = Instance.new("Frame", holder)
    switch.Size = UDim2.new(0,50,0,24)
    switch.Position = UDim2.new(0.75,0,0.2,0)
    switch.BackgroundColor3 = Color3.fromRGB(50,50,50)

    Instance.new("UICorner", switch).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0,20,0,20)
    knob.Position = UDim2.new(0,2,0,2)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local state = false

    switch.InputBegan:Connect(function(input)
        if input.UserInputType.Name == "MouseButton1" then
            state = not state

            local goal = state and UDim2.new(1,-22,0,2) or UDim2.new(0,2,0,2)
            TweenService:Create(knob, TweenInfo.new(0.2), {Position = goal}):Play()

            switch.BackgroundColor3 = state and Color3.fromRGB(0,170,255) or Color3.fromRGB(50,50,50)

            callback(state)
        end
    end)
end

-- SWITCHES
createSwitch("ESP", 0.25, function(v)
    espEnabled = v
end)

createSwitch("FOLLOW", 0.45, function(v)
    followEnabled = v
end)

createSwitch("SPEED", 0.65, function(v)
    speedEnabled = v
end)

-- ẨN/HIỆN MENU
toggleBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- ESP
RunService.RenderStepped:Connect(function()
    if not espEnabled then return end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            if not p.Character:FindFirstChild("Highlight") then
                local h = Instance.new("Highlight")
                h.FillColor = Color3.fromRGB(0,255,0)
                h.Parent = p.Character
            end
        end
    end
end)

-- FOLLOW
function getClosest()
    local closest, dist = nil, math.huge
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (p.Character.HumanoidRootPart.Position - myChar.HumanoidRootPart.Position).Magnitude
            if d < dist then
                dist = d
                closest = p
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if not followEnabled then return end

    local target = getClosest()
    local myChar = LocalPlayer.Character

    if target and myChar and myChar:FindFirstChild("HumanoidRootPart") then
        local hrp = myChar.HumanoidRootPart
        local thrp = target.Character.HumanoidRootPart

        hrp.CFrame = hrp.CFrame:Lerp(thrp.CFrame * CFrame.new(0,0,3),0.15)
    end
end)

-- SPEED
RunService.RenderStepped:Connect(function()
    if speedEnabled then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = 22
        end
    end
end)
