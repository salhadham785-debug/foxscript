-- ==============================================================================
-- PROJECT: Fox Script - Ultimate Freecam & Teleport Hub
-- PLATFORM: Delta Executor / Roblox Lua (Luau)
-- DESCRIPTION: High-performance professional script with deep logic structure,
--              responsive UI, and zero-error architecture.
-- ==============================================================================

-- [1] SERVICES INITIALIZATION
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

-- [2] PLAYER & ENVIRONMENT VARIABLES
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera

-- Secure Character Setup function with error prevention
local function GetCharacterComponents()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
    local humanoid = character:WaitForChild("Humanoid", 5)
    return character, humanoidRootPart, humanoid
end

local Character, HumanoidRootPart, Humanoid = GetCharacterComponents()

-- [3] SCRIPT STATE CONFIGURATIONS
local ScriptState = {
    FreecamActive = false,
    CamPosition = CurrentCamera.CFrame.Position,
    CamAngles = Vector2.new(0, 0),
    CameraSpeed = 1.5,
    IsMinimized = false
}

-- [4] GUI CREATION & HIERARCHY SETUP
local FoxScreenGui = Instance.new("ScreenGui")
FoxScreenGui.Name = "FoxScriptMainGui"
FoxScreenGui.ResetOnSpawn = false

-- Safe Parent assignment for Delta Executor
if syn and syn.protect_gui then
    syn.protect_gui(FoxScreenGui)
    FoxScreenGui.Parent = CoreGui
elseif gethui then
    FoxScreenGui.Parent = gethui()
else
    FoxScreenGui.Parent = CoreGui
end

-- Main Application Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = FoxScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -115)
MainFrame.Size = UDim2.new(0, 320, 0, 230)

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Parent = MainFrame
MainStroke.Color = Color3.fromRGB(255, 110, 0)
MainStroke.Thickness = 1.5

-- [5] TOP BAR DESIGN & CONTROLS (+, -, X)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BorderSizePixel = 0

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 12)
TopBarCorner.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TopBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.Size = UDim2.new(0.5, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Fox Script Hub"
TitleLabel.TextColor3 = Color3.fromRGB(255, 130, 0)
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = TextXAlignment.Left

-- Function for Window Action Buttons (+, -, X)
local function CreateHeaderButton(text, color, posX)
    local btn = Instance.new("TextButton")
    btn.Parent = TopBar
    btn.BackgroundColor3 = color
    btn.Position = UDim2.new(1, posX, 0, 8)
    btn.Size = UDim2.new(0, 22, 0, 22)
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    return btn
end

local CloseButton = CreateHeaderButton("X", Color3.fromRGB(210, 50, 50), -30)
local MinimizeButton = CreateHeaderButton("-", Color3.fromRGB(180, 140, 40), -58)
local MaximizeButton = CreateHeaderButton("+", Color3.fromRGB(40, 160, 80), -86)

-- [6] CONTENT CONTAINER & FUNCTIONAL MODULES
local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Parent = MainFrame
ContentContainer.BackgroundTransparency = 1
ContentContainer.Position = UDim2.new(0, 0, 0, 45)
ContentContainer.Size = UDim2.new(1, 0, 1, -45)
ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 190)
ContentContainer.ScrollBarThickness = 3

-- Component Builder for Interactive Buttons
local function CreateFeatureButton(name, defaultText, posY, baseColor)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Parent = ContentContainer
    btn.BackgroundColor3 = baseColor
    btn.Position = UDim2.new(0.1, 0, 0, posY)
    btn.Size = UDim2.new(0.8, 0, 0, 48)
    btn.Font = Enum.Font.GothamBold
    btn.Text = defaultText
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Parent = btn
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.8
    
    return btn
end

local FreecamBtn = CreateFeatureButton("FreecamBtn", "تشغيل الفري كاميرا: [مغلق]", 15, Color3.fromRGB(35, 35, 50))
local GetToolBtn = CreateFeatureButton("GetToolBtn", "استلام الاداه", 75, Color3.fromRGB(0, 120, 200))

-- [7] UI WINDOW CONTROLLER LOGIC (+, -, X)
MinimizeButton.MouseButton1Click:Connect(function()
    if not ScriptState.IsMinimized then
        MainFrame:TweenSize(UDim2.new(0, 320, 0, 38), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
        ContentContainer.Visible = false
        ScriptState.IsMinimized = true
    end
end)

MaximizeButton.MouseButton1Click:Connect(function()
    if ScriptState.IsMinimized then
        MainFrame:TweenSize(UDim2.new(0, 320, 0, 230), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
        ContentContainer.Visible = true
        ScriptState.IsMinimized = false
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    if ScriptState.FreecamActive then
        CurrentCamera.CameraType = Enum.CameraType.Custom
        if HumanoidRootPart then HumanoidRootPart.Anchored = false end
    end
    FoxScreenGui:Destroy()
end)

-- [8] ADVANCED FREECAM LOGIC (Joystick integration & Complete Player Lock)
FreecamBtn.MouseButton1Click:Connect(function()
    ScriptState.FreecamActive = not ScriptState.FreecamActive
    
    -- Refresh character references dynamically
    _, HumanoidRootPart, Humanoid = GetCharacterComponents()
    
    if ScriptState.FreecamActive then
        FreecamBtn.Text = "تشغيل الفري كاميرا: [شغال]"
        FreecamBtn.BackgroundColor3 = Color3.fromRGB(220, 110, 0)
        
        if HumanoidRootPart then
            HumanoidRootPart.Anchored = true
        end
        
        ScriptState.CamPosition = CurrentCamera.CFrame.Position
        CurrentCamera.CameraType = Enum.CameraType.Scriptable
    else
        FreecamBtn.Text = "تشغيل الفري كاميرا: [مغلق]"
        FreecamBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        
        if HumanoidRootPart then
            HumanoidRootPart.Anchored = false
        end
        
        CurrentCamera.CameraType = Enum.CameraType.Custom
        if Humanoid then
            CurrentCamera.CameraSubject = Humanoid
        end
    end
end)

-- Render loop handling continuous mobile joystick movement for Freecam
RunService.RenderStepped:Connect(function(dt)
    if ScriptState.FreecamActive and Humanoid then
        local moveDirection = Humanoid.MoveDirection
        
        if moveDirection.Magnitude > 0 then
            local camCFrame = CurrentCamera.CFrame
            local displacement = (camCFrame.RightVector * moveDirection.X + camCFrame.LookVector * moveDirection.Z) * (ScriptState.CameraSpeed * 60 * dt)
            ScriptState.CamPosition = ScriptState.CamPosition + displacement
        end
        
        -- Smooth camera updates without shifting player location
        CurrentCamera.CFrame = CFrame.new(ScriptState.CamPosition) * CFrame.Angles(CurrentCamera.CFrame:ToEulerAnglesXYZ())
    end
end)

-- [9] TELEPORT TOOL LOGIC (Invisible backpack handler)
GetToolBtn.MouseButton1Click:Connect(function()
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer.CharacterAdded:Wait():WaitForChild("Backpack")
    
    if backpack then
        -- Check if tool already exists to avoid duplication
        if backpack:FindFirstChild("Fox TP Tool") or (Character and Character:FindFirstChild("Fox TP Tool")) then
            GetToolBtn.Text = "الأداة موجودة بالفعل!"
            task.wait(1.2)
            GetToolBtn.Text = "استلام الاداه"
            return
        end
        
        local tpTool = Instance.new("Tool")
        tpTool.Name = "Fox TP Tool"
        tpTool.RequiresHandle = false
        tpTool.TextureId = "rbxassetid://0" -- Invisible icon representation in inventory layout
        
        tpTool.Activated:Connect(function()
            local mouse = LocalPlayer:GetMouse()
            local targetHit = mouse.Hit
            
            _, HumanoidRootPart, _ = GetCharacterComponents()
            
            if targetHit and HumanoidRootPart then
                -- Perform instant smooth teleportation to target point
                HumanoidRootPart.CFrame = targetHit + Vector3.new(0, 3, 0)
            end
        end)
        
        tpTool.Parent = backpack
        GetToolBtn.Text = "تم استلام الأداة بنجاح!"
        task.wait(1.5)
        GetToolBtn.Text = "استلام الاداه"
    end
end)

-- Handle Character respawn mapping sync securely
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    HumanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
    Humanoid = newChar:WaitForChild("Humanoid")
    if ScriptState.FreecamActive then
        ScriptState.FreecamActive = false
        FreecamBtn.Text = "تشغيل الفري كاميرا: [مغلق]"
        FreecamBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        CurrentCamera.CameraType = Enum.CameraType.Custom
    end
end)
