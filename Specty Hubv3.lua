--// SPECTY HUB COMPLETO FINAL

local player = game.Players.LocalPlayer
local vim = game:GetService("VirtualInputManager")

-- ================= INVISÍVEL =================
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Mohamedguguu/invisible-V1-BY-MU/main/Maincode"))()
end)

-- ================= UI =================
local gui = Instance.new("ScreenGui", game.CoreGui)

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 200, 0, 110)
frame.Position = UDim2.new(0.5, -100, 0.5, -55)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Active = true
frame.Draggable = true

local btn = Instance.new("TextButton", frame)
btn.Size = UDim2.new(1,0,0.5,0)
btn.Text = "Auto E: OFF"

local hide = Instance.new("TextButton", frame)
hide.Size = UDim2.new(1,0,0.5,0)
hide.Position = UDim2.new(0,0,0.5,0)
hide.Text = "Ocultar"

local open = Instance.new("TextButton", gui)
open.Size = UDim2.new(0,100,0,40)
open.Position = UDim2.new(0,10,0,10)
open.Text = "Abrir"
open.Visible = false

-- NOTIF
local notif = Instance.new("TextLabel", gui)
notif.Size = UDim2.new(0.3,0,0.1,0)
notif.Position = UDim2.new(0.35,0,0.1,0)
notif.BackgroundColor3 = Color3.fromRGB(150,0,0)
notif.TextColor3 = Color3.new(1,1,1)
notif.TextScaled = true
notif.Visible = false
notif.Text = "AIRDROP SPAWNOU!"

-- ================= VAR =================
local autoE = false
local jaProcessado = {}

-- ================= FUNÇÕES =================
local function getHRP()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:WaitForChild("HumanoidRootPart")
end

-- 🔥 pegar caixa azul
local function getCaixaAirdrop(obj)
    local menor = nil
    for _, v in pairs(obj:GetDescendants()) do
        if v:IsA("BasePart") and v.Size.Magnitude < 30 then
            if not menor or v.Size.Magnitude < menor.Size.Magnitude then
                menor = v
            end
        end
    end
    return menor
end

local function notificar()
    notif.Visible = true
    task.wait(2)
    notif.Visible = false
end

-- 🔥 LOOP TP RÁPIDO
local function loopTP(part)
    task.spawn(function()
        while part and part.Parent do
            local hrp = getHRP()
            if hrp then
                hrp.CFrame = part.CFrame + Vector3.new(0,3,0)
                hrp.Velocity = Vector3.new(0,0,0)
            end
            task.wait(0.05)
        end
    end)
end

-- 🔥 PROCESSAR AIRDROP
local function processar(obj)
    if jaProcessado[obj] then return end

    task.spawn(function()
        local part
        for i = 1,100 do
            part = getCaixaAirdrop(obj)
            if part then break end
            task.wait(0.1)
        end

        if part then
            jaProcessado[obj] = true
            notificar()
            loopTP(part)
        end
    end)
end

-- ================= AUTO E =================
task.spawn(function()
    while true do
        if autoE then
            vim:SendKeyEvent(true,"E",false,game)
            vim:SendKeyEvent(false,"E",false,game)
        end
        task.wait(0.05)
    end
end)

-- ================= BOTÕES =================
btn.MouseButton1Click:Connect(function()
    autoE = not autoE
    btn.Text = autoE and "Auto E: ON" or "Auto E: OFF"
end)

hide.MouseButton1Click:Connect(function()
    frame.Visible = false
    open.Visible = true
end)

open.MouseButton1Click:Connect(function()
    frame.Visible = true
    open.Visible = false
end)

-- ================= INSTANT INTERACT (COMPLETO) =================
local function aplicarInstant(v)
    v.HoldDuration = 0
    v.RequiresLineOfSight = false
end

-- aplicar nos já existentes
for _, v in pairs(workspace:GetDescendants()) do
    if v:IsA("ProximityPrompt") then
        aplicarInstant(v)
    end
end

-- novos prompts
workspace.DescendantAdded:Connect(function(v)
    if v:IsA("ProximityPrompt") then
        aplicarInstant(v)
    end
end)

-- 🔥 AUTO INTERACT (PERTO PRA NÃO BUGAR)
task.spawn(function()
    while true do
        local hrp = getHRP()

        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
                local dist = (hrp.Position - v.Parent.Position).Magnitude
                if dist < 10 then
                    fireproximityprompt(v)
                end
            end
        end

        task.wait(0.2)
    end
end)

-- ================= ANTI DANO =================
local function antiDano()
    local char = player.Character or player.CharacterAdded:Wait()
    local humanoid = char:WaitForChild("Humanoid")

    local max = humanoid.MaxHealth

    humanoid.HealthChanged:Connect(function()
        if humanoid.Health < max then
            humanoid.Health = max
        end
    end)
end

if player.Character then antiDano() end
player.CharacterAdded:Connect(function()
    task.wait(1)
    antiDano()
end)

-- ================= DETECTAR AIRDROP =================
workspace.DescendantAdded:Connect(function(obj)
    if obj.Name:lower() == "airdrop" then
        processar(obj)
    end
end)

for _, obj in pairs(workspace:GetDescendants()) do
    if obj.Name:lower() == "airdrop" then
        processar(obj)
    end
end
