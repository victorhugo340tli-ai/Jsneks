-- Dex Hub Script for Roblox
-- Features: Draggable GUI, Toggle Icon, ESP with colors (Red, Green), Teleport to Click, Fly, Switches for toggles
-- Note: This script assumes it's run in a Roblox exploit environment that supports Lua execution.
-- ESP is basic box ESP on players. Colors: Red for enemies? But simplified to all players.
-- Teleport: Click to teleport (uses Mouse.Button1Down).
-- Fly: Basic fly toggle with WASD controls.
-- Info: Simple info text.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui  -- Use CoreGui for exploits
ScreenGui.Name = "DexHubGui"

-- Toggle Icon (small button to show/hide hub)
local ToggleIcon = Instance.new("Frame")
ToggleIcon.Size = UDim2.new(0, 50, 0, 50)
ToggleIcon.Position = UDim2.new(0.95, 0, 0.05, 0)
ToggleIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 0)  -- Yellow
ToggleIcon.BorderSizePixel = 0
ToggleIcon.Parent = ScreenGui

local IconText = Instance.new("TextLabel")
IconText.Size = UDim2.new(1, 0, 1, 0)
IconText.BackgroundTransparency = 1
IconText.Text = "Dex"
IconText.TextColor3 = Color3.fromRGB(0, 0, 0)
IconText.TextSize = 20
IconText.Font = Enum.Font.SourceSansBold
IconText.Parent = ToggleIcon

-- Main Hub Frame (smaller size: 300x200)
local HubFrame = Instance.new("Frame")
HubFrame.Size = UDim2.new(0, 300, 0, 200)
HubFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
HubFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
HubFrame.BorderSizePixel = 0
HubFrame.Visible = false
HubFrame.Parent = ScreenGui

-- Make Hub Draggable
local dragging = false
local dragInput, dragStart, startPos
HubFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = HubFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
HubFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        HubFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Sidebar (Yellow, left side, 80 width)
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 80, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = HubFrame

-- Sidebar Buttons
local function CreateSidebarButton(name, posY, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 0, 30)
    Button.Position = UDim2.new(0, 0, 0, posY)
    Button.BackgroundColor3 = Color3.fromRGB(200, 200, 0)
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(0, 0, 0)
    Button.TextSize = 14
    Button.Font = Enum.Font.SourceSans
    Button.Parent = Sidebar
    Button.MouseButton1Click:Connect(callback)
    return Button
end

-- Main Area (right side, larger, gray)
local MainArea = Instance.new("Frame")
MainArea.Size = UDim2.new(1, -80, 1, 0)
MainArea.Position = UDim2.new(0, 80, 0, 0)
MainArea.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
MainArea.BorderSizePixel = 0
MainArea.Parent = HubFrame

-- Clear Main Area Function
local function ClearMainArea()
    for _, child in ipairs(MainArea:GetChildren()) do
        child:Destroy()
    end
end

-- ESP Variables
local ESPEnabled = false
local ESPColorRed = false
local ESPColorGreen = false
local ESPConnections = {}

local function CreateESP(player)
    if player == LocalPlayer or not player.Character then return end
    local Box = Drawing.new("Square")
    Box.Thickness = 2
    Box.Filled = false
    Box.Transparency = 1
    table.insert(ESPConnections, RunService.RenderStepped:Connect(function()
        if ESPEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local Root = player.Character.HumanoidRootPart
            local _, OnScreen = workspace.CurrentCamera:WorldToViewportPoint(Root.Position)
            if OnScreen then
                local Size = (workspace.CurrentCamera:WorldToViewportPoint(Root.Position - Vector3.new(0, 3, 0)).Y - workspace.CurrentCamera:WorldToViewportPoint(Root.Position + Vector3.new(0, 3, 0)).Y) / 2
                Box.Size = Vector2.new(Size * 1.5, Size * 2.5)
                Box.Position = Vector2.new(workspace.CurrentCamera:WorldToViewportPoint(Root.Position + Vector3.new(0, 3, 0)).X - Box.Size.X / 2, workspace.CurrentCamera:WorldToViewportPoint(Root.Position + Vector3.new(0, 3, 0)).Y)
                Box.Visible = true
                if ESPColorRed then
                    Box.Color = Color3.fromRGB(255, 0, 0)
                elseif ESPColorGreen then
                    Box.Color = Color3.fromRGB(0, 255, 0)
                else
                    Box.Color = Color3.fromRGB(255, 255, 255)
                end
            else
                Box.Visible = false
            end
        else
            Box.Visible = false
        end
    end))
    table.insert(ESPConnections, Box)
end

local function ToggleESP(state)
    ESPEnabled = state
    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            CreateESP(player)
        end
        Players.PlayerAdded:Connect(CreateESP)
    else
        for _, conn in ipairs(ESPConnections) do
            if typeof(conn) == "Instance" then
                conn:Destroy()
            elseif typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            end
        end
        ESPConnections = {}
    end
end

-- Show ESP Page
local function ShowESPPage()
    ClearMainArea()
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundTransparency = 1
    Title.Text = "ESP Options"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 18
    Title.Parent = MainArea

    local function CreateSwitch(name, posY, callback)
        local SwitchFrame = Instance.new("Frame")
        SwitchFrame.Size = UDim2.new(1, 0, 0, 30)
        SwitchFrame.Position = UDim2.new(0, 0, 0, posY)
        SwitchFrame.BackgroundTransparency = 1
        SwitchFrame.Parent = MainArea

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.7, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = name
        Label.TextColor3 = Color3.fromRGB(255, 255, 255)
        Label.TextSize = 14
        Label.Parent = SwitchFrame

        local Switch = Instance.new("TextButton")
        Switch.Size = UDim2.new(0.3, 0, 1, 0)
        Switch.Position = UDim2.new(0.7, 0, 0, 0)
        Switch.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
        Switch.Text = "OFF"
        Switch.TextColor3 = Color3.fromRGB(255, 255, 255)
        Switch.TextSize = 14
        Switch.Parent = SwitchFrame

        local state = false
        Switch.MouseButton1Click:Connect(function()
            state = not state
            Switch.Text = state and "ON" or "OFF"
            Switch.BackgroundColor3 = state and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
            callback(state)
        end)
    end

    CreateSwitch("Enable ESP", 30, ToggleESP)
    CreateSwitch("Red Color", 60, function(state) ESPColorRed = state; ESPColorGreen = false end)
    CreateSwitch("Green Color", 90, function(state) ESPColorGreen = state; ESPColorRed = false end)
end

-- Functions Variables
local TeleportEnabled = false
local FlyEnabled = false
local FlySpeed = 50
local FlyConnection

local function ToggleTeleport(state)
    TeleportEnabled = state
    if state then
        Mouse.Button1Down:Connect(function()
            if TeleportEnabled then
                local Hit = Mouse.Hit
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Hit + Vector3.new(0, 5, 0)
                end
            end
        end)
    end
end

local function ToggleFly(state)
    FlyEnabled = state
    if state then
        local BodyVelocity = Instance.new("BodyVelocity")
        BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        BodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        BodyVelocity.Parent = LocalPlayer.Character.HumanoidRootPart

        local BodyGyro = Instance.new("BodyGyro")
        BodyGyro.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
        BodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        BodyGyro.Parent = LocalPlayer.Character.HumanoidRootPart

        FlyConnection = RunService.RenderStepped:Connect(function()
            if FlyEnabled then
                local MoveDirection = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then MoveDirection = MoveDirection + workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then MoveDirection = MoveDirection - workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then MoveDirection = MoveDirection - workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then MoveDirection = MoveDirection + workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then MoveDirection = MoveDirection + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then MoveDirection = MoveDirection - Vector3.new(0, 1, 0) end

                BodyVelocity.Velocity = MoveDirection * FlySpeed
                BodyGyro.CFrame = workspace.CurrentCamera.CFrame
            end
        end)
    else
        if FlyConnection then FlyConnection:Disconnect() end
        if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyVelocity") then LocalPlayer.Character.HumanoidRootPart.BodyVelocity:Destroy() end
        if LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyGyro") then LocalPlayer.Character.HumanoidRootPart.BodyGyro:Destroy() end
    end
end

-- Show Functions Page
local function ShowFunctionsPage()
    ClearMainArea()
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 30)
    Title.BackgroundTransparency = 1
    Title.Text = "Functions"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 18
    Title.Parent = MainArea

    local function CreateSwitch(name, posY, callback)
        local SwitchFrame = Instance.new("Frame")
        SwitchFrame.Size = UDim2.new(1, 0, 0, 30)
        SwitchFrame.Position = UDim2.new(0, 0, 0, posY)
        SwitchFrame.BackgroundTransparency = 1
        SwitchFrame.Parent = MainArea

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.7, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = name
        Label.TextColor3 = Color3.fromRGB(255, 255, 255)
        Label.TextSize = 14
        Label.Parent = SwitchFrame

        local Switch = Instance.new("TextButton")
        Switch.Size = UDim2.new(0.3, 0, 1, 0)
        Switch.Position = UDim2.new(0.7, 0, 0, 0)
        Switch.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
        Switch.Text = "OFF"
        Switch.TextColor3 = Color3.fromRGB(255, 255, 255)
        Switch.TextSize = 14
        Switch.Parent = SwitchFrame

        local state = false
        Switch.MouseButton1Click:Connect(function()
            state = not state
            Switch.Text = state and "ON" or "OFF"
            Switch.BackgroundColor3 = state and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
            callback(state)
        end)
    end

    CreateSwitch("Teleport to Click", 30, ToggleTeleport)
    CreateSwitch("Fly", 60, ToggleFly)
end

-- Show Info Page
local function ShowInfoPage()
    ClearMainArea()
    local InfoText = Instance.new("TextLabel")
    InfoText.Size = UDim2.new(1, 0, 1, 0)
    InfoText.BackgroundTransparency = 1
    InfoText.Text = "Dex Hub Info:\n- Created by Grok\n- Version 1.0\n- Use at your own risk\n- Enjoy cheating responsibly!"
    InfoText.TextColor3 = Color3.fromRGB(255, 255, 255)
    InfoText.TextSize = 14
    InfoText.TextWrapped = true
    InfoText.Parent = MainArea
end

-- Sidebar Buttons
CreateSidebarButton("ESP", 0, ShowESPPage)
CreateSidebarButton("Functions", 30, ShowFunctionsPage)
CreateSidebarButton("Info", 60, ShowInfoPage)

-- Toggle Hub Visibility
local hubVisible = false
ToggleIcon.MouseButton1Click:Connect(function()
    hubVisible = not hubVisible
    HubFrame.Visible = hubVisible
end)

-- Initial Show (optional, but hidden by default)
ShowESPPage()  -- Default page
