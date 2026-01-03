local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // Configuration
local Config = {
    Esp = false,
    Hitbox = false,
    Aimbot = false,
    WallShot = false,
    Size = Vector3.new(12, 12, 12) -- Mobile hitboxes need to be bigger
}

-- // UI Creation
local ScreenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui.Name = "NikasMobileHub"
ScreenGui.ResetOnSpawn = false

-- --- 1. AWP FLOATING BUTTON ---
local AwpIcon = Instance.new("ImageButton", ScreenGui)
AwpIcon.Size = UDim2.new(0, 70, 0, 70) -- Bigger for thumbs
AwpIcon.Position = UDim2.new(0.05, 0, 0.4, 0)
AwpIcon.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
AwpIcon.Image = "rbxassetid://13115456108"
Instance.new("UICorner", AwpIcon).CornerRadius = UDim.new(1, 0)
local Stroke = Instance.new("UIStroke", AwpIcon)
Stroke.Thickness = 3
Stroke.Color = Color3.new(1, 1, 1)

-- --- 2. MAIN MENU ---
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 240, 0, 310)
Main.Position = UDim2.new(0.5, -120, 0.5, -155)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.Visible = false
Instance.new("UICorner", Main)

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Text = "NIKAS MOBILE V1"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18

-- Mobile Toggle Logic
AwpIcon.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- Button Builder
local function createBtn(text, y, configName)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0.9, 0, 0, 42)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.Text = text .. ": OFF"
    b.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamSemibold
    Instance.new("UICorner", b)
    
    b.MouseButton1Click:Connect(function()
        Config[configName] = not Config[configName]
        b.Text = text .. ": " .. (Config[configName] and "ON" or "OFF")
        b.BackgroundColor3 = Config[configName] and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(231, 76, 60)
    end)
end

createBtn("ESP", 60, "Esp")
createBtn("Hitbox", 110, "Hitbox")
createBtn("Auto Aim Lock", 160, "Aimbot") -- Tapping this will LOCK onto heads
createBtn("Wall Shot", 210, "WallShot")

-- // LOGIC FUNCTIONS
local function getClosest()
    local target, closest = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            local _, vis = Camera:WorldToViewportPoint(head.Position)
            if vis or Config.WallShot then
                local dist = (head.Position - Camera.CFrame.Position).Magnitude
                if dist < closest then
                    target = p
                    closest = dist
                end
            end
        end
    end
    return target
end

-- // MOBILE UPDATE LOOP
RunService.RenderStepped:Connect(function()
    -- Mobile Aimbot (Locked on when ON)
    if Config.Aimbot then
        local t = getClosest()
        if t and t.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Character.Head.Position)
        end
    end

    -- ESP & Hitbox Refresh
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Size = Config.Hitbox and Config.Size or Vector3.new(2, 2, 1)
                hrp.Transparency = Config.Hitbox and 0.6 or 1
            end
            
            local high = p.Character:FindFirstChild("HighMobile")
            if Config.Esp then
                if not high then
                    high = Instance.new("Highlight", p.Character)
                    high.Name = "HighMobile"
                    high.FillColor = Color3.fromRGB(255, 0, 0)
                end
            elseif high then
                high:Destroy()
            end
        end
    end
end)
