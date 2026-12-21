-- Luau | PIA_hub.lua | Roblox client via Delta | PIA: Inicio, Misc, Ajustes, Contribuidores (+ API de modulos)
local genv = getgenv and getgenv() or _G
if genv.__PIA_Destroy then pcall(genv.__PIA_Destroy) end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local pl = Players.LocalPlayer
local pg = (gethui and gethui()) or pl:WaitForChild("PlayerGui")
for _, n in ipairs({"PIA_Hub", "PIA_Black"}) do
    local o = pg:FindFirstChild(n)
    if o then o:Destroy() end
end

local CONFIG = { ToggleKey = Enum.KeyCode.M, UseWorldBlur = true, Version = "1.0-core", ConfigFile = "PIA_config.json", NavW = 168 }
local CREDITS = { {"Claude (Anthropic)", "Reorganizacion del codigo y diseno del hub"} }

-- Config JSON unica: CFG.ui = ajustes de PIA; cada modulo guarda lo suyo en CFG[id]
local CFG = {}
if isfile and readfile then
    local ok, d = pcall(function()
        if isfile(CONFIG.ConfigFile) then return HttpService:JSONDecode(readfile(CONFIG.ConfigFile)) end
    end)
    if ok and type(d) == "table" then CFG = d end
end
if type(CFG.ui) ~= "table" then CFG.ui = {} end
local U = CFG.ui
local function pref(k, d) if U[k] == nil then return d end return U[k] end
local function saveCfg()
    if writefile then pcall(function() writefile(CONFIG.ConfigFile, HttpService:JSONEncode(CFG)) end) end
end

local CONNS = {}
local function bind(sig, fn)
    local c = sig:Connect(fn)
    CONNS[#CONNS+1] = c
    return c
end

local S = { rain = pref("rain", true), sheen = pref("sheen", true), anim = pref("anim", true), spin = pref("spin", true), blur = pref("blur", true), fps = false, no3d = false }
local mode, currentTab, isOpen = "pc", "home", false
local UI = {}
local white, black = Color3.new(1,1,1), Color3.new(0,0,0)
local F = { reg=Enum.Font.GothamMedium, bold=Enum.Font.GothamBold, black=Enum.Font.GothamBlack }
local GLYPH = { home="H", misc="M", set="S", art="A", x="X", menu="=", bolt="!" }
local DEVICE_NAMES = { phone="Telefono", tablet="Tablet", pc="PC", console="Consola" }

-- API para modulos (TP, Caos, Autofarm...): PIA.registerModule{id,title,desc,set=function(on),isOpen=function,destroy=function}
local PIA = { modules = {}, order = {}, cfg = CFG, save = saveCfg, version = CONFIG.Version }
genv.PIA = PIA
function PIA.registerModule(def)
    if type(def) ~= "table" or not def.id or type(def.set) ~= "function" then return end
    if not PIA.modules[def.id] then PIA.order[#PIA.order+1] = def.id end
    PIA.modules[def.id] = def
    if PIA._refresh then PIA._refresh() end
end
function PIA.unregisterModule(id)
    PIA.modules[id] = nil
    for i, v in ipairs(PIA.order) do
        if v == id then table.remove(PIA.order, i) break end
    end
    if PIA._refresh then PIA._refresh() end
end

local function new(c,p,par)
    local o = Instance.new(c)
    if p then for k,v in pairs(p) do o[k] = v end end
    if par then o.Parent = par end
    return o
end
local function tween(o,t,g,st,d)
    if not S.anim then for k,v in pairs(g) do o[k] = v end return nil end
    local tw = TweenService:Create(o, TweenInfo.new(t, st or Enum.EasingStyle.Quint, d or Enum.EasingDirection.Out), g)
    tw:Play()
    return tw
end
local function list(par,p)
    local t = {SortOrder=Enum.SortOrder.LayoutOrder}
    if p then for k,v in pairs(p) do t[k] = v end end
    return new("UIListLayout",t,par)
end
local function ord(p)
    local n = (p:GetAttribute("n") or 0) + 1
    p:SetAttribute("n", n)
    return n
end
local function corner(par,px)
    return new("UICorner",{CornerRadius = px=="full" and UDim.new(1,0) or UDim.new(0, px or 8)},par)
end
local function pad(par,l,t,r,b)
    return new("UIPadding",{PaddingLeft=UDim.new(0,l),PaddingTop=UDim.new(0,t),PaddingRight=UDim.new(0,r or l),PaddingBottom=UDim.new(0,b or t)},par)
end
local function u3(cp)
    return string.char(224 + math.floor(cp/4096), 128 + math.floor(cp/64) % 64, 128 + cp % 64)
end

local B64 = "4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qKA4qGA4qCk4qCk4qCg4qGW4qCy4qOE4qOA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCB4qCQ4qCA4qCA4qCACuKggOKggOKggOKggOKggOKhoOKgtuKjtOKjtuKjhOKggOKggOKggOKigOKjtOKjnuKjvOKjtOKjluKjtuKjvuKht+KjtuKjv+Kjv+Kjt+KipuKhgOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKghOKggOKgieKggOKggOKggOKggArioIDioIDioIDioIDiorjioIDioIDioIDioJniop/ioJvioLTio7bio7/io7/ioJ/ioJnio43ioJHioozioJniorXio53ior/io73ioa7io47ior/ioabioYDioIDioIDioIDioIDioIDioIDioIDioIDioIDioITioIDioIDioILioIHioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qK44qCA4qCA4qCA4qCA4qCA4qKx4qG24qOL4qC/4qO94qO44qGA4qCY4qOO4qKi4qGw4qO34qK/4qOj4qC54qO/4qK44qO/4qK/4qC/4qGm4qOE4qCA4qCA4qCA4qCA4qCA4qCA4qGg4qCA4qCA4qCC4qCC4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKiuOKggOKggOKggOKggOKggOKip+Khv+Kjh+KhheKjv+Kjh+Kgl+KipOKjuOKjv+Kis+KjueKhgOKgs+Kjt+Kju+KjvOKiv+Kjr+Kht+Kjv+KjgeKgkuKgoOKihOKhgOKggOKggOKhgOKggOKggeKghOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIjioIDioIDioIDioIDioIDio7zio7/io6fioY/io7/io7/ior7io6/ioaDio77io7jio7/iob/io6bio5nio7/iornioYfio7/io7fio53ioL/io4Xio4LioYDioIDioKHiooLioITio4jioIDioITioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCH4qCA4qCA4qCA4qCA4qO/4qGf4qO/4qGH4qGP4qO/4qO94qO/4qOn4qK74qGX4qGH4qOH4qOk4qO/4qO/4qO/4qOn4qO/4qO/4qGy4qOt4qOA4qGt4qCb4qCB4qCA4qCA4qOo4qCB4qCJ4qOC4qKE4qCA4qCA4qCA4qCA4qCACuKhhOKggOKggOKggOKggOKguOKggOKggOKggOKggOKiu+Kjv+Kjh+KjpeKjj+KjmOKjv+Kjj+Kgm+Kgu+Kjt+Kgv+Khu+Khm+Kgt+KhveKhv+Kjv+Kjv+Kjv+Kjt+Kgn+Kgk+KgieKgouKihOKhgOKioOKgh+KggOKggOKggOKggeKgq+KiouKggOKggOKggArioIjioqfioIDioIDioIDioIDioofioIDioIDioIDiorjio77io7/io73io7/io4/io7vioLvioIHioqDioIHioIDioIDioIDioJjio7Dio7/io7/iop/iorniorvioIDioIDioIDioIDioIDioIjioZLiooTioYDioIDioIDioIDioIDioIDioIDioJHiooQK4qCA4qCA4qKH4qCA4qCA4qCA4qCY4qGE4qCA4qCA4qK44qOv4qO/4qO/4qO/4qK34qGA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCb4qOp4qO/4qO/4qK/4qO+4qO44qCA4qCA4qCA4qCA4qCA4qCA4qOF4qGg4qCa4qCJ4qCJ4qCB4qCA4qCA4qCA4qKA4qCMCuKggOKggOKgqOKggOKggOKggOKggOKioeKggOKggOKggOKin+Kjv+Kjr+Khn+Kgv+Khn+Kih+KhgOKggOKggOKgkOKggeKigOKitOKgi+KhvOKio+Kjv+Kju+Khj+KggOKggOKggOKjgOKghOKgguKggeKggOKggOKggOKggOKggOKggOKigOKhpOKgguKggArioIDioIDioJDioIDioIDioIDioIDioIDioIfioIDioIDioIjioIriorvio7/io5ziobnioYDioIjioLHioILioKTioJTioKHiorbio73iobfiop/iob/ioJXioJLioIDioInioIHioIDioIDioIDioIDioIDioIDioIDioIDioaDioJDioIHioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCY4qGE4qCA4qCA4qCA4qCA4qK/4qC/4qC/4qK/4qC+4qO94qCA4qCA4qCA4qCA4qCI4qC74qOl4qOD4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qOA4qCk4qCS4qCB4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKggOKgsOKhgOKhgOKggOKggOKggOKggOKggOKggOKggOKgiOKgguKhgOKggOKggOKgkOKgiOKggOKgmeKgs+KgoOKjoOKggOKggOKggOKjgOKgpOKgkuKgieKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioJjioLXioZDioITioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioKDioIDioIDioIDioJjioLbio5bioYnioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCI4qGl4qCI4qCC4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCg4qCA4qCA4qCQ4qCA4qCY4qOn4qGA4qCA4qCA4qCA4qCY4qOn4qOE4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKgmOKhhOKggOKggOKggOKggOKggOKggOKggOKigOKggOKhgOKjgOKhgOKggOKggOKgseKhv+KhhOKggOKigOKjgOKghOKgmeKgteKhhOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioJjioYTioIDioIDioYTioIDioIDioIDioYDiob7io7/iob/ioafioIDioIDioJDio73io7/ioIDio7zio5/io6fioIDioIDioJnio7fio4TioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCY4qGE4qCA4qC54qGG4qCA4qKo4qCg4qCJ4qCJ4qCA4qCQ4qCA4qKA4qCA4qKQ4qO/4qCA4qCZ4qCb4qCK4qCQ4qCA4qOw4qKf4qCb4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKisOKjgOKjgOKju+Kjv+Kjv+Kgv+KjnuKgpOKjpOKjtuKjtuKjpuKjpOKjvuKjv+KggOKigOKjgOKjoOKjtOKjvuKhv+Khj+KggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioJjioInioIHioIDioIjioInioJnioJvioL7ioL/ioL3ioL/ioJ/ioJvioYnioJvioLPio7/io7/ioL/iob/ioJ/ioInioIHioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qGH4qCA4qCA4qCA4qCA4qCA4qCA4qO64qCA4qCA4qCA4qCA4qKg4qGH4qCA4qCA4qKg4qGP4qKx4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKhh+KggOKggOKggOKggOKggOKjoOKgj+KhhuKggOKggOKgkOKgi+KggOKggOKjoOKhn+KggOKjuOKhh+KggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDiobDioIDioIDioIDioIDioIDiorDioIPioIDioqfioIDioIDioIDioIDioIDiopTioI/ioIDiobTioIPioYfioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qKA4qGg4qCK4qCA4qCA4qCA4qCA4qCA4qCA4qC44qGA4qCA4qO44qCA4qCA4qCA4qCA4qCI4qGG4qCA4qKA4qCH4qCA4qC54qGE4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKhoOKgkuKggeKggOKggOKggOKggOKggOKggOKggOKggOKggOKgieKgieKigeKghOKggOKggOKggOKggOKhh+KggOKguOKhgOKggOKigOKhn+KggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioIDiooDioaDioIrioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDio6DioIrioIDioIDioIDioIDioIDio4PioIDioIDioIjioKLioI/ioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qGg4qO74qGE4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCB4qCA4qCA4qCA4qCA4qCA4qCA4qKr4qGE4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKjsOKhv+Kjv+Kjv+KjpuKjhOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKgmOKjp+KhgOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDio7zioI/io7jio7/io7fiorfioJnio7viorbio6Tio4Tio4DiooDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDiooDio6DioL7ioInio7/io4bioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCw4qOP4qCA4qO/4qO/4qGY4qO84qGH4qCA4qCB4qCZ4qCz4qGl4qCI4qCC4qKJ4qOk4qG84qCM4qCA4qCA4qKC4qKQ4qOy4qCP4qCJ4qCB4qCA4qCA4qO94qO/4qGH4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKimeKgk+Kgm+KgmOKjp+KgvuKit+KjhOKggOKggOKggOKgiOKgsuKjouKgqeKjv+KjruKjlOKjkOKguOKgvuKgi+KggOKggOKggOKggOKggOKggOKjv+Kin+Kih+KggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioLjioIDioIDioIDiorjio6fioIDioLnio4bioIDioIDioIDioIDioIjioqvio7/iobnioKbioIjioIHioIDioIDioIDioIDioIDioIDioIDioIDio7/iooLioJnior/iobfio6bioYDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qKD4qCA4qCA4qCI4qCZ4qCA4qCA4qC74qGE4qCA4qCA4qCA4qCA4qC44qGA4qC54qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qG+4qCQ4qCg4qCA4qC74qCs4qCE4qGS4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKgiOKhhOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKio+KhgOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKhh+KggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggArioIDioIDioIDioIDioIDioIDioJjioYTioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIjioYfioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioqDioIHioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIDioIAK4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCQ4qGA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qKB4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qGI4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCA4qCACuKggOKggOKggOKggOKggOKggOKggOKggOKgkeKhhOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKgmOKhgOKggOKggOKggOKggOKggOKggOKggOKggOKigOKgg+KggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggOKggA=="
local ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64dec(data)
    local out, buf, bits = {}, 0, 0
    for i = 1, #data do
        local v = ALPHA:find(data:sub(i,i), 1, true)
        if v then
            buf = buf * 64 + (v - 1)
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                out[#out+1] = string.char(math.floor(buf / (2 ^ bits)) % 256)
                buf = buf % (2 ^ bits)
            end
        end
    end
    return table.concat(out)
end
local ART_RAW = b64dec(B64)
local DX = {0,0,0,1,1,1,0,1}
local DY = {0,1,2,0,1,2,3,3}
local CELLS = {}
do
    local row = {}
    local i, n = 1, #ART_RAW
    while i <= n do
        local b = ART_RAW:byte(i)
        if b == 10 then
            CELLS[#CELLS+1] = row
            row = {}
            i = i + 1
        elseif b >= 224 and b < 240 then
            local b2 = ART_RAW:byte(i+1) or 128
            local b3 = ART_RAW:byte(i+2) or 128
            local cp = (b % 16) * 4096 + (b2 % 64) * 64 + (b3 % 64)
            local bits = cp - 10240
            if bits < 0 or bits > 255 then bits = 0 end
            row[#row+1] = bits
            i = i + 3
        else
            i = i + 1
        end
    end
    CELLS[#CELLS+1] = row
end
local ART_W, ART_H, ART_DOTS = 0, #CELLS * 4, 0
for _, row in ipairs(CELLS) do
    if #row * 2 > ART_W then ART_W = #row * 2 end
    for _, bits in ipairs(row) do
        for b = 0, 7 do
            if math.floor(bits / (2 ^ b)) % 2 == 1 then ART_DOTS = ART_DOTS + 1 end
        end
    end
end
local function artAscii()
    local out = {}
    for _, row in ipairs(CELLS) do
        for dy = 0, 3 do
            local line = {}
            for _, bits in ipairs(row) do
                for dx = 0, 1 do
                    local on = false
                    for b = 0, 7 do
                        if DX[b+1] == dx and DY[b+1] == dy then
                            if math.floor(bits / (2 ^ b)) % 2 == 1 then on = true end
                        end
                    end
                    line[#line+1] = on and "#" or " "
                end
            end
            out[#out+1] = table.concat(line)
        end
    end
    return table.concat(out, "\n")
end
local ART_ASCII = artAscii()
local function artPixels(host, ps, col)
    local grid = {}
    for ry, row in ipairs(CELLS) do
        for cx, bits in ipairs(row) do
            for b = 0, 7 do
                if math.floor(bits / (2 ^ b)) % 2 == 1 then
                    local py = (ry-1) * 4 + DY[b+1]
                    local px = (cx-1) * 2 + DX[b+1]
                    if not grid[py] then grid[py] = {} end
                    grid[py][px] = true
                end
            end
        end
    end
    local runs = 0
    for py = 0, ART_H - 1 do
        local r = grid[py]
        if r then
            local x = 0
            while x < ART_W do
                if r[x] then
                    local x0 = x
                    while x < ART_W and r[x] do x = x + 1 end
                    new("Frame", {BackgroundColor3=col, BorderSizePixel=0, Position=UDim2.fromOffset(x0*ps, py*ps), Size=UDim2.fromOffset((x-x0)*ps, ps)}, host)
                    runs = runs + 1
                else
                    x = x + 1
                end
            end
        end
    end
    return runs
end

-- TEXTO EN BLOQUES: patron ASCII (# lleno, _ mitad baja, ^ mitad alta)
local BLK_LINES = {
    "###    ### ######   ######  ######   ######  ######   #####  ",
    "####  #### ##   ## ##      ##       ##    ## ##   ## ##   ## ",
    "## #### ## ######  ##      ##   ### ##    ## ##   ## ####### ",
    "##  ##  ## ##   ## ##      ##    ## ## __ ## ##   ## ##   ## ",
    "##      ## ##   ##  ######  ######   ######  ######  ##   ## ",
    "                                        ^^",
}
local function lines_of(s)
    local t = {}
    for l in (s .. "\n"):gmatch("(.-)\n") do t[#t+1] = l end
    return t
end
local function max_len(lines)
    local m = 0
    for _, l in ipairs(lines) do
        if #l > m then m = #l end
    end
    return m
end
local function to_block_raw(lines)
    local map = { ["#"] = u3(0x2588), ["_"] = u3(0x2584), ["^"] = u3(0x2580), [" "] = " " }
    local out = {}
    for i, line in ipairs(lines) do
        local s = {}
        for j = 1, #line do s[j] = map[line:sub(j,j)] or " " end
        out[i] = table.concat(s)
    end
    return table.concat(out, "\n")
end
local function blockPixels(host, ps, col, lines)
    local n = 0
    for ry, line in ipairs(lines) do
        for cx = 1, #line do
            local ch = line:sub(cx, cx)
            local top, bot = false, false
            if ch == "#" then top, bot = true, true
            elseif ch == "_" then bot = true
            elseif ch == "^" then top = true end
            if top or bot then
                local x = (cx-1) * 2 * ps
                local y = (ry-1) * 2 * ps
                if top and bot then
                    new("Frame", {BackgroundColor3=col, BorderSizePixel=0, Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(2*ps, 2*ps)}, host)
                else
                    new("Frame", {BackgroundColor3=col, BorderSizePixel=0, Position=UDim2.fromOffset(x, top and y or (y+ps)), Size=UDim2.fromOffset(2*ps, ps)}, host)
                end
                n = n + 1
            end
        end
    end
    return n
end

-- Firma: CLAUDE en el mismo estilo de bloques (5 filas, letras de 6 columnas)
local CLAUDE_LINES = {}
do
    local G = {
        C = {" #### ", "##    ", "##    ", "##    ", " #### "},
        L = {"##    ", "##    ", "##    ", "##    ", "######"},
        A = {" #### ", "##  ##", "######", "##  ##", "##  ##"},
        U = {"##  ##", "##  ##", "##  ##", "##  ##", " #### "},
        D = {"##### ", "##  ##", "##  ##", "##  ##", "##### "},
        E = {"######", "##    ", "####  ", "##    ", "######"},
    }
    for r = 1, 5 do
        local parts = {}
        for ch in ("CLAUDE"):gmatch(".") do parts[#parts+1] = G[ch][r] end
        CLAUDE_LINES[r] = table.concat(parts, " ")
    end
end

-- px=true: se puede dibujar como pixeles; px=false: solo ASCII (figlets)
local TEXTS = {
    { lines = BLK_LINES, px = true, col = Color3.fromRGB(255,206,110) },
    { lines = lines_of([==[ ___       __   ________  ___   _________  _______   ________     
|\  \     |\  \|\   __  \|\  \ |\___   ___\\  ___ \ |\   __  \    
\ \  \    \ \  \ \  \|\  \ \  \\|___ \  \_\ \   __/|\ \  \|\  \   
 \ \  \  __\ \  \ \   __  \ \  \    \ \  \ \ \  \_|/_\ \   _  _\  
  \ \  \|\__\_\  \ \  \ \  \ \  \____\ \  \ \ \  \_|\ \ \  \\  \| 
   \ \____________\ \__\ \__\ \_______\ \__\ \ \_______\ \__\\ _\ 
    \|____________|\|__|\|__|\|_______|\|__|  \|_______|\|__|\|__|]==]), px = false, col = Color3.fromRGB(120,255,170) },
    { lines = lines_of([==[ ___       ________  ___          
|\  \     |\   __  \|\  \         
\ \  \    \ \  \|\  \ \  \        
 \ \  \    \ \  \\\  \ \  \       
  \ \  \____\ \  \\\  \ \  \____  
   \ \_______\ \_______\ \_______\
    \|_______|\|_______|\|_______|]==]), px = false, col = Color3.fromRGB(120,220,255) },
    { lines = CLAUDE_LINES, px = true, col = Color3.fromRGB(190,160,255) },
}
for _, t in ipairs(TEXTS) do
    t.cols = max_len(t.lines)
    t.ascii = table.concat(t.lines, "\n")
    t.raw = t.px and to_block_raw(t.lines) or t.ascii
end

local hueNV = new("NumberValue")
hueNV.Value = pref("hue", 352)
local themedFns, spinners = {}, {}
local function hsl(h,s,l)
    h = (h % 360) / 360
    local v = l + s * math.min(l, 1-l)
    local sv = (v == 0) and 0 or 2 * (1 - l/v)
    return Color3.fromHSV(h, sv, v)
end
local function K() local h = hueNV.Value return hsl(h,1,.68), hsl(h+45,1,.62), hsl(h+190,1,.68) end
local function P() local h = hueNV.Value return hsl(h,1,.62), hsl(h,.92,.38) end
local function themed(fn) fn() themedFns[#themedFns+1] = fn end
hueNV.Changed:Connect(function() for _, fn in ipairs(themedFns) do fn() end end)
local function seq2(a,b) return ColorSequence.new(a,b) end
local function seq4(a,b,c)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0,a), ColorSequenceKeypoint.new(.33,b),
        ColorSequenceKeypoint.new(.66,c), ColorSequenceKeypoint.new(1,a),
    })
end
local VARIANTS = { a={1,2,1}, b={2,1,2}, c={3,1,3} }
local function stroke(par,variant,thick)
    local st = new("UIStroke",{Thickness=thick or 1.5, Color=white, ApplyStrokeMode=Enum.ApplyStrokeMode.Border},par)
    local g = new("UIGradient",nil,st)
    local v = VARIANTS[variant or "a"]
    themed(function()
        local k0,k1,k2 = K()
        local ks = {k0,k1,k2}
        g.Color = seq4(ks[v[1]], ks[v[2]], ks[v[3]])
    end)
    spinners[#spinners+1] = g
    return st
end
local gui = new("ScreenGui",{Name="PIA_Hub",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=10},pg)
local root = new("Frame",{Name="Root",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)},gui)
local uiScale = new("UIScale",nil,root)
local function rescale()
    local vp = gui.AbsoluteSize
    if vp.X < 10 or vp.Y < 10 then return end
    local s = math.clamp(math.min(vp.X/560, vp.Y/400), .6, 2.2)
    uiScale.Scale = s
    root.Size = UDim2.fromScale(1/s, 1/s)
end
local toastL = new("TextLabel",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,.96,0),AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.new(),BackgroundColor3=Color3.fromRGB(10,4,6),BackgroundTransparency=1,TextTransparency=1,Font=F.bold,TextSize=13,TextColor3=white,Text="",ZIndex=20},root)
pad(toastL,14,8)
corner(toastL,8)
local toastTok = 0
local function toast(m)
    toastTok = toastTok + 1
    local t = toastTok
    toastL.Text = m
    tween(toastL,.25,{BackgroundTransparency=.2,TextTransparency=0})
    task.delay(1.4, function()
        if t == toastTok then tween(toastL,.3,{BackgroundTransparency=1,TextTransparency=1}) end
    end)
end
local function label(par,txt,size,font,trans,props)
    local l = new("TextLabel",{BackgroundTransparency=1,Text=txt,TextColor3=white,TextTransparency=trans or 0,Font=font or F.reg,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},par)
    if props then for k,v in pairs(props) do l[k] = v end end
    return l
end
local function inline(par,txt,size,font,trans,order)
    return label(par,txt,size,font,trans,{Size=UDim2.new(),AutomaticSize=Enum.AutomaticSize.XY,TextWrapped=false,LayoutOrder=order or 0})
end
local function icon(par,name,size,props)
    local o = new("TextLabel",{BackgroundTransparency=1,Text=GLYPH[name] or "?",TextSize=size-2,Font=F.bold,TextColor3=white,Size=UDim2.fromOffset(size,size)},par)
    if props then for k,v in pairs(props) do o[k] = v end end
    return o
end
local center = {AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5)}
local function fx(b)
    local sc = new("UIScale",nil,b)
    b.MouseEnter:Connect(function() tween(sc,.2,{Scale=1.05},Enum.EasingStyle.Back) end)
    b.MouseLeave:Connect(function() tween(sc,.2,{Scale=1},Enum.EasingStyle.Back) end)
    b.MouseButton1Down:Connect(function() tween(sc,.1,{Scale=.95}) end)
    b.MouseButton1Up:Connect(function() tween(sc,.2,{Scale=1},Enum.EasingStyle.Back) end)
end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function ripple(b,pos)
    local a, sz, s = b.AbsolutePosition, b.AbsoluteSize, uiScale.Scale
    local c = new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((pos.X-a.X)/s,(pos.Y-a.Y)/s),Size=UDim2.new(),BackgroundColor3=white,BackgroundTransparency=.65,BorderSizePixel=0,ZIndex=2},b)
    corner(c,"full")
    local d = math.max(sz.X,sz.Y)/s*2
    tween(c,.6,{Size=UDim2.fromOffset(d,d),BackgroundTransparency=1},Enum.EasingStyle.Quad)
    Debris:AddItem(c,.7)
end
local panel = new("Frame",{Name="Panel",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.72,.82),BackgroundTransparency=1,Visible=false},root)
corner(panel,10)
local panelStroke = stroke(panel,"a",2)
panelStroke.Transparency = 1
local content = new("CanvasGroup",{Name="Content",Position=UDim2.fromOffset(2,2),Size=UDim2.new(1,-4,1,-4),BackgroundTransparency=1,GroupTransparency=1},panel)
corner(content,8)
local scrim = new("Frame",{BackgroundColor3=black,BorderSizePixel=0,Size=UDim2.fromScale(1,1)},content)
local tint = new("Frame",{BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.fromScale(1,1)},content)
local tintG = new("UIGradient",{Rotation=45},tint)
themed(function() local h = hueNV.Value tintG.Color = seq2(hsl(h,1,.34), hsl(h,.9,.10)) end)
local sheen = new("Frame",{BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.fromScale(1,1)},content)
new("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.84),NumberSequenceKeypoint.new(.34,1),NumberSequenceKeypoint.new(1,1)})},sheen)
local function setGlass(t)
    tint.BackgroundTransparency = t
    scrim.BackgroundTransparency = 1 - (.06 + (1-t)*.4)
end
setGlass(.6)
local rainBox = new("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1},content)
local drops = {}
for i = 1, 40 do
    local l = 6 + math.random()*10
    local f = new("Frame",{BorderSizePixel=0,BackgroundColor3=white,BackgroundTransparency=.75+math.random()*.13,Size=UDim2.fromOffset(1,l),Rotation=8,ZIndex=1},rainBox)
    drops[i] = {f=f,l=l,v=40+math.random()*70,x=math.random(),y=math.random()*400}
end
themed(function()
    local c = hsl(hueNV.Value,1,.82)
    for _, d in ipairs(drops) do d.f.BackgroundColor3 = c end
end)
local glowBox = new("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1},content)
local glowRings = {}
for _, r in ipairs({{170,.965},{120,.96},{78,.955},{40,.95}}) do
    local c = new("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(r[1],r[1]),BackgroundColor3=white,BackgroundTransparency=1,BorderSizePixel=0},glowBox)
    corner(c,"full")
    glowRings[#glowRings+1] = {f=c,t=r[2]}
end
local glowOn = false
local function setGlow(v)
    if v == glowOn then return end
    glowOn = v
    for _, r in ipairs(glowRings) do tween(r.f,.3,{BackgroundTransparency = v and r.t or 1}) end
end

local header = new("Frame",{Name="Header",BackgroundTransparency=1,Size=UDim2.new(1,0,0,52),ZIndex=2},content)
new("Frame",{BackgroundColor3=white,BackgroundTransparency=.88,BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,1)},header)
local brand = new("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(14,0),Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X},header)
list(brand,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,8)})
local logo = new("Frame",{Size=UDim2.fromOffset(28,28),BackgroundColor3=white,BorderSizePixel=0,LayoutOrder=1},brand)
corner(logo,8)
local logoG = new("UIGradient",{Rotation=45},logo)
themed(function() local p1,p2 = P() logoG.Color = seq2(p1,p2) end)
stroke(logo,"a",1.2)
icon(logo,"bolt",16,center)
local logoScale = new("UIScale",nil,logo)
local title = inline(brand,"PIA",16,F.black,0,2)
local right = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X},header)
list(right,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,HorizontalAlignment=Enum.HorizontalAlignment.Right,Padding=UDim.new(0,8)})
local function roundBtn(par,order)
    local b = new("TextButton",{Text="",AutoButtonColor=false,Size=UDim2.fromOffset(32,32),BackgroundColor3=white,BorderSizePixel=0,LayoutOrder=order},par)
    corner(b,8)
    fx(b)
    return b
end
local closeBtn = roundBtn(right,4)
new("UIGradient",{Rotation=90,Color=seq2(Color3.fromRGB(255,107,107),Color3.fromRGB(214,40,57))},closeBtn)
icon(closeBtn,"x",16,center)
local nav = new("Frame",{Name="Nav",BackgroundColor3=black,BackgroundTransparency=.86,BorderSizePixel=0,ZIndex=2},content)
pad(nav,8,10)
local navList = list(nav,{Padding=UDim.new(0,3)})
local body = new("ScrollingFrame",{Name="Body",BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=white,ScrollBarImageTransparency=.6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=2},content)
pad(body,14,14,18,14)
local foot = new("Frame",{Name="Foot",BackgroundTransparency=1,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,26),ZIndex=2},content)
new("Frame",{BackgroundColor3=white,BackgroundTransparency=.88,BorderSizePixel=0,Size=UDim2.new(1,0,0,1)},foot)
local st = new("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(14,0),Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X},foot)
list(st,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,12)})
inline(st,"v" .. CONFIG.Version,11,F.reg,.15,2)
local pingL = inline(st,"-- ms",11,F.reg,.15,3)

local fpsLabel = new("TextLabel",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-14,0,14),AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.new(),BackgroundColor3=black,BackgroundTransparency=.5,TextColor3=white,Font=F.bold,TextSize=13,Text="-- FPS",Visible=false,ZIndex=15},root)
pad(fpsLabel,8,4)
corner(fpsLabel,6)

local pages, LAZY = {}, {}
local function newPage(id)
    local p = new("CanvasGroup",{Name=id,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false,GroupTransparency=1},body)
    list(p,{Padding=UDim.new(0,10)})
    pad(p,3,3)
    pages[id] = p
    return p
end
local function h4(par,txt)
    local l = label(par,txt,12,F.bold,.2,{LayoutOrder=ord(par)})
    pad(l,4,4,0,0)
    return l
end
local function rows(par)
    local r = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.8,BorderSizePixel=0,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(par)},par)
    corner(r,8)
    list(r)
    return r
end
local function rowBase(par,name)
    if (par:GetAttribute("n") or 0) > 0 then
        new("Frame",{BackgroundColor3=white,BackgroundTransparency=.9,BorderSizePixel=0,Size=UDim2.new(1,0,0,1),LayoutOrder=ord(par)},par)
    end
    local row = new("Frame",{Name=name,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(par)},par)
    pad(row,14,10)
    return row
end
-- fila con control a la derecha (ancho fijo ctrlW)
local function makeRow(par,ttl,sub,ctrlW)
    local row = rowBase(par,ttl)
    local lblBox = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-(ctrlW+12),0,0),AutomaticSize=Enum.AutomaticSize.Y},row)
    list(lblBox)
    label(lblBox,ttl,14,F.bold,0,{LayoutOrder=1})
    if sub then label(lblBox,sub,11,F.reg,.28,{LayoutOrder=2}) end
    local val = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,.5),Position=UDim2.fromScale(1,.5),Size=UDim2.fromOffset(ctrlW,32)},row)
    return row, val
end
-- fila con el control DEBAJO del texto y a todo el ancho (sliders, segmentados)
local function makeWideRow(par,ttl,sub,h)
    local row = rowBase(par,ttl)
    list(row,{Padding=UDim.new(0,8)})
    local lb = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=1},row)
    list(lb)
    label(lb,ttl,14,F.bold,0,{LayoutOrder=1})
    if sub then label(lb,sub,11,F.reg,.28,{LayoutOrder=2}) end
    local c = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,h or 0),LayoutOrder=2},row)
    if not h then c.AutomaticSize = Enum.AutomaticSize.Y end
    return c
end
local function Switch(par,init,nm,cb)
    local on = init
    local b = new("TextButton",{Text="",AutoButtonColor=false,Size=UDim2.fromOffset(46,24),BackgroundColor3=white,BackgroundTransparency=.78,BorderSizePixel=0},par)
    corner(b,"full")
    local g = new("UIGradient",nil,b)
    local knob = new("Frame",{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3),BackgroundColor3=white,BorderSizePixel=0},b)
    corner(knob,"full")
    local function paint()
        if on then
            local p1 = P()
            local _, k1 = K()
            g.Color = seq2(p1,k1)
        else
            g.Color = seq2(white,white)
        end
    end
    themed(paint)
    local function render(anim)
        local pos = on and UDim2.fromOffset(25,3) or UDim2.fromOffset(3,3)
        local bt = on and 0 or .78
        if anim then
            tween(knob,.25,{Position=pos},Enum.EasingStyle.Back)
            tween(b,.2,{BackgroundTransparency=bt})
        else
            knob.Position = pos
            b.BackgroundTransparency = bt
        end
        paint()
    end
    render(false)
    b.Activated:Connect(function()
        on = not on
        render(true)
        toast(nm .. ": " .. (on and "ON" or "OFF"))
        if cb then cb(on) end
    end)
    return {btn=b, set=function(v) on = v render(true) end}
end
local function switchRow(par,ttl,sub,init,cb)
    local row, val = makeRow(par,ttl,sub,50)
    local sw = Switch(val,init,ttl,cb)
    sw.btn.AnchorPoint = Vector2.new(1,.5)
    sw.btn.Position = UDim2.fromScale(1,.5)
    return sw, row
end
-- par debe tener tamano propio (makeWideRow con h=32): la pista ocupa todo el ancho menos el valor
local function Slider(par,min,max,step,init,fmt,cb,onEnd)
    local box = new("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1)},par)
    local out = label(box,fmt(init),13,F.bold,0,{Size=UDim2.new(0,48,1,0),AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(1,0),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false})
    local area = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-56,1,0)},box)
    local track = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.6,BorderSizePixel=0,AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.new(1,0,0,6)},area)
    corner(track,"full")
    local fill = new("Frame",{BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.fromScale(0,1)},track)
    corner(fill,"full")
    local fg = new("UIGradient",nil,fill)
    themed(function() local p1 = P() local _,k1 = K() fg.Color = seq2(p1,k1) end)
    local knob = new("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(16,16),BackgroundColor3=white,BorderSizePixel=0,ZIndex=2},track)
    corner(knob,"full")
    local hit = new("TextButton",{Text="",AutoButtonColor=false,BackgroundTransparency=1,AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.new(1,0,0,30),ZIndex=3},area)
    local value, dragging = init, false
    local function render(v)
        local t = (v-min)/(max-min)
        fill.Size = UDim2.fromScale(t,1)
        knob.Position = UDim2.fromScale(t,.5)
        out.Text = fmt(v)
    end
    local function fromX(x)
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        local t = math.clamp((x - track.AbsolutePosition.X)/w, 0, 1)
        local n = math.floor(t*(max-min)/step + .5)
        local v = min + n*step
        if v ~= value then
            value = v
            render(v)
            if cb then cb(v) end
        end
    end
    hit.InputBegan:Connect(function(i)
        if isPress(i) then
            dragging = true
            body.ScrollingEnabled = false
            fromX(i.Position.X)
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end)
    bind(UIS.InputEnded, function(i)
        if dragging and isPress(i) then
            dragging = false
            body.ScrollingEnabled = true
            if onEnd then onEnd(value) end
        end
    end)
    render(init)
end
local function Segmented(par,options,selected,cb)
    local box = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.72,BorderSizePixel=0,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},par)
    corner(box,8)
    pad(box,3,3)
    list(box,{FillDirection=Enum.FillDirection.Horizontal,Wraps=true,Padding=UDim.new(0,3)})
    local btns, sel = {}, selected
    local function paint()
        local p1,p2 = P()
        for id,o in pairs(btns) do
            local on = id == sel
            o.b.BackgroundTransparency = on and 0 or 1
            o.g.Color = seq2(p1,p2)
            o.l.TextTransparency = on and 0 or .2
        end
    end
    for i,opt in ipairs(options) do
        local b = new("TextButton",{Text="",AutoButtonColor=false,BackgroundColor3=white,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromOffset(0,28),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=i},box)
        corner(b,6)
        pad(b,12,0)
        local g = new("UIGradient",{Rotation=45},b)
        local l = label(b,opt[2],13,F.bold,.2,{Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X,TextWrapped=false,TextXAlignment=Enum.TextXAlignment.Center})
        btns[opt[1]] = {b=b,g=g,l=l}
        b.Activated:Connect(function()
            sel = opt[1]
            paint()
            if cb then cb(opt[1],opt[2]) end
        end)
    end
    themed(paint)
end
local function Button(par,txt,o,onClick)
    o = o or {}
    local b = new("TextButton",{Text="",AutoButtonColor=false,BackgroundColor3=white,BorderSizePixel=0,ClipsDescendants=true,BackgroundTransparency = o.prim and 0 or .9,Size = o.size or UDim2.fromOffset(96,34)},par)
    corner(b,8)
    local g = new("UIGradient",{Rotation=45},b)
    themed(function()
        if o.prim then local p1,p2 = P() g.Color = seq2(p1,p2) else g.Color = seq2(white,white) end
    end)
    new("UIGradient",{Rotation=90,Transparency=NumberSequence.new(.78,1)},new("Frame",{BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.fromScale(1,.55)},b))
    label(b,txt,13,F.bold,0,{Size=UDim2.fromScale(1,1),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,ZIndex=3})
    fx(b)
    b.InputBegan:Connect(function(i) if isPress(i) then ripple(b,i.Position) end end)
    b.Activated:Connect(function()
        if onClick then onClick() end
    end)
    return b
end
local function card(par,variant,fixed)
    local c = new("Frame",{BackgroundColor3=white,BorderSizePixel=0,LayoutOrder=ord(par)},par)
    if not fixed then
        c.Size = UDim2.new(1,0,0,0)
        c.AutomaticSize = Enum.AutomaticSize.Y
    end
    corner(c,8)
    new("UIGradient",{Rotation=70,Transparency=NumberSequence.new(.84,.96)},c)
    stroke(c,variant,1.5)
    pad(c,12,10)
    local lay = list(c,{Padding=UDim.new(0,3)})
    return c, lay
end

-- ===== Rendimiento: FPS Boost (con restauracion) y pantalla negra =====
local Perf = { level = "off", snap = setmetatable({}, {__mode = "k"}), env = nil, conns = {}, token = 0 }
local function perf_apply(o, lvl)
    if o.Name == "PIA_Blur" or o:IsA("Terrain") then return end
    if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("PostEffect") then
        if Perf.snap[o] == nil then Perf.snap[o] = { Enabled = o.Enabled } end
        o.Enabled = false
    elseif lvl == "max" and o:IsA("BasePart") then
        if Perf.snap[o] == nil then Perf.snap[o] = { CastShadow = o.CastShadow, Material = o.Material, Reflectance = o.Reflectance } end
        o.CastShadow = false
        o.Material = Enum.Material.Plastic
        o.Reflectance = 0
    end
end
local function perf_restore()
    for _, c in ipairs(Perf.conns) do pcall(function() c:Disconnect() end) end
    Perf.conns = {}
    for o, props in pairs(Perf.snap) do
        if o.Parent then
            pcall(function() for k, v in pairs(props) do o[k] = v end end)
        end
    end
    Perf.snap = setmetatable({}, {__mode = "k"})
    if Perf.env then
        pcall(function() Lighting.GlobalShadows = Perf.env.shadows end)
        pcall(function() if workspace.Terrain and Perf.env.deco ~= nil then workspace.Terrain.Decoration = Perf.env.deco end end)
        pcall(function() if Perf.env.quality then settings().Rendering.QualityLevel = Perf.env.quality end end)
        Perf.env = nil
    end
end
local function perfSet(lvl)
    Perf.token = Perf.token + 1
    local tk = Perf.token
    perf_restore()
    Perf.level = lvl
    if lvl ~= "off" then
        Perf.env = { shadows = Lighting.GlobalShadows }
        pcall(function() Perf.env.deco = workspace.Terrain.Decoration end)
        pcall(function() Perf.env.quality = settings().Rendering.QualityLevel end)
        Lighting.GlobalShadows = false
        pcall(function() workspace.Terrain.Decoration = false end)
        if lvl == "max" then pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end) end
        for _, r in ipairs({workspace, Lighting}) do
            Perf.conns[#Perf.conns+1] = r.DescendantAdded:Connect(function(o) pcall(perf_apply, o, lvl) end)
        end
        task.spawn(function()
            local n = 0
            for _, r in ipairs({workspace, Lighting}) do
                for _, o in ipairs(r:GetDescendants()) do
                    if tk ~= Perf.token then return end
                    pcall(perf_apply, o, lvl)
                    n = n + 1
                    if n % 400 == 0 then task.wait() end
                end
            end
        end)
    end
    if UI.shadowSw then UI.shadowSw.set(Lighting.GlobalShadows) end
end

local blackGui = new("ScreenGui",{Name="PIA_Black",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=1000,Enabled=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg)
new("Frame",{BackgroundColor3=black,BorderSizePixel=0,Size=UDim2.fromScale(1,1)},blackGui)
local blackBtn = new("TextButton",{Text="MOSTRAR PANTALLA",AutoButtonColor=false,AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,.96,0),Size=UDim2.fromOffset(200,40),BackgroundColor3=Color3.fromRGB(30,30,34),TextColor3=white,Font=F.bold,TextSize=14,BorderSizePixel=0,ZIndex=2},blackGui)
corner(blackBtn,8)
local blackOn = false
local function apply3d()
    pcall(function() RunService:Set3dRenderingEnabled(not (blackOn and S.no3d)) end)
end
local function setBlack(v)
    blackOn = v
    blackGui.Enabled = v
    apply3d()
    if v and UI.close then UI.close() end
    if UI.blackSw then UI.blackSw.set(v) end
end
blackBtn.Activated:Connect(function() setBlack(false) end)

-- ===== Inicio =====
local modBox
do
    local p = newPage("home")
    local hero = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.8,BorderSizePixel=0,Size=UDim2.new(1,0,0,72),LayoutOrder=ord(p)},p)
    corner(hero,8)
    stroke(hero,"a",1.5)
    local av = new("Frame",{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,14,.5,0),Size=UDim2.fromOffset(42,42),BackgroundColor3=white,BorderSizePixel=0},hero)
    corner(av,"full")
    local avG = new("UIGradient",{Rotation=45},av)
    themed(function() local p1,p2 = P() avG.Color = seq2(p1,p2) end)
    label(av,string.upper(string.sub(pl.DisplayName,1,1)),18,F.black,0,{Size=UDim2.fromScale(1,1),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center})
    local who = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,68,.5,0),Size=UDim2.new(1,-82,0,0),AutomaticSize=Enum.AutomaticSize.Y},hero)
    list(who,{Padding=UDim.new(0,3)})
    label(who,"Hola, " .. pl.DisplayName,15,F.bold,0,{LayoutOrder=1})
    label(who,"@" .. pl.Name,11,F.reg,.28,{LayoutOrder=2})
    h4(p,"Modulos")
    modBox = rows(p)
end
local function refreshModules()
    for _, c in ipairs(modBox:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    modBox:SetAttribute("n", 0)
    if #PIA.order == 0 then
        makeRow(modBox, "Sin modulos cargados todavia", "Ejecuta TP, Caos o Autofarm y apareceran aqui.", 0)
        return
    end
    for _, id in ipairs(PIA.order) do
        local m = PIA.modules[id]
        if m then
            local init = false
            if m.isOpen then
                local ok, v = pcall(m.isOpen)
                init = ok and v == true
            end
            switchRow(modBox, m.title or id, m.desc, init, function(v) pcall(m.set, v) end)
        end
    end
end
PIA._refresh = refreshModules
refreshModules()

-- ===== Misc =====
do
    local p = newPage("misc")
    h4(p,"FPS Boost")
    local r1 = rows(p)
    local c = makeWideRow(r1,"Nivel","Ligero: sin sombras ni efectos. Maximo: ademas materiales planos y calidad minima. Apagado restaura todo.")
    Segmented(c,{{"off","Apagado"},{"light","Ligero"},{"max","Maximo"}},Perf.level,function(id,nm) perfSet(id) toast("FPS Boost: " .. nm) end)
    h4(p,"Pantalla negra")
    local r2 = rows(p)
    UI.blackSw = switchRow(r2,"Pantalla negra","Cubre la pantalla y cierra el panel. El boton MOSTRAR PANTALLA la quita.",false,function(v) setBlack(v) end)
    switchRow(r2,"Apagar render 3D","Solo con la pantalla negra activa. Efecto sobre el exito del TP: sin verificar.",false,function(v) S.no3d = v apply3d() end)
    h4(p,"Pantalla")
    local r3 = rows(p)
    UI.shadowSw = switchRow(r3,"Sombras","Lighting.GlobalShadows",Lighting.GlobalShadows,function(v) Lighting.GlobalShadows = v end)
    switchRow(r3,"Mostrar FPS","Contador en pantalla",false,function(v) S.fps = v fpsLabel.Visible = v end)
end

-- ===== Ajustes =====
local swatches = {}
local THEMES = {{"Rojo",352},{"Naranja",22},{"Ambar",42},{"Verde",145},{"Turquesa",178},{"Azul",215},{"Violeta",265},{"Rosa",322}}
do
    local p = newPage("set")
    local initHue = pref("hue", 352)
    local initName = "Rojo"
    for _, t in ipairs(THEMES) do
        if t[2] == initHue then initName = t[1] end
    end
    h4(p,"Color del tema")
    local rt = rows(p)
    local box = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(rt)},rt)
    pad(box,12,12)
    list(box,{Padding=UDim.new(0,8)})
    local sg = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=1},box)
    new("UIGridLayout",{CellSize=UDim2.fromOffset(40,40),CellPadding=UDim2.fromOffset(10,10),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center},sg)
    local themeName = label(box,initName,13,F.bold,0,{TextXAlignment=Enum.TextXAlignment.Center,LayoutOrder=2})
    local function setTheme(h,nm)
        local cur = hueNV.Value
        local target = cur + ((h - cur + 180) % 360 - 180)
        tween(hueNV,.6,{Value=target})
        themeName.Text = nm
        for _, s in ipairs(swatches) do
            local on = s.h == h
            s.st.Enabled = on
            s.ck.Visible = on
        end
        U.hue = h
        saveCfg()
    end
    for i,t in ipairs(THEMES) do
        local on0 = t[2] == initHue
        local b = new("TextButton",{Text="",AutoButtonColor=false,BackgroundColor3=white,BorderSizePixel=0,LayoutOrder=i},sg)
        corner(b,"full")
        new("UIGradient",{Rotation=45,Color=seq2(hsl(t[2],1,.66),hsl(t[2]+40,1,.56))},b)
        local ring = new("UIStroke",{Color=white,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Enabled=on0},b)
        local ck = label(b,"OK",12,F.black,0,{Size=UDim2.fromScale(1,1),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,Visible=on0,ZIndex=3})
        fx(b)
        swatches[#swatches+1] = {h=t[2],st=ring,ck=ck}
        b.Activated:Connect(function()
            setTheme(t[2],t[1])
            toast("Tema: " .. t[1])
        end)
    end
    h4(p,"Efecto cristal")
    local re = rows(p)
    local vGlass = makeWideRow(re,"Transparencia","BackgroundTransparency del panel",32)
    local g0 = pref("glass", 60)
    setGlass(g0/100)
    Slider(vGlass,30,90,5,g0,function(v) return string.format("%.2f", v/100) end,function(v) setGlass(v/100) U.glass = v end,saveCfg)
    switchRow(re,"Borde animado","El degradado gira lentamente",S.spin,function(v) S.spin = v U.spin = v saveCfg() end)
    h4(p,"Efectos")
    local rf = rows(p)
    switchRow(rf,"Lluvia de particulas","Gotas finas sobre el cristal",S.rain,function(v) S.rain = v U.rain = v saveCfg() end)
    switchRow(rf,"Brillo al tocar","La luz sigue tu dedo o cursor",S.sheen,function(v) S.sheen = v U.sheen = v saveCfg() if not v then setGlow(false) end end)
    switchRow(rf,"Animaciones","Apagalas para ahorrar bateria",S.anim,function(v) S.anim = v U.anim = v saveCfg() end)
    switchRow(rf,"Desenfoque del mundo","Blur detras del panel abierto",S.blur,function(v) S.blur = v U.blur = v saveCfg() if UI.blur then tween(UI.blur,.3,{Size = (v and isOpen) and 14 or 0}) end end)
end

-- ===== Contribuidores (se construye al abrir la pestana por primera vez) =====
local function buildArte(p)
    local c = card(p,"c")
    label(c,"Contribuidores",14,F.bold,0,{LayoutOrder=1})
    local info = label(c,"",11,F.reg,.28,{LayoutOrder=2})
    local box = new("Frame",{BackgroundColor3=Color3.fromRGB(8,8,12),BorderSizePixel=0,Size=UDim2.new(1,0,0,250),LayoutOrder=3,ClipsDescendants=true},c)
    corner(box,8)
    local sc = new("ScrollingFrame",{Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-8,1,-8),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromRGB(124,92,255),ScrollBarImageTransparency=.25,AutomaticCanvasSize=Enum.AutomaticSize.None,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.XY},box)
    local canvas = new("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,0),Size=UDim2.new()},sc)
    local canvasScale = new("UIScale",{Scale=1},canvas)

    local artTxt = new("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=6,LineHeight=1,Text=ART_ASCII,TextColor3=Color3.fromRGB(120,255,170),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false},canvas)
    local artPix, artRuns
    local blocks = {}
    for i, t in ipairs(TEXTS) do
        blocks[i] = { t = t, txt = new("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=8,LineHeight=1,Text=t.ascii,TextColor3=t.col,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false},canvas) }
    end

    local usePixels, scale, autoFit = false, 1, true
    local GAP, GAP_Y = 30, 18
    local function build_pixels()
        if artPix then return end
        artPix = new("Frame",{BackgroundTransparency=1},canvas)
        artRuns = artPixels(artPix,3,Color3.fromRGB(205,214,255))
        for _, b in ipairs(blocks) do
            if b.t.px then
                b.pix = new("Frame",{BackgroundTransparency=1},canvas)
                blockPixels(b.pix,3,b.t.col,b.t.lines)
            end
        end
    end
    local function layout()
        if usePixels then build_pixels() end
        local aw, ah
        if usePixels then aw, ah = ART_W*3, ART_H*3 else aw, ah = ART_W*4, ART_H*7 end
        local colH, colW = 0, 0
        for i, b in ipairs(blocks) do
            b.usePix = usePixels and b.pix ~= nil
            if b.usePix then b.w, b.h = b.t.cols*6, #b.t.lines*6 else b.w, b.h = b.t.cols*5, #b.t.lines*9 end
            colH = colH + b.h + (i > 1 and GAP_Y or 0)
            if b.w > colW then colW = b.w end
        end
        local ay = math.max(0, math.floor((colH-ah)/2))
        if artPix then
            artPix.Visible = usePixels
            artPix.Size = UDim2.fromOffset(aw,ah)
            artPix.Position = UDim2.fromOffset(0,ay)
        end
        artTxt.Visible = not usePixels
        artTxt.Size = UDim2.fromOffset(aw,ah)
        artTxt.Position = UDim2.fromOffset(0,ay)
        local y = math.max(0, math.floor((ah-colH)/2))
        for _, b in ipairs(blocks) do
            local pos = UDim2.fromOffset(aw+GAP, y)
            local sz = UDim2.fromOffset(b.w, b.h)
            if b.pix then b.pix.Visible = b.usePix b.pix.Position = pos b.pix.Size = sz end
            b.txt.Visible = not b.usePix
            b.txt.Position = pos
            b.txt.Size = sz
            y = y + b.h + GAP_Y
        end
        local cw, ch = aw+GAP+colW, math.max(ah,colH)
        canvas.Size = UDim2.fromOffset(cw,ch)
        canvasScale.Scale = scale
        sc.CanvasSize = UDim2.fromOffset(math.floor(cw*scale)+8, math.floor(ch*scale)+8)
        info.Text = (usePixels and "pixeles" or "ascii") .. "  zoom " .. string.format("%.2f", scale) .. "  arte " .. ART_W .. "x" .. ART_H .. (artRuns and (" (" .. artRuns .. " trazos)") or "")
    end
    local function fit()
        local w = sc.AbsoluteSize.X
        if w < 40 then w = 330 end
        local cw = canvas.Size.X.Offset
        if cw > 0 then scale = math.clamp((w-10)/cw, .12, 2) end
        layout()
    end
    local function zoom(d)
        autoFit = false
        scale = math.clamp(scale + d, .12, 2.5)
        layout()
    end

    local ctrl = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=4},c)
    list(ctrl,{FillDirection=Enum.FillDirection.Horizontal,Wraps=true,Padding=UDim.new(0,6)})
    local function cbtn(txt,prim,order,fn)
        local b = Button(ctrl,txt,{prim=prim,size=UDim2.fromOffset(86,30)},fn)
        b.LayoutOrder = order
        return b
    end
    local function all_raw()
        local parts = { ART_RAW }
        for _, t in ipairs(TEXTS) do parts[#parts+1] = t.raw end
        return table.concat(parts, "\n\n")
    end
    cbtn("PIXELES",true,1,function() usePixels = true layout() if autoFit then fit() end end)
    cbtn("ASCII",false,2,function() usePixels = false layout() if autoFit then fit() end end)
    cbtn("AJUSTAR",false,3,function() autoFit = true fit() toast("Ajustado al ancho") end)
    cbtn("ZOOM -",false,4,function() zoom(-.15) end)
    cbtn("ZOOM +",false,5,function() zoom(.15) end)
    cbtn("COPIAR",false,6,function()
        if setclipboard then setclipboard(all_raw()) toast("Arte + textos copiados") else toast("setclipboard no disponible") end
    end)
    cbtn("GUARDAR",false,7,function()
        if writefile then writefile("PIA_Contribuidores.txt", all_raw()) toast("Guardado PIA_Contribuidores.txt") else toast("writefile no disponible") end
    end)

    box:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if autoFit then fit() end
    end)
    layout()
    task.defer(fit)

    h4(p,"Creditos")
    local r = rows(p)
    for _, cr in ipairs(CREDITS) do makeRow(r, cr[1], cr[2], 0) end
end
do
    local p = newPage("arte")
    LAZY.arte = function() buildArte(p) end
end

local TAB_DEFS = {{"home","Inicio","home"},{"misc","Misc","misc"},{"set","Ajustes","set"},{"arte","Contribuidores","art"}}
local tabs, selectTab = {}, nil
for i,def in ipairs(TAB_DEFS) do
    local b = new("TextButton",{Name=def[1],Text="",AutoButtonColor=false,BackgroundColor3=white,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.new(1,0,0,40),LayoutOrder=i},nav)
    corner(b,8)
    local g = new("UIGradient",{Rotation=45},b)
    themed(function() local p1,p2 = P() g.Color = seq2(p1,p2) end)
    local ringS = stroke(b,"a",1.2)
    ringS.Enabled = false
    local row = new("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X},b)
    pad(row,12,0)
    list(row,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,8)})
    icon(row,def[3],18).LayoutOrder = 1
    local lbl = inline(row,def[2],14,F.bold,.28,2)
    tabs[def[1]] = {btn=b,lbl=lbl,st=ringS,on=false}
    b.MouseEnter:Connect(function()
        if not tabs[def[1]].on then tween(b,.15,{BackgroundTransparency=.9}) end
    end)
    b.MouseLeave:Connect(function()
        if not tabs[def[1]].on then tween(b,.15,{BackgroundTransparency=1}) end
    end)
    b.Activated:Connect(function() selectTab(def[1]) end)
end
selectTab = function(id,keep)
    currentTab = id
    if LAZY[id] then
        local fn = LAZY[id]
        LAZY[id] = nil
        local ok, err = pcall(fn)
        if not ok then toast("Error al construir la pestana") warn("PIA:", err) end
    end
    for tid,t in pairs(tabs) do
        local on = tid == id
        t.on = on
        tween(t.btn,.2,{BackgroundTransparency = on and 0 or 1})
        tween(t.lbl,.2,{TextTransparency = on and 0 or .28})
        t.lbl.Visible = (mode ~= "phone") or on
        t.st.Enabled = on
    end
    for pid,pg2 in pairs(pages) do
        if pid == id then
            local wasHidden = not pg2.Visible
            pg2.Visible = true
            if not keep or wasHidden then
                pg2.GroupTransparency = 1
                tween(pg2,.25,{GroupTransparency=0})
                body.CanvasPosition = Vector2.new(0,0)
            end
        else
            pg2.Visible = false
        end
    end
end
local function cycleTab(d)
    local idx = 1
    for i,def in ipairs(TAB_DEFS) do
        if def[1] == currentTab then idx = i end
    end
    idx = (idx - 1 + d) % #TAB_DEFS + 1
    selectTab(TAB_DEFS[idx][1])
end

local LAYOUT = {phone={w=.94,h=.92},tablet={w=.88,h=.86},pc={w=.68,h=.78},console={w=.74,h=.80}}
local function detectDevice()
    local vp = gui.AbsoluteSize
    if UIS.GamepadEnabled and not UIS.TouchEnabled and not UIS.KeyboardEnabled then return "console" end
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        return (math.min(vp.X,vp.Y) < 600) and "phone" or "tablet"
    end
    return "pc"
end
local function applyLayout()
    rescale()
    mode = detectDevice()
    local cfg = LAYOUT[mode]
    local portrait = gui.AbsoluteSize.Y > gui.AbsoluteSize.X
    panel.Size = UDim2.fromScale(cfg.w, (mode == "phone" and portrait) and .7 or cfg.h)
    local phone = mode == "phone"
    local footH = phone and 0 or 26
    foot.Visible = not phone
    title.Visible = not phone
    if phone then
        nav.Position = UDim2.fromOffset(0,52)
        nav.Size = UDim2.new(1,0,0,48)
        navList.FillDirection = Enum.FillDirection.Horizontal
        navList.HorizontalAlignment = Enum.HorizontalAlignment.Center
        navList.VerticalAlignment = Enum.VerticalAlignment.Center
        body.Position = UDim2.fromOffset(0,100)
        body.Size = UDim2.new(1,0,1,-100)
    else
        nav.Position = UDim2.fromOffset(0,52)
        nav.Size = UDim2.new(0,CONFIG.NavW,1,-52-footH)
        navList.FillDirection = Enum.FillDirection.Vertical
        navList.HorizontalAlignment = Enum.HorizontalAlignment.Left
        navList.VerticalAlignment = Enum.VerticalAlignment.Top
        body.Position = UDim2.fromOffset(CONFIG.NavW,52)
        body.Size = UDim2.new(1,-CONFIG.NavW,1,-52-footH)
    end
    for _,t in pairs(tabs) do
        if phone then
            t.btn.Size = UDim2.fromOffset(0,36)
            t.btn.AutomaticSize = Enum.AutomaticSize.X
        else
            t.btn.AutomaticSize = Enum.AutomaticSize.None
            t.btn.Size = UDim2.new(1,0,0,40)
        end
    end
    selectTab(currentTab,true)
end

local menuBtn = new("TextButton",{Name="MenuButton",Text="",AutoButtonColor=false,Position=UDim2.fromOffset(14,14),Size=UDim2.fromOffset(54,54),BackgroundColor3=white,BorderSizePixel=0,Visible=false,ZIndex=5},root)
corner(menuBtn,10)
local mbG = new("UIGradient",{Rotation=45},menuBtn)
themed(function() local p1,p2 = P() mbG.Color = seq2(p1,p2) end)
icon(menuBtn,"menu",24,center)
fx(menuBtn)
if CONFIG.UseWorldBlur then
    UI.blur = Lighting:FindFirstChild("PIA_Blur") or new("BlurEffect",{Name="PIA_Blur",Size=0},Lighting)
end
local function open()
    if isOpen then return end
    isOpen = true
    menuBtn.Visible = false
    panel.Visible = true
    panel.Position = UDim2.new(.5,0,.5,24)
    tween(panel,.35,{Position=UDim2.fromScale(.5,.5)},Enum.EasingStyle.Back)
    tween(content,.25,{GroupTransparency=0},Enum.EasingStyle.Quad)
    tween(panelStroke,.25,{Transparency=0},Enum.EasingStyle.Quad)
    if UI.blur and S.blur then tween(UI.blur,.35,{Size=14}) end
    selectTab(currentTab)
    tween(logoScale,.11,{Scale=1.2},Enum.EasingStyle.Back)
    task.delay(.11,function() tween(logoScale,.11,{Scale=1}) end)
end
local function close()
    if not isOpen then return end
    isOpen = false
    setGlow(false)
    tween(panel,.2,{Position=UDim2.new(.5,0,.5,24)})
    tween(content,.2,{GroupTransparency=1},Enum.EasingStyle.Quad)
    tween(panelStroke,.2,{Transparency=1},Enum.EasingStyle.Quad)
    if UI.blur then tween(UI.blur,.25,{Size=0}) end
    task.delay(.22,function()
        if not isOpen then
            panel.Visible = false
            menuBtn.Visible = not blackOn
        end
    end)
end
UI.close = close
closeBtn.Activated:Connect(close)
menuBtn.Activated:Connect(open)

bind(UIS.InputBegan, function(i,gp)
    if i.KeyCode == Enum.KeyCode.ButtonB then
        if isOpen then close() end
        return
    end
    if isOpen and i.KeyCode == Enum.KeyCode.ButtonR1 then cycleTab(1) return end
    if isOpen and i.KeyCode == Enum.KeyCode.ButtonL1 then cycleTab(-1) return end
    if gp then return end
    if i.KeyCode == CONFIG.ToggleKey then
        if isOpen then close() else open() end
    end
end)
local function inside(p)
    local a, s = content.AbsolutePosition, content.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end
bind(UIS.InputChanged, function(i)
    if not isOpen or not S.sheen then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local p = Vector2.new(i.Position.X, i.Position.Y)
    if inside(p) then
        local a, s = content.AbsolutePosition, content.AbsoluteSize
        local pos = UDim2.fromScale((p.X-a.X)/s.X, (p.Y-a.Y)/s.Y)
        for _,r in ipairs(glowRings) do r.f.Position = pos end
        setGlow(true)
    else
        setGlow(false)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.Touch then setGlow(false) end
end)
local fpsAcc, fpsN = 0, 0
bind(RunService.RenderStepped, function(dt)
    if isOpen and S.spin and S.anim then
        local a = (os.clock()*40) % 360
        for _,g in ipairs(spinners) do g.Rotation = a end
    end
    local showRain = isOpen and S.rain and S.anim
    rainBox.Visible = showRain
    if showRain then
        local H = content.AbsoluteSize.Y / uiScale.Scale
        for _,d in ipairs(drops) do
            d.y = d.y + d.v*dt
            if d.y > H + d.l then
                d.y = -d.l
                d.x = math.random()
            end
            d.f.Position = UDim2.new(d.x,0,0,d.y)
        end
    end
    if fpsLabel.Visible then
        fpsAcc = fpsAcc + dt
        fpsN = fpsN + 1
        if fpsAcc >= .5 then
            fpsLabel.Text = math.floor(fpsN/fpsAcc + .5) .. " FPS"
            fpsAcc, fpsN = 0, 0
        end
    end
end)
local pingAlive = true
task.spawn(function()
    while pingAlive do
        local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        pingL.Text = ok and (math.floor(v+.5) .. " ms") or "-- ms"
        task.wait(2)
    end
end)
bind(gui:GetPropertyChangedSignal("AbsoluteSize"), applyLayout)
applyLayout()
task.defer(open)

genv.__PIA_Destroy = function()
    pingAlive = false
    for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
    pcall(perfSet, "off")
    blackOn = false
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    for _, id in ipairs(PIA.order) do
        local m = PIA.modules[id]
        if m and m.destroy then pcall(m.destroy) end
    end
    pcall(function() gui:Destroy() end)
    pcall(function() blackGui:Destroy() end)
    if UI.blur then pcall(function() UI.blur:Destroy() end) end
    genv.PIA = nil
    genv.__PIA_Destroy = nil
end
