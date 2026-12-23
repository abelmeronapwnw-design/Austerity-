-- ============================================================================
--  CAOS KIT v1 · DELTA
--  Orbe CX -> panel propio (CARRO + BOMBA con lista de victimas)
--  Panel flotante de 4 botones al acercarte a un carro + highlight naranja
--  Nada de esto vive dentro del FALL TP.
-- ----------------------------------------------------------------------------
--  Confirmado en juego:
--   Interact(DriveSeat,"E") subir/manejar | Interact(PassengerSeat,"E") viajero
--   Interact(PassengerSeat,"F") bloquear/desbloquear | Interact(Seat dummy,"V") tienda
--   PassengerSeat es clase Seat bajo car.Body.<nombre>  (NO VehicleSeat)
--   Agarrar = TP crudo + "E" en el mismo frame + spam 8 frames
--   Dano real = avanzar / freno seco / reversa / freno seco hasta 15% HP
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local CFG = {
    proxDistance   = 45,
    proxRefresh    = 0.15,
    stealRadius    = 250,
    escapeCarDist  = 150,
    crashSpeed     = 140,
    crashTime      = 0.6,
    crashMaxCycles = 60,
    carMaxHP       = 1800,
    firePercent    = 15,
    liftHeight     = 100,
    launchSpeed    = 300,
    fallAttempts   = 40,
    height         = 80,
    fallVel        = 60,
    successDist    = 30,
    bombWait       = 1.0,
}
local SAFE_POS = Vector3.new(1250, 42, 1712)

local logLines, logBox = {}, nil
local function log(s)
    logLines[#logLines + 1] = tostring(s)
    if #logLines > 300 then table.remove(logLines, 1) end
    if logBox then logBox.Text = table.concat(logLines, "\n") end
    print("[CAOS] " .. tostring(s))
end

-- ============================ BASE ==========================================
local function getChar()
    local c = LP.Character
    return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function findSeat(car)
    return car:FindFirstChild("DriveSeat") or car:FindFirstChildWhichIsA("VehicleSeat")
end
local function passSeats(car)
    local out = {}
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("Seat") and not d:IsA("VehicleSeat") then out[#out + 1] = d end
    end
    return out
end
local function carRoot(car)
    return car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart")
end
local function listCars()
    local cars, seen = {}, {}
    local vf = workspace:FindFirstChild("Vehicles")
    for _, o in ipairs(vf and vf:GetChildren() or workspace:GetDescendants()) do
        if o:IsA("Model") and findSeat(o) and not seen[o] then
            seen[o] = true
            cars[#cars + 1] = o
        elseif o:IsA("VehicleSeat") then
            local m = o:FindFirstAncestorOfClass("Model")
            if m and not seen[m] then
                seen[m] = true
                cars[#cars + 1] = m
            end
        end
    end
    return cars
end
local function isOccupied(car)
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("Seat") and d.Occupant then return true end
    end
    local drv = car:GetAttribute("Driver")
    return drv ~= nil and drv ~= 0
end
local function nearestCar(md, emptyOnly)
    local _, _, hrp = getChar()
    if not hrp then return nil end
    local b, bd = nil, math.huge
    for _, c in ipairs(listCars()) do
        if not emptyOnly or not isOccupied(c) then
            local r = carRoot(c)
            if r then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bd then b, bd = c, d end
            end
        end
    end
    return (b and bd <= md) and b or nil
end
local function health(car)
    local st = car:FindFirstChild("Stats")
    local h = st and st:FindFirstChild("Health")
    return (h and (h:IsA("IntValue") or h:IsA("NumberValue"))) and h.Value or nil
end

local Interact = RS:WaitForChild("Events"):WaitForChild("Interact")
local function interact(seat, key)
    return pcall(function() Interact:FireServer(seat, key) end)
end
local function seated(h, seat)
    return h ~= nil and h.Sit == true and (seat == nil or h.SeatPart == seat)
end

-- ============================ MOVIMIENTO ====================================
local function rawTP(pos)
    local c, h, hrp = getChar()
    if not (c and hrp) then return false end
    local cf = CFrame.new(pos)
    pcall(function() c:PivotTo(cf) end)
    hrp.CFrame = cf
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    return true
end
local function fallTP(dest)
    for i = 1, CFG.fallAttempts do
        local c, h, hrp = getChar()
        if not (c and h and hrp) or h.Health <= 0 then return false end
        if (hrp.Position - dest).Magnitude < CFG.successDist then return true end
        pcall(function() c:PivotTo(CFrame.new(hrp.Position + Vector3.new(0, CFG.height, 0))) end)
        hrp.AssemblyLinearVelocity = Vector3.new(0, -CFG.fallVel, 0)
        local pre = i <= 10 and 1 or (i <= 20 and 2 or (i <= 30 and 4 or 6))
        for _ = 1, pre do RunService.Heartbeat:Wait() end
        local cf = CFrame.new(dest + Vector3.new(0, 4, 0))
        pcall(function() c:PivotTo(cf) end)
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        local post = i <= 15 and 3 or (i <= 30 and 5 or 8)
        for _ = 1, post do RunService.Heartbeat:Wait() end
        if (hrp.Position - dest).Magnitude < CFG.successDist then return true end
    end
    return false
end
local function fallVerified(dest, tag)
    for r = 1, 3 do
        if fallTP(dest) then log("fallTP " .. tag .. " OK") return true end
        log("fallTP " .. tag .. " reintento " .. r)
        task.wait(CFG.bombWait)
    end
    return false
end

-- ============================ ACCIONES ======================================
local busy, cancelSeq = false, false

local function stealTrick(car)
    local c, h = getChar()
    local seat = findSeat(car)
    if not (h and seat) then return false end
    rawTP(seat.Position + Vector3.new(0, 2, 0))
    interact(seat, "E")
    for _ = 1, 8 do
        RunService.Heartbeat:Wait()
        local _, hh = getChar()
        if seated(hh, seat) then return true end
        interact(seat, "E")
    end
    local _, h2 = getChar()
    return seated(h2, seat)
end
local function bringCar(car)
    if not car then log("TRAER: sin carro") return false end
    local ok = stealTrick(car)
    local got, t0 = false, os.clock()
    while os.clock() - t0 < 3 do
        task.wait(0.15)
        local _, _, hrp = getChar()
        local r = hrp and carRoot(car)
        if r and (r.Position - hrp.Position).Magnitude < 25 then got = true break end
    end
    log("TRAER montado=" .. tostring(ok) .. " carroCerca=" .. tostring(got))
    return got
end
local function crashToFire(car)
    if not car then return false end
    local _, h = getChar()
    if not seated(h, findSeat(car)) and not stealTrick(car) then
        log("DANO: no soy conductor")
        return false
    end
    local maxHP = math.max(CFG.carMaxHP, health(car) or 0)
    local target = maxHP * CFG.firePercent / 100
    log(string.format("DANO hasta <= %.0f (15%% de %.0f)", target, maxHP))
    for cyc = 1, CFG.crashMaxCycles do
        if cancelSeq then log("DANO: cancelado") return false end
        local hp = health(car)
        if hp and hp <= target then log("DANO: FUEGO hp=" .. hp) return true end
        local r = carRoot(car)
        if not r then break end
        local dir = r.CFrame.LookVector
        r.AssemblyLinearVelocity = dir * CFG.crashSpeed
        task.wait(CFG.crashTime)
        r.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.25)
        r.AssemblyLinearVelocity = -dir * CFG.crashSpeed
        task.wait(CFG.crashTime)
        r.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.25)
        if cyc % 4 == 0 then log("DANO ciclo " .. cyc .. " hp=" .. tostring(health(car))) end
    end
    return false
end
local selectedVictim = nil
local function victimPos()
    if selectedVictim and selectedVictim.Character then
        local c = selectedVictim.Character
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
            or c:FindFirstChild("Torso") or c:FindFirstChild("Head") or c.PrimaryPart
        if r then return r.Position end
    end
    return nil
end
local function bomba(car)
    if busy then log("BOMBA: ya hay una secuencia") return end
    if not car then log("BOMBA: sin carro") return end
    local vp = victimPos()
    if not vp then log("BOMBA: elige victima") return end
    busy, cancelSeq = true, false
    local _, h = getChar()
    if h and h.Sit then pcall(function() h.Sit = false end) task.wait(0.35) end
    log("BOMBA 1/5 zona segura")
    if not fallVerified(SAFE_POS, "zona") then busy = false return end
    task.wait(CFG.bombWait)
    log("BOMBA 2/5 agarrar carro")
    bringCar(car)
    task.wait(CFG.bombWait)
    log("BOMBA 3/5 dano")
    crashToFire(car)
    task.wait(0.4)
    log("BOMBA 4/5 a la victima")
    local _, h2 = getChar()
    if h2 then
        pcall(function() h2.Sit = false end)
        pcall(function() h2:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
    task.wait(0.4)
    if not fallVerified(victimPos() or vp, "victima") then busy = false return end
    task.wait(CFG.bombWait)
    log("BOMBA 5/5 llevar carro en llamas")
    bringCar(car)
    log("BOMBA ENTREGADA")
    busy = false
end
local function steal(car)
    if busy then return end
    if not car then log("ROBAR: sin carro vacio") return end
    log("ROBAR " .. car.Name .. " montado=" .. tostring(stealTrick(car)))
end
local function launch(car, targetPos)
    if busy or not car then return end
    local c, h = getChar()
    if not h then return end
    if not seated(h, findSeat(car)) and not stealTrick(car) then log("LANZAR: no monte") return end
    local r = carRoot(car)
    if not r then return end
    car:PivotTo(CFrame.new(r.Position + Vector3.new(0, CFG.liftHeight, 0)))
    r = carRoot(car)
    task.wait(0.15)
    local dir
    if targetPos then
        local v = targetPos - r.Position
        dir = Vector3.new(v.X, v.Y + 10, v.Z).Unit
    else
        dir = workspace.CurrentCamera.CFrame.LookVector
    end
    r.AssemblyLinearVelocity = dir * CFG.launchSpeed
    task.wait(0.12)
    pcall(function() h.Sit = false end)
    local _, _, hrp = getChar()
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    r.AssemblyLinearVelocity = dir * CFG.launchSpeed
    log("LANZADO " .. car.Name)
end
local function escape()
    if busy then return end
    local c, h, hrp = getChar()
    if not hrp then return end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = {c}
    rp.RespectCanCollide = true
    local hit = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, 100, 0), rp)
    if not hit then log("ESCAPE: no hay techo") return end
    local car = nearestCar(CFG.escapeCarDist, false)
    if not car then log("ESCAPE: sin carro cerca") return end
    local ps = passSeats(car)[1] or findSeat(car)
    if not ps then return end
    rawTP(ps.Position + Vector3.new(0, 2, 0))
    interact(ps, "E")
    for _ = 1, 6 do
        RunService.Heartbeat:Wait()
        local _, hh = getChar()
        if seated(hh, ps) then break end
        interact(ps, "E")
    end
    task.wait(0.3)
    local _, h2 = getChar()
    log("ESCAPE sentado=" .. tostring(h2 and h2.Sit))
    if h2 then
        pcall(function() h2.Sit = false end)
        pcall(function() h2:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end

-- ============================ UI ============================================
local old = LP.PlayerGui:FindFirstChild("CaosKitGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CaosKitGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999997
gui.IgnoreGuiInset = true
gui.Parent = LP:WaitForChild("PlayerGui")

local function new(cl, pr, pa)
    local o = Instance.new(cl)
    for k, v in pairs(pr) do o[k] = v end
    if pa then o.Parent = pa end
    return o
end
local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 7)}, p) end
local function btn(pa, t, x, y, w, h, col, fn)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = col, Text = t, TextColor3 = Color3.fromRGB(237, 242, 255),
        TextSize = 10, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 6,
    }, pa)
    corner(b, 7)
    b.MouseButton1Click:Connect(function() task.spawn(function() pcall(fn) end) end)
    return b
end

-- PANEL CX
local panel = new("Frame", {
    Size = UDim2.fromOffset(300, 380), Position = UDim2.fromOffset(12, 60),
    BackgroundColor3 = Color3.fromRGB(14, 16, 28), BackgroundTransparency = 0.04,
    Active = true, Visible = false, ZIndex = 3,
}, gui)
corner(panel, 12)
new("UIStroke", {Color = Color3.fromRGB(255, 132, 40), Thickness = 1.5}, panel)

local head = new("Frame", {
    Size = UDim2.fromOffset(300, 30), BackgroundColor3 = Color3.fromRGB(32, 37, 58),
    Active = true, ZIndex = 6,
}, panel)
corner(head, 12)
new("TextLabel", {
    Size = UDim2.fromOffset(120, 30), Position = UDim2.fromOffset(10, 0),
    BackgroundTransparency = 1, Text = "CAOS KIT", TextColor3 = Color3.fromRGB(255, 132, 40),
    TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 7,
}, head)
btn(head, "STOP", 232, 4, 34, 22, Color3.fromRGB(44, 51, 76), function()
    cancelSeq = true
    log("STOP solicitado")
end)
btn(head, "X", 270, 4, 24, 22, Color3.fromRGB(44, 51, 76), function() panel.Visible = false end)

local orb = new("TextButton", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -52, 0.4, 0),
    BackgroundColor3 = Color3.fromRGB(255, 132, 40), Text = "CX",
    TextColor3 = Color3.fromRGB(10, 12, 20), TextSize = 12, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 40,
}, gui)
corner(orb, 22)
orb.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)

-- VICTIMAS
new("TextLabel", {
    Size = UDim2.fromOffset(120, 14), Position = UDim2.fromOffset(8, 34),
    BackgroundTransparency = 1, Text = "VICTIMAS (BOMBA)", TextColor3 = Color3.fromRGB(255, 76, 96),
    TextSize = 9, Font = Enum.Font.GothamBold, ZIndex = 5,
}, panel)
local vicList = new("ScrollingFrame", {
    Size = UDim2.fromOffset(284, 78), Position = UDim2.fromOffset(8, 50),
    BackgroundColor3 = Color3.fromRGB(22, 26, 42), BorderSizePixel = 0,
    ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(255, 76, 96),
    CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 5,
}, panel)
corner(vicList, 6)
local function refreshVic()
    for _, ch in ipairs(vicList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local y = 3
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP then
            local b = new("TextButton", {
                Size = UDim2.fromOffset(272, 22), Position = UDim2.fromOffset(4, y),
                BackgroundColor3 = (selectedVictim == pl) and Color3.fromRGB(255, 76, 96) or Color3.fromRGB(44, 51, 76),
                Text = pl.DisplayName .. " @" .. pl.Name, TextColor3 = Color3.fromRGB(237, 242, 255),
                TextSize = 10, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false, ZIndex = 6,
            }, vicList)
            corner(b, 5)
            b.MouseButton1Click:Connect(function()
                selectedVictim = pl
                refreshVic()
                log("victima=" .. pl.Name)
            end)
            y = y + 25
        end
    end
    vicList.CanvasSize = UDim2.fromOffset(0, math.max(y + 4, 10))
end

local function curCar() return nearestCar(600, false) end

-- SECCION CARRO
new("TextLabel", {
    Size = UDim2.fromOffset(120, 14), Position = UDim2.fromOffset(8, 132),
    BackgroundTransparency = 1, Text = "CARRO", TextColor3 = Color3.fromRGB(0, 209, 255),
    TextSize = 9, Font = Enum.Font.GothamBold, ZIndex = 5,
}, panel)
btn(panel, "TRAER (AGARRAR)", 8, 148, 138, 30, Color3.fromRGB(0, 209, 255), function()
    local c = curCar() if c then bringCar(c) else log("sin carro") end
end)
btn(panel, "DANO CHOQUE", 154, 148, 138, 30, Color3.fromRGB(255, 187, 56), function()
    local c = curCar() if c then crashToFire(c) else log("sin carro") end
end)
btn(panel, "LANZAR (MIRA)", 8, 182, 138, 28, Color3.fromRGB(160, 94, 255), function()
    local c = curCar() if c then launch(c, nil) else log("sin carro") end
end)
btn(panel, "LANZAR (VICTIMA)", 154, 182, 138, 28, Color3.fromRGB(160, 94, 255), function()
    local c = curCar() if c then launch(c, victimPos()) else log("sin carro") end
end)
btn(panel, "ROBAR VACIO", 8, 214, 138, 28, Color3.fromRGB(0, 206, 132), function()
    steal(nearestCar(CFG.stealRadius, true))
end)
btn(panel, "ESCAPE CERRADO", 154, 214, 138, 28, Color3.fromRGB(255, 76, 96), escape)

-- SECCION BOMBA
new("TextLabel", {
    Size = UDim2.fromOffset(120, 14), Position = UDim2.fromOffset(8, 246),
    BackgroundTransparency = 1, Text = "BOMBA", TextColor3 = Color3.fromRGB(255, 76, 96),
    TextSize = 9, Font = Enum.Font.GothamBold, ZIndex = 5,
}, panel)
btn(panel, "BOMBA COMPLETA", 8, 262, 284, 34, Color3.fromRGB(255, 76, 96), function()
    local c = curCar() if c then bomba(c) else log("sin carro") end
end)

logBox = new("TextBox", {
    Size = UDim2.fromOffset(284, 74), Position = UDim2.fromOffset(8, 300),
    BackgroundColor3 = Color3.fromRGB(22, 26, 42), TextColor3 = Color3.fromRGB(237, 242, 255),
    TextSize = 9, Font = Enum.Font.Code, TextWrapped = true, MultiLine = true,
    TextEditable = false, ClearTextOnFocus = false, Text = "",
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5,
}, panel)
corner(logBox, 6)

-- PANEL PROXIMIDAD + HIGHLIGHT
local prox = new("Frame", {
    Size = UDim2.fromOffset(240, 104), Position = UDim2.new(0.5, -120, 1, -116),
    BackgroundColor3 = Color3.fromRGB(14, 16, 28), BackgroundTransparency = 0.1,
    Visible = false, ZIndex = 30,
}, gui)
corner(prox, 12)
new("UIStroke", {Color = Color3.fromRGB(255, 132, 40), Thickness = 1.5}, prox)
local proxName = new("TextLabel", {
    Size = UDim2.fromOffset(220, 16), Position = UDim2.fromOffset(10, 6),
    BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(237, 242, 255),
    TextSize = 12, Font = Enum.Font.GothamBold, ZIndex = 31,
}, prox)

local proxCar, proxHL = nil, nil
local function setHighlight(car)
    if proxHL then proxHL:Destroy() proxHL = nil end
    if car then
        proxHL = Instance.new("Highlight")
        proxHL.Name = "CaosHighlight"
        proxHL.Adornee = car
        proxHL.FillColor = Color3.fromRGB(255, 132, 40)
        proxHL.FillTransparency = 0.62
        proxHL.OutlineColor = Color3.fromRGB(255, 132, 40)
        proxHL.OutlineTransparency = 0
        proxHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        proxHL.Parent = gui
    end
end

local function hop(seat)
    local c, h, hrp = getChar()
    if not (hrp and seat) then return false end
    local d = (seat.Position - hrp.Position).Magnitude
    if d <= 7 then return true end
    if d <= 20 then
        pcall(function() c:PivotTo(CFrame.new(seat.Position + Vector3.new(0, 2, 0))) end)
        task.wait(0.1)
        return true
    end
    log("acercate mas (estas a " .. string.format("%.0f", d) .. ")")
    return false
end

btn(prox, "SUBIR", 10, 34, 105, 26, Color3.fromRGB(0, 206, 132), function()
    if not proxCar then return end
    local s = findSeat(proxCar)
    if not s or not hop(s) then return end
    interact(s, "E")
    task.wait(0.35)
    local _, h = getChar()
    log("SUBIR ok=" .. tostring(seated(h, s)))
end)
btn(prox, "VIAJERO", 125, 34, 105, 26, Color3.fromRGB(0, 209, 255), function()
    if not proxCar then return end
    local ps = passSeats(proxCar)[1]
    if not ps then log("sin PassengerSeat") return end
    if not hop(ps) then return end
    interact(ps, "E")
    task.wait(0.35)
    local _, h = getChar()
    log("VIAJERO ok=" .. tostring(seated(h, ps)))
end)

local blockState = {}
local blockBtn
blockBtn = btn(prox, "BLOQUEAR", 10, 64, 105, 26, Color3.fromRGB(255, 187, 56), function()
    if not proxCar then return end
    local ps = passSeats(proxCar)[1]
    if not ps then log("sin PassengerSeat") return end
    if not hop(ps) then return end
    interact(ps, "F")
    blockState[proxCar] = not blockState[proxCar]
    blockBtn.Text = blockState[proxCar] and "DESBLOQ." or "BLOQUEAR"
    log("F -> " .. proxCar.Name .. " estado=" .. tostring(blockState[proxCar]))
end)
btn(prox, "TIENDA", 125, 64, 105, 26, Color3.fromRGB(160, 94, 255), function()
    if not proxCar then return end
    interact(Instance.new("Seat"), "V")
    log("TIENDA (V) -> " .. proxCar.Name)
end)

-- ============================ LOOP DE PROXIMIDAD ============================
local accProx = 0
RunService.Heartbeat:Connect(function(dt)
    accProx = accProx + dt
    if accProx < CFG.proxRefresh then return end
    accProx = 0
    local _, h, hrp = getChar()
    if not hrp then
        prox.Visible = false
        if proxCar then proxCar = nil setHighlight(nil) end
        return
    end
    local car = nearestCar(CFG.proxDistance, false)
    if car ~= proxCar then
        proxCar = car
        setHighlight(car)
        if blockBtn then blockBtn.Text = (car and blockState[car]) and "DESBLOQ." or "BLOQUEAR" end
    end
    if not car then prox.Visible = false return end
    local r = carRoot(car)
    proxName.Text = string.format("%s  ·  %.0fm", car.Name, r and (r.Position - hrp.Position).Magnitude or 0)
    local seat = h and h.SeatPart
    prox.Visible = not (h and h.Sit and seat and seat:IsDescendantOf(car))
end)

-- ============================ EVENTOS =======================================
Players.PlayerAdded:Connect(function() task.wait(0.3) refreshVic() end)
Players.PlayerRemoving:Connect(function(pl)
    if selectedVictim == pl then selectedVictim = nil end
    task.wait(0.3)
    refreshVic()
end)
LP.CharacterAdded:Connect(function() task.wait(0.4) refreshVic() end)

refreshVic()
log("CAOS KIT listo · orbe CX = panel")
