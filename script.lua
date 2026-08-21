script.lua
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

-- CONFIGURAÇÕES
local _G = {
    Aimbot = false, FOV = 150, ESP = false, Hitbox = false,
    HitboxSize = 15, Noclip = false, FullBright = false,
    Fly = false, Speed = 16, FPSBoost = false
}

local hue = 0
local menuOpen = false

-- INTERFACE
local gui = Instance.new("ScreenGui", player.PlayerGui)
gui.Name = "YurixFinalEdition"
gui.ResetOnSpawn = false

-- HUD FPS FAKE
local fpsLabel = Instance.new("TextLabel", gui)
fpsLabel.Size = UDim2.new(0, 100, 0, 30)
fpsLabel.Position = UDim2.new(0, 15, 0, 15)
fpsLabel.BackgroundTransparency = 1
fpsLabel.TextColor3 = Color3.new(1, 1, 1)
fpsLabel.Font = Enum.Font.Code
fpsLabel.TextSize = 18
fpsLabel.Visible = false

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromScale(0.35, 0.8)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Visible = false 
main.BackgroundTransparency = 0 -- CORREÇÃO: Mantido em 0 para não bugar ao abrir

-- FUNDO DO DRAGÃO KALI
local bgImage = Instance.new("ImageLabel", main)
bgImage.Size = UDim2.fromScale(1.4, 1.4)
bgImage.Position = UDim2.fromScale(0.5, 0.5)
bgImage.AnchorPoint = Vector2.new(0.5, 0.5)
bgImage.Image = "rbxassetid://8354316023"
bgImage.BackgroundTransparency = 1
bgImage.ImageTransparency = 0.7
bgImage.ZIndex = 0

task.spawn(function()
    while true do
        TweenService:Create(bgImage, TweenInfo.new(8, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(0.5, 0.4)}):Play()
        task.wait(8)
        TweenService:Create(bgImage, TweenInfo.new(8, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(0.5, 0.6)}):Play()
        task.wait(8)
    end
end)

local canvasGroup = Instance.new("CanvasGroup", main) 
canvasGroup.Size = UDim2.fromScale(1, 1)
canvasGroup.BackgroundTransparency = 1
canvasGroup.GroupTransparency = 1

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)
local stroke = Instance.new("UIStroke", main)
stroke.Thickness = 3; stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local bg = Instance.new("Frame", canvasGroup)
bg.Size = UDim2.fromScale(1, 1); bg.BackgroundTransparency = 1
local particles = {}
for i = 1, 20 do
    local p = Instance.new("Frame", bg)
    p.Size = UDim2.fromOffset(math.random(2,4), math.random(2,4))
    Instance.new("UICorner", p).CornerRadius = UDim.new(1,0)
    table.insert(particles, {obj = p, vel = Vector2.new(math.random(-10,10)/100, math.random(-10,10)/100), pos = Vector2.new(math.random(), math.random())})
end

local dragHandle = Instance.new("Frame", canvasGroup)
dragHandle.Size = UDim2.new(1, 0, 0, 70); dragHandle.BackgroundTransparency = 1; dragHandle.ZIndex = 10
local header = Instance.new("TextLabel", dragHandle)
header.Size = UDim2.fromScale(1, 1); header.Text = "Yurix Hub"; header.Font = Enum.Font.Antique
header.TextSize = 42; header.BackgroundTransparency = 1

local scroll = Instance.new("ScrollingFrame", canvasGroup)
scroll.Size = UDim2.new(1, -30, 1, -90); scroll.Position = UDim2.new(0, 15, 0, 80); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 0
Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 12)

-- LÓGICA FPS FAKE
task.spawn(function()
    while true do
        if _G.FPSBoost then
            local val = math.random(592, 605)
            if math.random(1, 10) > 8 then val = math.random(537, 560) end
            fpsLabel.Text = "FPS: " .. val
        end
        task.wait(0.1)
    end
end)

--==================================================
-- FUNÇÃO POTATO EXTREME
--==================================================
local function togglePotato(t)
    _G.FPSBoost = t
    fpsLabel.Visible = t
    if t then
        if setfpscap then setfpscap(999) end
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
            elseif v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
                v.TextureID = ""
            elseif v:IsA("DataModelMesh") then
                v.Offset = Vector3.new(0,0,0)
                v.Scale = Vector3.new(1,1,1)
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        settings().Rendering.QualityLevel = 1
    else
        if setfpscap then setfpscap(60) end
    end
end

--==================================================
-- SISTEMA DE ABERTURA CORRIGIDO (LETRA P)
--==================================================
local function toggleMenu()
    menuOpen = not menuOpen
    if menuOpen then
        main.Visible = true
        main.Size = UDim2.fromScale(0.1, 0.1)
        TweenService:Create(main, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromScale(0.35, 0.8)}):Play()
        TweenService:Create(canvasGroup, TweenInfo.new(0.4), {GroupTransparency = 0}):Play()
    else
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.fromScale(0.1, 0.1)}):Play()
        TweenService:Create(canvasGroup, TweenInfo.new(0.2), {GroupTransparency = 1}):Play()
        task.wait(0.4)
        if not menuOpen then main.Visible = false end
    end
end

local dragging, dragStart, startPos
dragHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = input.Position; startPos = main.Position end
end)
UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

--==================================================
-- COMPONENTES
--==================================================
local function createToggle(text, callback)
    local frame = Instance.new("Frame", scroll); frame.Size = UDim2.new(1, 0, 0, 40); frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30); frame.BackgroundTransparency = 0.5; Instance.new("UICorner", frame)
    local label = Instance.new("TextLabel", frame); label.Size = UDim2.new(0.7, 0, 1, 0); label.Position = UDim2.new(0, 10, 0, 0); label.Text = text; label.TextColor3 = Color3.new(1,1,1); label.Font = Enum.Font.GothamMedium; label.TextXAlignment = 0; label.BackgroundTransparency = 1
    local btn = Instance.new("TextButton", frame); btn.Size = UDim2.new(0, 45, 0, 22); btn.Position = UDim2.new(1, -55, 0.5, -11); btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45); btn.Text = ""; Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local k = Instance.new("Frame", btn); k.Size = UDim2.new(0, 16, 0, 16); k.Position = UDim2.new(0, 4, 0.5, -8); k.BackgroundColor3 = Color3.new(1,1,1); Instance.new("UICorner", k).CornerRadius = UDim.new(1, 0)
    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        TweenService:Create(k, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = active and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8)}):Play()
        TweenService:Create(frame, TweenInfo.new(0.3), {BackgroundColor3 = active and Color3.fromRGB(45, 0, 0) or Color3.fromRGB(25, 25, 30)}):Play()
        callback(active)
    end)
end

local function createSlider(text, min, max, default, callback)
    local frame = Instance.new("Frame", scroll); frame.Size = UDim2.new(1, 0, 0, 50); frame.BackgroundTransparency = 1
    local label = Instance.new("TextLabel", frame); label.Size = UDim2.new(1, 0, 0, 20); label.Text = text..": "..default; label.TextColor3 = Color3.new(0.8,0.8,0.8); label.Font = Enum.Font.Gotham; label.BackgroundTransparency = 1
    local bar = Instance.new("Frame", frame); bar.Size = UDim2.new(0.9, 0, 0, 5); bar.Position = UDim2.new(0.05, 0, 0.75, 0); bar.BackgroundColor3 = Color3.fromRGB(40,40,45); Instance.new("UICorner", bar)
    local fill = Instance.new("Frame", bar); fill.Size = UDim2.fromScale((default-min)/(max-min), 1); fill.BackgroundColor3 = Color3.new(1,0,0); Instance.new("UICorner", fill)
    local drag = false
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
    RS.RenderStepped:Connect(function()
        if drag then
            local p = math.clamp((UIS:GetMouseLocation().X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.fromScale(p, 1); local val = math.floor(min + (max - min) * p)
            label.Text = text .. ": " .. val; callback(val)
        end
    end)
end

-- BOTÕES (TODOS DO ORIGINAL)
createToggle("POTATO MODE FPS UNLOCKER", function(t) togglePotato(t) end)
createToggle("INVISIBILIDADE REAL", function(t) if t then loadstring(game:HttpGet('https://pastebin.com/raw/3Rnd9rHf'))() end end)
createToggle("VOAR (FLY)", function(t) _G.Fly = t end)
createToggle("AUTO-AIMBOT", function(t) _G.Aimbot = t end)
createSlider("RAIO DO FOV", 10, 800, 150, function(v) _G.FOV = v end)
createSlider("VELOCIDADE / FLY SPEED", 16, 350, 16, function(v) _G.Speed = v end)
createToggle("ESP BRILHANTE", function(t) _G.ESP = t end)
createToggle("HITBOX SUPREMA", function(t) _G.Hitbox = t end)
createSlider("TAMANHO HITBOX", 2, 70, 15, function(v) _G.HitboxSize = v end)
createToggle("NOCLIP (FANTASMA)", function(t) _G.Noclip = t end)
createToggle("FULLBRIGHT CORRIGIDO", function(t) _G.FullBright = t end)

-- LÓGICA DAS FUNÇÕES
local FOVCircle = Drawing.new("Circle"); FOVCircle.Thickness = 2; FOVCircle.Filled = false
local bodyVel, bodyGyro

RS.RenderStepped:Connect(function()
    hue = hue + 0.005; if hue > 1 then hue = 0 end
    local color = Color3.fromHSV(hue, 1, 1)
    stroke.Color = color; header.TextColor3 = color; fpsLabel.TextColor3 = color
    
    for _, d in pairs(particles) do
        d.pos = d.pos + d.vel
        if d.pos.X > 1 or d.pos.X < 0 then d.vel = Vector2.new(-d.vel.X, d.vel.Y) end
        if d.pos.Y > 1 or d.pos.Y < 0 then d.vel = Vector2.new(d.vel.X, -d.vel.Y) end
        d.obj.Position = UDim2.fromScale(d.pos.X, d.pos.Y); d.obj.BackgroundColor3 = color
    end

    if _G.Fly and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = player.Character.HumanoidRootPart
        if not hrp:FindFirstChild("YurixFlyVel") then
            bodyVel = Instance.new("BodyVelocity", hrp); bodyVel.Name = "YurixFlyVel"; bodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bodyGyro = Instance.new("BodyGyro", hrp); bodyGyro.Name = "YurixFlyGyro"; bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        end
        local moveDir = Vector3.new(0, 0, 0)
        if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
        bodyVel.Velocity = moveDir * _G.Speed; bodyGyro.CFrame = cam.CFrame
    elseif player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart:FindFirstChild("YurixFlyVel") then
        player.Character.HumanoidRootPart.YurixFlyVel:Destroy(); player.Character.HumanoidRootPart.YurixFlyGyro:Destroy()
    end

    FOVCircle.Visible = _G.Aimbot; FOVCircle.Radius = _G.FOV; FOVCircle.Color = color; FOVCircle.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    if _G.Aimbot then
        local target = nil; local dist = _G.FOV; local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character.Humanoid.Health > 0 then
                local pos, vis = cam:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                if vis then
                    local m = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if m < dist then dist = m; target = p.Character.HumanoidRootPart end
                end
            end
        end
        if target then cam.CFrame = CFrame.new(cam.CFrame.Position, target.Position) end
    end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            if _G.Hitbox then hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize); hrp.Transparency = 0.7; hrp.CanCollide = false
            else hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 0 end
            if _G.ESP then
                if not p.Character:FindFirstChild("YurixHighlight") then Instance.new("Highlight", p.Character).Name = "YurixHighlight" end
                p.Character.YurixHighlight.FillColor = color
            elseif p.Character:FindFirstChild("YurixHighlight") then p.Character.YurixHighlight:Destroy() end
        end
    end

    if _G.FullBright then Lighting.Ambient = Color3.new(1, 1, 1); Lighting.GlobalShadows = false end
    if _G.Noclip and player.Character then for _, v in pairs(player.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
    if not _G.Fly and player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed = _G.Speed end
end)

UIS.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.P then toggleMenu() end end)
