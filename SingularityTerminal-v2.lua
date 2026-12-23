-- ============================================================
-- SINGULARITY TERMINAL v2.0 // ALL-IN-ONE DEFENSE & ALLY SYSTEM
-- Dev: fall-debug | Mobile & PC Executor Ready
-- Features: Ally Guard (;ally), Anti-Fling (;neutralize),
--           Auto-Evac Beacon (;beacon), Persistent Blacklist,
--           Live Lua (;lua), Pipe (|), Macro (;macro), IF Logic
-- ============================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- Shared Bus untuk sinkronisasi dengan PP7, Aerock, FPS V2, dll
getgenv().MythicBus = getgenv().MythicBus or {}
local Bus = getgenv().MythicBus
Bus.Lockdown = Bus.Lockdown or false
Bus.Stealth = Bus.Stealth or false
Bus.SafePos = Bus.SafePos or nil
Bus.BeaconPos = Bus.BeaconPos or nil
Bus.Blacklist = Bus.Blacklist or {}
Bus.Allies = Bus.Allies or {}
Bus.Macros = Bus.Macros or {
    war = ";neutralize on | ;autorecover on | ;jp 100 | ;savepos",
    protect = ";neutralize on | ;autorecover on | ;beacon on | ;scan",
    reset = ";ws 16 | ;jp 50 | ;neutralize off | ;autorecover off | ;blink off"
}

-- ============================================================
-- 0. PERSISTENT CONFIG (WRITEFILE / READFILE)
-- ============================================================
local CONFIG_FILE = "SingularityBlacklist.json"

local function LoadPersistentBlacklist()
    if isfile and readfile and isfile(CONFIG_FILE) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end)
        if ok and type(data) == "table" then
            Bus.Blacklist = data
        end
    end
end

local function SavePersistentBlacklist()
    if writefile then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(Bus.Blacklist))
        end)
    end
end

LoadPersistentBlacklist()

-- Hapus UI lama jika di-execute ulang
local oldUI = CoreGui:FindFirstChild("SingularityTerminalUI")
if oldUI then oldUI:Destroy() end

-- ============================================================
-- 1. PEMBUATAN UI TERMINAL (NEON GREEN DARK THEME)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SingularityTerminalUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 465, 0, 275)
MainFrame.Position = UDim2.new(0.5, -232, 0.16, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 8)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(0, 255, 136)
MainStroke.Thickness = 1.5

-- Header Bar
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 32)
Header.BackgroundColor3 = Color3.fromRGB(18, 23, 27)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = ">_ SINGULARITY TERMINAL v2.0 // FALL-DEBUG"
Title.TextColor3 = Color3.fromRGB(0, 255, 136)
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 22)
MinBtn.Position = UDim2.new(1, -60, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 44)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 14
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 22)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.Code
CloseBtn.TextSize = 13
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- Floating Toggle Pill
local TogglePill = Instance.new("TextButton")
TogglePill.Size = UDim2.new(0, 112, 0, 28)
TogglePill.Position = UDim2.new(0, 12, 0.45, 0)
TogglePill.BackgroundColor3 = Color3.fromRGB(12, 15, 18)
TogglePill.Text = ">_ SINGULARITY"
TogglePill.TextColor3 = Color3.fromRGB(0, 255, 136)
TogglePill.Font = Enum.Font.Code
TogglePill.TextSize = 11
TogglePill.Visible = false
TogglePill.Active = true
TogglePill.Draggable = true
TogglePill.Parent = ScreenGui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(0, 6)
local PillStroke = Instance.new("UIStroke", TogglePill)
PillStroke.Color = Color3.fromRGB(0, 255, 136)
PillStroke.Thickness = 1.2

-- Area Log Output
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -16, 1, -112)
LogScroll.Position = UDim2.new(0, 8, 0, 38)
LogScroll.BackgroundColor3 = Color3.fromRGB(9, 11, 13)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 4
LogScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 136)
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = MainFrame
Instance.new("UICorner", LogScroll).CornerRadius = UDim.new(0, 6)

local LogLayout = Instance.new("UIListLayout", LogScroll)
LogLayout.Padding = UDim.new(0, 3)
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder

local LogPadding = Instance.new("UIPadding", LogScroll)
LogPadding.PaddingLeft = UDim.new(0, 8)
LogPadding.PaddingTop = UDim.new(0, 6)
LogPadding.PaddingBottom = UDim.new(0, 6)

-- Quick Bar
local QuickBar = Instance.new("ScrollingFrame")
QuickBar.Size = UDim2.new(1, -16, 0, 28)
QuickBar.Position = UDim2.new(0, 8, 1, -68)
QuickBar.BackgroundTransparency = 1
QuickBar.ScrollBarThickness = 0
QuickBar.CanvasSize = UDim2.new(0, 0, 0, 0)
QuickBar.AutomaticCanvasSize = Enum.AutomaticSize.X
QuickBar.ScrollingDirection = Enum.ScrollingDirection.X
QuickBar.Parent = MainFrame

local QuickLayout = Instance.new("UIListLayout", QuickBar)
QuickLayout.FillDirection = Enum.FillDirection.Horizontal
QuickLayout.Padding = UDim.new(0, 6)

-- Input Box
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -16, 0, 30)
InputFrame.Position = UDim2.new(0, 8, 1, -36)
InputFrame.BackgroundColor3 = Color3.fromRGB(18, 23, 27)
InputFrame.Parent = MainFrame
Instance.new("UICorner", InputFrame).CornerRadius = UDim.new(0, 6)
local InputStroke = Instance.new("UIStroke", InputFrame)
InputStroke.Color = Color3.fromRGB(45, 55, 65)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -65, 1, 0)
CmdBox.Position = UDim2.new(0, 10, 0, 0)
CmdBox.BackgroundTransparency = 1
CmdBox.PlaceholderText = "Ketik command (;help | ;ally nama | ;neutralize on | ;lua)..."
CmdBox.PlaceholderColor3 = Color3.fromRGB(110, 120, 130)
CmdBox.Text = ""
CmdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
CmdBox.Font = Enum.Font.Code
CmdBox.TextSize = 12
CmdBox.TextXAlignment = Enum.TextXAlignment.Left
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = InputFrame

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 50, 0, 22)
RunBtn.Position = UDim2.new(1, -54, 0, 4)
RunBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 136)
RunBtn.Text = "EXEC"
RunBtn.TextColor3 = Color3.fromRGB(10, 15, 15)
RunBtn.Font = Enum.Font.Code
RunBtn.TextSize = 11
RunBtn.Parent = InputFrame
Instance.new("UICorner", RunBtn).CornerRadius = UDim.new(0, 4)

-- ============================================================
-- 2. SISTEM LOG & TARGET SELECTOR
-- ============================================================
local function AddLog(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = "> " .. tostring(text)
    lbl.TextColor3 = color or Color3.fromRGB(210, 220, 230)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = LogScroll

    task.defer(function()
        LogScroll.CanvasPosition = Vector2.new(0, LogScroll.AbsoluteCanvasSize.Y)
    end)
end

local function ResolveTarget(arg)
    if not arg or arg == "" then return nil end
    if arg:lower() == "@nearest" then
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local closest, dist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = p
                end
            end
        end
        return closest
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and (p.Name:lower():find(arg:lower(), 1, true) or p.DisplayName:lower():find(arg:lower(), 1, true)) then
            return p
        end
    end
    return nil
end

-- Deteksi Blacklist otomatis saat pemain masuk server
Players.PlayerAdded:Connect(function(p)
    if Bus.Blacklist[tostring(p.UserId)] then
        Bus.Lockdown = true
        AddLog("[BLACKLIST ALERT] Target berbahaya masuk server: " .. p.Name .. "!", Color3.fromRGB(255, 50, 70))
    end
end)

-- ============================================================
-- 3. ENGINE PERTAHANAN (ALLY GUARD, ANTI-FLING, AUTORECOVER, BEACON)
-- ============================================================
local AutoRecoverActive = false
local LastSafeCFrame = nil
local NeutralizeActive = false
local BeaconActive = false
local BlinkActive = false

local lastAllyAlert = 0
local partScanTimer = 0

RunService.Heartbeat:Connect(function(dt)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not char or not hum or not hrp then return end

    -- A. Auto-Recover (Anti-Void & Anti-Fling Velocity)
    if AutoRecoverActive then
        if hum.FloorMaterial ~= Enum.Material.Air and hrp.AssemblyLinearVelocity.Magnitude < 65 then
            LastSafeCFrame = hrp.CFrame
        elseif (hrp.Position.Y < -80 or hrp.AssemblyLinearVelocity.Magnitude > 180) and LastSafeCFrame then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = LastSafeCFrame + Vector3.new(0, 3, 0)
            AddLog("[AUTORECOVER] Menarik karakter kembali ke pijakan aman!", Color3.fromRGB(0, 255, 200))
        end
    end

    -- B. Auto-Evac Safe Beacon
    if BeaconActive and Bus.BeaconPos and hum.Health > 0 and (hum.Health / hum.MaxHealth) < 0.25 then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = Bus.BeaconPos
        BeaconActive = false
        AddLog("[BEACON EVAC] HP kritis (<25%)! Dievakuasi ke Safe Beacon.", Color3.fromRGB(255, 210, 60))
    end

    -- C. Anti-Fling & Unanchored Part Neutralizer
    if NeutralizeActive then
        -- Redam kecepatan lemparan ekstrem pada karakter sendiri
        if hrp.AssemblyLinearVelocity.Magnitude > 130 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        -- Matikan CanCollide pada karakter pemain lain agar tidak bisa menabrak/fling
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                for _, part in ipairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
        -- Scan berkala setiap 0.4 detik untuk unanchored parts di radius 35 studs
        partScanTimer = partScanTimer + dt
        if partScanTimer >= 0.4 then
            partScanTimer = 0
            for _, obj in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, 35)) do
                if not obj.Anchored and not obj:IsDescendantOf(char) then
                    obj.CanCollide = false
                end
            end
        end
    end

    -- D. Ally Auto-Guard (FE Body-Block & Threat Detection)
    for allyUserId, allyName in pairs(Bus.Allies) do
        local allyPlayer = Players:GetPlayerByUserId(tonumber(allyUserId))
        if allyPlayer and allyPlayer.Character and allyPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local allyHrp = allyPlayer.Character.HumanoidRootPart
            local threatDetected = false
            local threatReason = ""

            -- Cek apakah Ally kena fling / kecepatan tidak wajar
            if allyHrp.AssemblyLinearVelocity.Magnitude > 95 then
                threatDetected = true
                threatReason = "terlempar (Fling)"
            end

            -- Cek apakah ada pemain berkecepatan tinggi mendekati Ally dalam radius 15 studs
            if not threatDetected then
                for _, other in ipairs(Players:GetPlayers()) do
                    if other ~= LocalPlayer and other ~= allyPlayer and other.Character and other.Character:FindFirstChild("HumanoidRootPart") then
                        local oHrp = other.Character.HumanoidRootPart
                        local oHum = other.Character:FindFirstChildOfClass("Humanoid")
                        local distToAlly = (oHrp.Position - allyHrp.Position).Magnitude
                        if distToAlly < 15 and ((oHum and oHum.WalkSpeed > 26) or oHrp.AssemblyLinearVelocity.Magnitude > 75) then
                            threatDetected = true
                            threatReason = "didekati exploiter (" .. other.Name .. ")"
                            break
                        end
                    end
                end
            end

            if threatDetected and (tick() - lastAllyAlert > 2.5) then
                lastAllyAlert = tick()
                -- Teleport karakter kamu tepat di dekat Ally untuk pasang badan (FE)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.CFrame = allyHrp.CFrame * CFrame.new(0, 0, -2.5)
                AddLog("[ALLY GUARD] " .. allyPlayer.Name .. " " .. threatReason .. "! Teleport pasang badan.", Color3.fromRGB(255, 85, 95))
            end
        end
    end
end)

-- ============================================================
-- 4. COMMAND PARSER (;lua, ;ally, ;neutralize, ;beacon, |, ;macro)
-- ============================================================
local ExecuteSingleCommand

local function ExecuteLuaCode(rawCode)
    if not rawCode or rawCode:match("^%s*$") then
        AddLog("[ERROR] Masukkan kode Lua! Contoh: ;lua hum.WalkSpeed = 80", Color3.fromRGB(255, 80, 80))
        return
    end
    local loadFunc = loadstring or load
    if not loadFunc then
        AddLog("[ERROR] Executor tidak mendukung loadstring.", Color3.fromRGB(255, 80, 80))
        return
    end

    local fn, err = loadFunc(rawCode)
    if not fn then
        AddLog("[SYNTAX ERR] " .. tostring(err), Color3.fromRGB(255, 90, 90))
        return
    end

    local env = getfenv(fn)
    env.lp = LocalPlayer
    env.char = LocalPlayer.Character
    env.hum = env.char and env.char:FindFirstChildOfClass("Humanoid")
    env.hrp = env.char and env.char:FindFirstChild("HumanoidRootPart")
    env.ws = Workspace
    env.bus = Bus
    env.log = function(m) AddLog(m, Color3.fromRGB(100, 220, 255)) end

    local ok, res = pcall(fn)
    if ok then
        if res ~= nil then
            AddLog("[LUA OUT] => " .. tostring(res), Color3.fromRGB(0, 255, 136))
        else
            AddLog("[LUA OK] Eksekusi berhasil.", Color3.fromRGB(0, 255, 136))
        end
    else
        AddLog("[RUNTIME ERR] " .. tostring(res), Color3.fromRGB(255, 90, 90))
    end
end

ExecuteSingleCommand = function(rawInput, pipeData)
    local trimmed = rawInput:match("^%s*(.-)%s*$")
    if trimmed == "" then return end

    if trimmed:sub(1, 5):lower() == ";lua " then
        ExecuteLuaCode(trimmed:sub(6))
        return
    end

    if trimmed:sub(1, 4):lower() == ";if " then
        local cond, action = trimmed:match("^;[iI][fF]%s+(.-)%s+[tT][hH][eE][nN]%s+(.+)$")
        if cond and action then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hp = hum and hum.Health or 100
            cond = cond:gsub("%$hp", tostring(hp))
            local fn = (loadstring or load)("return (" .. cond .. ")")
            if fn then
                local ok, pass = pcall(fn)
                if ok and pass then
                    AddLog("[IF TRUE] Menjalankan: " .. action, Color3.fromRGB(255, 220, 80))
                    ExecuteSingleCommand(action)
                else
                    AddLog("[IF FALSE] Kondisi tidak terpenuhi.", Color3.fromRGB(150, 150, 150))
                end
            end
        else
            AddLog("[ERROR] Format: ;if $hp < 50 then ;loadpos", Color3.fromRGB(255, 80, 80))
        end
        return
    end

    local args = {}
    for word in trimmed:gmatch("%S+") do
        table.insert(args, word)
    end
    local cmd = (args[1] or ""):lower()

    if cmd == ";help" then
        AddLog("=== SINGULARITY v2.0 COMMANDS ===", Color3.fromRGB(0, 255, 136))
        AddLog(";ally [nama/@nearest] | ;unally | ;neutralize [on/off]", Color3.fromRGB(180, 255, 210))
        AddLog(";setbeacon | ;beacon [on/off] | ;autorecover [on/off]", Color3.fromRGB(180, 255, 210))
        AddLog(";lua [kode] | ;macro [war/protect/reset] | ;if $hp<50 then [cmd]", Color3.fromRGB(180, 255, 210))
        AddLog(";ws [num] | ;jp [num] | ;savepos | ;loadpos | ;tp [target]", Color3.fromRGB(180, 255, 210))
        AddLog(";blink [on/off] | ;fireprompt | ;scan | ;blacklist [nama] | ;stealth", Color3.fromRGB(180, 255, 210))

    elseif cmd == ";clear" then
        for _, child in ipairs(LogScroll:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end

    elseif cmd == ";ally" then
        local targetName = pipeData or args[2]
        local target = ResolveTarget(targetName)
        if target then
            Bus.Allies[tostring(target.UserId)] = target.Name
            AddLog("[ALLY GUARD] Melindungi: " .. target.Name .. " (" .. target.UserId .. ")", Color3.fromRGB(0, 255, 180))
        else
            AddLog("[ERROR] Pemain tidak ditemukan! Contoh: ;ally @nearest", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";unally" then
        Bus.Allies = {}
        AddLog("[ALLY GUARD] Daftar perlindungan Ally dikosongkan.", Color3.fromRGB(255, 200, 80))

    elseif cmd == ";neutralize" then
        local state = (args[2] or (NeutralizeActive and "off" or "on")):lower()
        NeutralizeActive = (state == "on")
        AddLog("[ANTI-FLING NEUTRALIZER] Status: " .. (NeutralizeActive and "ON" or "OFF"), Color3.fromRGB(0, 255, 136))

    elseif cmd == ";setbeacon" then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            Bus.BeaconPos = hrp.CFrame
            BeaconActive = true
            AddLog("[BEACON] Zona evakuasi disimpan & Auto-Evac aktif!", Color3.fromRGB(0, 255, 200))
        end

    elseif cmd == ";beacon" then
        local state = (args[2] or "on"):lower()
        if state == "on" and not Bus.BeaconPos then
            AddLog("[ERROR] Set lokasi dulu pakai ;setbeacon!", Color3.fromRGB(255, 80, 80))
        else
            BeaconActive = (state == "on")
            AddLog("[BEACON EVAC] Status: " .. (BeaconActive and "ON" or "OFF"), Color3.fromRGB(0, 255, 200))
        end

    elseif cmd == ";ws" then
        local val = tonumber(args[2]) or 16
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = val end
        AddLog("[SPEED] WalkSpeed: " .. val, Color3.fromRGB(0, 255, 136))

    elseif cmd == ";jp" then
        local val = tonumber(args[2]) or 50
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.UseJumpPower = true; hum.JumpPower = val end
        AddLog("[JUMP] JumpPower: " .. val, Color3.fromRGB(0, 255, 136))

    elseif cmd == ";savepos" then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            Bus.SafePos = hrp.CFrame
            AddLog(string.format("[SAVEPOS] Disimpan: (%.0f, %.0f, %.0f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z), Color3.fromRGB(0, 255, 136))
        end

    elseif cmd == ";loadpos" then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and Bus.SafePos then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = Bus.SafePos
            AddLog("[LOADPOS] Kembali ke titik aman!", Color3.fromRGB(0, 255, 136))
        else
            AddLog("[ERROR] Belum ada titik ;savepos!", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";tp" then
        local targetName = pipeData or args[2]
        local target = ResolveTarget(targetName)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            AddLog("[TP] Teleport ke: " .. target.Name, Color3.fromRGB(0, 255, 136))
        else
            AddLog("[ERROR] Target tidak ditemukan!", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";autorecover" then
        local state = (args[2] or "on"):lower()
        AutoRecoverActive = (state == "on")
        AddLog("[AUTORECOVER] Status: " .. (AutoRecoverActive and "ON" or "OFF"), Color3.fromRGB(0, 255, 200))

    elseif cmd == ";blink" then
        local state = (args[2] or (BlinkActive and "off" or "on")):lower()
        BlinkActive = (state == "on")
        pcall(function() settings().Network.IncomingReplicationLag = BlinkActive and 1000 or 0 end)
        AddLog("[BLINK / DESYNC] Status: " .. (BlinkActive and "ACTIVE" or "OFF"), Color3.fromRGB(255, 200, 50))

    elseif cmd == ";fireprompt" then
        local count = 0
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and fireproximityprompt then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Parent and obj.Parent:IsA("BasePart") then
                    if (obj.Parent.Position - hrp.Position).Magnitude <= 35 then
                        fireproximityprompt(obj)
                        count = count + 1
                    end
                end
            end
            AddLog("[FIREPROMPT] Memicu " .. count .. " prompt di sekitar!", Color3.fromRGB(0, 255, 136))
        else
            AddLog("[INFO] Tidak ada prompt dalam jarak 35 studs / tidak didukung.", Color3.fromRGB(255, 180, 80))
        end

    elseif cmd == ";scan" then
        local foundSuspicious = nil
        AddLog("[SCAN] Memindai seluruh pemain di server...", Color3.fromRGB(100, 200, 255))
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and (hum.WalkSpeed > 22 or hum.JumpPower > 60) then
                    foundSuspicious = p.Name
                    AddLog(string.format("[ALERT] %s -> WS:%.0f | JP:%.0f", p.Name, hum.WalkSpeed, hum.JumpPower), Color3.fromRGB(255, 80, 80))
                end
            end
        end
        if not foundSuspicious then
            AddLog("[SCAN] Server bersih. Tidak ada kecepatan abnormal.", Color3.fromRGB(0, 255, 136))
        end
        return foundSuspicious

    elseif cmd == ";blacklist" then
        local targetName = pipeData or args[2]
        local target = ResolveTarget(targetName)
        if target then
            Bus.Blacklist[tostring(target.UserId)] = target.Name
            SavePersistentBlacklist()
            AddLog("[BLACKLIST] " .. target.Name .. " (" .. target.UserId .. ") disimpan permanen!", Color3.fromRGB(255, 90, 90))
        else
            AddLog("[ERROR] Target untuk blacklist tidak ditemukan.", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";macro" then
        local macroName = (args[2] or ""):lower()
        local macroChain = Bus.Macros[macroName]
        if macroChain then
            AddLog("[MACRO] Menjalankan preset: " .. macroName, Color3.fromRGB(0, 255, 200))
            return "MACRO:" .. macroChain
        else
            AddLog("[ERROR] Macro tidak ada! Tersedia: war, protect, reset", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";stealth" then
        MainFrame.Visible = false
        TogglePill.Visible = true

    else
        AddLog("[UNKNOWN] Command tidak dikenal: " .. cmd .. " (ketik ;help)", Color3.fromRGB(255, 120, 80))
    end
end

local function ProcessFullInput(text)
    if not text or text:match("^%s*$") then return end

    if text:match("^%s*;[lL][uU][aA]%s+") then
        ExecuteSingleCommand(text)
        return
    end

    if text:match("^%s*;[mM][aA][cC][rR][oO]%s+") then
        local res = ExecuteSingleCommand(text)
        if type(res) == "string" and res:sub(1, 6) == "MACRO:" then
            text = res:sub(7)
        else
            return
        end
    end

    local lastOutput = nil
    for segment in text:gmatch("[^|]+") do
        lastOutput = ExecuteSingleCommand(segment, lastOutput)
    end
end

-- ============================================================
-- 5. TOMBOL QUICK BAR & EVENT UI
-- ============================================================
local quickCommands = {
    ";help", ";ally @nearest", ";neutralize on", ";setbeacon", ";savepos", ";loadpos", ";scan", ";macro protect", ";clear"
}

for _, qCmd in ipairs(quickCommands) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, (#qCmd * 7) + 18, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(20, 26, 31)
    btn.Text = qCmd
    btn.TextColor3 = Color3.fromRGB(0, 255, 136)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = QuickBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local s = Instance.new("UIStroke", btn)
    s.Color = Color3.fromRGB(0, 140, 80)

    btn.MouseButton1Click:Connect(function()
        ProcessFullInput(qCmd)
    end)
end

RunBtn.MouseButton1Click:Connect(function()
    local txt = CmdBox.Text
    CmdBox.Text = ""
    ProcessFullInput(txt)
end)

CmdBox.FocusLost:Connect(function(enterPressed)
    if enterPressed and CmdBox.Text ~= "" then
        local txt = CmdBox.Text
        CmdBox.Text = ""
        ProcessFullInput(txt)
    end
end)

local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    LogScroll.Visible = not isMinimized
    QuickBar.Visible = not isMinimized
    InputFrame.Visible = not isMinimized
    MainFrame.Size = isMinimized and UDim2.new(0, 465, 0, 32) or UDim2.new(0, 465, 0, 275)
    MinBtn.Text = isMinimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
    TogglePill.Visible = false
    MainFrame.Visible = true
end)

AddLog("SINGULARITY TERMINAL v2.0 ONLINE // FALL-DEBUG", Color3.fromRGB(0, 255, 136))
AddLog("Gunakan ;ally [nama] untuk melindungi teman | ;help untuk semua fitur", Color3.fromRGB(160, 175, 190))
