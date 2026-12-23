--[[
    Waypoint TP v4 para Delta

    Fixes:
    - Sin delays apilados: 1 espera entre paradas + 1 espera de subida (opcional)
    - Sin lock que saltaba TPs
    - Ajustes se aplican mientras escribes (Fix FocusLost en Delta)
    - Delay 0 = máximo (~60 TP/s)
    - Spam por parada configurable
    - Contador de TPs visible
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ==================== CONFIGURACIÓN ====================
local Config = {
    delayParadas = 0.5,       -- Espera entre parada y parada (0 = máximo)
    delaySubida = 0.1,        -- Espera entre subida y destino (solo si subida ON)
    spamPorParada = 1,        -- Cuántas veces repetir el TP en cada destino
    maxTP = 0,                -- Paradas máximas, 0 = infinito
    alturaArriba = 15,        -- Altura del TP hacia arriba
    tpArribaActivo = false,
    idaYvuelta = false
}

-- ==================== DATOS ====================
local waypoints = {}
local selectedOrder = {}
local selectedSet = {}

local waypointFloatButtons = {}
local waypointFloatActive = {}

local idCounter = 0
local seqIndex = 1
local seqDir = 1
local autoActive = false
local tpDone = 0
local statusText = ""
local notifyToken = 0

-- ==================== UTILIDADES ====================
local function clamp(n, min, max)
    return math.max(min, math.min(max, n))
end

local function round(obj, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = obj
end

local function circle(obj)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = obj
end

-- ==================== GUI PARENT ====================
local guiParent = LocalPlayer:WaitForChild("PlayerGui")
if type(gethui) == "function" then
    local ok, h = pcall(gethui)
    if ok and h then
        guiParent = h
    end
end

-- ==================== GUI BASE ====================
local gui = Instance.new("ScreenGui")
gui.Name = "WaypointTP_v4"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.Parent = guiParent

local mainButton = Instance.new("TextButton")
mainButton.Size = UDim2.new(0, 75, 0, 45)
mainButton.Position = UDim2.new(0, 15, 0.45, 0)
mainButton.BackgroundColor3 = Color3.fromRGB(45, 45, 70)
mainButton.TextColor3 = Color3.fromRGB(255, 255, 255)
mainButton.Text = "TP Menu"
mainButton.TextSize = 14
mainButton.Font = Enum.Font.GothamBold
mainButton.BorderSizePixel = 0
mainButton.Parent = gui
round(mainButton, 10)

local camera = workspace.CurrentCamera
local screenX, screenY = 900, 700
if camera then
    screenX = camera.ViewportSize.X
    screenY = camera.ViewportSize.Y
end

local panelW = clamp(screenX * 0.95, 280, 440)
local panelH = clamp(screenY * 0.82, 390, 580)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, panelW, 0, panelH)
panel.Position = UDim2.new(0.5, -panelW / 2, 0.5, -panelH / 2)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Active = true
panel.Parent = gui
round(panel, 12)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.Position = UDim2.new(0, 0, 0, 0)
topBar.BackgroundColor3 = Color3.fromRGB(38, 38, 60)
topBar.BorderSizePixel = 0
topBar.Parent = panel
round(topBar, 12)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Waypoint TP v4"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 28, 0, 28)
closeButton.Position = UDim2.new(1, -33, 0, 4)
closeButton.BackgroundColor3 = Color3.fromRGB(170, 60, 60)
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Text = "X"
closeButton.TextSize = 14
closeButton.Font = Enum.Font.GothamBold
closeButton.BorderSizePixel = 0
closeButton.Parent = topBar
round(closeButton, 6)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -10, 0, 28)
tabBar.Position = UDim2.new(0, 5, 0, 40)
tabBar.BackgroundTransparency = 1
tabBar.Parent = panel

local tabWaypoints = Instance.new("TextButton")
tabWaypoints.Size = UDim2.new(0.5, -3, 1, 0)
tabWaypoints.Position = UDim2.new(0, 0, 0, 0)
tabWaypoints.BackgroundColor3 = Color3.fromRGB(70, 70, 110)
tabWaypoints.TextColor3 = Color3.fromRGB(255, 255, 255)
tabWaypoints.Text = "Waypoints"
tabWaypoints.TextSize = 13
tabWaypoints.Font = Enum.Font.GothamBold
tabWaypoints.BorderSizePixel = 0
tabWaypoints.Parent = tabBar
round(tabWaypoints, 6)

local tabSettings = Instance.new("TextButton")
tabSettings.Size = UDim2.new(0.5, -3, 1, 0)
tabSettings.Position = UDim2.new(0.5, 3, 0, 0)
tabSettings.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
tabSettings.TextColor3 = Color3.fromRGB(255, 255, 255)
tabSettings.Text = "Ajustes"
tabSettings.TextSize = 13
tabSettings.Font = Enum.Font.GothamBold
tabSettings.BorderSizePixel = 0
tabSettings.Parent = tabBar
round(tabSettings, 6)

local waypointsPage = Instance.new("Frame")
waypointsPage.Size = UDim2.new(1, -10, 1, -80)
waypointsPage.Position = UDim2.new(0, 5, 0, 74)
waypointsPage.BackgroundTransparency = 1
waypointsPage.Visible = true
waypointsPage.Parent = panel

local settingsPage = Instance.new("Frame")
settingsPage.Size = UDim2.new(1, -10, 1, -80)
settingsPage.Position = UDim2.new(0, 5, 0, 74)
settingsPage.BackgroundTransparency = 1
settingsPage.Visible = false
settingsPage.Parent = panel

-- ==================== PÁGINA WAYPOINTS ====================
local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, 0, 0, 42)
infoLabel.Position = UDim2.new(0, 0, 0, 0)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = ""
infoLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
infoLabel.TextSize = 12
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.TextWrapped = true
infoLabel.Parent = waypointsPage

local buttonRow = Instance.new("Frame")
buttonRow.Size = UDim2.new(1, 0, 0, 30)
buttonRow.Position = UDim2.new(0, 0, 0, 46)
buttonRow.BackgroundTransparency = 1
buttonRow.Parent = waypointsPage

local function makeButton(parent, text, pos, size, color)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = parent
    round(btn, 6)
    return btn
end

local btnGuardar = makeButton(buttonRow, "Guardar", UDim2.new(0, 0, 0, 0), UDim2.new(0.24, 0, 1, 0), Color3.fromRGB(55, 130, 65))
local btnLimpiar = makeButton(buttonRow, "Limpiar", UDim2.new(0.253, 0, 0, 0), UDim2.new(0.24, 0, 1, 0), Color3.fromRGB(160, 60, 60))
local btnSelTodos = makeButton(buttonRow, "Sel Todos", UDim2.new(0.506, 0, 0, 0), UDim2.new(0.24, 0, 1, 0), Color3.fromRGB(70, 100, 160))
local btnQuitarSel = makeButton(buttonRow, "Quitar Sel", UDim2.new(0.759, 0, 0, 0), UDim2.new(0.241, 0, 1, 0), Color3.fromRGB(120, 90, 40))

local wpScroll = Instance.new("ScrollingFrame")
wpScroll.Position = UDim2.new(0, 0, 0, 82)
wpScroll.Size = UDim2.new(1, 0, 1, -175)
wpScroll.BackgroundTransparency = 1
wpScroll.BorderSizePixel = 0
wpScroll.ScrollBarThickness = 4
wpScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
wpScroll.ScrollingDirection = Enum.ScrollingDirection.Y
wpScroll.Parent = waypointsPage

local wpListLayout = Instance.new("UIListLayout")
wpListLayout.Padding = UDim.new(0, 4)
wpListLayout.SortOrder = Enum.SortOrder.LayoutOrder
wpListLayout.Parent = wpScroll

local bottomControls = Instance.new("Frame")
bottomControls.Size = UDim2.new(1, 0, 0, 86)
bottomControls.Position = UDim2.new(0, 0, 1, -88)
bottomControls.BackgroundTransparency = 1
bottomControls.Parent = waypointsPage

local btnAuto = makeButton(bottomControls, "Iniciar Secuencia Auto", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 34), Color3.fromRGB(80, 80, 150))
local btnFloat = makeButton(bottomControls, "Mostrar Botón TP", UDim2.new(0, 0, 0, 38), UDim2.new(0.49, 0, 0, 34), Color3.fromRGB(120, 70, 200))
local btnManual = makeButton(bottomControls, "TP Siguiente", UDim2.new(0.51, 0, 0, 38), UDim2.new(0.49, 0, 0, 34), Color3.fromRGB(60, 120, 190))

-- ==================== PÁGINA AJUSTES ====================
local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.Position = UDim2.new(0, 0, 0, 0)
settingsScroll.BackgroundTransparency = 1
settingsScroll.BorderSizePixel = 0
settingsScroll.ScrollBarThickness = 4
settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
settingsScroll.Parent = settingsPage

local settingsContainer = Instance.new("Frame")
settingsContainer.Size = UDim2.new(1, -8, 0, 0)
settingsContainer.Position = UDim2.new(0, 4, 0, 0)
settingsContainer.BackgroundTransparency = 1
settingsContainer.Parent = settingsScroll

pcall(function()
    settingsContainer.AutomaticSize = Enum.AutomaticSize.Y
end)

local settingsList = Instance.new("UIListLayout")
settingsList.Padding = UDim.new(0, 5)
settingsList.SortOrder = Enum.SortOrder.LayoutOrder
settingsList.Parent = settingsContainer

local settingOrder = 0

local function updateSettingsCanvas()
    settingsScroll.CanvasSize = UDim2.new(0, 0, 0, settingsList.AbsoluteContentSize.Y + 20)
end

settingsList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    task.defer(updateSettingsCanvas)
end)

-- FIX: los valores se aplican MIENTRAS escribes, no solo al salir del TextBox
local function addNumberRow(labelText, default, onChange)
    settingOrder = settingOrder + 1

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(38, 38, 55)
    row.BorderSizePixel = 0
    row.LayoutOrder = settingOrder
    row.Parent = settingsContainer
    round(row, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.62, -8, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = row

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.38, -10, 0, 24)
    box.Position = UDim2.new(0.62, 0, 0, 4)
    box.BackgroundColor3 = Color3.fromRGB(60, 60, 85)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Text = tostring(default)
    box.PlaceholderText = tostring(default)
    box.TextSize = 12
    box.Font = Enum.Font.Gotham
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.Parent = row
    round(box, 5)

    local current = default

    box:GetPropertyChangedSignal("Text"):Connect(function()
        local v = tonumber(box.Text)
        if v then
            current = v
            onChange(v)
        end
    end)

    box.FocusLost:Connect(function()
        local v = tonumber(box.Text)
        if v == nil then
            box.Text = tostring(current)
        else
            box.Text = tostring(v)
        end
    end)

    onChange(current)
end

local function addToggleRow(labelText, default, onChange)
    settingOrder = settingOrder + 1

    local state = default

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(38, 38, 55)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.LayoutOrder = settingOrder
    btn.TextWrapped = true
    btn.Parent = settingsContainer
    round(btn, 6)

    local function update()
        if state then
            btn.Text = labelText .. ": ON"
            btn.BackgroundColor3 = Color3.fromRGB(45, 110, 60)
        else
            btn.Text = labelText .. ": OFF"
            btn.BackgroundColor3 = Color3.fromRGB(110, 45, 45)
        end
    end

    btn.MouseButton1Click:Connect(function()
        state = not state
        update()
        onChange(state)
    end)

    update()
end

local function addNote(text)
    settingOrder = settingOrder + 1

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 60)
    label.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(210, 210, 210)
    label.TextSize = 11
    label.Font = Enum.Font.Gotham
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.BorderSizePixel = 0
    label.LayoutOrder = settingOrder
    label.Parent = settingsContainer
    round(label, 6)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 5)
    padding.PaddingLeft = UDim.new(0, 6)
    padding.PaddingRight = UDim.new(0, 6)
    padding.Parent = label
end

addNumberRow("Delay entre paradas (seg)", Config.delayParadas, function(v)
    Config.delayParadas = math.max(0, v)
end)

addNumberRow("Delay subida (seg)", Config.delaySubida, function(v)
    Config.delaySubida = math.max(0, v)
end)

addNumberRow("Spam por parada", Config.spamPorParada, function(v)
    Config.spamPorParada = math.max(1, math.floor(v))
end)

addNumberRow("TP máximos, 0 = infinito", Config.maxTP, function(v)
    Config.maxTP = math.max(0, math.floor(v))
end)

addNumberRow("Altura TP hacia arriba", Config.alturaArriba, function(v)
    Config.alturaArriba = v
end)

addToggleRow("TP hacia arriba antes del destino", Config.tpArribaActivo, function(v)
    Config.tpArribaActivo = v
end)

addToggleRow("Ida y vuelta (A > B > A)", Config.idaYvuelta, function(v)
    Config.idaYvuelta = v
end)

addNote("Delay 0 = lo más rápido posible (~60 TP/s). Spam por parada repite el TP en el mismo destino antes de avanzar. TP máximos cuenta paradas, no spams. Los valores se aplican al escribirlos.")
addNote("El botón '+' de cada waypoint crea un botón circular arrastrable en pantalla para TP directo.")

task.defer(updateSettingsCanvas)

-- ==================== BOTÓN FLOTANTE GLOBAL ====================
local floatButton = Instance.new("TextButton")
floatButton.Size = UDim2.new(0, 60, 0, 60)
floatButton.Position = UDim2.new(0.82, -70, 0.55, 0)
floatButton.BackgroundColor3 = Color3.fromRGB(120, 60, 220)
floatButton.TextColor3 = Color3.fromRGB(255, 255, 255)
floatButton.Text = "TP"
floatButton.TextSize = 18
floatButton.Font = Enum.Font.GothamBold
floatButton.BorderSizePixel = 0
floatButton.Visible = false
floatButton.ZIndex = 10
floatButton.Parent = gui
circle(floatButton)

-- ==================== FUNCIONES ====================
local function resetSequencePointer()
    seqIndex = 1
    seqDir = 1
end

local function getWaypointById(id)
    for _, wp in ipairs(waypoints) do
        if wp.id == id then
            return wp
        end
    end
    return nil
end

local function updateInfo()
    local routeNames = {}
    for _, id in ipairs(selectedOrder) do
        local wp = getWaypointById(id)
        if wp then
            table.insert(routeNames, wp.name)
        end
    end

    local routeText = "Ninguna"
    if #routeNames > 0 then
        routeText = table.concat(routeNames, " > ")
    end

    local extra = ""
    if statusText ~= "" then
        extra = "\nEstado: " .. statusText
    end

    infoLabel.Text = string.format(
        "Waypoints: %d | Sel: %d | TPs: %d\nRuta: %s%s",
        #waypoints,
        #selectedOrder,
        tpDone,
        routeText,
        extra
    )
end

local function notify(msg)
    notifyToken = notifyToken + 1
    local token = notifyToken
    statusText = msg
    updateInfo()

    task.delay(2.5, function()
        if token == notifyToken then
            statusText = ""
            updateInfo()
        end
    end)
end

-- Forward declarations
local refreshList
local destroyWaypointFloat
local makeDraggableClickable

local function deleteWaypoint(id)
    if autoActive then
        notify("Detén la secuencia antes de editar waypoints.")
        return
    end

    destroyWaypointFloat(id)

    for i, wp in ipairs(waypoints) do
        if wp.id == id then
            table.remove(waypoints, i)
            break
        end
    end

    selectedSet[id] = nil
    for i, selId in ipairs(selectedOrder) do
        if selId == id then
            table.remove(selectedOrder, i)
            break
        end
    end

    resetSequencePointer()
    refreshList()
    notify("Waypoint eliminado.")
end

local function toggleSelect(id)
    if autoActive then
        notify("Detén la secuencia antes de cambiar la selección.")
        return
    end

    if selectedSet[id] then
        selectedSet[id] = nil
        for i, selId in ipairs(selectedOrder) do
            if selId == id then
                table.remove(selectedOrder, i)
                break
            end
        end
    else
        selectedSet[id] = true
        table.insert(selectedOrder, id)
    end

    resetSequencePointer()
    refreshList()
end

local function getRootPart()
    local char = LocalPlayer.Character
    if not char then
        char = LocalPlayer.CharacterAdded:Wait()
    end

    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
        root = char:WaitForChild("HumanoidRootPart", 3)
    end

    return root
end

-- ==================== MOTOR DE TP (SIN LOCK, SIN DELAYS APILADOS) ====================
local function doStop(destPos)
    -- Subida opcional: solo si está activada, con su propio delay
    if Config.tpArribaActivo then
        local root = getRootPart()
        if root then
            root.CFrame = root.CFrame + Vector3.new(0, Config.alturaArriba, 0)
            if Config.delaySubida > 0 then
                task.wait(Config.delaySubida)
            else
                task.wait()
            end
        end
    end

    -- Spam al destino: cada repetición en un frame distinto para que cuente
    local reps = math.max(1, math.floor(Config.spamPorParada))
    for i = 1, reps do
        local root = getRootPart()
        if root then
            root.CFrame = CFrame.new(destPos)
        end
        if i < reps then
            task.wait()
        end
    end

    tpDone = tpDone + 1
    updateInfo()
end

-- Espera que se puede interrumpir al detener la secuencia
local function waitInterruptible(t)
    t = math.max(0, tonumber(t) or 0)
    if t <= 0 then
        task.wait()
        return
    end

    local elapsed = 0
    while elapsed < t and autoActive do
        elapsed = elapsed + task.wait()
    end
end

-- ==================== ARRASTRE ====================
local function makePanelDraggable(dragFrame, handle)
    local dragging = false
    local dragStart = nil
    local startPos = nil

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = dragFrame.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            dragFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeDraggableClickable = function(obj, onClick)
    local dragging = false
    local moved = false
    local dragStart = nil
    local startPos = nil

    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = obj.Position
        end
    end)

    local changedConn = UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart

            if math.abs(delta.X) > 8 or math.abs(delta.Y) > 8 then
                moved = true
            end

            if moved then
                obj.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    obj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false

            if not moved and onClick then
                onClick()
            end
        end
    end)

    local endedConn = UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    obj.Destroying:Connect(function()
        pcall(function()
            changedConn:Disconnect()
        end)
        pcall(function()
            endedConn:Disconnect()
        end)
    end)
end

-- ==================== BOTONES FLOTANTES POR WAYPOINT ====================
destroyWaypointFloat = function(id)
    local btn = waypointFloatButtons[id]
    if btn then
        btn:Destroy()
    end

    waypointFloatButtons[id] = nil
    waypointFloatActive[id] = false
end

local function createWaypointFloat(wp)
    if waypointFloatButtons[wp.id] then
        waypointFloatButtons[wp.id].Visible = true
        waypointFloatActive[wp.id] = true
        return
    end

    local activeCount = 0
    for _, isActive in pairs(waypointFloatActive) do
        if isActive then
            activeCount = activeCount + 1
        end
    end

    local btn = Instance.new("TextButton")
    btn.Name = "FloatWP_" .. tostring(wp.id)
    btn.Size = UDim2.new(0, 44, 0, 44)
    btn.Position = UDim2.new(0.8, -55, 0.2 + ((activeCount % 7) * 0.09), 0)
    btn.BackgroundColor3 = Color3.fromRGB(95, 60, 180)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = tostring(wp.id)
    btn.TextSize = 16
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.ZIndex = 20
    btn.Parent = gui
    circle(btn)

    makeDraggableClickable(btn, function()
        task.spawn(function()
            doStop(wp.position)
        end)
    end)

    waypointFloatButtons[wp.id] = btn
    waypointFloatActive[wp.id] = true
end

local function toggleWaypointFloat(id)
    local wp = getWaypointById(id)
    if not wp then
        return
    end

    if waypointFloatActive[id] then
        destroyWaypointFloat(id)
    else
        createWaypointFloat(wp)
    end

    refreshList()
end

-- ==================== SECUENCIA ====================
local function getRouteIds()
    if #selectedOrder > 0 then
        return selectedOrder
    end

    local ids = {}
    for _, wp in ipairs(waypoints) do
        table.insert(ids, wp.id)
    end

    return ids
end

local function getNextPosition()
    local ids = getRouteIds()
    if #ids == 0 then
        return nil
    end

    if seqIndex < 1 or seqIndex > #ids then
        seqIndex = 1
        seqDir = 1
    end

    local wp = getWaypointById(ids[seqIndex])
    if not wp then
        return nil
    end

    if Config.idaYvuelta and #ids >= 2 then
        if seqDir == 1 then
            if seqIndex == #ids then
                seqDir = -1
                seqIndex = #ids - 1
            else
                seqIndex = seqIndex + 1
            end
        else
            if seqIndex == 1 then
                seqDir = 1
                seqIndex = 2
            else
                seqIndex = seqIndex - 1
            end
        end
    else
        seqIndex = (seqIndex % #ids) + 1
    end

    return wp.position
end

local function manualNext()
    if autoActive then
        notify("La secuencia automática ya está corriendo.")
        return
    end

    local ids = getRouteIds()
    if #ids == 0 then
        notify("No hay waypoints guardados.")
        return
    end

    task.spawn(function()
        local pos = getNextPosition()
        if pos then
            doStop(pos)
        end
    end)
end

local function stopAuto(message)
    autoActive = false
    btnAuto.Text = "Iniciar Secuencia Auto"
    btnAuto.BackgroundColor3 = Color3.fromRGB(80, 80, 150)

    if message then
        notify(message)
    end
end

local function startAuto()
    if autoActive then
        stopAuto("Secuencia detenida.")
        return
    end

    if #selectedOrder < 2 then
        notify("Selecciona mínimo 2 waypoints para iniciar la secuencia.")
        return
    end

    autoActive = true
    btnAuto.Text = "Detener Secuencia Auto"
    btnAuto.BackgroundColor3 = Color3.fromRGB(160, 60, 60)

    seqIndex = 1
    seqDir = 1
    tpDone = 0
    updateInfo()

    local done = 0

    task.spawn(function()
        while autoActive do
            -- FIX: 0 = infinito de verdad (el valor ya se aplicó al escribirlo)
            if Config.maxTP > 0 and done >= Config.maxTP then
                stopAuto("Límite de TP alcanzado (" .. done .. ").")
                return
            end

            local pos = getNextPosition()
            if not pos then
                stopAuto("Ruta inválida.")
                return
            end

            doStop(pos)
            done = done + 1

            if not autoActive then
                return
            end

            -- UNA sola espera entre paradas (nada de delays apilados)
            waitInterruptible(Config.delayParadas)
        end

        if autoActive then
            stopAuto("Secuencia finalizada.")
        end
    end)
end

local floatVisible = false
local function toggleFloatButton()
    floatVisible = not floatVisible
    floatButton.Visible = floatVisible

    if floatVisible then
        btnFloat.Text = "Ocultar Botón TP"
    else
        btnFloat.Text = "Mostrar Botón TP"
    end
end

local function updateWpCanvas()
    wpScroll.CanvasSize = UDim2.new(0, 0, 0, wpListLayout.AbsoluteContentSize.Y + 6)
end

wpListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateWpCanvas)

refreshList = function()
    for _, child in ipairs(wpScroll:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end

    local orderMap = {}
    for i, id in ipairs(selectedOrder) do
        orderMap[id] = i
    end

    for idx, wp in ipairs(waypoints) do
        local item = Instance.new("Frame")
        item.Size = UDim2.new(1, -8, 0, 38)
        item.BackgroundColor3 = Color3.fromRGB(40, 40, 58)
        item.BorderSizePixel = 0
        item.LayoutOrder = idx
        item.Parent = wpScroll
        round(item, 6)

        local posText = string.format("%.0f, %.0f, %.0f", wp.position.X, wp.position.Y, wp.position.Z)
        local selectText = wp.name .. " | " .. posText

        if orderMap[wp.id] then
            selectText = "[" .. orderMap[wp.id] .. "] " .. selectText
        end

        local selectBtn = Instance.new("TextButton")
        selectBtn.Size = UDim2.new(1, -100, 1, 0)
        selectBtn.Position = UDim2.new(0, 0, 0, 0)
        selectBtn.Text = selectText
        selectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        selectBtn.TextSize = 12
        selectBtn.Font = Enum.Font.Gotham
        selectBtn.TextXAlignment = Enum.TextXAlignment.Left
        selectBtn.TextWrapped = true
        selectBtn.BorderSizePixel = 0
        selectBtn.Parent = item

        if orderMap[wp.id] then
            selectBtn.BackgroundColor3 = Color3.fromRGB(55, 110, 70)
        else
            selectBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 78)
        end

        selectBtn.MouseButton1Click:Connect(function()
            toggleSelect(wp.id)
        end)

        local floatCreateBtn = Instance.new("TextButton")
        floatCreateBtn.Size = UDim2.new(0, 28, 0, 28)
        floatCreateBtn.Position = UDim2.new(1, -94, 0, 5)
        floatCreateBtn.Text = waypointFloatActive[wp.id] and "-" or "+"
        floatCreateBtn.TextSize = 14
        floatCreateBtn.Font = Enum.Font.GothamBold
        floatCreateBtn.BorderSizePixel = 0
        floatCreateBtn.Parent = item

        if waypointFloatActive[wp.id] then
            floatCreateBtn.BackgroundColor3 = Color3.fromRGB(60, 150, 80)
        else
            floatCreateBtn.BackgroundColor3 = Color3.fromRGB(95, 60, 170)
        end

        circle(floatCreateBtn)

        floatCreateBtn.MouseButton1Click:Connect(function()
            toggleWaypointFloat(wp.id)
        end)

        local tpBtn = Instance.new("TextButton")
        tpBtn.Size = UDim2.new(0, 28, 0, 28)
        tpBtn.Position = UDim2.new(1, -62, 0, 5)
        tpBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 190)
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Text = "TP"
        tpBtn.TextSize = 11
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.BorderSizePixel = 0
        tpBtn.Parent = item
        circle(tpBtn)

        tpBtn.MouseButton1Click:Connect(function()
            task.spawn(function()
                doStop(wp.position)
            end)
        end)

        local delBtn = Instance.new("TextButton")
        delBtn.Size = UDim2.new(0, 28, 0, 28)
        delBtn.Position = UDim2.new(1, -30, 0, 5)
        delBtn.BackgroundColor3 = Color3.fromRGB(170, 60, 60)
        delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        delBtn.Text = "X"
        delBtn.TextSize = 11
        delBtn.Font = Enum.Font.GothamBold
        delBtn.BorderSizePixel = 0
        delBtn.Parent = item
        circle(delBtn)

        delBtn.MouseButton1Click:Connect(function()
            deleteWaypoint(wp.id)
        end)
    end

    task.defer(updateWpCanvas)
    updateInfo()
end

local function addWaypoint()
    local root = getRootPart()
    if not root then
        notify("No se encontró tu personaje.")
        return
    end

    idCounter = idCounter + 1

    table.insert(waypoints, {
        id = idCounter,
        name = "WP " .. idCounter,
        position = root.Position
    })

    refreshList()
    notify("Waypoint guardado.")
end

local function clearAllWaypoints()
    if autoActive then
        notify("Detén la secuencia antes de limpiar waypoints.")
        return
    end

    local ids = {}
    for id in pairs(waypointFloatButtons) do
        table.insert(ids, id)
    end

    for _, id in ipairs(ids) do
        destroyWaypointFloat(id)
    end

    waypoints = {}
    selectedOrder = {}
    selectedSet = {}
    idCounter = 0

    resetSequencePointer()
    refreshList()
    notify("Todos los waypoints fueron eliminados.")
end

local function selectAllWaypoints()
    if autoActive then
        notify("Detén la secuencia antes de seleccionar.")
        return
    end

    selectedOrder = {}
    selectedSet = {}

    for _, wp in ipairs(waypoints) do
        table.insert(selectedOrder, wp.id)
        selectedSet[wp.id] = true
    end

    resetSequencePointer()
    refreshList()
    notify("Todos los waypoints seleccionados.")
end

local function clearSelection()
    if autoActive then
        notify("Detén la secuencia antes de cambiar la selección.")
        return
    end

    selectedOrder = {}
    selectedSet = {}

    resetSequencePointer()
    refreshList()
    notify("Selección limpiada.")
end

local function setTab(tab)
    local isWaypoints = tab == "waypoints"

    waypointsPage.Visible = isWaypoints
    settingsPage.Visible = not isWaypoints

    if isWaypoints then
        tabWaypoints.BackgroundColor3 = Color3.fromRGB(70, 70, 110)
        tabSettings.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
    else
        tabWaypoints.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
        tabSettings.BackgroundColor3 = Color3.fromRGB(70, 70, 110)
    end
end

-- ==================== CONEXIONES ====================
makePanelDraggable(panel, topBar)

makeDraggableClickable(mainButton, function()
    panel.Visible = not panel.Visible
end)

makeDraggableClickable(floatButton, function()
    manualNext()
end)

closeButton.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

tabWaypoints.MouseButton1Click:Connect(function()
    setTab("waypoints")
end)

tabSettings.MouseButton1Click:Connect(function()
    setTab("settings")
end)

btnGuardar.MouseButton1Click:Connect(function()
    addWaypoint()
end)

btnLimpiar.MouseButton1Click:Connect(function()
    clearAllWaypoints()
end)

btnSelTodos.MouseButton1Click:Connect(function()
    selectAllWaypoints()
end)

btnQuitarSel.MouseButton1Click:Connect(function()
    clearSelection()
end)

btnAuto.MouseButton1Click:Connect(function()
    startAuto()
end)

btnFloat.MouseButton1Click:Connect(function()
    toggleFloatButton()
end)

btnManual.MouseButton1Click:Connect(function()
    manualNext()
end)

-- ==================== INICIO ====================
setTab("waypoints")
refreshList()
updateInfo()
notify("Script cargado.")
