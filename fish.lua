-- =========================================================
-- NEONFISH ULTIMATE PRO V18 - RAYFIELD INTERFACE
-- GAME: FISHING GAME CORE (ANTI-PATCH & MOBILE OPTIMIZED)
-- =========================================================

-- Khởi tạo Rayfield phiên bản tối ưu tốc độ tải cho Mobile (Bypass chặn mạng)
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/bannable-v2/Rayfield-Fix/main/Source.lua'))()
    or loadstring(game:HttpGet('https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source'))()

local Window = Rayfield:CreateWindow({
    Name = "🐟 NeonFish Ultimate V18",
    LoadingTitle = "Injecting Rayfield Fishing Core...",
    LoadingSubtitle = "Anti-Boot Error Enabled",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false -- Vào thẳng menu không cần key rườm rà
})

-- CORE SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- NETWORK SCANNER (Tự động dò tìm RemoteEvent để chống lỗi khi game update)
local NetworkFolder = ReplicatedStorage:FindFirstChild("events") 
    or ReplicatedStorage:FindFirstChild("Events") 
    or ReplicatedStorage:FindFirstChild("Remotes") 
    or ReplicatedStorage:FindFirstChild("Network")

local function FireNetworkEvent(name, ...)
    if NetworkFolder and NetworkFolder:FindFirstChild(name) then
        NetworkFolder[name]:FireServer(...)
    else
        -- Quét sâu (Deep Scan) nếu game ẩn giấu Event ở thư mục khác
        local alt = ReplicatedStorage:FindFirstChild(name, true)
        if alt and alt:IsA("RemoteEvent") then
            alt:FireServer(...)
        end
    end
end

-- TRẠNG THÁI CẤU HÌNH
local Settings = {
    AutoFarm = false,
    FishingSpeed = "Instant",
    SelectedBait = "Basic Bait",
    AutoBuyBait = false,
    WalkSpeed = 16
}

---------------------------------------------------------
-- TAB 1: FISHING HUB (TỰ ĐỘNG CÂU CÁ CAO CẤP)
---------------------------------------------------------
local FishingTab = Window:CreateTab("Fishing Hub", 4483345998)

local FpsParagraph = FishingTab:CreateParagraph({Title = "Performance", Content = "FPS: Calculating..."})

-- Bộ tính toán FPS thời gian thực
task.spawn(function()
    while true do
        local fps = math.floor(1 / RunService.RenderStepped:Wait())
        FpsParagraph:SetContent("FPS: " .. fps .. " | Engine Status: Operational ✅")
        task.wait(1)
    end
end)

FishingTab:CreateDropdown({
    Name = "Fishing Speed Mode",
    Options = {"Instant", "Fish Lock Center Bar"},
    CurrentOption = {"Instant"},
    MultipleOptions = false,
    Callback = function(Option) Settings.FishingSpeed = Option[1] end,
})

FishingTab:CreateToggle({
    Name = "🔥 Master Auto-Fishing",
    CurrentValue = false,
    Callback = function(Value) Settings.AutoFarm = Value end,
})

-- LUỒNG LOGIC CÂU CÁ TỰ ĐỘNG SIÊU TỐC
task.spawn(function()
    while true do
        if Settings.AutoFarm then
            pcall(function()
                local Character = LocalPlayer.Character
                local Backpack = LocalPlayer:FindFirstChild("Backpack")
                local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
                
                -- 1. Tự động cầm cần câu
                if Character and not Character:FindFirstChildOfClass("Tool") and Backpack then
                    for _, v in pairs(Backpack:GetChildren()) do
                        if v:IsA("Tool") and (v.Name:lower():find("rod") or v:FindFirstChild("Click")) then
                            Character.Humanoid:EquipTool(v)
                            task.wait(0.3)
                            break
                        end
                    end
                end
                
                -- 2. Thả cần (Cast) tuần tự
                local Tool = Character and Character:FindFirstChildOfClass("Tool")
                if Tool and Tool:FindFirstChild("Click") and PlayerGui then
                    if not PlayerGui:FindFirstChild("Reel") and not PlayerGui:FindFirstChild("Cast") then
                        Tool.Click:Activate()
                        FireNetworkEvent("cast", 100, true)
                        task.wait(1.0)
                    end
                    
                    -- 3. Auto Shake siêu tốc bỏ qua hoạt ảnh trễ
                    if PlayerGui:FindFirstChild("Shake") then
                        local btn = PlayerGui.Shake:FindFirstChild("button")
                        if btn and btn.Visible then
                            FireNetworkEvent("shake")
                        end
                    end
                end
            end)
        end
        task.wait(0.04)
    end
end)

-- 4. XỬ LÝ THU CẦN TRỰC TIẾP TRÊN KHUNG HÌNH (ĐỒNG BỘ CHÍNH XÁC CAO)
RunService.Stepped:Connect(function()
    if Settings.AutoFarm then
        pcall(function()
            local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
            local Reel = PlayerGui and PlayerGui:FindFirstChild("Reel")
            if Reel then
                if Settings.FishingSpeed == "Instant" then
                    FireNetworkEvent("reelfinish", 100, true)
                elseif Settings.FishingSpeed == "Fish Lock Center Bar" then
                    local Bar = Reel:FindFirstChild("Bar")
                    local Fish = Reel:FindFirstChild("Fish")
                    if Bar and Fish then 
                        -- Ép con cá đứng im dính chặt vào giữa thanh câu của bạn để lấy Perfect 100%
                        Fish.Position = Bar.Position
                    end
                    FireNetworkEvent("reelfinish", 100, false)
                end
            end
        end)
    end
end)

---------------------------------------------------------
-- TAB 2: BAIT SHOP (QUẢN LÝ MỒI CÂU MỞ RỘNG)
---------------------------------------------------------
local BaitTab = Window:CreateTab("Bait Shop", 4483345998)

BaitTab:CreateDropdown({
    Name = "Select Bait Type",
    Options = {"Basic Bait", "Worm Bait", "Shrimp Bait", "Minnow Bait", "Squid Bait", "Fish Head Bait", "Bagel Bait", "Insect Bait"},
    CurrentOption = {"Basic Bait"},
    MultipleOptions = false,
    Callback = function(Option) Settings.SelectedBait = Option[1] end,
})

BaitTab:CreateToggle({
    Name = "🛒 Auto Buy Selected Bait",
    CurrentValue = false,
    Callback = function(Value) Settings.AutoBuyBait = Value end,
})

-- Vòng lặp tự động gia hạn mua mồi
task.spawn(function()
    while true do
        if Settings.AutoBuyBait then
            pcall(function() FireNetworkEvent("buybait", Settings.SelectedBait, 1) end)
            task.wait(2.5)
        else
            task.wait(1)
        end
    end
end)

---------------------------------------------------------
-- TAB 3: UTILITIES (TỐI ƯU NHÂN VẬT & MÁY)
---------------------------------------------------------
local UtilTab = Window:CreateTab("Utilities", 4483345998)

UtilTab:CreateSlider({
    Name = "WalkSpeed Customizer",
    Min = 16, Max = 150, CurrentValue = 16,
    Callback = function(Value)
        Settings.WalkSpeed = Value
    end,
})

-- Ép tốc độ chạy không bị game reset
RunService.Stepped:Connect(function()
    pcall(function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            if LocalPlayer.Character.Humanoid.WalkSpeed ~= Settings.WalkSpeed then
                LocalPlayer.Character.Humanoid.WalkSpeed = Settings.WalkSpeed
            end
        end
    end)
end)

UtilTab:CreateButton({
    Name = "Fullbright (Xóa Bóng Tối)",
    Callback = function()
        pcall(function()
            game:GetService("Lighting").Ambient = Color3.fromRGB(255, 255, 255)
            game:GetService("Lighting").Brightness = 2
        end)
    end,
})

-- TỰ ĐỘNG GIẢI PHÓNG BỘ NHỚ RAM KHI TREO MÁY
task.spawn(function()
    while task.wait(15) do
        collectgarbage("step", 200)
    end
end)
