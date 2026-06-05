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

-- Status Awal: Otomatis ON saat pertama kali diexecute
local ScriptSistemAktif = true

-- Hapus UI lama jika sebelumnya sudah pernah ter-execute agar tidak menumpuk di layar
if PlayerGui:FindFirstChild("BypassGui") then
    PlayerGui.BypassGui:Destroy()
end

-- ==========================================
-- 1. MEMBUAT GUI TOMBOL ON/OFF (ANTI-RESET)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")

ScreenGui.Name = "BypassGui"
ScreenGui.ResetOnSpawn = false -- Biar tombol GAK HILANG pas kamu mati/respawn
ScreenGui.Parent = PlayerGui

-- Mengatur Tampilan Tombol
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = ScreenGui
ToggleButton.Size = UDim2.new(0, 140, 0, 45)
ToggleButton.Position = UDim2.new(0.1, 0, 0.2, 0) -- Posisi default di sebelah kiri layar
ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 220, 60) -- Hijau (ON secara default)
ToggleButton.Text = "SYSTEM: ON"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 16
ToggleButton.Active = true
ToggleButton.Draggable = true -- Bisa kamu geser/pindahkan pakai jari/mouse

-- Membuat sudut tombol agak bulat agar rapi
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = ToggleButton

-- Fungsi untuk membersihkan hologram/ESP saat sistem dimatikan
local function BersihkanESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("DeltaGlow") then
            p.Character.DeltaGlow:Destroy()
        end
    end
end

-- Fungsi regenerasi ESP untuk player yang sudah ada saat sistem dinyalakan kembali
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

-- Logika saat tombol ON/OFF diklik
ToggleButton.MouseButton1Click:Connect(function()
    ScriptSistemAktif = not ScriptSistemAktif -- Tukar status true/false
    
    if ScriptSistemAktif then
        ToggleButton.Text = "SYSTEM: ON"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 220, 60) -- Hijau
        RefreshESP()
        print("DELTA BYPASS: AIMBOT & ESP AKTIF")
    else
        ToggleButton.Text = "SYSTEM: OFF"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(220, 60, 60) -- Merah
        BersihkanESP()
        print("DELTA BYPASS: AIMBOT & ESP NONAKTIF")
    end
end)


-- ==========================================
-- 2. AUTO HOLOGRAM (ESP) - INTEGRASI TOMBOL
-- ==========================================
local function BeriHologram(player)
    if player ~= LocalPlayer then
        local function Pasang(character)
            task.wait(1)
            if character:FindFirstChild("DeltaGlow") then character.DeltaGlow:Destroy() end
            
            -- Hanya memasang ESP jika status tombol sedang ON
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


-- ==========================================
-- 3. AUTO AIMBOT LOCK - INTEGRASI TOMBOL
-- ==========================================
local function CariMusuhTerdekat()
    if not ScriptSistemAktif then return nil end -- Berhenti mencari jika status OFF
    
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
    if ScriptSistemAktif then -- Hanya lock kamera jika status ON
        local Target = CariMusuhTerdekat()
        if Target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, Target.Position)
        end
    end
end)

print("Script ESP & Aimbot dengan Tombol GUI Berhasil Dimuat!")
