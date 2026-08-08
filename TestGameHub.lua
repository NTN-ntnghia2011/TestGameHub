-- // TestGameHub - Core Engine v3
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // UI Library Setup (Expanded for Flight Controls)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TestGameHub"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.05, 0, 0.1, 0)
MainFrame.Size = UDim2.new(0, 220, 0, 360)
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Title.BorderSizePixel = 0
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Font = Enum.Font.GothamBold
Title.Text = "TestGameHub v3"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14

-- // Flight Control Panel (Hidden by default)
local FlightPanel = Instance.new("Frame")
FlightPanel.Name = "FlightPanel"
FlightPanel.Parent = ScreenGui
FlightPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
FlightPanel.BorderSizePixel = 0
FlightPanel.Position = UDim2.new(0.05, 230, 0.1, 0)
FlightPanel.Size = UDim2.new(0, 160, 0, 120)
FlightPanel.Visible = false
FlightPanel.Active = true
FlightPanel.Draggable = true

local FlightTitle = Instance.new("TextLabel")
FlightTitle.Parent = FlightPanel
FlightTitle.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FlightTitle.Size = UDim2.new(1, 0, 0, 25)
FlightTitle.Font = Enum.Font.GothamBold
FlightTitle.Text = "Flight Controls"
FlightTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
FlightTitle.TextSize = 12

local flightSpeedVal = 50
local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Parent = FlightPanel
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Position = UDim2.new(0, 10, 0, 35)
SpeedLabel.Size = UDim2.new(1, -20, 0, 20)
SpeedLabel.Font = Enum.Font.Gotham
SpeedLabel.Text = "Speed: " .. flightSpeedVal
SpeedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SpeedLabel.TextSize = 11

local function createFlightBtn(text, posX, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = FlightPanel
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.Position = UDim2.new(0, posX, 0, posY)
    btn.Size = UDim2.new(0, 65, 0, 25)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    btn.MouseButton1Click:Connect(callback)
end

createFlightBtn("Speed +", 10, 60, function()
    flightSpeedVal = math.clamp(flightSpeedVal + 10, 10, 300)
    SpeedLabel.Text = "Speed: " .. flightSpeedVal
end)

createFlightBtn("Speed -", 85, 60, function()
    flightSpeedVal = math.clamp(flightSpeedVal - 10, 10, 300)
    SpeedLabel.Text = "Speed: " .. flightSpeedVal
end)

-- // Feature States
local states = {
    flying = false,
    highJump = false,
    noClip = false,
    esp = false,
    speed = false,
    lagFix = false
}

-- // Utility Button Creator
local function createButton(name, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Btn"
    btn.Parent = MainFrame
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.BorderSizePixel = 0
    btn.Position = UDim2.new(0.05, 0, 0, posY)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.TextSize = 12

    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        btn.Text = name .. (active and ": ON" or ": OFF")
        btn.BackgroundColor3 = active and Color3.fromRGB(0, 120, 60) or Color3.fromRGB(45, 45, 45)
        callback(active)
    end)
    return btn
end

-- // 1. Speed Hack
createButton("Speed", 45, function(state)
    states.speed = state
    task.spawn(function()
        while states.speed and task.wait() do
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + char.Humanoid.MoveDirection * 1.5
            end
        end
    end)
end)

-- // 2. High Jump
createButton("High Jump", 85, function(state)
    states.highJump = state
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = states.highJump and 250 or 50
    end
end)

-- // 3. No-Clip
createButton("No-Clip", 125, function(state)
    states.noClip = state
end)

RunService.Stepped:Connect(function()
    if states.noClip then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- // 4. Advanced Flight with PlatformStand Fix
createButton("Flight", 165, function(state)
    states.flying = state
    FlightPanel.Visible = state
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end

    if states.flying then
        humanoid.PlatformStand = true

        local bv = Instance.new("BodyVelocity")
        bv.Name = "FlightVelocity"
        bv.Parent = hrp
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.new(0, 0, 0)

        local bg = Instance.new("BodyGyro")
        bg.Name = "FlightGyro"
        bg.Parent = hrp
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 10000

        task.spawn(function()
            while states.flying and task.wait() do
                bg.CFrame = Camera.CFrame
                local camCFrame = Camera.CFrame
                local moveDir = Vector3.new()
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end

                bv.Velocity = moveDir * flightSpeedVal
            end
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
            if humanoid then humanoid.PlatformStand = false end
        end)
    else
        if hrp:FindFirstChild("FlightVelocity") then hrp.FlightVelocity:Destroy() end
        if hrp:FindFirstChild("FlightGyro") then hrp.FlightGyro:Destroy() end
        if humanoid then humanoid.PlatformStand = false end
    end
end)

-- // 5. ESP
createButton("ESP", 205, function(state)
    states.esp = state
    task.spawn(function()
        while states.esp and task.wait(1) do
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                    if not player.Character.Head:FindFirstChild("AxiomESP") then
                        local blg = Instance.new("BillboardGui")
                        blg.Name = "AxiomESP"
                        blg.Parent = player.Character.Head
                        blg.Size = UDim2.new(0, 50, 0, 25)
                        blg.AlwaysOnTop = true

                        local txt = Instance.new("TextLabel")
                        txt.Parent = blg
                        txt.Size = UDim2.new(1, 0, 1, 0)
                        txt.BackgroundTransparency = 1
                        txt.Text = player.Name
                        txt.TextColor3 = Color3.fromRGB(255, 0, 0)
                        txt.TextSize = 10
                    end
                end
            end
        end
        if not states.esp then
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character and player.Character:FindFirstChild("Head") then
                    local esp = player.Character.Head:FindFirstChild("AxiomESP")
                    if esp then esp:Destroy() end
                end
            end
        end
    end)
end)

-- // 6. Real Lag Fix (Graphics, Textures, Particles Stripper)
createButton("Lag Fix", 245, function(state)
    states.lagFix = state
    if states.lagFix then
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 0
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
                obj.Enabled = false
            end
        end
    else
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        Lighting.GlobalShadows = true
    end
end)

-- // Toggle GUI Keybind (RightShift)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
        if not MainFrame.Visible then
            FlightPanel.Visible = false
        elseif states.flying then
            FlightPanel.Visible = true
        end
    end
end)
