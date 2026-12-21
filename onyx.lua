-- =====================================================================
-- ONYX FULL — The Lost Front
-- Key System + Aimbot + SilentAim + TriggerBot + ESP + Movement + Player + Visuals
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local C = {
    bg = Color3.fromRGB(10, 10, 14),
    panel = Color3.fromRGB(18, 18, 26),
    card = Color3.fromRGB(28, 28, 40),
    accent = Color3.fromRGB(155, 89, 182),
    accent2 = Color3.fromRGB(255, 110, 199),
    text = Color3.fromRGB(255, 255, 255),
    dim = Color3.fromRGB(140, 140, 160),
    enemy = Color3.fromRGB(255, 70, 70),
    team = Color3.fromRGB(70, 170, 255),
    on = Color3.fromRGB(155, 89, 182),
    off = Color3.fromRGB(50, 50, 65),
    green = Color3.fromRGB(0, 255, 100),
    red = Color3.fromRGB(255, 80, 80)
}

local KEY_FILE = "onyx_keys.json"
local MASTER_CODE = "ONYX-MASTER-2024"

local function loadKeys()
    if isfile(KEY_FILE) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(KEY_FILE)) end)
        if ok and type(data) == "table" then return data end
    end
    return {}
end

local function saveKeys(keys)
    local ok, json = pcall(function() return HttpService:JSONEncode(keys) end)
    if ok then writefile(KEY_FILE, json) end
end

local function generateKey()
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local key = "ONYX"
    for i = 1, 12 do
        local idx = math.random(1, #chars)
        key = key .. chars:sub(idx, idx)
    end
    return key
end

local function checkKey(key)
    local keys = loadKeys()
    local data = keys[key]
    if not data then return false, "Ключ не найден" end

    if data.expires == nil or data.expires == 0 then
        if data.duration == "forever" then
            data.expires = -1
        else
            data.expires = os.time() + data.duration_seconds
        end
        saveKeys(keys)
    end

    if data.expires == -1 then return true, "Навсегда" end

    local now = os.time()
    if now > data.expires then return false, "Ключ истёк" end

    local left = data.expires - now
    local days = math.floor(left / 86400)
    local hours = math.floor((left % 86400) / 3600)
    local mins = math.floor((left % 3600) / 60)
    return true, string.format("Осталось: %d д. %d ч. %d мин.", days, hours, mins)
end

local function addKey(masterCode, keyName, durationType)
    if masterCode ~= MASTER_CODE then return false, "Неверный мастер-код" end
    local keys = loadKeys()
    if keys[keyName] then return false, "Ключ уже существует" end

    local durations = {
        ["forever"] = { duration = "forever", duration_seconds = nil },
        ["month"] = { duration = "month", duration_seconds = 30*24*60*60 },
        ["week"] = { duration = "week", duration_seconds = 7*24*60*60 },
        ["day"] = { duration = "day", duration_seconds = 24*60*60 },
        ["hour"] = { duration = "hour", duration_seconds = 60*60 },
        ["3month"] = { duration = "3month", duration_seconds = 90*24*60*60 }
    }
    local dur = durations[durationType]
    if not dur then return false, "Неизвестный тип срока" end

    keys[keyName] = { duration = dur.duration, duration_seconds = dur.duration_seconds, expires = nil }
    saveKeys(keys)
    return true, "Ключ добавлен"
end

local state = {
    silentaim = false, aimbot = false, triggerbot = false,
    fov = 250, smooth = 8, trigger_delay = 8,
    teamcheck = true, bone = "Head", show_fov = true,
    fly = false, speed = false, noclip = false,
    highjump = false, infjump = false, walkspeed = 16,
    godmode = false, antiafk = false, autorespawn = false,
    esp = false, fullbright = false, optimization = false, nofog = false
}

-- ===== ОКНО КЛЮЧА =====
local keyGui = Instance.new("ScreenGui")
keyGui.Name = "OnyxKey"
keyGui.ResetOnSpawn = false
keyGui.Parent = game.CoreGui

local keyFrame = Instance.new("Frame")
keyFrame.Size = UDim2.new(0, 460, 0, 340)
keyFrame.Position = UDim2.new(0.5, -230, 0.5, -170)
keyFrame.BackgroundColor3 = C.bg
keyFrame.BorderSizePixel = 0
keyFrame.Parent = keyGui

local keyTitle = Instance.new("TextLabel")
keyTitle.Size = UDim2.new(1, 0, 0, 40)
keyTitle.BackgroundColor3 = C.panel
keyTitle.Text = "ONYX — Активация ключа"
keyTitle.TextColor3 = C.accent2
keyTitle.Font = Enum.Font.SourceSansBold
keyTitle.TextSize = 18
keyTitle.Parent = keyFrame

local keyInput = Instance.new("TextBox")
keyInput.Size = UDim2.new(0, 420, 0, 40)
keyInput.Position = UDim2.new(0, 20, 0, 60)
keyInput.BackgroundColor3 = C.card
keyInput.Text = ""
keyInput.PlaceholderText = "ONYX-XXXXXXXXXXXX"
keyInput.TextColor3 = C.text
keyInput.Font = Enum.Font.SourceSans
keyInput.TextSize = 16
keyInput.Parent = keyFrame

local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(0, 420, 0, 40)
keyBtn.Position = UDim2.new(0, 20, 0, 110)
keyBtn.BackgroundColor3 = C.accent
keyBtn.Text = "Активировать ключ"
keyBtn.TextColor3 = C.text
keyBtn.Font = Enum.Font.SourceSansBold
keyBtn.TextSize = 16
keyBtn.Parent = keyFrame

local keyStatus = Instance.new("TextLabel")
keyStatus.Size = UDim2.new(1, 0, 0, 30)
keyStatus.Position = UDim2.new(0, 0, 0, 160)
keyStatus.BackgroundTransparency = 1
keyStatus.Text = ""
keyStatus.TextColor3 = C.red
keyStatus.Font = Enum.Font.SourceSans
keyStatus.TextSize = 14
keyStatus.Parent = keyFrame

local masterInput = Instance.new("TextBox")
masterInput.Size = UDim2.new(0, 200, 0, 40)
masterInput.Position = UDim2.new(0, 20, 0, 210)
masterInput.BackgroundColor3 = C.card
masterInput.Text = ""
masterInput.PlaceholderText = "Мастер-код"
masterInput.TextColor3 = C.text
masterInput.Font = Enum.Font.SourceSans
masterInput.TextSize = 14
masterInput.Parent = keyFrame

local durationInput = Instance.new("TextBox")
durationInput.Size = UDim2.new(0, 200, 0, 40)
durationInput.Position = UDim2.new(0, 240, 0, 210)
durationInput.BackgroundColor3 = C.card
durationInput.Text = ""
durationInput.PlaceholderText = "forever/month/week/day/hour/3month"
durationInput.TextColor3 = C.text
durationInput.Font = Enum.Font.SourceSans
durationInput.TextSize = 14
durationInput.Parent = keyFrame

local addBtn = Instance.new("TextButton")
addBtn.Size = UDim2.new(0, 420, 0, 40)
addBtn.Position = UDim2.new(0, 20, 0, 260)
addBtn.BackgroundColor3 = Color3.fromRGB(80, 180, 80)
addBtn.Text = "Добавить новый ключ (по мастер-коду)"
addBtn.TextColor3 = C.text
addBtn.Font = Enum.Font.SourceSansBold
addBtn.TextSize = 14
addBtn.Parent = keyFrame

keyBtn.MouseButton1Click:Connect(function()
    local ok, msg = checkKey(keyInput.Text)
    if ok then
        keyStatus.Text = "Ключ активирован! " .. msg
        keyStatus.TextColor3 = C.green
        task.wait(1)
        keyGui:Destroy()
        print("[Onyx] Key accepted: " .. msg)
        -- ЗДЕСЬ ЗАПУСКАЕТСЯ ОСНОВНОЙ ЧИТ (меню и логика ниже)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ТВОЙ_НИК/ТВОЙ_РЕПО/main/onyx_main.lua"))()
    else
        keyStatus.Text = "Ошибка: " .. msg
        keyStatus.TextColor3 = C.red
    end
end)

addBtn.MouseButton1Click:Connect(function()
    local newKey = generateKey()
    local ok, msg = addKey(masterInput.Text, newKey, durationInput.Text)
    if ok then
        keyStatus.Text = "Новый ключ: " .. newKey .. " (" .. durationInput.Text .. ")"
        keyStatus.TextColor3 = C.green
    else
        keyStatus.Text = "Ошибка: " .. msg
        keyStatus.TextColor3 = C.red
    end
end)
