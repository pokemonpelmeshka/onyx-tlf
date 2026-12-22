local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local CONFIG = {
    colors = {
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
    },
    glass = {
        panelTransparency = 0.15,
        cardTransparency = 0.2,
        strokeTransparency = 0.4,
        strokeThickness = 1,
        cornerRadius = 14,
        cardCornerRadius = 10,
        buttonCornerRadius = 8,
        gradient = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 45)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 18))
            })
        },
        strokeGradient = {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 80, 100))
            })
        }
    },
    anim = {
        openTime = 0.3,
        hoverTime = 0.15,
        clickTime = 0.1,
        toggleTime = 0.2,
        tabTime = 0.25,
        openScale = 0.85,
        clickScale = 0.94
    }
}

local function tween(instance, time, props, style)
    local info = TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local t = TweenService:Create(instance, info, props)
    t:Play()
    return t
end

local function ApplyGlassStyle(instance, isCard)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, isCard and CONFIG.glass.cardCornerRadius or CONFIG.glass.cornerRadius)
    corner.Parent = instance

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = CONFIG.glass.strokeThickness
    stroke.Transparency = CONFIG.glass.strokeTransparency
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = instance

    local grad = Instance.new("UIGradient")
    grad.Color = CONFIG.glass.strokeGradient.Color
    grad.Rotation = 45
    grad.Parent = stroke

    return corner, stroke
end

local function AddSpringClick(button)
    local baseSize = button.Size
    local pressed = false

    button.MouseButton1Down:Connect(function()
        pressed = true
        tween(button, CONFIG.anim.clickTime, {Size = UDim2.new(baseSize.X.Scale * CONFIG.anim.clickScale, baseSize.X.Offset * CONFIG.anim.clickScale, baseSize.Y.Scale * CONFIG.anim.clickScale, baseSize.Y.Offset * CONFIG.anim.clickScale)}, Enum.EasingStyle.Back)
    end)

    button.MouseButton1Up:Connect(function()
        if pressed then
            pressed = false
            tween(button, CONFIG.anim.clickTime, {Size = baseSize}, Enum.EasingStyle.Back)
        end
    end)

    button.MouseLeave:Connect(function()
        if pressed then
            pressed = false
            tween(button, CONFIG.anim.clickTime, {Size = baseSize}, Enum.EasingStyle.Back)
        end
    end)
end

local function AddRippleEffect(button)
    button.ClipsDescendants = true
    local ripple = Instance.new("Frame")
    ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ripple.BackgroundTransparency = 0.7
    ripple.Size = UDim2.new(0, 0, 0, 0)
    ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    ripple.ZIndex = 10
    ripple.Parent = button

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = ripple

    button.MouseButton1Down:Connect(function()
        local mouse = UserInputService:GetMouseLocation()
        local abs = button.AbsolutePosition
        local relX = (mouse.X - abs.X) / button.AbsoluteSize.X
        local relY = (mouse.Y - abs.Y) / button.AbsoluteSize.Y

        ripple.Position = UDim2.new(relX, 0, relY, 0)
        ripple.Size = UDim2.new(0, 0, 0, 0)
        ripple.BackgroundTransparency = 0.7

        local maxSize = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.5
        local t1 = tween(ripple, 0.45, {Size = UDim2.new(0, maxSize, 0, maxSize), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
        t1.Completed:Connect(function()
            ripple.Size = UDim2.new(0, 0, 0, 0)
            ripple.BackgroundTransparency = 0.7
        end)
    end)
end

local function CreateGlassFrame(parent, size, position, transparency, isCard)
    local frame = Instance.new("Frame")
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = CONFIG.colors.bg
    frame.BackgroundTransparency = transparency or CONFIG.glass.panelTransparency
    frame.BorderSizePixel = 0
    frame.Parent = parent
    ApplyGlassStyle(frame, isCard)

    local grad = Instance.new("UIGradient")
    grad.Color = CONFIG.glass.gradient.Color
    grad.Rotation = 90
    grad.Parent = frame

    return frame
end

local function CreateGlassButton(parent, text, size, position)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = position
    btn.BackgroundColor3 = CONFIG.colors.card
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = CONFIG.colors.text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Parent = parent

    ApplyGlassStyle(btn)
    AddSpringClick(btn)
    AddRippleEffect(btn)

    local originalStroke
    for _, c in ipairs(btn:GetChildren()) do
        if c:IsA("UIStroke") then originalStroke = c break end
    end

    btn.MouseEnter:Connect(function()
        if originalStroke then
            tween(originalStroke, CONFIG.anim.hoverTime, {Color = CONFIG.colors.accent2, Transparency = 0.1})
        end
        tween(btn, CONFIG.anim.hoverTime, {BackgroundTransparency = 0.1})
    end)

    btn.MouseLeave:Connect(function()
        if originalStroke then
            tween(originalStroke, CONFIG.anim.hoverTime, {Color = Color3.fromRGB(255,255,255), Transparency = CONFIG.glass.strokeTransparency})
        end
        tween(btn, CONFIG.anim.hoverTime, {BackgroundTransparency = 0.2})
    end)

    return btn
end

local function CreateToggle(parent, label, initialState, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 34)
    frame.BackgroundColor3 = CONFIG.colors.card
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = parent
    ApplyGlassStyle(frame, true)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.7, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = CONFIG.colors.text
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 36, 0, 18)
    track.Position = UDim2.new(1, -46, 0.5, -9)
    track.BackgroundColor3 = initialState and CONFIG.colors.on or CONFIG.colors.off
    track.BorderSizePixel = 0
    track.Parent = frame

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(0, initialState and 20 or 2, 0.5, -7)
    dot.BackgroundColor3 = CONFIG.colors.text
    dot.BorderSizePixel = 0
    dot.Parent = track

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    local state = initialState
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            state = not state
            tween(dot, CONFIG.anim.toggleTime, {Position = UDim2.new(0, state and 20 or 2, 0.5, -7)}, Enum.EasingStyle.Exponential)
            tween(track, CONFIG.anim.toggleTime, {BackgroundColor3 = state and CONFIG.colors.on or CONFIG.colors.off}, Enum.EasingStyle.Exponential)
            if callback then callback(state) end
        end
    end)

    return frame
end

local function CreateSlider(parent, label, min, max, value, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 46)
    frame.BackgroundColor3 = CONFIG.colors.card
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = parent
    ApplyGlassStyle(frame, true)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. ": " .. tostring(value)
    lbl.TextColor3 = CONFIG.colors.text
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 26)
    bar.BackgroundColor3 = CONFIG.colors.off
    bar.BorderSizePixel = 0
    bar.Parent = frame

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = CONFIG.colors.accent
    fill.BorderSizePixel = 0
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    btn.MouseButton1Click:Connect(function()
        local mouseX = UserInputService:GetMouseLocation().X
        local barPos = bar.AbsolutePosition.X
        local barSize = bar.AbsoluteSize.X
        local percent = math.clamp((mouseX - barPos) / barSize, 0, 1)
        local newVal = math.floor(min + (max - min) * percent)
        lbl.Text = label .. ": " .. tostring(newVal)
        tween(fill, 0.15, {Size = UDim2.new(percent, 0, 1, 0)}, Enum.EasingStyle.Quint)
        if callback then callback(newVal) end
    end)

    return frame
end

local function CreateTab(parent, name)
    local btn = CreateGlassButton(parent, name, UDim2.new(1, -10, 0, 32), UDim2.new(0, 5, 0, 0))
    return btn
end

local function AnimateOpen(frame)
    frame.Size = UDim2.new(0.85, 0, 0.85, 0)
    local center = frame.AnchorPoint
    tween(frame, CONFIG.anim.openTime, {Size = UDim2.new(1, 0, 1, 0)}, Enum.EasingStyle.Back)
end

local function AnimateTabSwitch(oldFrame, newFrame)
    if oldFrame then
        tween(oldFrame, CONFIG.anim.tabTime, {BackgroundTransparency = 1}, Enum.EasingStyle.Quint)
    end
    if newFrame then
        newFrame.BackgroundTransparency = 1
        tween(newFrame, CONFIG.anim.tabTime, {BackgroundTransparency = 0.2}, Enum.EasingStyle.Quint)
    end
end
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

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

local DURATIONS = {
    ["forever"] = { duration = "forever", duration_seconds = nil },
    ["month"] = { duration = "month", duration_seconds = 30*24*60*60 },
    ["week"] = { duration = "week", duration_seconds = 7*24*60*60 },
    ["day"] = { duration = "day", duration_seconds = 24*60*60 },
    ["hour"] = { duration = "hour", duration_seconds = 60*60 },
    ["3month"] = { duration = "3month", duration_seconds = 90*24*60*60 }
}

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

local state = {
    silentaim = false, aimbot = false, triggerbot = false,
    fov = 250, smooth = 8, trigger_delay = 8,
    teamcheck = true, bone = "Head", show_fov = true,
    fly = false, speed = false, noclip = false,
    highjump = false, infjump = false, walkspeed = 16,
    godmode = false, antiafk = false, autorespawn = false,
    esp = false, fullbright = false, optimization = false, nofog = false,
    boxes = false, healthbar = false, nametags = false, tracers = false, chams = false
}

local keyGui = Instance.new("ScreenGui")
keyGui.Name = "OnyxKey"
keyGui.ResetOnSpawn = false
keyGui.Parent = game.CoreGui

local keyFrame = Instance.new("Frame")
keyFrame.Size = UDim2.new(0, 460, 0, 220)
keyFrame.Position = UDim2.new(0.5, -230, 0.5, -110)
keyFrame.BackgroundColor3 = CONFIG.colors.bg
keyFrame.BackgroundTransparency = CONFIG.glass.panelTransparency
keyFrame.BorderSizePixel = 0
keyFrame.Parent = keyGui
ApplyGlassStyle(keyFrame)

local keyTitle = Instance.new("TextLabel")
keyTitle.Size = UDim2.new(1, 0, 0, 40)
keyTitle.BackgroundColor3 = CONFIG.colors.panel
keyTitle.BackgroundTransparency = 0.1
keyTitle.Text = "ONYX — Активация ключа"
keyTitle.TextColor3 = CONFIG.colors.accent2
keyTitle.Font = Enum.Font.SourceSansBold
keyTitle.TextSize = 18
keyTitle.Parent = keyFrame

local keyInput = Instance.new("TextBox")
keyInput.Size = UDim2.new(0, 420, 0, 40)
keyInput.Position = UDim2.new(0, 20, 0, 60)
keyInput.BackgroundColor3 = CONFIG.colors.card
keyInput.BackgroundTransparency = 0.2
keyInput.Text = ""
keyInput.PlaceholderText = "ONYX-XXXXXXXXXXXX"
keyInput.TextColor3 = CONFIG.colors.text
keyInput.Font = Enum.Font.SourceSans
keyInput.TextSize = 16
keyInput.Parent = keyFrame
ApplyGlassStyle(keyInput, true)

local keyBtn = CreateGlassButton(keyFrame, "Активировать ключ", UDim2.new(0, 420, 0, 40), UDim2.new(0, 20, 0, 110))

local keyStatus = Instance.new("TextLabel")
keyStatus.Size = UDim2.new(1, 0, 0, 30)
keyStatus.Position = UDim2.new(0, 0, 0, 160)
keyStatus.BackgroundTransparency = 1
keyStatus.Text = ""
keyStatus.TextColor3 = CONFIG.colors.red
keyStatus.Font = Enum.Font.SourceSans
keyStatus.TextSize = 14
keyStatus.Parent = keyFrame

local function startMainCheat()
    local gui = Instance.new("ScreenGui")
    gui.Name = "OnyxMain"
    gui.ResetOnSpawn = false
    gui.Parent = game.CoreGui

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 920, 0, 520)
    main.Position = UDim2.new(0.5, -460, 0.5, -260)
    main.BackgroundColor3 = CONFIG.colors.bg
    main.BackgroundTransparency = CONFIG.glass.panelTransparency
    main.BorderSizePixel = 0
    main.Parent = gui
    main.Active = true
    main.Draggable = true
    ApplyGlassStyle(main)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = CONFIG.colors.panel
    title.BackgroundTransparency = 0.1
    title.Text = "ONYX — The Lost Front"
    title.TextColor3 = CONFIG.colors.accent2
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
        col.BackgroundColor3 = CONFIG.colors.panel
        col.BackgroundTransparency = 0.2
        col.BorderSizePixel = 0
        col.Parent = cols
        ApplyGlassStyle(col, true)

        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, 0, 0, 28)
        header.BackgroundColor3 = CONFIG.colors.bg
        header.BackgroundTransparency = 0.1
        header.Text = name
        header.TextColor3 = CONFIG.colors.accent2
        header.Font = Enum.Font.SourceSansBold
        header.TextSize = 15
        header.Parent = col

        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 1, -33)
        list.Position = UDim2.new(0, 0, 0, 33)
        list.BackgroundTransparency = 1
        list.Parent = col

        local ll = Instance.new("UIListLayout")
        ll.Padding = UDim.new(0, 6)
        ll.Parent = list

        return list
    end

    local aimList = createColumn("Aimbot", 210)
    CreateToggle(aimList, "Silent Aim", false, function(v) state.silentaim = v end)
    CreateToggle(aimList, "Aimbot", false, function(v) state.aimbot = v end)
    CreateToggle(aimList, "TriggerBot", false, function(v) state.triggerbot = v end)
    CreateToggle(aimList, "Team Check", true, function(v) state.teamcheck = v end)

    local movList = createColumn("Movement", 210)
    CreateToggle(movList, "Fly", false, function(v) state.fly = v end)
    CreateToggle(movList, "Speed", false, function(v) state.speed = v end)
    CreateToggle(movList, "NoClip", false, function(v) state.noclip = v end)
    CreateToggle(movList, "High Jump", false, function(v) state.highjump = v end)
    CreateToggle(movList, "Infinite Jump", false, function(v) state.infjump = v end)

    local plList = createColumn("Player", 210)
    CreateToggle(plList, "God Mode", false, function(v) state.godmode = v end)
    CreateToggle(plList, "Anti AFK", false, function(v) state.antiafk = v end)
    CreateToggle(plList, "Auto Respawn", false, function(v) state.autorespawn = v end)

    local visList = createColumn("Visuals", 210)
    CreateToggle(visList, "ESP", false, function(v) state.esp = v end)
    CreateToggle(visList, "Boxes", false, function(v) state.boxes = v end)
    CreateToggle(visList, "Health Bar", false, function(v) state.healthbar = v end)
    CreateToggle(visList, "Name Tags", false, function(v) state.nametags = v end)
    CreateToggle(visList, "Tracers", false, function(v) state.tracers = v end)
    CreateToggle(visList, "Chams", false, function(v) state.chams = v end)
    CreateToggle(visList, "Full Bright", false, function(v) state.fullbright = v end)
    CreateToggle(visList, "Optimization", false, function(v) state.optimization = v end)
    CreateToggle(visList, "No Fog", false, function(v) state.nofog = v end)

    AnimateOpen(main)

    UserInputService.InputBegan:Connect(function(input, gp)
        if input.KeyCode == Enum.KeyCode.Insert then
            main.Visible = not main.Visible
        end
    end)
end

local fovCircle

local function startVisuals()
    local gui = Instance.new("ScreenGui")
    gui.Name = "OnyxVisuals"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = game.CoreGui

    local espFolder = Instance.new("Folder")
    espFolder.Name = "OnyxESP"
    espFolder.Parent = gui

    local tracerFolder = Instance.new("Folder")
    tracerFolder.Name = "OnyxTracers"
    tracerFolder.Parent = gui

    local espCache = {}
    local function createESP(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        if espCache[player] then return end
        local hl = Instance.new("Highlight")
        hl.Name = "OnyxESP"
        hl.FillColor = (state.teamcheck and player.Team == LocalPlayer.Team) and CONFIG.colors.team or CONFIG.colors.enemy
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
                        hl.FillColor = CONFIG.colors.team
                    else
                        hl.FillColor = CONFIG.colors.enemy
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

    LocalPlayer.Idled:Connect(function()
        if state.antiafk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)

    fovCircle = Instance.new("Frame")
    fovCircle.Name = "OnyxFOV"
    fovCircle.Size = UDim2.new(0, state.fov * 2, 0, state.fov * 2)
    fovCircle.Position = UDim2.new(0.5, -state.fov, 0.5, -state.fov)
    fovCircle.BackgroundTransparency = 1
    fovCircle.BorderSizePixel = 2
    fovCircle.BorderColor3 = CONFIG.colors.accent2
    fovCircle.Parent = gui
end

local oldStart = startMainCheat
startMainCheat = function()
    startVisuals()
    oldStart()
end

keyBtn.MouseButton1Click:Connect(function()
    local key = keyInput.Text:gsub("%s+", ""):upper()

    if key == MASTER_CODE then
        keyGui:Destroy()

        local adminGui = Instance.new("ScreenGui")
        adminGui.Name = "OnyxAdmin"
        adminGui.ResetOnSpawn = false
        adminGui.Parent = game.CoreGui

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 420, 0, 280)
        frame.Position = UDim2.new(0.5, -210, 0.5, -140)
        frame.BackgroundColor3 = CONFIG.colors.bg
        frame.BackgroundTransparency = CONFIG.glass.panelTransparency
        frame.BorderSizePixel = 0
        frame.Parent = adminGui
        ApplyGlassStyle(frame)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 36)
        title.BackgroundColor3 = CONFIG.colors.panel
        title.BackgroundTransparency = 0.1
        title.Text = "ONYX — Админ-панель"
        title.TextColor3 = CONFIG.colors.accent2
        title.Font = Enum.Font.SourceSansBold
        title.TextSize = 18
        title.Parent = frame

        local keyBox = Instance.new("TextBox")
        keyBox.Size = UDim2.new(0, 380, 0, 36)
        keyBox.Position = UDim2.new(0, 20, 0, 50)
        keyBox.BackgroundColor3 = CONFIG.colors.card
        keyBox.BackgroundTransparency = 0.2
        keyBox.PlaceholderText = "Ключ (пусто — сгенерирует)"
        keyBox.Text = ""
        keyBox.TextColor3 = CONFIG.colors.text
        keyBox.Parent = frame
        ApplyGlassStyle(keyBox, true)

        local durBox = Instance.new("TextBox")
        durBox.Size = UDim2.new(0, 380, 0, 36)
        durBox.Position = UDim2.new(0, 20, 0, 96)
        durBox.BackgroundColor3 = CONFIG.colors.card
        durBox.BackgroundTransparency = 0.2
        durBox.PlaceholderText = "Срок: forever/month/week/day/hour/3month"
        durBox.Text = ""
        durBox.TextColor3 = CONFIG.colors.text
        durBox.Parent = frame
        ApplyGlassStyle(durBox, true)

        local createBtn = CreateGlassButton(frame, "Создать ключ", UDim2.new(0, 380, 0, 38), UDim2.new(0, 20, 0, 142))

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(1, 0, 0, 30)
        status.Position = UDim2.new(0, 0, 0, 190)
        status.BackgroundTransparency = 1
        status.Text = ""
        status.TextColor3 = CONFIG.colors.green
        status.Parent = frame

        createBtn.MouseButton1Click:Connect(function()
            local dur = durBox.Text:lower():gsub("%s+", "")
            if dur == "" then
                status.Text = "Укажи срок"
                status.TextColor3 = CONFIG.colors.red
                return
            end
            local newKey = keyBox.Text:gsub("%s+", ""):upper()
            if newKey == "" then newKey = generateKey() end

            local keys = loadKeys()
            if keys[newKey] then
                status.Text = "Ключ уже существует"
                status.TextColor3 = CONFIG.colors.red
                return
            end

            local d = DURATIONS[dur]
            if not d then
                status.Text = "Неверный срок"
                status.TextColor3 = CONFIG.colors.red
                return
            end

            keys[newKey] = { duration = d.duration, duration_seconds = d.duration_seconds, expires = nil }
            saveKeys(keys)
            status.Text = "Создан: " .. newKey .. " (" .. dur .. ")"
            status.TextColor3 = CONFIG.colors.green
            keyBox.Text = ""
        end)
        return
    end

    local ok, msg = checkKey(key)
    if ok then
        keyStatus.Text = "Ключ активирован! " .. msg
        keyStatus.TextColor3 = CONFIG.colors.green
        task.wait(1)
        keyGui:Destroy()
        startMainCheat()
    else
        keyStatus.Text = "Ошибка: " .. msg
        keyStatus.TextColor3 = CONFIG.colors.red
    end
end)
local function startESPVisuals()
    local gui = Instance.new("ScreenGui")
    gui.Name = "OnyxESPVisuals"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = game.CoreGui

    local espFolder = Instance.new("Folder")
    espFolder.Name = "OnyxESP"
    espFolder.Parent = gui

    local tracerFolder = Instance.new("Folder")
    tracerFolder.Name = "OnyxTracers"
    tracerFolder.Parent = gui

    local function createHealthBar(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        local bar = Instance.new("Frame")
        bar.Name = "OnyxHealth_" .. player.Name
        bar.Size = UDim2.new(0, 4, 0, 40)
        bar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        bar.BorderSizePixel = 0
        bar.Parent = espFolder

        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.Size = UDim2.new(1, 0, hum.Health / hum.MaxHealth, 0)
        fill.Position = UDim2.new(0, 0, 1 - hum.Health / hum.MaxHealth, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
        fill.BorderSizePixel = 0
        fill.Parent = bar

        return bar, fill, hum
    end

    local function createNameTag(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        local head = char:FindFirstChild("Head")
        if not head then return end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "OnyxName_" .. player.Name
        billboard.Size = UDim2.new(0, 200, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = head
        billboard.Parent = espFolder

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = player.DisplayName
        label.TextColor3 = CONFIG.colors.text
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 16
        label.Parent = billboard

        return billboard, label
    end

    local function createBox(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local box = Instance.new("Frame")
        box.Name = "OnyxBox_" .. player.Name
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 2
        box.BorderColor3 = CONFIG.colors.enemy
        box.Parent = espFolder

        return box, root
    end

    local function createTracer(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        local head = char:FindFirstChild("Head")
        if not head then return end

        local line = Instance.new("Frame")
        line.Name = "OnyxTracer_" .. player.Name
        line.BackgroundColor3 = CONFIG.colors.enemy
        line.BorderSizePixel = 0
        line.Size = UDim2.new(0, 2, 0, 2)
        line.Parent = tracerFolder

        return line, head
    end

    local function createChams(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end

        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                local hl = Instance.new("Highlight")
                hl.Name = "OnyxCham"
                hl.FillColor = CONFIG.colors.enemy
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Adornee = part
                hl.Parent = part
            end
        end
    end

    local healthBars = {}
    local nameTags = {}
    local boxes = {}
    local tracers = {}

    local function updateESP()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                local head = char:FindFirstChild("Head")
                local root = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChildOfClass("Humanoid")

                if head and root and hum then
                    local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    local rootPos, rootOnScreen = Camera:WorldToViewportPoint(root.Position)

                    if onScreen and rootOnScreen then
                        if state.boxes then
                            if not boxes[player] then
                                boxes[player] = createBox(player)
                            end
                            local box = boxes[player][1]
                            local top = headPos.Y - 20
                            local bottom = rootPos.Y + 20
                            local left = headPos.X - 20
                            local right = headPos.X + 20
                            box.Position = UDim2.new(0, left, 0, top)
                            box.Size = UDim2.new(0, right - left, 0, bottom - top)
                            box.Visible = true
                            box.BorderColor3 = (state.teamcheck and player.Team == LocalPlayer.Team) and CONFIG.colors.team or CONFIG.colors.enemy
                        elseif boxes[player] then
                            boxes[player][1].Visible = false
                        end

                        if state.healthbar then
                            if not healthBars[player] then
                                healthBars[player] = createHealthBar(player)
                            end
                            local bar = healthBars[player][1]
                            local fill = healthBars[player][2]
                            local h = healthBars[player][3]
                            bar.Position = UDim2.new(0, headPos.X - 30, 0, headPos.Y - 20)
                            bar.Visible = true
                            if h then
                                local ratio = h.Health / h.MaxHealth
                                fill.Size = UDim2.new(1, 0, ratio, 0)
                                fill.Position = UDim2.new(0, 0, 1 - ratio, 0)
                                fill.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 0)
                            end
                        elseif healthBars[player] then
                            healthBars[player][1].Visible = false
                        end

                        if state.nametags then
                            if not nameTags[player] then
                                nameTags[player] = createNameTag(player)
                            end
                            local bb = nameTags[player][1]
                            local lbl = nameTags[player][2]
                            bb.Enabled = true
                            lbl.Text = player.DisplayName .. " [" .. math.floor(hum.Health) .. "]"
                        elseif nameTags[player] then
                            nameTags[player][1].Enabled = false
                        end

                        if state.tracers then
                            if not tracers[player] then
                                tracers[player] = createTracer(player)
                            end
                            local line = tracers[player][1]
                            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                            local dist = (Vector2.new(headPos.X, headPos.Y) - center).Magnitude
                            local angle = math.deg(math.atan2(headPos.Y - center.Y, headPos.X - center.X))
                            line.Position = UDim2.new(0, center.X, 0, center.Y)
                            line.Size = UDim2.new(0, 2, 0, dist)
                            line.Rotation = angle - 90
                            line.BackgroundColor3 = (state.teamcheck and player.Team == LocalPlayer.Team) and CONFIG.colors.team or CONFIG.colors.enemy
                            line.Visible = true
                        elseif tracers[player] then
                            tracers[player][1].Visible = false
                        end

                        if state.chams then
                            createChams(player)
                        end
                    else
                        if boxes[player] then boxes[player][1].Visible = false end
                        if healthBars[player] then healthBars[player][1].Visible = false end
                        if tracers[player] then tracers[player][1].Visible = false end
                    end
                end
            end
        end
    end

    RunService.RenderStepped:Connect(updateESP)
end

local oldVisuals = startVisuals
startVisuals = function()
    oldVisuals()
    startESPVisuals()
end
local function startLogic()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local espCache = {}

    local function createESP(player)
        if player == LocalPlayer then return end
        local char = player.Character
        if not char then return end
        if espCache[player] then return end
        local hl = Instance.new("Highlight")
        hl.Name = "OnyxESP"
        hl.FillColor = (state.teamcheck and player.Team == LocalPlayer.Team) and CONFIG.colors.team or CONFIG.colors.enemy
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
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
                        hl.FillColor = CONFIG.colors.team
                    else
                        hl.FillColor = CONFIG.colors.enemy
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

    LocalPlayer.Idled:Connect(function()
        if state.antiafk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)
end

local oldStartLogic = startMainCheat
startMainCheat = function()
    oldStartLogic()
    startLogic()
end
