local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

-- Memastikan PlayerGui sudah siap
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
if not PlayerGui then
    warn("PlayerGui tidak ditemukan! Coba execute ulang.")
    return
end

-- ==========================================
-- [ KONFIGURASI UTAMA & STATUS ]
-- ==========================================
local ScriptSistemAktif = true -- Status Awal Aimbot/ESP (ON default)
local spinSpeed = 50
local spinning = false
local heartbeatConnection = nil

-- Hapus UI lama jika sebelumnya sudah pernah ter-execute agar tidak menumpuk di layar
if PlayerGui:FindFirstChild("BypassGui") then PlayerGui.BypassGui:Destroy() end
if PlayerGui:FindFirstChild("SpinbotGui") then PlayerGui.SpinbotGui:Destroy() end


-- ==========================================
-- 1. MEMBUAT GUI TOMBOL SYSTEM (AIMBOT & ESP)
-- ==========================================
local ScreenGuiSystem = Instance.new("ScreenGui")
local ToggleButtonSystem = Instance.new("TextButton")
local UICornerSystem = Instance.new("UICorner")

ScreenGuiSystem.Name = "BypassGui"
ScreenGuiSystem.ResetOnSpawn = false
ScreenGuiSystem.Parent = PlayerGui

ToggleButtonSystem.Name = "ToggleButton"
ToggleButtonSystem.Parent = ScreenGuiSystem
ToggleButtonSystem.Size = UDim2.new(0, 140, 0, 45)
ToggleButtonSystem.Position = UDim2.new(0.1, 0, 0.2, 0) -- Posisi kiri atas
ToggleButtonSystem.BackgroundColor3 = Color3.fromRGB(60, 220, 60) -- Hijau (ON)
ToggleButtonSystem.Text = "SYSTEM: ON"
ToggleButtonSystem.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButtonSystem.Font = Enum.Font.SourceSansBold
ToggleButtonSystem.TextSize = 16
ToggleButtonSystem.Active = true
ToggleButtonSystem.Draggable = true

UICornerSystem.CornerRadius = UDim.new(0, 8)
UICornerSystem.Parent = ToggleButtonSystem


-- ==========================================
-- 2. MEMBUAT GUI TOMBOL SPINBOT
-- ==========================================
local ScreenGuiSpin = Instance.new("ScreenGui")
local ToggleButtonSpin = Instance.new("TextButton")
local UICornerSpin = Instance.new("UICorner")

ScreenGuiSpin.Name = "SpinbotGui"
ScreenGuiSpin.ResetOnSpawn = false
ScreenGuiSpin.Parent = PlayerGui

ToggleButtonSpin.Name = "ToggleButton"
ToggleButtonSpin.Parent = ScreenGuiSpin
ToggleButtonSpin.Size = UDim2.new(0, 130, 0, 45)
ToggleButtonSpin.Position = UDim2.new(0.1, 0, 0.28, 0) -- Di bawah tombol system sedikit
ToggleButtonSpin.BackgroundColor3 = Color3.fromRGB(220, 60, 60) -- Merah (OFF)
ToggleButtonSpin.Text = "Spinbot: OFF"
ToggleButtonSpin.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButtonSpin.Font = Enum.Font.SourceSansBold
ToggleButtonSpin.TextSize = 16
ToggleButtonSpin.Active = true
ToggleButtonSpin.Draggable = true

UICornerSpin.CornerRadius = UDim.new(0, 8)
UICornerSpin.Parent = ToggleButtonSpin


-- ==========================================
-- 3. LOGIKA & FUNGSI UTAMA (HOLOGRAM & AIMBOT)
-- ==========================================
local function BersihkanESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("DeltaGlow") then
            p.Character.DeltaGlow:Destroy()
        end
    end
end

local function RefreshESP()
    if not ScriptSistemAktif then return end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            if not p.Character:FindFirstChild("DeltaGlow") then
                local Highlight = Instance.new("Highlight")
                Highlight.Name = "DeltaGlow"
                Highlight.FillColor = Color3.fromRGB(255, 0, 0)
                Highlight.FillTransparency = 0.4
                Highlight.Adornee = p.Character
                Highlight.Parent = p.Character
            end
        end
    end
end

ToggleButtonSystem.MouseButton1Click:Connect(function()
    ScriptSistemAktif = not ScriptSistemAktif
    if ScriptSistemAktif then
        ToggleButtonSystem.Text = "SYSTEM: ON"
        ToggleButtonSystem.BackgroundColor3 = Color3.fromRGB(60, 220, 60)
        RefreshESP()
    else
        ToggleButtonSystem.Text = "SYSTEM: OFF"
        ToggleButtonSystem.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
        BersihkanESP()
    end
end)

local function BeriHologram(player)
    if player ~= LocalPlayer then
        local function Pasang(character)
            task.wait(1)
            if character:FindFirstChild("DeltaGlow") then character.DeltaGlow:Destroy() end
            if ScriptSistemAktif then
                local Highlight = Instance.new("Highlight")
                Highlight.Name = "DeltaGlow"
                Highlight.FillColor = Color3.fromRGB(255, 0, 0)
                Highlight.FillTransparency = 0.4
                Highlight.Adornee = character
                Highlight.Parent = character
            end
        end
        if player.Character then Pasang(player.Character) end
        player.CharacterAdded:Connect(Pasang)
    end
end

for _, p in pairs(Players:GetPlayers()) do BeriHologram(p) end
Players.PlayerAdded:Connect(BeriHologram)

local function CariMusuhTerdekat()
    if not ScriptSistemAktif then return nil end
    local TargetTerdekat = nil
    local JarakTerkecil = math.huge
    local TitikTengah = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local Kepala = player.Character:FindFirstChild("Head")
            local Hum = player.Character:FindFirstChildOfClass("Humanoid")

            if Kepala and Hum and Hum.Health > 0 then
                local PosisiLayar, OnScreen = Camera:WorldToViewportPoint(Kepala.Position)
                if OnScreen then
                    local JarakKursor = (Vector2.new(PosisiLayar.X, PosisiLayar.Y) - TitikTengah).Magnitude
                    if JarakKursor < JarakTerkecil then
                        JarakTerkecil = JarakKursor
                        TargetTerdekat = Kepala
                    end
                end
            end
        end
    end
    return TargetTerdekat
end

RunService.Stepped:Connect(function()
    if ScriptSistemAktif then
        local Target = CariMusuhTerdekat()
        if Target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, Target.Position)
        end
    end
end)


-- ==========================================
-- 4. LOGIKA & FUNGSI UTAMA (SPINBOT)
-- ==========================================
local function stopSpinning()
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end
end

local function startSpinning(character)
    stopSpinning()
    if not spinning then return end
    
    local root = character:WaitForChild("HumanoidRootPart", 7)
    local humanoid = character:WaitForChild("Humanoid", 7)
    
    if root and humanoid then
        heartbeatConnection = RunService.Heartbeat:Connect(function()
            if spinning and humanoid.Health > 0 and root:IsDescendantOf(workspace) then
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0)
            else
                stopSpinning()
            end
        end)
    end
end

ToggleButtonSpin.MouseButton1Click:Connect(function()
    spinning = not spinning
    if spinning then
        ToggleButtonSpin.Text = "Spinbot: ON"
        ToggleButtonSpin.BackgroundColor3 = Color3.fromRGB(60, 220, 60)
        if LocalPlayer.Character then
            task.spawn(startSpinning, LocalPlayer.Character)
        end
    else
        ToggleButtonSpin.Text = "Spinbot: OFF"
        ToggleButtonSpin.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
        stopSpinning()
    end
end)

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    if spinning then task.spawn(startSpinning, newCharacter) end
end)

if LocalPlayer.Character and spinning then
    task.spawn(startSpinning, LocalPlayer.Character)
end

print("Script Gabungan (Aimbot, ESP & Spinbot) Berhasil Dimuat!")

