local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local MAX_SPEED = 995
local ACCELERATION = 20
local TURN_SPEED = 2
local RAY_DISTANCE = 10
local RAY_OFFSET = 5
local VEHICLE_SEARCH_RADIUS = 60
local LIFT = 2

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoDriveUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,360,0,220)
frame.Position = UDim2.new(0,50,0,50)
frame.BackgroundColor3 = Color3.fromRGB(10,10,30)
frame.BorderSizePixel = 0
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local function makeLabel(text,y,color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-16,0,20)
    lbl.Position = UDim2.new(0,8,0,y)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 16
    lbl.TextColor3 = color or Color3.fromRGB(255,255,255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = frame
    return lbl
end

local title = makeLabel("Auto Farm & Cash",8,Color3.fromRGB(200,200,255))
title.Font = Enum.Font.GothamBold
title.TextSize = 20

local playerLabel = makeLabel("Player: "..LocalPlayer.Name,40,Color3.fromRGB(180,255,180))
local timeLabel = makeLabel("Time: "..os.date("%X"),60,Color3.fromRGB(180,180,255))
local altitudeLabel = makeLabel("Altitude: 0",80,Color3.fromRGB(255,180,180))
local cashLabel = makeLabel("Cash: 0",110,Color3.fromRGB(255,255,100))

local activateBtn = Instance.new("TextButton")
activateBtn.Size = UDim2.new(0,140,0,34)
activateBtn.Position = UDim2.new(0,8,1,-46)
activateBtn.BackgroundColor3 = Color3.fromRGB(100,180,255)
activateBtn.Font = Enum.Font.GothamBold
activateBtn.TextSize = 16
activateBtn.Text = "Enable AutoDrive"
activateBtn.TextColor3 = Color3.fromRGB(20,20,20)
activateBtn.Parent = frame
Instance.new("UICorner",activateBtn).CornerRadius=UDim.new(0,6)

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0,140,0,34)
stopBtn.Position = UDim2.new(1,-148,1,-46)
stopBtn.BackgroundColor3 = Color3.fromRGB(220,100,100)
stopBtn.Font = Enum.Font.GothamBold
stopBtn.TextSize = 16
stopBtn.Text = "Stop"
stopBtn.TextColor3 = Color3.fromRGB(20,20,20)
stopBtn.Parent = frame
Instance.new("UICorner",stopBtn).CornerRadius=UDim.new(0,6)

task.spawn(function()
    while true do
        timeLabel.Text = "Time: "..os.date("%X")
        task.wait(1)
    end
end)

task.spawn(function()
    local leaderstats = LocalPlayer:WaitForChild("leaderstats",10)
    if not leaderstats then return end
    local cashValue = leaderstats:WaitForChild("Cash",10)
    if not cashValue then return end
    cashLabel.Text = "Cash: "..cashValue.Value
    cashValue.Changed:Connect(function(v)
        cashLabel.Text = "Cash: "..v
    end)
end)

local active=false
local primary,bv,bg
local speed=0

local function findVehicle()
    local root=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local best,dist=nil,9999
    for _,seat in ipairs(Workspace:GetDescendants()) do
        if seat:IsA("VehicleSeat") then
            local d=(seat.Position-root.Position).Magnitude
            if d<dist then best,dist=seat,d end
        end
    end
    return best
end

local function attach(part)
    if bv then bv:Destroy() end
    if bg then bg:Destroy() end
    bv=Instance.new("BodyVelocity")
    bv.MaxForce=Vector3.new(1e5,1e5,1e5)
    bv.P=4500
    bv.Parent=part
    bg=Instance.new("BodyGyro")
    bg.MaxTorque=Vector3.new(1e5,1e5,1e5)
    bg.P=3000
    bg.CFrame=part.CFrame
    bg.Parent=part
end

local function detach()
    if bv then bv:Destroy();bv=nil end
    if bg then bg:Destroy();bg=nil end
end

local function drive(dt)
    if not primary then return end
    local forward=primary.CFrame.LookVector
    speed=math.min(MAX_SPEED,speed+ACCELERATION*dt)
    bv.Velocity=forward*speed+Vector3.new(0,LIFT,0)
    bg.CFrame=primary.CFrame
    altitudeLabel.Text="Altitude: "..math.floor(primary.Position.Y)
end

activateBtn.MouseButton1Click:Connect(function()
    if active then return end
    active=true
    local veh=findVehicle()
    if veh then
        primary=veh
        attach(veh)
        local char=LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            pcall(function() veh:Sit(char.Humanoid) end)
        end
    end
end)

stopBtn.MouseButton1Click:Connect(function()
    active=false
    detach()
    primary=nil
    speed=0
end)

RunService.Heartbeat:Connect(function(dt)
    if active and primary then drive(dt) end
end)

LocalPlayer.CharacterRemoving:Connect(detach)

print("✅ AutoDrive + Cash Tracker Loaded!") 
