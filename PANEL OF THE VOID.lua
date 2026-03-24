local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- --- INTERFAZ PRINCIPAL ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PanelOfTheVoid"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 350)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.new(1, 1, 1)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.7, 0, 0, 30)
Title.Text = "  PANEL OF THE VOID"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "X"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.BackgroundColor3 = Color3.new(0,0,0)
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Parent = MainFrame

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Text = "-"
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -60, 0, 0)
MinimizeBtn.BackgroundColor3 = Color3.new(0,0,0)
MinimizeBtn.TextColor3 = Color3.new(1,1,1)
MinimizeBtn.Parent = MainFrame

local PlayerInput = Instance.new("TextBox")
PlayerInput.PlaceholderText = "Nombre del jugador..."
PlayerInput.Size = UDim2.new(0.8, 0, 0, 30)
PlayerInput.Position = UDim2.new(0.1, 0, 0.15, 0)
PlayerInput.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
PlayerInput.TextColor3 = Color3.new(1,1,1)
PlayerInput.Parent = MainFrame

-- --- FUNCIONALIDAD DE APOYO ---
local function GetPlayer(name)
    for _, p in pairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #name) == name:lower() then
            return p
        end
    end
end

local function CreateBtn(name, pos, callback)
    local btn = Instance.new("TextButton")
    btn.Text = name
    btn.Size = UDim2.new(0.8, 0, 0, 40)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.new(1, 1, 1)
    btn.TextColor3 = Color3.new(0, 0, 0)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 16
    btn.Parent = MainFrame
    btn.MouseButton1Click:Connect(function() callback(btn) end)
    return btn
end

-- --- BOTONES ---

-- 1. TP
CreateBtn("TP", UDim2.new(0.1, 0, 0.3, 0), function()
    local target = GetPlayer(PlayerInput.Text)
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
    end
end)

-- 2. VIEW
local viewing = false
CreateBtn("view: OFF", UDim2.new(0.1, 0, 0.45, 0), function(btn)
    viewing = not viewing
    if viewing then
        btn.Text = "view: ON"
        local target = GetPlayer(PlayerInput.Text)
        if target and target.Character and target.Character:FindFirstChild("Humanoid") then 
            Camera.CameraSubject = target.Character.Humanoid 
        end
    else
        btn.Text = "view: OFF"
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            Camera.CameraSubject = LocalPlayer.Character.Humanoid
        end
    end
end)

-- 3. SIT (Versión con Replicación de Física)
local sitting = false
local sitLoop
CreateBtn("SIT: OFF", UDim2.new(0.1, 0, 0.6, 0), function(btn)
    sitting = not sitting
    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myHum = myChar and myChar:FindFirstChild("Humanoid")

    if sitting then
        btn.Text = "SIT: ON"
        
        -- Usamos Stepped para forzar la posición física antes de cada cálculo del servidor
        sitLoop = RunService.Stepped:Connect(function()
            local target = GetPlayer(PlayerInput.Text)
            if target and target.Character and myChar then
                local tHrp = target.Character:FindFirstChild("HumanoidRootPart")
                if tHrp and myHrp and myHum then
                    myHum.Sit = true
                    -- Posición exacta: Detrás (1.2 studs) y girado 180°
                    myHrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, math.pi, 0)
                    
                    -- Limpieza de fuerzas para evitar que el servidor nos "empuje" lejos
                    myHrp.Velocity = Vector3.new(0,0,0)
                    myHrp.RotVelocity = Vector3.new(0,0,0)
                end
            end
        end)
    else
        btn.Text = "SIT: OFF"
        if sitLoop then 
            sitLoop:Disconnect() 
            sitLoop = nil 
        end
        if myHum then 
            myHum.Sit = false 
        end
    end
end)

-- 4. VOID (Walkfling con Auto-Stop)
local flinging = false
CreateBtn("VOID", UDim2.new(0.1, 0, 0.75, 0), function()
    if flinging then return end 
    
    local target = GetPlayer(PlayerInput.Text)
    local myChar = LocalPlayer.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    
    if target and target.Character and myHrp then
        local tChar = target.Character
        local tHum = tChar:FindFirstChild("Humanoid")
        local tHrp = tChar:FindFirstChild("HumanoidRootPart")
        
        if tHum and tHrp and tHum.Health > 0 then
            flinging = true
            local oldPos = myHrp.CFrame
            
            local bV = Instance.new("BodyAngularVelocity")
            bV.AngularVelocity = Vector3.new(0, 99999, 0)
            bV.MaxTorque = Vector3.new(0, math.huge, 0)
            bV.P = 1250
            bV.Parent = myHrp
            
            local flingLoop
            flingLoop = RunService.Heartbeat:Connect(function()
                if tHum and tHum.Health > 0 and tHrp and flinging then
                    myHrp.CFrame = tHrp.CFrame
                    myHrp.Velocity = Vector3.new(99, 99, 99) 
                else
                    flinging = false
                    bV:Destroy()
                    flingLoop:Disconnect()
                    myHrp.Velocity = Vector3.new(0, 0, 0)
                    myHrp.CFrame = oldPos
                end
            end)
            
            task.delay(10, function()
                if flinging then flinging = false end
            end)
        end
    end
end)

-- --- LÓGICA DE CONTROL ---
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local minimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, v in pairs(MainFrame:GetChildren()) do
        if v ~= Title and v ~= CloseBtn and v ~= MinimizeBtn then
            v.Visible = not minimized
        end
    end
    MainFrame.Size = minimized and UDim2.new(0, 300, 0, 30) or UDim2.new(0, 300, 0, 350)
end)
