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

-- ===== ФУНКЦИЯ ЗАПУСКА ОСНОВНОГО ЧИТА =====
local function startMainCheat()
    -- ===== МЕНЮ =====
    local gui = Instance.new("ScreenGui")
    gui.Name = "OnyxMain"
    gui.ResetOnSpawn = false
    gui.Parent = game.CoreGui

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 920, 0, 520)
    main.Position = UDim2.new(0.5, -460, 0.5, -260)
    main.BackgroundColor3 = C.bg
    main.BorderSizePixel = 0
    main.Parent = gui
    main.Active = true
    main.Draggable = true

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = C.panel
    title.Text = "ONYX — The Lost Front"
    title.TextColor3 = C.accent2
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 20
    title.Parent = main

    local cols = Instance.new("Frame")
    cols.Size = UDim2.new(1, -20, 1, -56)
    cols.Position = UDim2.new(0, 10, 0, 46)
    cols.BackgroundTransparency = 1
    cols.Parent = main

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 10)
    layout.Parent = cols

    local function createColumn(name, width)
        local col = Instance.new("Frame")
        col.Size = UDim2.new(0, width or 200, 1, 0)
        col.BackgroundColor3 = C.panel
        col.Parent = cols
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, 0, 0, 28)
        header.BackgroundColor3 = C.bg
        header.Text = name
        header.TextColor3 = C.accent2
        header.Font = Enum.Font.SourceSansBold
        header.TextSize = 15
        header.Parent = col
        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 1, -33)
        list.Position = UDim2.new(0, 0, 0, 33)
        list.BackgroundTransparency = 1
        list.Parent = col
        local ll = Instance.new("UIListLayout")
        ll.Padding = UDim.new(0, 4)
        ll.Parent = list
        return list
    end

    local function createToggle(parent, label, key)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -10, 0, 32)
        frame.BackgroundColor3 = C.card
        frame.Parent = parent
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.7, 0, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = C.text
        lbl.Font = Enum.Font.SourceSans
        lbl.TextSize = 14
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = frame
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 34, 0, 16)
        btn.Position = UDim2.new(1, -42, 0.5, -8)
        btn.BackgroundColor3 = state[key] and C.on or C.off
        btn.Text = ""
        btn.Parent = frame
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 12, 0, 12)
        dot.Position = UDim2.new(0, state[key] and 20 or 2, 0.5, -6)
        dot.BackgroundColor3 = C.text
        dot.Parent = btn
        btn.MouseButton1Click:Connect(function()
            state[key] = not state[key]
            btn.BackgroundColor3 = state[key] and C.on or C.off
            dot.Position = UDim2.new(0, state[key] and 20 or 2, 0.5, -6)
        end)
    end

    local aimList = createColumn("Aimbot", 210)
    createToggle(aimList, "Silent Aim", "silentaim")
    createToggle(aimList, "Aimbot", "aimbot")
    createToggle(aimList, "TriggerBot", "triggerbot")
    createToggle(aimList, "Team Check", "teamcheck")

    local movList = createColumn("Movement", 210)
    createToggle(movList, "Fly", "fly")
    createToggle(movList, "Speed", "speed")
    createToggle(movList, "NoClip", "noclip")
    createToggle(movList, "High Jump", "highjump")
    createToggle(movList, "Infinite Jump", "infjump")

    local plList = createColumn("Player", 210)
    createToggle(plList, "God Mode", "godmode")
    createToggle(plList, "Anti AFK", "antiafk")
    createToggle(plList, "Auto Respawn", "autorespawn")

    local visList = createColumn("Visuals", 210)
    createToggle(visList, "ESP", "esp")
    createToggle(visList, "Full Bright", "fullbright")
    createToggle(visList, "Optimization", "optimization")
    createToggle(visList, "No Fog", "nofog")

    -- ===== ESP =====
    local espCache = {}
    local function createESP(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        if espCache[player] then return end
        local hl = Instance.new("Highlight")
        hl.Name = "OnyxESP"
        hl.FillColor = (state.teamcheck and player.Team == LocalPlayer.Team) and C.team or C.enemy
        hl.OutlineColor = Color3.fromRGB(255,255,255)
        hl.FillTransparency = 0.5
        hl.Adornee = char
        hl.Parent = char
        espCache[player] = hl
    end

    local function removeESP(player)
        if espCache[player] then espCache[player]:Destroy() espCache[player] = nil end
    end

    Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function()
            task.wait(1)
            if state.esp then createESP(p) end
        end)
    end)
    Players.PlayerRemoving:Connect(removeESP)
    for _, p in ipairs(Players:GetPlayers()) do if p.Character then createESP(p) end end

    -- ===== ЦЕЛЬ =====
    local function getTarget()
        local closest, shortest = nil, math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if state.teamcheck and player.Team == LocalPlayer.Team then continue end
                local part = player.Character:FindFirstChild(state.bone)
                if part then
                    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
                        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if dist < shortest and dist < state.fov then
                            shortest = dist
                            closest = { part = part, pos = pos, dist = dist, player = player }
                        end
                    end
                end
            end
        end
        return closest
    end

    -- ===== MAIN LOOP =====
    RunService.RenderStepped:Connect(function()
        local target = getTarget()
        if target then
            local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            local delta = Vector2.new(target.pos.X, target.pos.Y) - center
            if state.aimbot then
                mousemoverel(delta.X * (state.smooth / 100), delta.Y * (state.smooth / 100))
            end
            if state.silentaim then
                mousemoverel(delta.X, delta.Y)
            end
            if state.triggerbot and target.dist < 30 then
                task.delay(state.trigger_delay / 100, function()
                    if target and target.part and target.part.Parent then
                        mouse1click()
                    end
                end)
            end
        end

        if state.esp then
            for player, hl in pairs(espCache) do
                if player.Character and hl then
                    if state.teamcheck and player.Team == LocalPlayer.Team then
                        hl.FillColor = C.team
                    else
                        hl.FillColor = C.enemy
                    end
                end
            end
        end

        if state.optimization then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and (obj.Name:lower():find("tree") or obj.Name:lower():find("grass")) then
                    obj.Transparency = 1
                end
                if obj:IsA("ParticleEmitter") then obj.Enabled = false end
            end
        end

        if state.fullbright then
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(150,150,150)
        end
        if state.nofog then Lighting.FogEnd = 100000 end
    end)

    -- ===== MOVEMENT =====
    RunService.Heartbeat:Connect(function()
        if LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hum and root then
                if state.speed then hum.WalkSpeed = state.walkspeed end
                if state.fly then
                    local bv = root:FindFirstChild("OnyxFly")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "OnyxFly"
                        bv.MaxForce = Vector3.new(1e5,1e5,1e5)
                        bv.Parent = root
                    end
                    bv.Velocity = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        bv.Velocity = Camera.CFrame.LookVector * 50
                    end
                else
                    local bv = root:FindFirstChild("OnyxFly")
                    if bv then bv:Destroy() end
                end
                if state.noclip then
                    for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                else
                    for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = true end
                    end
                end
                if state.highjump then hum.JumpPower = 100 end
                if state.infjump then hum.UseJumpPower = true; hum.JumpPower = 50 end
                if state.godmode then hum.Health = hum.MaxHealth end
            end
        end
    end)

    -- ===== АВТО-РЕСПАВН =====
    local respawnConn = {}
    RunService.Heartbeat:Connect(function()
        if state.autorespawn then
            for _, p in ipairs(Players:GetPlayers()) do
                if not respawnConn[p] then
                    local function setup(player)
                        if respawnConn[player] then respawnConn[player]:Disconnect() end
                        local function onChar(char)
                            local hum = char:WaitForChild("Humanoid", 10)
                            if not hum then return end
                            hum.Died:Connect(function()
                                task.wait(3)
                                if player.Parent and player.Character == char then
                                    pcall(function() player:LoadCharacterAsync() end)
                                end
                            end)
                        end
                        if player.Character then onChar(player.Character) end
                        respawnConn[player] = player.CharacterAdded:Connect(onChar)
                    end
                    setup(p)
                end
            end
        else
            for p, conn in pairs(respawnConn) do conn:Disconnect() respawnConn[p] = nil end
        end
    end)

    -- ===== АНТИ-АФК =====
    local afkThread = nil
    local function startAntiAFK()
        if afkThread then return end
        afkThread = task.spawn(function()
            while state.antiafk do
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
                task.wait(60)
            end
        end)
    end
    local function stopAntiAFK()
        if afkThread then task.cancel(afkThread) afkThread = nil end
    end

    LocalPlayer.Idled:Connect(function()
        if state.antiafk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)

    -- ===== КНОПКА МЕНЮ =====
    UserInputService.InputBegan:Connect(function(input, gp)
        if input.KeyCode == Enum.KeyCode.Insert then
            main.Visible = not main.Visible
        end
    end)
end

keyBtn.MouseButton1Click:Connect(function()
    local ok, msg = checkKey(keyInput.Text)
    if ok then
        keyStatus.Text = "Ключ активирован! " .. msg
        keyStatus.TextColor3 = C.green
        task.wait(1)
        keyGui:Destroy()
        print("[Onyx] Key accepted: " .. msg)
        startMainCheat()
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
