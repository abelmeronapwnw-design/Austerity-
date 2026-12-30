-- ===== PLACE GUARD =====
if game.PlaceId ~= 138857780930989 then
	warn("[GUARD] PlaceId incorrecto ("..tostring(game.PlaceId)..") - script cancelado")
    	return
        end
-- Luau | PIA_hub.lua | Roblox client via Delta | PIA: Home, Misc, Ajustes, Contribuidores + TP, Carros, Autofarm, Elfos, Venta, Soltar/Reset, Armas, Arresto, ESP, Extras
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

local CONFIG = { ToggleKey = Enum.KeyCode.M, UseWorldBlur = true, Version = "1.0", ConfigFile = "PIA_config.json", NavW = 168 }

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
local GLYPH = { home="H", misc="M", set="A", art="C", x="X", menu="O", bolt="O" }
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
    local scroller = par:FindFirstAncestorOfClass("ScrollingFrame") or body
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
            scroller.ScrollingEnabled = false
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
            scroller.ScrollingEnabled = true
            if onEnd then onEnd(value) end
        end
    end)
    render(init)
    return { set = function(v) value = v render(v) end }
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
    local tl = label(b,txt,13,F.bold,0,{Size=UDim2.fromScale(1,1),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,ZIndex=3})
    fx(b)
    b.InputBegan:Connect(function(i) if isPress(i) then ripple(b,i.Position) end end)
    b.Activated:Connect(function()
        if onClick then onClick() end
    end)
    return b, tl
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
local blackText = new("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.42),Size=UDim2.new(.9,0,0,70),Text="",TextColor3=Color3.fromRGB(200,200,210),Font=F.bold,TextSize=18,TextWrapped=true,Visible=false,ZIndex=2},blackGui)
local blackOn = false
UI.tpBlackOn = false
-- overlay negro para el TP (solo cubre; no toca el render 3D ni cierra el panel)
function UI.tpBlack(v, txt)
    UI.tpBlackOn = v
    blackGui.Enabled = v or blackOn
    blackText.Visible = v
    if txt then blackText.Text = txt end
end
local function apply3d()
    pcall(function() RunService:Set3dRenderingEnabled(not (blackOn and S.no3d)) end)
end
local function setBlack(v)
    blackOn = v
    blackGui.Enabled = v or UI.tpBlackOn
    apply3d()
    if v then
        UI.wasOpen = UI.isOpen and UI.isOpen() or false
        if UI.close then UI.close() end
    else
        if UI.wasOpen and UI.open then UI.open()
        elseif UI.menuBtn then UI.menuBtn.Visible = true end
    end
    if UI.blackSw then UI.blackSw.set(v) end
end
blackBtn.Activated:Connect(function()
    UI.tpBlackOn = false
    blackText.Visible = false
    setBlack(false)
end)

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
    UI.homeGroup = "Todo"
    local gtabs = rows(p)
    local gc = makeWideRow(gtabs, "Seccion", nil)
    Segmented(gc, {{"Todo","Todo"},{"Movimiento","Movimiento"},{"Autofarm","Autofarm"},{"Carros","Carros"},{"Combate","Combate"},{"Supervivencia","Supervivencia"},{"Vision","Vision"},{"Sistema","Sistema"}}, "Todo", function(id)
        UI.homeGroup = id
        if PIA._refresh then PIA._refresh() end
    end)
    modBox = rows(p)
end
UI.modSw = {}
local function refreshModules()
    for _, c in ipairs(modBox:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    modBox:SetAttribute("n", 0)
    UI.modSw = {}
    if #PIA.order == 0 then
        makeRow(modBox, "Sin modulos cargados todavia", "Ejecuta TP, Caos o Autofarm y apareceran aqui.", 0)
        return
    end
    local GROUPS = {"Movimiento", "Carros", "Autofarm", "Supervivencia", "Combate", "Vision", "Sistema"}
    local sorted = {}
    for _, g in ipairs(GROUPS) do
        for _, id in ipairs(PIA.order) do
            local m = PIA.modules[id]
            if m and (m.group or "Sistema") == g then sorted[#sorted+1] = id end
        end
    end
    for _, id in ipairs(PIA.order) do -- grupos no listados al final
        local m, found = PIA.modules[id], false
        for _, sid in ipairs(sorted) do if sid == id then found = true break end end
        if m and not found then sorted[#sorted+1] = id end
    end
    local lastG, shown = nil, 0
    for _, id in ipairs(sorted) do
        local m = PIA.modules[id]
        local only = UI.homeGroup
        if m and (not only or only == "Todo" or (m.group or "Sistema") == only) then
            shown += 1
            local g = m.group or "Sistema"
            if g ~= lastG then
                lastG = g
                label(modBox, string.upper(g), 10, F.bold, .35, {LayoutOrder = ord(modBox)})
            end
            local init = false
            if m.isOpen then
                local ok, v = pcall(m.isOpen)
                init = ok and v == true
            end
            -- fila: [Ajustes] (abre el panel) + interruptor de la funcion; los modulos sin funcion unica solo llevan [Abrir]
            local row, val = makeRow(modBox, m.title or id, m.desc, m.enable and 140 or 84)
            list(val, {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8)})
            local bt = Button(val, m.enable and "Ajustes" or "Abrir", {size = UDim2.fromOffset(76, 30)}, function()
                local open = false
                if m.isOpen then local ok, v = pcall(m.isOpen) open = ok and v == true end
                pcall(m.set, not open)
            end)
            bt.LayoutOrder = 1
            if m.enable then
                local okg, cur = pcall(m.get)
                local sw = Switch(val, okg and cur == true, m.title or id, function(v) pcall(m.enable, v) end)
                sw.btn.LayoutOrder = 2
                UI.modSw[id] = sw
            end
        end
    end
    if shown == 0 then makeRow(modBox, "Nada aqui todavia", "Esta seccion no tiene modulos cargados.", 0) end
end
PIA._refresh = refreshModules
function PIA.syncModule(id)
    local m, sw = PIA.modules[id], UI.modSw[id]
    if m and sw and m.get then
        local ok, v = pcall(m.get)
        if ok then sw.set(v == true) end
    end
end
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
    local initName = "Personalizado"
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
    -- paleta libre: arrastra por el arcoiris y el tema toma ese color exacto
    do
        local hueBar = new("TextButton",{Text="",AutoButtonColor=false,BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.new(1,0,0,24),LayoutOrder=3},box)
        corner(hueBar,"full")
        local keys = {}
        for i = 0, 6 do keys[#keys+1] = ColorSequenceKeypoint.new(i/6, hsl(i*60, 1, .6)) end
        new("UIGradient",{Color=ColorSequence.new(keys)},hueBar)
        local hk = new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(math.clamp((initHue % 360)/360, 0, 1),.5),Size=UDim2.fromOffset(8,30),BackgroundColor3=white,BorderSizePixel=0,ZIndex=2},hueBar)
        corner(hk,4)
        new("UIStroke",{Color=black,Thickness=1.5,Transparency=.3},hk)
        local scroller = box:FindFirstAncestorOfClass("ScrollingFrame")
        local dragging = false
        local function fromX(x)
            local w = hueBar.AbsoluteSize.X
            if w <= 0 then return end
            local t = math.clamp((x - hueBar.AbsolutePosition.X)/w, 0, 1)
            hk.Position = UDim2.fromScale(t,.5)
            local h = t * 360
            hueNV.Value = h
            U.hue = h
            themeName.Text = "Personalizado"
            for _, s in ipairs(swatches) do s.st.Enabled = false s.ck.Visible = false end
        end
        hueBar.InputBegan:Connect(function(i)
            if isPress(i) then
                dragging = true
                if scroller then scroller.ScrollingEnabled = false end
                fromX(i.Position.X)
            end
        end)
        bind(UIS.InputChanged, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
        end)
        bind(UIS.InputEnded, function(i)
            if dragging and isPress(i) then
                dragging = false
                if scroller then scroller.ScrollingEnabled = true end
                saveCfg()
            end
        end)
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
        local y = 0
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
    box:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if autoFit then fit() end
    end)
    layout()
    task.defer(fit)

end
do
    local p = newPage("arte")
    LAZY.arte = function() buildArte(p) end
end

local TAB_DEFS = {{"home","Home","home"},{"misc","Misc","misc"},{"set","Ajustes","set"},{"arte","Contribuidores","art"}}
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
UI.open = open
UI.isOpen = function() return isOpen end
UI.menuBtn = menuBtn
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
    if (isOpen or UI.anyWin) and S.spin and S.anim then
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
-- ===== Ventanas flotantes (TP, Caos, panel de proximidad) =====
local WIN = { list = {}, z = 5 }
local function refresh_any_win()
    local any = false
    for _, w in ipairs(WIN.list) do
        if w.frame.Visible then any = true end
    end
    UI.anyWin = any
end
local function makeWindow(id, title, w, h, opts)
    opts = opts or {}
    local win = { id = id }
    local f = new("Frame",{Name="Win_"..id,BackgroundColor3=white,BackgroundTransparency=.1,BorderSizePixel=0,Size=UDim2.fromOffset(w,h),Visible=false,ZIndex=WIN.z},root)
    corner(f,10)
    local fg = new("UIGradient",{Rotation=45},f)
    themed(function() local hh = hueNV.Value fg.Color = seq2(hsl(hh,1,.22), hsl(hh,.9,.08)) end)
    stroke(f,"a",1.5)
    win.frame = f

    local head = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,36),Active=true},f)
    new("Frame",{BackgroundColor3=white,BackgroundTransparency=.88,BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,1)},head)
    local t = inline(head,title,14,F.black,0,1)
    t.AnchorPoint = Vector2.new(0,.5)
    t.Position = UDim2.new(0,12,.5,0)
    local right = new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-8,.5,0),Size=UDim2.fromScale(0,1),AutomaticSize=Enum.AutomaticSize.X},head)
    list(right,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,HorizontalAlignment=Enum.HorizontalAlignment.Right,Padding=UDim.new(0,6)})
    win.right = right
    if not opts.noClose then
        local cb = new("TextButton",{Text="",AutoButtonColor=false,Size=UDim2.fromOffset(26,26),BackgroundColor3=white,BorderSizePixel=0,LayoutOrder=9},right)
        corner(cb,7)
        new("UIGradient",{Rotation=90,Color=seq2(Color3.fromRGB(255,107,107),Color3.fromRGB(214,40,57))},cb)
        icon(cb,"x",14,center)
        fx(cb)
        cb.Activated:Connect(function() win.close() end)
    end

    local bodyS = new("ScrollingFrame",{BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(0,36),Size=UDim2.new(1,0,1,-36),ScrollBarThickness=4,ScrollBarImageColor3=white,ScrollBarImageTransparency=.6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y},f)
    pad(bodyS,10,8,12,10)
    list(bodyS,{Padding=UDim.new(0,8)})
    win.body = bodyS

    function win.fit()
        local vp = gui.AbsoluteSize / uiScale.Scale
        local ww, hh = math.min(w, vp.X - 16), math.min(h, vp.Y - 16)
        f.Size = UDim2.fromOffset(ww, hh)
        local p = f.Position
        f.Position = UDim2.fromOffset(math.clamp(p.X.Offset, 0, math.max(0, vp.X - ww)), math.clamp(p.Y.Offset, 0, math.max(0, vp.Y - hh)))
    end
    function win.raise()
        WIN.z = math.min(WIN.z + 1, 14)
        f.ZIndex = WIN.z
    end
    function win.open()
        f.Visible = true
        win.raise()
        win.fit()
        refresh_any_win()
        if win.onOpen then pcall(win.onOpen) end
    end
    function win.close()
        f.Visible = false
        refresh_any_win()
        if win.onClose then pcall(win.onClose) end
    end
    function win.isOpen() return f.Visible end
    function win.toggle() if f.Visible then win.close() else win.open() end end

    local sp = type(CFG.win) == "table" and CFG.win[id]
    if type(sp) == "table" and tonumber(sp.x) and tonumber(sp.y) then
        f.Position = UDim2.fromOffset(sp.x, sp.y)
    else
        f.Position = opts.pos or UDim2.fromOffset(24 + #WIN.list * 30, 70 + #WIN.list * 30)
    end

    local drag
    head.InputBegan:Connect(function(i)
        if isPress(i) then
            win.raise()
            drag = { start = Vector2.new(i.Position.X, i.Position.Y), x = f.Position.X.Offset, y = f.Position.Y.Offset }
        end
    end)
    bind(UIS.InputChanged, function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = (Vector2.new(i.Position.X, i.Position.Y) - drag.start) / uiScale.Scale
            local vp = gui.AbsoluteSize / uiScale.Scale
            local sz = f.AbsoluteSize / uiScale.Scale
            f.Position = UDim2.fromOffset(math.clamp(drag.x + d.X, 0, math.max(0, vp.X - sz.X)), math.clamp(drag.y + d.Y, 0, math.max(0, vp.Y - sz.Y)))
        end
    end)
    bind(UIS.InputEnded, function(i)
        if drag and isPress(i) then
            drag = nil
            if type(CFG.win) ~= "table" then CFG.win = {} end
            CFG.win[id] = { x = f.Position.X.Offset, y = f.Position.Y.Offset }
            saveCfg()
        end
    end)
    WIN.list[#WIN.list+1] = win
    return win
end
bind(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
    for _, w in ipairs(WIN.list) do w.fit() end
end)


-- Logs: ocultos hasta que se valida la clave (ver modulo Extras)
UI.logOn, UI.logSubs = false, {}
local function makeLog(par)
    local lines = {}
    local box = new("TextBox",{Size=UDim2.new(1,0,0,110),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,TextSize=10,Font=Enum.Font.Code,TextWrapped=true,MultiLine=true,TextEditable=false,ClearTextOnFocus=false,Text="",TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Visible=UI.logOn,LayoutOrder=ord(par)},par)
    corner(box,8)
    pad(box,6,4)
    local cp = Button(par,"COPIAR LOG",{size=UDim2.new(1,0,0,30)},function()
        if setclipboard then pcall(setclipboard, table.concat(lines, "\n")) end
    end)
    cp.LayoutOrder = ord(par)
    cp.Visible = UI.logOn
    UI.logSubs[#UI.logSubs+1] = function(on) box.Visible = on cp.Visible = on end
    return function(...)
        local t = {}
        for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
        lines[#lines+1] = table.concat(t, " ")
        if #lines > 200 then table.remove(lines, 1) end
        box.Text = table.concat(lines, "\n")
    end
end
-- ===== Modulo TP (antes "FALL TP", logica de Omekase v5) =====
;(function()
    local function alive() return genv.PIA == PIA end
    local DEFAULTS = {
        ver = 9, jumpPower = 300, height = 110, heightA = 45, lowGravity = 2, anchorWait = 6, legacySpam = false, legacyCount = 45, useFlags = false, fallVel = 0, intervalP = .07, intervalL = .07, countP = 1, countL = 1, afterFree = 0, maxRounds = 0,
        offsetY = 3, successDist = 30, telemetry = true,
        airWait = .7, skyMax = 2, walkWait = 6, freeMove = 1.5, confirmSecs = 2.5, blackTP = true,
    }

    -- Config + migracion desde fall_tp_v3.json (solo la primera vez)
    if type(CFG.tp) ~= "table" then
        CFG.tp = { cfg = {}, places = {} }
        if isfile and readfile then
            pcall(function()
                if isfile("fall_tp_v3.json") then
                    local d = HttpService:JSONDecode(readfile("fall_tp_v3.json"))
                    if type(d) == "table" then
                        if type(d.cfg) == "table" then CFG.tp.cfg = d.cfg end
                        if type(d.places) == "table" then CFG.tp.places = d.places end
                    end
                end
            end)
        end
    end
    local store = CFG.tp
    if type(store.cfg) ~= "table" then store.cfg = {} end
    if type(store.places) ~= "table" then store.places = {} end
    local CF = {}
    local fresh = store.cfg.ver ~= DEFAULTS.ver
    for k, v in pairs(DEFAULTS) do
        local got = (not fresh) and store.cfg[k] or nil
        CF[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    store.cfg = CF
    local places = {}
    for _, e in ipairs(store.places) do
        if type(e) == "table" and e.n and tonumber(e.x) and tonumber(e.y) and tonumber(e.z) then
            places[#places+1] = { name = tostring(e.n), pos = Vector3.new(e.x, e.y, e.z) }
        end
    end
    local function persist()
        local arr = {}
        for _, e in ipairs(places) do arr[#arr+1] = { n = e.name, x = e.pos.X, y = e.pos.Y, z = e.pos.Z } end
        store.places = arr
        saveCfg()
    end
    local saveQ = false
    local function queueSave()
        if saveQ then return end
        saveQ = true
        task.delay(.6, function()
            saveQ = false
            if alive() then persist() end
        end)
    end

    -- Estado
    local selected, posCache = nil, {}
    local running, cancel = false, false
    local tele = {}
    local bestDist, lastDist, runT0, runAttempt = math.huge, math.huge, 0, 0
    local tpCount = 0
    local placeSort, undoBuf, undoUntil = "name", nil, 0
    local stateLbl, timeLbl, metaLbl, progFill, stopBtn, teleFrame
    local teleBars = {}
    local targetLbl, searchBox, playerList, placeList, placeInfo, nearLbl
    local refreshPlayers, refreshPlaces
    local quick, syncers = {}, {}
    local STATE_COL = { ok = Color3.fromRGB(128,255,126), bad = Color3.fromRGB(255,76,96), run = Color3.fromRGB(255,187,56) }
    local TELE_COL = { Color3.fromRGB(128,255,126), Color3.fromRGB(110,220,255), Color3.fromRGB(255,187,56), Color3.fromRGB(255,76,96) }

    local function setStatus(txt, kind)
        if not stateLbl then return end
        stateLbl.Text = txt
        stateLbl.TextColor3 = STATE_COL[kind] or white
    end
    local function getChar()
        local c = pl.Character
        return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
    end
    local function ready()
        local c, h, hrp = getChar()
        if not (c and h and hrp) then setStatus("Sin personaje vivo", "bad") return false end
        if h.Health <= 0 then setStatus("Estas muerto", "bad") return false end
        return true
    end
    local function getTargetPos()
        if not selected or not selected.Parent then return nil end
        local c = selected.Character
        if c then
            local h = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso") or c:FindFirstChild("Head")
            if h then return h.Position, h.CFrame.RightVector end
        end
        return posCache[selected.UserId]
    end
    local function fmtDist(d)
        if d == math.huge then return "--" end
        return string.format("%.0f", d)
    end
    local function drawTele()
        if not teleFrame then return end
        teleFrame.Visible = CF.telemetry
        local sd = math.max(5, CF.successDist)
        for i = 1, 28 do
            local bar = teleBars[i]
            local d = tele[i - (28 - #tele)]
            if d then
                local f = math.clamp(d / (sd * 4), 0, 1)
                bar.Size = UDim2.new(1/28, -2, 0, 3 + math.floor(f * 19 + .5))
                bar.BackgroundColor3 = (d <= sd) and TELE_COL[1] or (d <= sd * 2) and TELE_COL[2] or (d <= sd * 4) and TELE_COL[3] or TELE_COL[4]
                bar.BackgroundTransparency = .15
            else
                bar.Size = UDim2.new(1/28, -2, 0, 2)
                bar.BackgroundColor3 = white
                bar.BackgroundTransparency = .8
            end
        end
    end
    local function frames(base)
        return math.max(1, math.floor(base / math.max(.02, CF.intervalL) / .0167 + .5))
    end

    -- Detecta si el personaje ya se puede mover: el juego lo "stunea" ~3 s tras subir (sin remoto, observado por el usuario).
    -- Se camina un instante y se mide cuanto se desplazo; CF.freeMove es el umbral (SIN CALIBRAR).
    local function probe_free(h, hrp)
        local p0 = hrp.Position
        local t0 = os.clock()
        while os.clock() - t0 < .25 do
            h:Move(Vector3.new(0, 0, -1), false)
            RunService.Heartbeat:Wait()
        end
        h:Move(Vector3.zero, false)
        local p1 = hrp.Position
        return Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z).Magnitude > CF.freeMove
    end

    -- TP: sube (caida fisica real), espera airWait en el aire y ahi empieza el spam de TP al destino.
    -- Tras el spam se espera confirmSecs sin tocar nada y se verifica la posicion (el servidor puede devolverte despues);
    -- si falla, camina hasta desanclar y repite. Pantalla negra solo mientras estas en el aire.
    local GRAV0 = workspace.Gravity -- gravedad normal (se restaura siempre)
    local function pingWin()
        local ok, p = pcall(function() return pl:GetNetworkPing() end)
        p = (ok and type(p) == "number") and p or .1
        if p > 1 then p = p / 1000 end
        return math.clamp(p * 2 + .15, .25, 1.25)
    end
    local function enclosed()
        local c, _, hrp = getChar()
        if not hrp then return false end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {c}
        local hit = workspace:Raycast(hrp.Position, Vector3.new(0, CF.height, 0), rp)
        return hit ~= nil and hit.Instance.CanCollide
    end
    -- distancia libre hasta el techo (studs); math.huge si no hay
    local function ceilGap(limit)
        local c, _, hrp = getChar()
        if not hrp then return math.huge end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {c}
        local hit = workspace:Raycast(hrp.Position, Vector3.new(0, limit, 0), rp)
        if hit and hit.Instance.CanCollide then return hit.Distance end
        return math.huge
    end
    -- stopFn: la llamada de afuera puede cortar el TP (ej. el autofarm al apagarse); toPlayer: avisa si estas encerrado
    local function runTP(getPos, tag, stopFn, toPlayer)
        if running then setStatus("Ya hay un TP en curso", "run") return false end
        local interval = math.max(.02, toPlayer and CF.intervalP or CF.intervalL)
        local spamCount = math.max(1, math.floor(toPlayer and CF.countP or CF.countL))
        -- devuelve destino y si queda sobre el suelo (true) o en el aire (false)
        local function destOf(pos, rv)
            local d = pos + Vector3.new(0, CF.offsetY, 0)
            if toPlayer and rv then d = d + rv * 5 end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local ex = {}
            for _, pp in ipairs(Players:GetPlayers()) do if pp.Character then ex[#ex+1] = pp.Character end end
            rp.FilterDescendantsInstances = ex
            local hit = workspace:Raycast(d + Vector3.new(0, 2, 0), Vector3.new(0, -10, 0), rp)
            if hit and hit.Instance.CanCollide then return Vector3.new(d.X, hit.Position.Y + 3, d.Z), true end
            return d, false
        end
        local aerial = false -- el destino de esta corrida esta en el aire
        if not getPos() then setStatus("Destino no disponible", "bad") return false end
        running, cancel = true, false
        bestDist, lastDist, runAttempt, tpCount = math.huge, math.huge, 0, 0
        runT0 = os.clock()
        tele = {}
        drawTele()
        if stopBtn then stopBtn.Visible = true end
        setStatus("TP -> " .. tostring(tag), "run")
        local success = false
        local restoreJump = function() end
        local function near(dest)
            local _, _, hr = getChar()
            if not (hr and dest) then return nil, nil end
            local dv = hr.Position - dest
            if aerial then dv = Vector3.new(dv.X, 0, dv.Z) end -- en el aire se cae: solo cuenta la distancia horizontal
            return dv.Magnitude < CF.successDist, dv.Magnitude
        end
        local ok, err = pcall(function()
            local c0, _, hrp0 = getChar()
            local t0pos, t0rv = getPos()
            if hrp0 and t0pos and (hrp0.Position - destOf(t0pos, t0rv)).Magnitude < CF.successDist then
                success, lastDist, bestDist = true, 0, 0
                return
            end
            local round = 0
            while true do
                round += 1
                if not alive() or cancel or (stopFn and stopFn()) then return end
                if CF.maxRounds > 0 and round > CF.maxRounds then return end
                runAttempt = round
                local c, h, hrp = getChar()
                if not (c and h and hrp) or h.Health <= 0 then return end
                if round > 1 then
                    local t0 = os.clock()
                    while os.clock() - t0 < CF.walkWait do
                        if cancel or not alive() then return end
                        local c2, h2, hrp2 = getChar()
                        if not (h2 and hrp2) or h2.Health <= 0 then return end
                        -- libre = sin Anchored ni AntiCheatHeld: se reintenta de inmediato
                        if not hrp2.Anchored and c2:GetAttribute("AntiCheatHeld") ~= true then break end
                        setStatus(string.format("Intento %d | esperando desanclar...", round), "run")
                        RunService.Heartbeat:Wait()
                    end
                    if not cancel then task.wait(CF.afterFree) end -- ya se mueve: se espera antes del siguiente TP
                    c, h, hrp = getChar()
                    if not hrp then return end
                end
                local dest, rolled = nil, false
                -- super salto: se queda en el aire el tiempo suficiente para que llegue el anclaje
                local jpSave = { h.UseJumpPower, h.JumpPower }
                restoreJump = function()
                    local _, hh = getChar()
                    if hh then pcall(function() hh.UseJumpPower = jpSave[1] hh.JumpPower = jpSave[2] end) end
                end
                h.UseJumpPower = true
                h.JumpPower = CF.jumpPower
                pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
                h.Jump = true
                if CF.blackTP and UI.tpBlack then UI.tpBlack(true, string.format("TP %s\nintento %d", tostring(tag), round)) end
                do
                    -- espera la senal de anclaje (HRP.Anchored o AntiCheatHeld) y SOLO entonces teletransporta (sin spam)
                    local got = false
                    local tw0 = os.clock()
                    while os.clock() - tw0 < CF.anchorWait do
                        if cancel or not alive() or (stopFn and stopFn()) then restoreJump() return end
                        local ch1, h1, hr1 = getChar()
                        if not (h1 and hr1) or h1.Health <= 0 then restoreJump() return end
                        if hr1.Anchored or ch1:GetAttribute("AntiCheatHeld") == true then got = true break end
                        setStatus(string.format("Intento %d | %s", round, "esperando anclaje..."), "run")
                        RunService.Heartbeat:Wait()
                    end
                    restoreJump()
                    if not got then
                        if UI.tpBlack then UI.tpBlack(false) end
                        setStatus(string.format("Intento %d | no hubo anclaje, repito", round), "run")
                        continue
                    end
                    local d0, g0 = destOf(getPos())
                    aerial = not g0
                    local nTP, gap = g0 and 1 or 5, g0 and interval or .7 -- regla: suelo = 1 TP; aire = 3 TP cada 0.7 s
                    for _ = 1, nTP do
                        if cancel or not alive() then return end
                        local ch2, h3, hrp3 = getChar()
                        if not (h3 and hrp3) or h3.Health <= 0 then return end
                        local tp2, rv2 = getPos()
                        if not tp2 then return end
                        dest = destOf(tp2, rv2)
                        local cf = CFrame.new(dest)
                        pcall(function() ch2:PivotTo(cf) end)
                        tpCount += 1
                        hrp3.CFrame = cf
                        hrp3.AssemblyLinearVelocity = Vector3.zero
                        hrp3.AssemblyAngularVelocity = Vector3.zero
                        local tw = os.clock()
                        repeat RunService.Heartbeat:Wait() until os.clock() - tw >= gap
                        lastDist = (hrp3.Position - dest).Magnitude
                        if lastDist < bestDist then bestDist = lastDist end
                    end
                end
                -- confirmacion: sin tocar nada, el servidor ya tuvo tiempo de devolverte
                setStatus(string.format("Intento %d | confirmando...", round), "run")
                local tc = os.clock()
                local stable = not rolled
                local confirmFor = math.max(CF.confirmSecs, pingWin())
                local flags0 = tonumber(pl:GetAttribute("AntiCheatFlags")) or 0
                while not rolled and os.clock() - tc < confirmFor do
                    if cancel or not alive() then return end
                    RunService.Heartbeat:Wait()
                    local n, dd = near(dest)
                    if dd then lastDist = dd if dd < bestDist then bestDist = dd end end
                    if not n then stable = false break end
                    if CF.useFlags and (tonumber(pl:GetAttribute("AntiCheatFlags")) or 0) > flags0 then stable = false break end
                end
                if UI.tpBlack then UI.tpBlack(false) end
                if stable and near(dest) then
                    success = true
                    return
                end
            end
        end)
        restoreJump()
        if UI.tpBlack then UI.tpBlack(false) end
        local elapsed = os.clock() - runT0
        if not ok then setStatus("Error: " .. tostring(err), "bad")
        elseif cancel then setStatus("TP cancelado · intento " .. runAttempt, "bad")
        elseif success then setStatus(string.format("TP EXITOSO (dist %s)", fmtDist(lastDist)), "ok")
        else setStatus(string.format("TP FALLIDO (mejor %s)", fmtDist(bestDist)), "bad") end
        if metaLbl then
            metaLbl.Text = string.format("int %d  ·  tps %d  ·  ult %s  ·  mejor %s  ·  %.1fs", runAttempt, tpCount, fmtDist(lastDist), fmtDist(bestDist), elapsed)
        end
        if progFill then tween(progFill, .2, {Size = UDim2.fromScale(success and 1 or math.clamp(runAttempt / 10, 0, .95), 1)}) end
        running = false
        if stopBtn then stopBtn.Visible = false end
        return success
    end
    PIA.tp = { runTP = runTP, cfg = CF, getChar = getChar, cancel = function() cancel = true end }

    task.spawn(function()
        while alive() do
            task.wait(.25)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= pl and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then posCache[p.UserId] = hrp.Position end
                end
            end
        end
    end)

    -- ===== Ventana =====
    local win = makeWindow("tp", "TP", 380, 560)
    local body = win.body
    stopBtn = Button(win.right, "PARAR", {size = UDim2.fromOffset(64,26)}, function()
        cancel = true
        setStatus("Cancelando...", "bad")
    end)
    stopBtn.LayoutOrder = 1
    stopBtn.Visible = false

    -- Estado
    do
        local c = card(body, "a")
        local top = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,20),LayoutOrder=1},c)
        stateLbl = label(top,"Listo",13,F.bold,0,{Size=UDim2.new(1,-64,1,0),AutomaticSize=Enum.AutomaticSize.None,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd,TextYAlignment=Enum.TextYAlignment.Center})
        timeLbl = label(top,"0.0s",11,F.reg,.28,{Size=UDim2.fromOffset(60,20),AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(1,0),AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false})
        metaLbl = label(c,"int 0  ·  ult --  ·  mejor --",10,F.reg,.28,{LayoutOrder=2,Font=Enum.Font.Code})
        local pt = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.6,BorderSizePixel=0,Size=UDim2.new(1,0,0,5),LayoutOrder=3},c)
        corner(pt,"full")
        progFill = new("Frame",{BackgroundColor3=white,BorderSizePixel=0,Size=UDim2.fromScale(0,1)},pt)
        corner(progFill,"full")
        local pg1 = new("UIGradient",nil,progFill)
        themed(function() local p1 = P() local _,k1 = K() pg1.Color = seq2(p1,k1) end)
        teleFrame = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,26),LayoutOrder=4},c)
        for i = 1, 28 do
            teleBars[i] = new("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.new((i-1)/28,1,1,0),Size=UDim2.new(1/28,-2,0,2),BackgroundColor3=white,BackgroundTransparency=.8,BorderSizePixel=0},teleFrame)
            corner(teleBars[i],2)
        end
    end

    -- Pestanas
    local tpages = {}
    local function showTab(id)
        for k, p in pairs(tpages) do p.Visible = (k == id) end
        if id == "l" and refreshPlaces then refreshPlaces() end
    end
    do
        local host = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(body)},body)
        Segmented(host,{{"p","Jugador"},{"l","Lugares"},{"a","Ajustes"}},"p",function(id) showTab(id) end)
    end
    local function mkPage(id, vis)
        local p = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=vis,LayoutOrder=ord(body)},body)
        list(p,{Padding=UDim.new(0,8)})
        tpages[id] = p
        return p
    end
    local function textBox(par, ph, order)
        local tb = new("TextBox",{Size=UDim2.new(1,0,0,30),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text="",PlaceholderText=ph,PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=12,Font=F.reg,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=order},par)
        corner(tb,8)
        pad(tb,10,0)
        return tb
    end
    local function scrollList(par, h, order)
        local s = new("ScrollingFrame",{BackgroundColor3=black,BackgroundTransparency=.72,BorderSizePixel=0,Size=UDim2.new(1,0,0,h),ScrollBarThickness=4,ScrollBarImageColor3=white,ScrollBarImageTransparency=.5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,LayoutOrder=order},par)
        corner(s,8)
        pad(s,4,4,4,4)
        list(s,{Padding=UDim.new(0,3)})
        return s
    end

    -- Jugador
    do
        local p = mkPage("p", true)
        local chip = new("Frame",{BackgroundColor3=black,BackgroundTransparency=.72,BorderSizePixel=0,Size=UDim2.new(1,0,0,30),LayoutOrder=1},p)
        corner(chip,8)
        targetLbl = label(chip,"Objetivo: ninguno",12,F.bold,0,{Size=UDim2.new(1,-44,1,0),Position=UDim2.fromOffset(10,0),AutomaticSize=Enum.AutomaticSize.None,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd})
        local xb = new("TextButton",{Text="x",Font=F.bold,TextSize=12,TextColor3=white,AutoButtonColor=false,BackgroundColor3=white,BackgroundTransparency=.88,BorderSizePixel=0,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-5,.5,0),Size=UDim2.fromOffset(26,22)},chip)
        corner(xb,6)
        xb.Activated:Connect(function()
            selected = nil
            targetLbl.Text = "Objetivo: ninguno"
            refreshPlayers()
            setStatus("Objetivo limpiado", "idle")
        end)
        searchBox = textBox(p, "Buscar jugador...", 2)
        playerList = scrollList(p, 132, 3)
        local go = Button(p,"INICIAR TP",{prim=true,size=UDim2.new(1,0,0,36)},function()
            if not ready() then return end
            if not selected then setStatus("Elige un jugador primero", "bad") return end
            task.spawn(runTP, getTargetPos, selected.Name, nil, true)
        end)
        go.LayoutOrder = 5
    end

    -- Lugares
    do
        local p = mkPage("l", false)
        local top = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,30),LayoutOrder=1},p)
        local nameBox = textBox(top, "Nombre del lugar...", 1)
        nameBox.Size = UDim2.new(1,-112,1,0)
        local sv = Button(top,"+ GUARDAR",{prim=true,size=UDim2.fromOffset(104,30)},function()
            local _, _, hrp = getChar()
            if not hrp then setStatus("Sin personaje para guardar", "bad") return end
            local nm = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
            if nm == "" then nm = string.format("Lugar %d", #places + 1) end
            local found
            for _, e in ipairs(places) do
                if e.name:lower() == nm:lower() then found = e break end
            end
            if found then
                found.pos = hrp.Position
                setStatus("Actualizado: " .. found.name, "ok")
            else
                places[#places+1] = { name = nm, pos = hrp.Position }
                setStatus("Guardado: " .. nm, "ok")
            end
            nameBox.Text = ""
            persist()
            refreshPlaces()
        end)
        sv.AnchorPoint = Vector2.new(1,0)
        sv.Position = UDim2.fromScale(1,0)
        local mid = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,28),LayoutOrder=2},p)
        placeInfo = label(mid,"0 lugares guardados",11,F.reg,.28,{Size=UDim2.new(1,-90,1,0),AutomaticSize=Enum.AutomaticSize.None,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false})
        local clr = Button(mid,"LIMPIAR",{size=UDim2.fromOffset(82,26)},function()
            if #places == 0 then return end
            undoBuf = {}
            for i, e in ipairs(places) do undoBuf[i] = { name = e.name, pos = e.pos } end
            undoUntil = os.clock() + 8
            places = {}
            persist()
            refreshPlaces()
            setStatus("Lista borrada · DESHACER disponible", "bad")
        end)
        clr.AnchorPoint = Vector2.new(1,.5)
        clr.Position = UDim2.fromScale(1,.5)
        placeList = scrollList(p, 190, 3)
        local bar = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,30),LayoutOrder=4},p)
        list(bar,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)})
        local sb, sl = Button(bar,"ORDEN: NOMBRE",{size=UDim2.new(.5,-3,1,0)},nil)
        sb.Activated:Connect(function()
            placeSort = (placeSort == "name") and "dist" or "name"
            sl.Text = "ORDEN: " .. (placeSort == "name" and "NOMBRE" or "DISTANCIA")
            refreshPlaces()
        end)
        local nb, nl = Button(bar,"IR AL MAS CERCANO",{prim=true,size=UDim2.new(.5,-3,1,0)},function()
            if undoBuf and os.clock() < undoUntil then
                places = undoBuf
                undoBuf, undoUntil = nil, 0
                persist()
                refreshPlaces()
                setStatus("Lista restaurada", "ok")
                return
            end
            local _, _, hrp = getChar()
            if not hrp or #places == 0 then setStatus("No hay lugares guardados", "bad") return end
            local best, bd = nil, math.huge
            for _, e in ipairs(places) do
                local d = (hrp.Position - e.pos).Magnitude
                if d < bd then best, bd = e, d end
            end
            if best then
                local pos = best.pos
                task.spawn(runTP, function() return pos end, best.name)
            end
        end)
        nearLbl = nl
        sb.LayoutOrder, nb.LayoutOrder = 1, 2
    end

    -- Ajustes
    local swSet = {}
    do
        local p = mkPage("a", false)
        local function syncAll()
            for _, fn in pairs(syncers) do pcall(fn) end
            for _, fn in pairs(quick) do pcall(fn) end
            for k, sw in pairs(swSet) do sw.set(CF[k]) end
            drawTele()
        end
        local r = rows(p)
        r.LayoutOrder = 2
        local function cfgSlider(text, key, min, max)
            local c = makeWideRow(r, text, nil, 30)
            local tb = new("TextBox",{Size=UDim2.new(1,0,0,30),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text=tostring(CF[key]),TextSize=13,Font=F.bold,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left},c)
            corner(tb,8)
            pad(tb,8,0)
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text)
                if n then
                    CF[key] = math.clamp(n, min, max)
                    if key == "successDist" then drawTele() end
                    queueSave()
                end
                tb.Text = tostring(CF[key])
            end)
            syncers[key] = function() tb.Text = tostring(CF[key]) end
        end
        cfgSlider("Fuerza del super salto", "jumpPower", 50, 5000)
        cfgSlider("Esperar el anclaje, maximo (s)", "anchorWait", 1, 30)
        cfgSlider("Segundos entre TPs - personas", "intervalP", .02, 2)
        cfgSlider("Segundos entre TPs - lugares", "intervalL", .02, 2)
        cfgSlider("TPs al detectar el anclaje - personas", "countP", 1, 1000)
        cfgSlider("TPs al detectar el anclaje - lugares", "countL", 1, 1000)
        cfgSlider("Confirmar posicion durante (s)", "confirmSecs", .5, 8)
        cfgSlider("Espera tras moverse antes del siguiente TP (s)", "afterFree", 0, 5)
        cfgSlider("Intentos maximos (0 = hasta lograr)", "maxRounds", 0, 999)
        cfgSlider("Offset Y del destino (studs)", "offsetY", 0, 30)
        cfgSlider("Distancia de exito (studs)", "successDist", 5, 150)
        cfgSlider("Esperar a desanclar, maximo (s)", "walkWait", 1, 20)
        cfgSlider("Umbral de movimiento (sin calibrar)", "freeMove", .5, 10)
        local r2 = rows(p)
        r2.LayoutOrder = 3
        swSet.blackTP = switchRow(r2, "Pantalla negra durante el salto", "Se quita al confirmar, cancelar o morir", CF.blackTP, function(v) CF.blackTP = v queueSave() end)
        swSet.telemetry = switchRow(r2, "Mostrar telemetria de distancia", nil, CF.telemetry, function(v) CF.telemetry = v drawTele() queueSave() end)
        local act = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=4},p)
        new("UIGridLayout",{CellSize=UDim2.new(.5,-3,0,30),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},act)
        Button(act,"RESET",{size=UDim2.new(.5,-3,0,30)},function()
            for k, v in pairs(DEFAULTS) do CF[k] = v end
            syncAll() queueSave()
            setStatus("Ajustes restaurados", "ok")
        end).LayoutOrder = 1
        Button(act,"COPIAR CFG",{size=UDim2.new(.5,-3,0,30)},function()
            local ok = false
            if setclipboard then ok = pcall(function() setclipboard(HttpService:JSONEncode(CF)) end) end
            setStatus(ok and "Config copiada al portapapeles" or "Portapapeles no disponible", ok and "ok" or "bad")
        end).LayoutOrder = 2
        Button(act,"GUARDAR CFG",{prim=true,size=UDim2.new(.5,-3,0,30)},function()
            persist()
            setStatus("Config guardada en archivo", "ok")
        end).LayoutOrder = 3
        local note = label(p,"Estas opciones se desbloquean con la clave (ventana Extras).",12,F.reg,.28,{LayoutOrder=0})
        local function gate(on)
            for _, ch in ipairs(p:GetChildren()) do
                if ch:IsA("GuiObject") and ch ~= note then ch.Visible = on end
            end
            note.Visible = not on
        end
        UI.logSubs[#UI.logSubs+1] = gate
        gate(UI.logOn)
    end

    -- Listas
    refreshPlayers = function()
        for _, ch in ipairs(playerList:GetChildren()) do
            if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
        end
        local f = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
        local pls = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= pl then pls[#pls+1] = p end
        end
        table.sort(pls, function(a, b) return a.Name:lower() < b.Name:lower() end)
        local count = 0
        for _, p in ipairs(pls) do
            if f == "" or p.Name:lower():find(f, 1, true) or p.DisplayName:lower():find(f, 1, true) then
                count += 1
                local isSel = selected == p
                local b = new("TextButton",{Size=UDim2.new(1,-6,0,28),BackgroundColor3=isSel and Color3.fromRGB(0,206,132) or white,BackgroundTransparency=isSel and .1 or .9,Text=p.DisplayName .. "  @" .. p.Name,TextColor3=isSel and black or white,TextSize=12,Font=isSel and F.bold or F.reg,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,LayoutOrder=count},playerList)
                corner(b,6)
                pad(b,8,0)
                b.Activated:Connect(function()
                    selected = p
                    targetLbl.Text = "Objetivo: " .. p.Name
                    setStatus("Objetivo fijado: " .. p.Name, "idle")
                    refreshPlayers()
                end)
            end
        end
        if count == 0 then
            label(playerList,"Sin jugadores que coincidan",11,F.reg,.28,{LayoutOrder=1})
        end
    end
    refreshPlaces = function()
        for _, ch in ipairs(placeList:GetChildren()) do
            if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
        end
        local order = {}
        for _, e in ipairs(places) do order[#order+1] = e end
        local _, _, hrp = getChar()
        if placeSort == "dist" and hrp then
            table.sort(order, function(a, b) return (hrp.Position - a.pos).Magnitude < (hrp.Position - b.pos).Magnitude end)
        else
            table.sort(order, function(a, b) return a.name:lower() < b.name:lower() end)
        end
        if #order == 0 then
            label(placeList,"Ve a un sitio y toca + GUARDAR. Luego usa IR para volver con el mismo metodo.",11,F.reg,.28,{LayoutOrder=1})
        end
        for i, entry in ipairs(order) do
            local row = new("Frame",{BackgroundColor3=white,BackgroundTransparency=.9,BorderSizePixel=0,Size=UDim2.new(1,-6,0,46),LayoutOrder=i},placeList)
            corner(row,8)
            label(row,entry.name,12,F.bold,0,{Size=UDim2.new(1,-112,0,18),Position=UDim2.fromOffset(8,4),AutomaticSize=Enum.AutomaticSize.None,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd})
            local info = label(row,"",10,F.reg,.28,{Size=UDim2.new(1,-112,0,16),Position=UDim2.fromOffset(8,24),AutomaticSize=Enum.AutomaticSize.None,TextWrapped=false,Font=Enum.Font.Code})
            local d = hrp and (hrp.Position - entry.pos).Magnitude or 0
            info.Text = string.format("%.0f,%.0f,%.0f | %.0f", entry.pos.X, entry.pos.Y, entry.pos.Z, d)
            entry.info = info
            local go = Button(row,"IR",{prim=true,size=UDim2.fromOffset(52,30)},function()
                local pos = entry.pos
                task.spawn(runTP, function() return pos end, entry.name)
            end)
            go.AnchorPoint = Vector2.new(1,.5)
            go.Position = UDim2.new(1,-40,.5,0)
            local del = Button(row,"X",{size=UDim2.fromOffset(28,30)},function()
                undoBuf = {{ name = entry.name, pos = entry.pos }}
                undoUntil = os.clock() + 8
                for j, e in ipairs(places) do
                    if e == entry then table.remove(places, j) break end
                end
                persist()
                refreshPlaces()
                setStatus("Eliminado: " .. entry.name .. " · DESHACER", "bad")
            end)
            del.AnchorPoint = Vector2.new(1,.5)
            del.Position = UDim2.new(1,-6,.5,0)
        end
        placeInfo.Text = string.format("%d lugares · orden %s", #places, placeSort == "name" and "nombre" or "distancia")
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(function() refreshPlayers() end)
    bind(Players.PlayerAdded, function() task.wait(.3) if alive() then refreshPlayers() end end)
    bind(Players.PlayerRemoving, function(p)
        if selected == p then
            selected = nil
            targetLbl.Text = "Objetivo: ninguno"
        end
        task.wait(.3)
        if alive() then refreshPlayers() end
    end)

    -- Bucle de la ventana (solo corre con la ventana abierta)
    local acc, accD = 0, 0
    bind(RunService.Heartbeat, function(dt)
        if not alive() or not win.isOpen() then return end
        acc += dt
        if acc >= .08 then
            acc = 0
            timeLbl.Text = string.format("%.1fs", running and (os.clock() - runT0) or 0)
            if running then
                metaLbl.Text = string.format("int %d  ·  tps %d  ·  ult %s  ·  mejor %s", runAttempt, tpCount, fmtDist(lastDist), fmtDist(bestDist))
                progFill.Size = UDim2.fromScale(math.clamp(runAttempt / 10, 0, .95), 1)
            end
            if undoBuf and os.clock() < undoUntil then
                if nearLbl.Text ~= "DESHACER" then nearLbl.Text = "DESHACER" end
            elseif nearLbl.Text ~= "IR AL MAS CERCANO" then
                nearLbl.Text = "IR AL MAS CERCANO"
                undoBuf = nil
            end
        end
        accD += dt
        if accD >= .5 then
            accD = 0
            if tpages.l.Visible then
                local _, _, hrp = getChar()
                for _, e in ipairs(places) do
                    if e.info and e.info.Parent then
                        local d = hrp and (hrp.Position - e.pos).Magnitude or 0
                        e.info.Text = string.format("%.0f,%.0f,%.0f | %.0f", e.pos.X, e.pos.Y, e.pos.Z, d)
                    end
                end
            end
            if selected and not selected.Parent then
                selected = nil
                targetLbl.Text = "Objetivo: ninguno"
                refreshPlayers()
            end
        end
    end)

    -- Reset al morir / reaparecer
    local function hookChar(char)
        local hum = char:WaitForChild("Humanoid", 8)
        if hum then
            bind(hum.Died, function()
                if not alive() then return end
                cancel = true
                setStatus("Moriste · esperando respawn", "bad")
            end)
        end
        task.wait(.5)
        if not alive() then return end
        running, cancel, tele = false, false, {}
        stopBtn.Visible = false
        progFill.Size = UDim2.fromScale(0,1)
        timeLbl.Text = "0.0s"
        metaLbl.Text = "int 0  ·  ult --  ·  mejor --"
        drawTele()
        setStatus("Reaparecido · listo", "idle")
        refreshPlayers()
    end
    bind(pl.CharacterAdded, hookChar)
    if pl.Character then task.spawn(hookChar, pl.Character) end

    win.onOpen = function() refreshPlayers() drawTele() end
    win.onClose = function() if PIA._refresh then PIA._refresh() end end
    refreshPlayers()
    drawTele()

    PIA.registerModule{
        id = "tp", group = "Movimiento", title = "TP", desc = "TP a jugadores y a lugares guardados",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        destroy = function() cancel = true end,
    }
end)()

-- ===== Modulo CAOS KIT (ROBAR / CARRO + panel de proximidad; logica de Omekase v5) =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    -- Valores heredados de Omekase v5; ninguno re-verificado en esta build del juego
    local K = {
        proxKeys = {SUBIR = Enum.KeyCode.Z, VIAJERO = Enum.KeyCode.X, BLOQUEAR = Enum.KeyCode.C, GUARDAR = Enum.KeyCode.B},
        proxDistance = 45, proxActionDist = 45, proxRefresh = .15, carPickRefresh = 1.2,
        stealRadius = 900, escapeCarDist = 150,
        crashSpeedMin = 60, crashStep = 15, crashSpeedMax = 300, crashTime = .6, crashPause = .15, crashMaxCycles = 90,
        driftLimit = 500, straightLen = 120, straightMin = 30,
        carMaxHP = 1800,   -- HP maximo asumido del carro (sin verificar)
        firePercent = 15,  -- % de HP al que el carro prende fuego (sin verificar)
        sitTries = 4,
        carsFolder = "Workspace.Vehicles", -- si no existe, se escanea todo workspace (sin verificar)
        carStep = 25, carStepWait = .25, stepMaxIter = 60, -- pasos <=25 studs: medido por el usuario (EXIT STEP 25 llego a 0)
        safePos = Vector3.new(1255, 42, 1704), -- zona de trabajo dada por el usuario (21-dic-2026); sin verificar en juego
        scanRange = 300, -- studs; ajustable en el panel, afterAnchorWait = 2.2,
        meleeName = "Machete",
        swingCombo = {1, 2},  -- el 2o argumento de Swing aparece como 1 y 2 en las capturas; significado sin verificar
        swingInterval = .3,   -- SIN CALIBRAR
        meleeMaxSwings = 400, meleeNoProgress = 25,
    }
    local busy, cancelSeq = false, false
    local logf = nil
    local function log(...) if logf then logf(...) end end

    local Interact
    do
        local ok, ev = pcall(function() return RS:WaitForChild("Events", 10):WaitForChild("Interact", 10) end)
        Interact = ok and ev or nil
    end
    local function getChar()
        local c = pl.Character
        return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
    end
    local function ready()
        local c, h, hrp = getChar()
        if not (c and h and hrp) then log("sin personaje vivo") return false end
        if h.Health <= 0 then log("estas muerto") return false end
        return true
    end
    local function interact(seat, key)
        if not Interact then return false end
        return pcall(function() Interact:FireServer(seat, key) end)
    end
    local function seated(h, seat) return h ~= nil and h.Sit == true and (seat == nil or h.SeatPart == seat) end
    local function findSeat(car) return car:FindFirstChild("DriveSeat") or car:FindFirstChildWhichIsA("VehicleSeat") end
    local function passSeats(car)
        local out = {}
        for _, d in ipairs(car:GetDescendants()) do
            if d:IsA("Seat") and not d:IsA("VehicleSeat") then out[#out+1] = d end
        end
        return out
    end
    local function carRoot(car) return car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart") end

    local carCache, carCacheT = {}, -10
    local function listCars()
        if os.clock() - carCacheT < 1 then return carCache end
        local cars, seen = {}, {}
        local vf = workspace:FindFirstChild("Vehicles")
        for _, o in ipairs(vf and vf:GetChildren() or workspace:GetDescendants()) do
            if o:IsA("Model") and findSeat(o) and not seen[o] then
                seen[o] = true
                cars[#cars+1] = o
            elseif o:IsA("VehicleSeat") then
                local m = o:FindFirstAncestorOfClass("Model")
                if m and not seen[m] then
                    seen[m] = true
                    cars[#cars+1] = m
                end
            end
        end
        carCache, carCacheT = cars, os.clock()
        return cars
    end
    local function noDriver(car)
        local s = findSeat(car)
        if s and s.Occupant then return false end
        local drv = car:GetAttribute("Driver")
        return drv == nil or drv == 0
    end
    local function hasPassenger(car)
        for _, s in ipairs(passSeats(car)) do
            if s.Occupant then return true end
        end
        return false
    end
    local function nearestCar(md, needNoDriver)
        local _, _, hrp = getChar()
        if not hrp then return nil end
        local b, bd = nil, math.huge
        for _, c in ipairs(listCars()) do
            if c.Parent and (not needNoDriver or noDriver(c)) then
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
    local function rawTP(pos)
        local c, _, hrp = getChar()
        if not (c and hrp) then return false end
        local cf = CFrame.new(pos)
        pcall(function() c:PivotTo(cf) end)
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        return true
    end
    local function carOfSeat()
        local _, h = getChar()
        local s = h and h.SeatPart
        if not s then return nil end
        return s:FindFirstAncestorOfClass("Model")
    end

    local function forceSit(seat)
        if not seat or not seat.Parent then return false end
        local _, h, hrp = getChar()
        if not (h and hrp) then return false end
        for intento = 1, K.sitTries do
            local _, hh = getChar()
            if seated(hh, seat) then return true end
            pcall(function() seat:Sit(hh) end)
            for _ = 1, 3 do
                RunService.Heartbeat:Wait()
                local _, h2 = getChar()
                if seated(h2, seat) then return true end
            end
            if intento >= 2 then interact(seat, "E") end
        end
        local _, h3 = getChar()
        return seated(h3, seat)
    end
    local function mountSeat(seat, tag)
        if not seat or not seat.Parent then log(tag .. ": silla invalida") return false end
        local _, _, hrp = getChar()
        if not hrp then return false end
        local d = (seat.Position - hrp.Position).Magnitude
        if d > K.proxActionDist then
            log(string.format("%s: estas a %.0f (max %.0f)", tag, d, K.proxActionDist))
            return false
        end
        for i = 1, 3 do
            rawTP(seat.Position + Vector3.new(0, 2, 0))
            if forceSit(seat) then log(tag .. " OK") return true end
            log(tag .. " reintento " .. i)
            task.wait(.12)
        end
        log(tag .. " FALLO")
        return false
    end
    local function grabSeat(car)
        local seat = findSeat(car)
        if not seat then return false end
        rawTP(seat.Position + Vector3.new(0, 2, 0))
        return forceSit(seat)
    end
    local function bringToAnchor(car, anchor)
        if not grabSeat(car) then log("no se pudo montar") return false end
        local t0 = os.clock()
        while os.clock() - t0 < 4 do
            task.wait(.1)
            local _, _, hrp = getChar()
            local r = carRoot(car)
            if hrp and r and (r.Position - hrp.Position).Magnitude < 30 then
                log(string.format("anclaje dist=%.0f", (hrp.Position - anchor).Magnitude))
                return true
            end
        end
        local _, _, hrp = getChar()
        local r = carRoot(car)
        return hrp ~= nil and r ~= nil and (r.Position - hrp.Position).Magnitude < 30
    end
    local function unsit()
        local _, h = getChar()
        if h then
            pcall(function() h.Sit = false end)
            pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
        for _ = 1, 25 do
            RunService.Heartbeat:Wait()
            local _, hh = getChar()
            if not (hh and hh.Sit) then return true end
            pcall(function() hh.Sit = false end)
        end
        return false
    end

    local function straightAxis(car)
        local r = carRoot(car)
        if not r then return nil end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {car, pl.Character}
        rp.RespectCanCollide = true
        local origin = r.Position + Vector3.new(0, 3, 0)
        local function clearOf(dir)
            local hit = workspace:Raycast(origin, dir * K.straightLen, rp)
            return hit and (hit.Position - origin).Magnitude or K.straightLen
        end
        local base = r.CFrame.LookVector
        base = Vector3.new(base.X, 0, base.Z)
        if base.Magnitude < .05 then base = Vector3.new(0, 0, 1) end
        base = base.Unit
        local bestDir, bestClear = nil, -1
        for i = 0, 3 do
            local d = CFrame.Angles(0, math.rad(90 * i), 0) * base
            d = Vector3.new(d.X, 0, d.Z).Unit
            local c = math.min(clearOf(d), clearOf(-d))
            if c > bestClear then bestDir, bestClear = d, c end
        end
        if not bestDir or bestClear < K.straightMin then return nil end
        local yaw = math.atan2(-bestDir.X, -bestDir.Z)
        pcall(function() car:PivotTo(CFrame.new(r.Position) * CFrame.Angles(0, yaw, 0)) end)
        local r2 = carRoot(car)
        if r2 then
            r2.AssemblyLinearVelocity = Vector3.zero
            r2.AssemblyAngularVelocity = Vector3.zero
        end
        return { dir = bestDir, clear = bestClear }
    end

    local function crashToFire(car, anchor, axisDir)
        local _, h = getChar()
        if not seated(h, findSeat(car)) then
            if not grabSeat(car) then log("DANO: no soy conductor") return false end
        end
        local maxHP = math.max(K.carMaxHP, health(car) or 0)
        local target = maxHP * K.firePercent / 100
        local speed = K.crashSpeedMin
        local dir = axisDir
        log(string.format("DANO hasta <= %.0f (%d%% de %.0f) · v %.0f", target, K.firePercent, maxHP, speed))
        for cyc = 1, K.crashMaxCycles do
            if cancelSeq then log("DANO: cancelado") return false end
            local hpBefore = health(car)
            if hpBefore and hpBefore <= target then log("DANO: FUEGO hp=" .. hpBefore) return true end
            local r = carRoot(car)
            if not r or not car.Parent then break end
            local _, hh = getChar()
            if not seated(hh, findSeat(car)) then grabSeat(car) end
            if (r.Position - anchor).Magnitude > K.driftLimit then
                log("DANO: deriva " .. string.format("%.0f", (r.Position - anchor).Magnitude) .. " -> reanclar")
                if not bringToAnchor(car, anchor) then break end
                local ax = straightAxis(car)
                if ax then dir = ax.dir end
                r = carRoot(car)
                if not r then break end
            end
            if not dir then
                dir = r.CFrame.LookVector
                dir = Vector3.new(dir.X, 0, dir.Z)
                if dir.Magnitude < .1 then dir = Vector3.new(0, 0, 1) else dir = dir.Unit end
            end
            for _, sign in ipairs({1, -1}) do
                local v = dir * (speed * sign)
                for _ = 1, 3 do
                    r.AssemblyLinearVelocity = v
                    RunService.Heartbeat:Wait()
                end
                task.wait(K.crashTime)
                r.AssemblyLinearVelocity = Vector3.zero
                task.wait(K.crashPause)
                local hpNow = health(car)
                if hpNow and hpNow <= target then log("DANO: FUEGO hp=" .. hpNow) return true end
                if cancelSeq then return false end
            end
            local hpAfter = health(car)
            local drop = (hpBefore or 0) - (hpAfter or 0)
            if drop <= 0 then
                local old = speed
                speed = math.min(speed + K.crashStep, K.crashSpeedMax)
                if speed ~= old then log(string.format("DANO: sin perdida -> v %.0f", speed)) end
            elseif hpAfter and (hpAfter - target) < drop then
                local old = speed
                speed = math.max(speed * .5, K.crashSpeedMin)
                if speed ~= old then log(string.format("DANO: cerca del objetivo (hp %d, golpe %d) -> v %.0f", hpAfter, drop, speed)) end
            end
            if cyc % 4 == 0 then log(string.format("DANO ciclo %d hp=%s v=%.0f", cyc, tostring(health(car)), speed)) end
        end
        return false
    end

    local stealSel = nil
    local function robCar(car)
        if busy or not ready() then return end
        car = car or stealSel or nearestCar(K.stealRadius, true)
        if not car or not car.Parent then log("ROBAR: sin carro libre") return end
        if not noDriver(car) then log("ROBAR: " .. car.Name .. " tiene conductor") return end
        local _, _, hrp = getChar()
        if not hrp then return end
        busy, cancelSeq = true, false
        log("ROBAR " .. car.Name)
        local ok = bringToAnchor(car, hrp.Position)
        log("ROBAR " .. car.Name .. " = " .. tostring(ok))
        busy = false
    end
    -- GUARDAR: solo envia el remoto (sin subirse ni hacer TP). Argumentos sin verificar: V con la silla real del carro;
    -- si el carro sigue ahi tras 1.2 s, repite con el Seat vacio que usaba Omekase v5.
    local function shopCar(car)
        car = car or carOfSeat() or nearestCar(60, false)
        if not car or not car.Parent then log("GUARDAR: sin carro") return end
        local seat = findSeat(car)
        log("GUARDAR " .. car.Name .. " (solo remoto)")
        interact(seat or Instance.new("Seat"), "V")
        task.wait(1.2)
        if car.Parent and car:IsDescendantOf(workspace) then
            log("GUARDAR: el carro sigue, repito con Seat vacio")
            interact(Instance.new("Seat"), "V")
        else
            log("GUARDAR: el carro ya no esta")
        end
    end

    -- Melee: Melee.Remotes.Swing:FireServer(tool, combo, {{parte, vector}})  (capturas del usuario)
    local function meleeTool()
        local c = pl.Character
        local t = c and c:FindFirstChild(K.meleeName)
        if t and t:IsA("Tool") then return t end
        local bp = pl:FindFirstChildOfClass("Backpack")
        t = bp and bp:FindFirstChild(K.meleeName)
        if t and t:IsA("Tool") then
            local _, h = getChar()
            if h then pcall(function() h:EquipTool(t) end) task.wait(.15) end
            return t
        end
        return nil
    end
    local swingRemote
    local function swingAt(tool, combo, part)
        if not swingRemote then
            local m = RS:FindFirstChild("Melee")
            local r = m and m:FindFirstChild("Remotes")
            swingRemote = r and r:FindFirstChild("Swing")
        end
        if not swingRemote then return false end
        local p = part.Position
        return pcall(function() swingRemote:FireServer(tool, combo, {{part, vector.create(p.X, p.Y, p.Z)}}) end)
    end
    local function carParts(car)
        local out = {}
        for _, d in ipairs((car:FindFirstChild("Body") or car):GetDescendants()) do
            if d:IsA("BasePart") then out[#out+1] = d end
        end
        return out
    end
    local function meleeToFire(car)
        local tool = meleeTool()
        if not tool then log("MELEE: sin " .. K.meleeName) return false end
        local parts = carParts(car)
        if #parts == 0 then log("MELEE: carro sin partes") return false end
        local maxHP = math.max(K.carMaxHP, health(car) or 0)
        local target = maxHP * K.firePercent / 100
        local r0 = carRoot(car)
        if r0 then rawTP(r0.Position + Vector3.new(4, 3, 0)) end
        log(string.format("MELEE hasta <= %.0f con %s", target, tool.Name))
        local lastHP, noProg = health(car), 0
        for n = 1, K.meleeMaxSwings do
            if cancelSeq or not car.Parent then log("MELEE: cancelado") return false end
            local hp = health(car)
            if hp and hp <= target then log("MELEE: FUEGO hp=" .. hp) return true end
            if hp then
                if lastHP and hp >= lastHP then noProg += 1 else noProg = 0 end
                lastHP = hp
                if noProg >= K.meleeNoProgress then log("MELEE: sin efecto tras " .. noProg .. " golpes (rango o remoto?)") return false end
            end
            swingAt(tool, K.swingCombo[(n - 1) % #K.swingCombo + 1], parts[(n - 1) % #parts + 1])
            task.wait(K.swingInterval)
        end
        return false
    end
    PIA.melee = { tool = meleeTool, swing = swingAt, parts = carParts }
    PIA.cars = { list = listCars, noDriver = noDriver, root = carRoot }

    -- TP directo (sin subida), como el recover; se verifica la posicion y se reintenta
    local function direct_tp(dest, tag)
        local i = 0
        while true do
            if cancelSeq then return false end
            local _, h0 = getChar()
            if not h0 or h0.Health <= 0 then return false end
            i += 1
            rawTP(dest + Vector3.new(0, 3, 0))
            task.wait(.35)
            local _, _, hrp = getChar()
            if hrp and (hrp.Position - dest).Magnitude <= 25 then
                log("TP " .. tag .. " verificado (intento " .. i .. ")")
                return true
            end
            log("TP " .. tag .. " reintento " .. i)
        end
    end

    -- Mueve el carro VACIO en pasos cortos con ajuste de altura al piso (medido por el usuario: salto grande revierte; el servidor valida la trayectoria)
    local function stepCar(car, target)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        for _ = 1, K.stepMaxIter do
            local r = carRoot(car)
            if not r or cancelSeq then return end
            local d = target - r.Position
            local flat = Vector3.new(d.X, 0, d.Z)
            if flat.Magnitude < 6 then return end
            local nx = r.Position + flat.Unit * math.min(K.carStep, flat.Magnitude)
            rp.FilterDescendantsInstances = {car, pl.Character}
            local hit = workspace:Raycast(nx + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), rp)
            local y = hit and (hit.Position.Y + 3.5) or r.Position.Y
            local cf = CFrame.new(nx.X, y, nx.Z) * (car:GetPivot() - car:GetPivot().Position)
            pcall(function() car:PivotTo(cf) end)
            r = carRoot(car)
            if r then r.AssemblyLinearVelocity = Vector3.zero r.AssemblyAngularVelocity = Vector3.zero end
            task.wait(K.carStepWait)
        end
    end

    -- TP con subida (el mismo metodo de la ventana TP), hasta llegar o hasta que se cancele
    local function air_tp(dest, tag)
        local tp = PIA.tp
        if not tp then return direct_tp(dest, tag) end
        return tp.runTP(function() return dest end, tag, function() return cancelSeq end) == true
    end

    -- DANO: fall/spam TP a la zona -> agarrar carro -> enderezar -> daño (melee si hay Machete, si no choque) hasta fuego
    local function damageCar()
        if busy or not ready() then return end
        busy, cancelSeq = true, false
        local ok, err = pcall(function()
            local car = carOfSeat() or nearestCar(K.scanRange, true) or nearestCar(K.scanRange, false)
            if not car then log("DANO: sin carro") return end
            log("=== DANO: " .. car.Name .. " ===")
            if not unsit() then log("DANO: no logre bajarme") return end
            log("1/5 TP a la zona")
            if not air_tp(K.safePos, "zona") then log("DANO: no llegue a la zona") return end
            task.wait(.4)
            log("2/5 agarrando carro")
            if not bringToAnchor(car, K.safePos) then log("DANO: no agarre el carro") return end
            task.wait(K.afterAnchorWait)
            log("2b/5 llevando el carro a la zona")
            stepCar(car, K.safePos)
            local rz = carRoot(car)
            if not rz or (rz.Position - K.safePos).Magnitude > 60 then
                log("DANO: el carro no quedo en la zona (dist " .. (rz and string.format("%.0f", (rz.Position - K.safePos).Magnitude) or "?") .. ")")
                return
            end
            log("3/5 enderezando")
            local axis = straightAxis(car)
            task.wait(.25)
            log("4/5 daño")
            local done
            if pl.Character and (pl.Character:FindFirstChild(K.meleeName) or (pl:FindFirstChildOfClass("Backpack") and pl.Backpack:FindFirstChild(K.meleeName))) then
                unsit()
                done = meleeToFire(car)
            else
                done = crashToFire(car, K.safePos, axis and axis.dir or nil)
            end
            log("5/5 " .. (done and "carro en fuego" or "no llego al objetivo"))
            unsit()
        end)
        if not ok then log("DANO error: " .. tostring(err)) end
        busy = false
    end
    -- ESCAPE CERRADO: solo con un carro que tenga a alguien sentado o este libre (asumido desbloqueado, sin verificar)
    local function escape()
        if busy or not ready() then return end
        local c, _, hrp = getChar()
        if not hrp then return end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {c}
        rp.RespectCanCollide = true
        local hit = workspace:Raycast(hrp.Position + Vector3.new(0, 2, 0), Vector3.new(0, 100, 0), rp)
        if not hit then log("ESCAPE: no hay techo") return end
        local near = {}
        for _, car in ipairs(listCars()) do
            local r = carRoot(car)
            if r then
                local seat = findSeat(car)
                local occupied = (seat and seat.Occupant ~= nil) or hasPassenger(car)
                if occupied or noDriver(car) then
                    local d = (r.Position - hrp.Position).Magnitude
                    if d <= K.escapeCarDist then near[#near+1] = { car = car, d = d } end
                end
            end
        end
        table.sort(near, function(a, b) return a.d < b.d end)
        if #near == 0 then log("ESCAPE: sin carro utilizable cerca") return end
        busy = true
        for i = 1, math.min(3, #near) do
            local car = near[i].car
            local ps = passSeats(car)[1] or findSeat(car)
            if ps then
                rawTP(ps.Position + Vector3.new(0, 2, 0))
                if forceSit(ps) then
                    log("ESCAPE sentado en " .. car.Name)
                    task.wait(.25)
                    local _, h2 = getChar()
                    if h2 then
                        pcall(function() h2.Sit = false end)
                        pcall(function() h2:ChangeState(Enum.HumanoidStateType.Jumping) end)
                    end
                    log("ESCAPE ok")
                    busy = false
                    return
                end
                log("ESCAPE fallo carro " .. i)
            end
        end
        log("ESCAPE: ningun carro acepto")
        busy = false
    end

    -- ===== Ventana: panel de carros (proximidad) =====
    local win = makeWindow("carros", "CARROS", 330, 420)
    local body = win.body
    if type(CFG.car) ~= "table" then CFG.car = {} end
    local CC = CFG.car
    if type(CC.keys) ~= "table" then CC.keys = {} end
    if type(CC.prox) ~= "boolean" then CC.prox = true end
    local DIG = {["0"]="Zero",["1"]="One",["2"]="Two",["3"]="Three",["4"]="Four",["5"]="Five",["6"]="Six",["7"]="Seven",["8"]="Eight",["9"]="Nine"}
    local function keyName(k) -- una letra o numero escrito por el usuario -> nombre de Enum.KeyCode
        k = tostring(k or ""):gsub("%s", ""):upper()
        if #k ~= 1 then return nil end
        return DIG[k] or k
    end
    local proxEnabled = CC.prox
    local r = rows(body)
    switchRow(r,"Panel de proximidad","Subir / viajero / bloquear / guardar junto a un carro",CC.prox,function(v) proxEnabled = v CC.prox = v saveCfg() end)
    label(body,"Teclas (PC): escribe una letra o numero. Vacio = sin tecla.",11,F.reg,.28,{LayoutOrder=ord(body)})
    local rk = rows(body)
    for _, nm in ipairs({"SUBIR","VIAJERO","BLOQUEAR","GUARDAR"}) do
        local kc = makeWideRow(rk, "Tecla " .. nm, nil)
        local tb = new("TextBox",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(44,26),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text=tostring(CC.keys[nm] or ""),PlaceholderText="-",PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=13,Font=F.bold,ClearTextOnFocus=false,MaxVisibleGraphemes=1},kc)
        corner(tb,8)
        tb.FocusLost:Connect(function()
            local k = keyName(tb.Text)
            CC.keys[nm] = k and tb.Text:upper():gsub("%s","") or ""
            tb.Text = CC.keys[nm]
            saveCfg()
        end)
    end
    Button(body,"CAR SPEED (HUB)",{size=UDim2.new(1,0,0,32)},function()
        log("cargando car hub...")
        local ok, err = pcall(function()
            loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Universal-car-hub-v610-238010"))()
        end)
        log(ok and "car hub cargado" or ("car hub fallo: " .. tostring(err)))
    end).LayoutOrder = ord(body)
    logf = makeLog(body)

    -- ===== Panel de proximidad =====
    local vpS = gui.AbsoluteSize / uiScale.Scale
    local prox = makeWindow("prox", "Carro cercano", 250, 150, {noClose = true, pos = UDim2.fromOffset(math.max(0, (vpS.X - 250) / 2), math.max(0, vpS.Y - 170))})
    local proxName = label(prox.body,"",12,F.bold,0,{LayoutOrder=1,TextWrapped=false,TextTruncate=Enum.TextTruncate.AtEnd})
    local grid = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2},prox.body)
    new("UIGridLayout",{CellSize=UDim2.new(.5,-3,0,30),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},grid)
    local proxCar, proxHL = nil, nil
    local blockState = {}
    local function setHighlight(car)
        if proxHL then proxHL:Destroy() proxHL = nil end
        if car then
            proxHL = Instance.new("Highlight")
            proxHL.Name = "PIA_CarHighlight"
            proxHL.Adornee = car
            proxHL.FillColor = P()
            proxHL.FillTransparency = .62
            proxHL.OutlineColor = P()
            proxHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            proxHL.Parent = gui
        end
    end
    themed(function()
        if proxHL then proxHL.FillColor = P() proxHL.OutlineColor = P() end
    end)
    local pcKeys = UIS.KeyboardEnabled
    local keyActs = {}
    local function hint(name) local k = CC.keys[name] return (pcKeys and k and k ~= "") and (" [" .. k .. "]") or "" end
    local function pbtn(txt, order, prim, fn)
        local b, l = Button(grid, txt .. hint(txt), {prim = prim, size = UDim2.new(.5,-3,0,30)}, fn)
        b.LayoutOrder = order
        keyActs[txt] = fn
        return l
    end
    pbtn("SUBIR", 1, true, function()
        if proxCar then task.spawn(mountSeat, findSeat(proxCar), "SUBIR") end
    end)
    pbtn("VIAJERO", 2, false, function()
        if not proxCar then return end
        local ps = passSeats(proxCar)[1]
        if not ps then log("sin PassengerSeat") return end
        task.spawn(mountSeat, ps, "VIAJERO")
    end)
    local blockLbl
    blockLbl = pbtn("BLOQUEAR", 3, false, function()
        if not proxCar then return end
        local ps = passSeats(proxCar)[1]
        if not ps then log("sin PassengerSeat") return end
        interact(ps, "F")
        blockState[proxCar] = not blockState[proxCar]
        blockLbl.Text = (blockState[proxCar] and "DESBLOQ." or "BLOQUEAR") .. hint("BLOQUEAR")
        log("F -> " .. proxCar.Name .. " estado=" .. tostring(blockState[proxCar]))
    end)
    pbtn("GUARDAR", 4, false, function()
        if proxCar then task.spawn(shopCar, proxCar) end
    end)

    bind(UIS.InputBegan, function(io, gp)
        if gp or not alive() or not prox.isOpen() or UIS:GetFocusedTextBox() then return end
        for nm, fn in pairs(keyActs) do
            local kn = keyName(CC.keys[nm])
            if kn and io.KeyCode.Name == kn then fn() return end
        end
    end)

    local accP, accC = 0, 0
    bind(RunService.Heartbeat, function(dt)
        if not alive() then return end
        accP += dt
        if accP >= K.proxRefresh then
            accP = 0
            local _, h, hrp = getChar()
            local car = (proxEnabled and hrp) and nearestCar(K.proxDistance, false) or nil
            if car ~= proxCar then
                proxCar = car
                setHighlight(car)
                blockLbl.Text = ((car and blockState[car]) and "DESBLOQ." or "BLOQUEAR") .. hint("BLOQUEAR")
            end
            local show = false
            if car and hrp then
                local rt = carRoot(car)
                proxName.Text = string.format("%s  ·  %.0fm", car.Name, rt and (rt.Position - hrp.Position).Magnitude or 0)
                local seat = h and h.SeatPart
                show = not (h and h.Sit and seat and seat:IsDescendantOf(car))
            end
            if show ~= prox.isOpen() then
                if show then prox.open() else prox.close() end
            end
        end
    end)

    local function hookChar(char)
        local hum = char:WaitForChild("Humanoid", 8)
        if hum then
            bind(hum.Died, function()
                if not alive() then return end
                busy, cancelSeq = false, true
                if prox.isOpen() then prox.close() end
                setHighlight(nil)
                proxCar = nil
            end)
        end
        task.wait(.5)
        if alive() then busy, cancelSeq, stealSel = false, false, nil end
    end
    bind(pl.CharacterAdded, hookChar)
    if pl.Character then task.spawn(hookChar, pl.Character) end

    win.onClose = function() if PIA._refresh then PIA._refresh() end end
    PIA.registerModule{
        id = "carros", group = "Carros", title = "Panel de carros", desc = "Panel junto a un carro, teclas propias y car hub",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        destroy = function() cancelSeq = true setHighlight(nil) end,
    }
end)()

-- ===== Modulo AUTOFARM: impresoras (Printer Fix v3 corregido); primero TP a la coordenada =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    local K = {
        maxPrinters = 3,
        giveUpCycles = 3,                      -- ciclos sin poder completar las 3 antes de seguir con las que hay
        cycle = 4,
        -- 4 campos (dados por el usuario): se usa el primero libre; si alguien mas esta farmeando ahi, se pasa al siguiente
        farmSpots = { Vector3.new(2070, 13, 224), Vector3.new(2075, 13, 147), Vector3.new(2087, 13, 86), Vector3.new(2115, 13, 53), Vector3.new(2152, 13, 26), Vector3.new(2671, -3, 1944), Vector3.new(2629, -3, 1942), Vector3.new(2593, -3, 1937), Vector3.new(2537, -3, 1938) },
        spotRadius = 18,     -- sin calibrar: distancia a la que otro jugador cuenta como "farmeando ahi"
        printerRadius = 60,  -- sin calibrar: solo cuentan las impresoras cerca del campo actual
    }
    local Events, Buy, DropTool, Interact, Notif, PlaceRemote
    do
        local ok, ev = pcall(function() return RS:WaitForChild("Events", 10) end)
        Events = ok and ev or nil
        if Events then
            Buy = Events:FindFirstChild("BuyTeamShopItem")
            DropTool = Events:FindFirstChild("DropTool")
            Interact = Events:FindFirstChild("Interact")
            Notif = Events:FindFirstChild("Notification")
        end
        local bc = RS:FindFirstChild("Bitcoin")
        local rm = bc and bc:FindFirstChild("Remotes")
        PlaceRemote = rm and rm:FindFirstChild("Place")
    end

    local logf = nil
    local function log(...) if logf then logf(...) end end
    if Notif then bind(Notif.OnClientEvent, function(...) log("Notif:", ...) end) end

    local function getChar()
        local c = pl.Character
        return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
    end

    -- ---- Impresoras ----
    -- Lugares propios del usuario (guardados por cuenta de archivo de config); si se usa uno, reemplaza a los 4 campos
    if type(CFG.farm) ~= "table" then CFG.farm = {} end
    local FM = CFG.farm
    if type(FM.custom) ~= "table" then FM.custom = {} end
    if type(FM.use) ~= "boolean" then FM.use = false end
    if type(FM.sel) ~= "number" then FM.sel = 0 end
    local function spots()
        local e = FM.use and FM.custom[FM.sel]
        if e and tonumber(e.x) and tonumber(e.y) and tonumber(e.z) then return { Vector3.new(e.x, e.y, e.z) } end
        return K.farmSpots
    end
    local unlocked = setmetatable({}, {__mode = "k"})
    local curSpot = 1
    local function spotOccupied(i)
        local pos = spots()[i] or spots()[1]
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= pl then
                local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if r and (r.Position - pos).Magnitude <= K.spotRadius then return true end
            end
        end
        return false
    end
    local function chooseSpot()
        if curSpot > #spots() then curSpot = 1 end
        if not spotOccupied(curSpot) then return curSpot end
        for i = 1, #spots() do
            if i ~= curSpot and not spotOccupied(i) then
                log("Campo ocupado, cambio al campo " .. i)
                curSpot = i
                return i
            end
        end
        return curSpot
    end
    local function myPrinters()
        local laptops = workspace:FindFirstChild("Laptops")
        local out = {}
        if not laptops then return out end
        local target = pl.Name .. "'s Money Printer"
        local spot = spots()[curSpot] or spots()[1]
        for _, o in ipairs(laptops:GetChildren()) do
            if o.Name == target then
                local pp = o:IsA("Model") and o:GetPivot().Position or (o:IsA("BasePart") and o.Position)
                if not pp or (pp - spot).Magnitude <= K.printerRadius then out[#out+1] = o end
            end
        end
        return out
    end
    local function mainOf(lp) return lp:FindFirstChild("Main") or lp:FindFirstChild("Main", true) end
    -- Dinero real: leaderstats.Dosh (confirmado por el usuario con su Dosh Tracker)
    local doshObj
    local function findDosh()
        local ls = pl:FindFirstChild("leaderstats")
        local d = ls and ls:FindFirstChild("Dosh")
        if d and d:IsA("ValueBase") then return d end
        for _, v in ipairs(pl:GetDescendants()) do
            if v:IsA("ValueBase") and v.Name:lower() == "dosh" then return v end
        end
        return nil
    end
    local function readMoney()
        if not (doshObj and doshObj.Parent) then doshObj = findDosh() end
        return doshObj and tonumber(doshObj.Value) or nil
    end
    local startMoney, earned, spent, trackConn = nil, 0, 0, nil
    local function startTrack()
        if trackConn then trackConn:Disconnect() trackConn = nil end
        earned, spent = 0, 0
        startMoney = readMoney()
        if not doshObj then return end
        local last = doshObj.Value
        trackConn = doshObj:GetPropertyChangedSignal("Value"):Connect(function()
            local nv = doshObj.Value
            local d = nv - last
            last = nv
            if d > 0 then earned += d elseif d < 0 then spent += -d end
        end)
    end
    local function toolSet()
        local s = {}
        local bp = pl:FindFirstChildOfClass("Backpack")
        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then s[t] = true end end end
        local ch = pl.Character
        if ch then for _, t in ipairs(ch:GetChildren()) do if t:IsA("Tool") then s[t] = true end end end
        return s
    end
    local function newTool(before)
        local function check(l)
            if not l then return nil end
            for _, t in ipairs(l:GetChildren()) do
                if t:IsA("Tool") and t.Name:lower() ~= "phone" and not before[t] then return t end
            end
        end
        return check(pl:FindFirstChildOfClass("Backpack")) or check(pl.Character)
    end
    local function placeFallback()
        if not PlaceRemote then log("Sin PlaceRemote") return end
        local _, _, hrp = getChar()
        if not hrp then log("Sin HRP") return end
        local cf = CFrame.new(hrp.Position + Vector3.new(0, -2.5, 0))
        local ok, res = pcall(function() return PlaceRemote:InvokeServer(cf) end)
        log("Place fallback ok=" .. tostring(ok) .. " res=" .. tostring(res))
    end
    -- F se manda UNA vez por impresora (si F alterna el bloqueo, repetirlo la volvia a bloquear y E pedia desbloquear; sin verificar)
    local lastF = setmetatable({}, {__mode = "k"})
    local function unlockPrinters(force)
        if not Interact then return 0 end
        local n = 0
        for _, lp in ipairs(myPrinters()) do
            -- estado real si el juego lo expone (atributo Locked); si no, se asume por lo que ya mandamos
            local la = lp:GetAttribute("Locked")
            local need
            if la == false then unlocked[lp] = true need = false
            elseif la == true then unlocked[lp] = false need = os.clock() - (lastF[lp] or 0) > 3
            else need = force or not unlocked[lp] end
            if need then
                local m = mainOf(lp)
                if m then
                    Interact:FireServer(m, "F")
                    lastF[lp] = os.clock()
                    if la == nil then unlocked[lp] = true end
                    n += 1
                end
            end
        end
        if n > 0 then log("F -> " .. n) end
        return n
    end
    local function collect()
        if not Interact then return end
        local n = 0
        for _, lp in ipairs(myPrinters()) do
            local la = lp:GetAttribute("Locked")
            if la == false or (la == nil and unlocked[lp]) then
                local m = mainOf(lp)
                if m then Interact:FireServer(m, "E") n += 1 end
            end
        end
        if n > 0 then log("E -> " .. n .. " dinero=" .. tostring(readMoney())) end
    end
    local function buyOne(unlockAfter)
        if not Buy then log("Sin BuyTeamShopItem") return false end
        local beforeCount = #myPrinters()
        local before = toolSet()
        log("Comprar... impresoras=" .. beforeCount .. " dinero=" .. tostring(readMoney()))
        Buy:FireServer("Money Printer")
        task.wait(.8)
        local tool = newTool(before)
        if tool then
            log("Tool detectado: " .. tool.Name)
            if DropTool then
                pcall(function() DropTool:FireServer(tool) end)
                task.wait(.6)
            end
            if #myPrinters() == beforeCount and tool.Parent then
                local _, hum = getChar()
                if hum then pcall(function() hum:EquipTool(tool) end) task.wait(.15) end
                if DropTool then pcall(function() DropTool:FireServer(tool) end) task.wait(.6) end
            end
            if #myPrinters() == beforeCount and DropTool then
                pcall(function() DropTool:FireServer() end)
                task.wait(.4)
            end
        else
            log("No salio Tool al Backpack")
        end
        if #myPrinters() == beforeCount then placeFallback() task.wait(.6) end
        local after = #myPrinters()
        log("Resultado: " .. beforeCount .. " -> " .. after .. " dinero=" .. tostring(readMoney()))
        if after > beforeCount and unlockAfter then unlockPrinters() end
        return after > beforeCount
    end

    local autoP, giveUp = false, 0
    -- Antes de poner impresoras: TP (verificado) a la coordenada de farm
    local function ensureAtFarm()
        local _, h, hrp = getChar()
        if not (h and hrp) or h.Health <= 0 then return false end
        local api = PIA.tp
        if not api then log("modulo TP no cargado") return false end
        local target = spots()[chooseSpot()]
        if (hrp.Position - target).Magnitude <= api.cfg.successDist * 1.5 then return true end
        log("TP al campo " .. curSpot)
        if api.runTP(function() return target end, "farm", function() return not autoP end) then
            -- el servidor puede devolverte despues del TP: se espera y se confirma dos veces antes de empezar
            for _ = 1, 2 do
                task.wait(.8)
                local _, h2, hrp2 = getChar()
                if not (h2 and hrp2) or h2.Health <= 0 or (hrp2.Position - target).Magnitude > api.cfg.successDist * 1.5 then
                    log("TP devuelto por el servidor, reintento")
                    return false
                end
            end
            log("TP confirmado, empiezo con las impresoras")
            return true
        end
        log("TP fallo, reintento en el proximo ciclo")
        return false
    end
    local buyPhase = false -- true mientras el autofarm va al lugar y compra sus impresoras
    PIA.farmBusy = function() return autoP and buyPhase end
    task.spawn(function()
        while alive() do
            task.wait(K.cycle)
            if autoP then
                buyPhase = true
                local okc, err = pcall(function()
                    if not ensureAtFarm() then return end
                    -- 1) completar las 3
                    while alive() and autoP and #myPrinters() < K.maxPrinters do
                        if not buyOne(false) then break end
                        task.wait(.5)
                    end
                    local n = #myPrinters()
                    if n < K.maxPrinters then
                        giveUp += 1
                        log(string.format("faltan impresoras (%d/%d) · ciclo %d/%d", n, K.maxPrinters, giveUp, K.giveUpCycles))
                        if giveUp < K.giveUpCycles then return end
                    end
                    giveUp = 0
                    buyPhase = false
                    -- 2) desbloquear una sola vez, 3) recoger
                    if n > 0 then
                        if unlockPrinters() > 0 then task.wait(.5) end
                        collect()
                    end
                    if PIA.oc and PIA.oc.get() then PIA.oc.run() end
                end)
                buyPhase = false
                if not okc then log("auto error: " .. tostring(err)) end
            end
        end
    end)

    -- ---- Ventana ----
    local win = makeWindow("farm", "AUTOFARM", 340, 700)
    local body = win.body
    local r1 = rows(body)
    local sw1, useSw
    local startedAt = nil
    local function setAuto(v)
        if v and FM.use and not FM.custom[FM.sel] then
            FM.use = false
            if useSw then useSw.set(false) end
            toast("Sin lugar elegido: uso los campos de siempre")
        end
        autoP = v giveUp = 0
        if v then
            startedAt = os.clock()
            for _, lp in ipairs(myPrinters()) do if lp:GetAttribute("Locked") ~= true then unlocked[lp] = true end end -- las que ya existen se asumen desbloqueadas, salvo que el juego diga que estan bloqueadas
            startTrack()
        elseif PIA.tp and PIA.tp.cancel then
            PIA.tp.cancel() -- si estaba intentando el TP, se corta al apagar
        end
    end
    sw1 = switchRow(r1, "Autofarm de impresoras", "Va al lugar, pone las 3 y recoge el dinero solo", false, function(v)
        setAuto(v)
        if PIA.syncModule then PIA.syncModule("farm") end
    end)
    switchRow(r1, "Auto overclock", "Le pone el Overclocker a tus impresoras y ya", false, function(v)
        if PIA.oc then PIA.oc.set(v) end
    end)
    switchRow(r1, "Dinero de impresoras (ESP)", "Muestra sobre cada impresora tuya su dinero y la distancia", FM.esp == true, function(v)
        FM.esp = v
        if PIA.money then PIA.money.setEsp(v) end
    end)
    switchRow(r1, "Anti-AFK", "Evita que Roblox te saque por inactividad", (CFG.ex and CFG.ex.afk) == true, function(v)
        if type(CFG.ex) ~= "table" then CFG.ex = {} end
        CFG.ex.afk = v
        saveCfg()
    end)
    do
        local c = card(body, "a")
        label(c, "Mi lugar de farm", 13, F.bold, 0, {LayoutOrder = 1})
        label(c, "Guarda donde estas parado y elige cual usar. Con el interruptor activo, el autofarm va ahi en vez de los campos de siempre.", 11, F.reg, .2, {LayoutOrder = 2})
        local rr = rows(c)
        rr.LayoutOrder = 3
        useSw = switchRow(rr, "Usar mi lugar elegido", nil, FM.use, function(v)
            if v and not FM.custom[FM.sel] then
                useSw.set(false)
                toast("Primero guarda y elige un lugar")
                return
            end
            FM.use = v curSpot = 1 saveCfg()
        end)
        local nameBox = new("TextBox",{Size=UDim2.new(1,0,0,30),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text="",PlaceholderText="Nombre del lugar...",PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=12,Font=F.reg,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=4},c)
        corner(nameBox,8)
        pad(nameBox,8,0)
        local listBox = new("ScrollingFrame",{BackgroundColor3=black,BackgroundTransparency=.72,BorderSizePixel=0,Size=UDim2.new(1,0,0,110),ScrollBarThickness=4,ScrollBarImageColor3=white,ScrollBarImageTransparency=.5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.Y,LayoutOrder=6},c)
        corner(listBox,8)
        pad(listBox,4,4,4,4)
        list(listBox,{Padding=UDim.new(0,3)})
        local function refreshList()
            for _, ch in ipairs(listBox:GetChildren()) do
                if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
            end
            if #FM.custom == 0 then label(listBox, "Sin lugares guardados", 11, F.reg, .28, {LayoutOrder = 1}) end
            for i, e in ipairs(FM.custom) do
                local isSel = FM.sel == i
                local b = new("TextButton",{Size=UDim2.new(1,-6,0,26),BackgroundColor3=isSel and Color3.fromRGB(255,132,40) or white,BackgroundTransparency=isSel and .1 or .9,Text=tostring(e.n),TextColor3=isSel and black or white,TextSize=11,Font=F.reg,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,LayoutOrder=i},listBox)
                corner(b,6)
                pad(b,8,0)
                b.Activated:Connect(function() FM.sel = i curSpot = 1 saveCfg() refreshList() end)
            end
        end
        local gb = Button(c, "GUARDAR AQUI", {prim = true, size = UDim2.new(1,0,0,30)}, function()
            local _, h, hrp = getChar()
            if not (h and hrp) or h.Health <= 0 then return end
            local nm = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
            if nm == "" then nm = "Lugar " .. (#FM.custom + 1) end
            FM.custom[#FM.custom + 1] = { n = nm, x = hrp.Position.X, y = hrp.Position.Y, z = hrp.Position.Z }
            FM.sel = #FM.custom
            nameBox.Text = ""
            saveCfg()
            refreshList()
        end)
        gb.LayoutOrder = 5
        local db = Button(c, "BORRAR EL ELEGIDO", {size = UDim2.new(1,0,0,28)}, function()
            if FM.custom[FM.sel] then
                table.remove(FM.custom, FM.sel)
                FM.sel = math.min(FM.sel, #FM.custom)
                if #FM.custom == 0 then FM.use = false if useSw then useSw.set(false) end end
                curSpot = 1
                saveCfg()
                refreshList()
            end
        end)
        db.LayoutOrder = 7
        refreshList()
    end
    local grid = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(body)},body)
    new("UIGridLayout",{CellSize=UDim2.new(1/3,-4,0,32),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},grid)
    Button(grid,"COMPRAR 1",{prim=true,size=UDim2.new(1/3,-4,0,32)},function() task.spawn(buyOne, true) end).LayoutOrder = 1
    Button(grid,"UNLOCK F",{size=UDim2.new(1/3,-4,0,32)},function() unlockPrinters(true) end).LayoutOrder = 2
    Button(grid,"RETIRAR E",{size=UDim2.new(1/3,-4,0,32)},function()
        for _, lp in ipairs(myPrinters()) do if lp:GetAttribute("Locked") ~= true then unlocked[lp] = true end end
        collect()
    end).LayoutOrder = 3
    do
        local c = card(body, "a")
        label(c, "Dinero", 13, F.bold, 0, {LayoutOrder = 1})
        local function fmt(n) return n and tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") or "--" end
        local l1 = label(c, "Inicial: --", 12, F.reg, .1, {LayoutOrder = 2})
        local l2 = label(c, "Ahora: --", 12, F.reg, .1, {LayoutOrder = 3})
        local l3 = label(c, "Ganado: --", 14, F.bold, 0, {LayoutOrder = 4})
        local l4 = label(c, "Gastado: --", 12, F.reg, .1, {LayoutOrder = 5})
        local l5 = label(c, "Activo: --", 12, F.reg, .1, {LayoutOrder = 6})
        local l6 = label(c, "Impresoras: --", 12, F.reg, .1, {LayoutOrder = 7})
        local l7 = label(c, "Overclock: --", 12, F.reg, .1, {LayoutOrder = 8})
        task.spawn(function()
            while alive() do
                task.wait(.5)
                if win.isOpen() then
                    local now = readMoney()
                    if PIA.money then
                        local tv, tn = PIA.money.total()
                        l6.Text = string.format("Mis impresoras: %s en %d", fmt(tv), tn)
                    end
                    if PIA.oc then
                        local d, st = PIA.oc.stats()
                        l7.Text = string.format("Overclock: %s | completados %d", st, d)
                    end
                    l1.Text = "Inicial: " .. fmt(startMoney)
                    l2.Text = "Ahora: " .. fmt(now)
                    l3.Text = "Ganado: " .. (startMoney and fmt(earned) or "--")
                    l4.Text = "Gastado: " .. (startMoney and fmt(spent) or "--")
                    if startedAt and autoP then
                        local el = math.floor(os.clock() - startedAt)
                        l5.Text = string.format("Activo: %02d:%02d:%02d", el // 3600, el % 3600 // 60, el % 60)
                    elseif not autoP then
                        l5.Text = l5.Text:gsub("^Activo:", "Ultima vez:")
                    end
                end
            end
        end)
    end
    logf = makeLog(body)
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "farm", group = "Autofarm", title = "Autofarm", desc = "Impresoras de dinero en automatico",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return autoP end,
        enable = function(v) setAuto(v) sw1.set(v) end,
        destroy = function() autoP = false if trackConn then trackConn:Disconnect() end end,
    }
end)()

-- ===== Modulo DROP / RESET (hub v8 del usuario, reorganizado) =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    local Events
    do
        local ok, ev = pcall(function() return RS:WaitForChild("Events", 10) end)
        Events = ok and ev or nil
    end
    if not Events then warn("PIA drop/reset: no Events folder") return end
    local Store, DropTool = Events:FindFirstChild("Store"), Events:FindFirstChild("DropTool")
    local Interact, SetTeam = Events:FindFirstChild("Interact"), Events:FindFirstChild("SetTeam")
    local OnSpawn, MenuFocus = Events:FindFirstChild("OnSpawn"), Events:FindFirstChild("MenuFocus")
    local Notif = Events:FindFirstChild("Notification")
    local Stats, Stored = pl:FindFirstChild("Stats"), pl:FindFirstChild("Stored")

    -- Build-dependent values. Source: user's hub_v8.lua / Eventos.txt / user reports; NOT re-verified on a live build
    local GAME = { spawn_key = "Eastwich", teams_path = {"Game", "Teams"}, void_y = -30 }
    local MAX_FALLBACK = { Crook = 8, ["Arms Dealer"] = 7 } -- seen full as 8/8 and 7/7 (user report); other teams: read from UI "n/max"
    local RANK_REQ = { Civilian = 0, Paramedic = 1, ["Arms Dealer"] = 3, Crook = 4 } -- user report
    local TUNE = { recover_timeout = 25, dwell = .12, pick_wait = .08, cluster_r = 8 } -- uncalibrated

    local DEFAULTS = {
        enabled = false, autoDrop = true, hpPct = 15, resetOnLow = true, resetDelay = .05,
        resetRetry = .2, resetTries = 8, resetOnDeath = true, autoRecover = true, myRank = -1,
        innocent = false, innocentPct = 50, keepTeam = true,
    }
    if type(CFG.dr) ~= "table" then CFG.dr = {} end
    local DR = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.dr[k]
        DR[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    CFG.dr = DR
    DR.resetDelay, DR.resetRetry, DR.resetTries, DR.myRank = .05, .2, 8, -1 -- fijos (ya no son ajustables)
    if DR.resetDelay >= .2 then DR.resetDelay = .05 end -- valores viejos mas lentos
    if DR.resetRetry >= .5 then DR.resetRetry = .2 end

    local logf = nil
    local function log(...) if logf then logf(...) end end

    local knownBad = {
        ["phone"]=true, ["paperclip"]=true, ["puffer jacket"]=true, ["machete"]=true,
        ["handcuffs"]=true, ["wanted poster"]=true, ["riot shield"]=true, ["battering ram"]=true,
        ["wallet"]=true, ["key"]=true, ["house key"]=true, ["car key"]=true, ["badge"]=true,
    }
    local gunKeywords = {"pistol","rifle","gun","shotgun","smg","sniper","magnum","revolver","carbine","launcher","machine","dmr","uzi","glock","deagle","lmg","heavy","light","tommy","ak","m4","ammo","bullet"}
    local gunChildKeywords = {"ammo","mag","fire","reload","shoot","gun","bullet","recoil","muzzle","barrel","aim"}

    local lastStoredAttemptName = nil
    if Notif then
        bind(Notif.OnClientEvent, function(...)
            local a = {...}
            local msg = tostring(a[1] or "")
            log("Notif:", ...)
            if msg:lower():find("can't store this") or msg:lower():find("cannot store this") then
                if lastStoredAttemptName then
                    knownBad[lastStoredAttemptName:lower()] = true
                    log("Learned NOT storable:", lastStoredAttemptName)
                end
            end
        end)
    end
    if Stored then bind(Stored.ChildAdded, function(c) log("Stored+ " .. c.Name) end) end
    local function isStored(t) return Stored ~= nil and t:IsDescendantOf(Stored) end

    local function hasGunPart(tool)
        for _, d in ipairs(tool:GetDescendants()) do
            local n = d.Name:lower()
            for _, k in ipairs(gunChildKeywords) do
                if n:find(k) then return true end
            end
        end
        for k in pairs(tool:GetAttributes()) do
            local kn = tostring(k):lower()
            for _, kw in ipairs(gunChildKeywords) do
                if kn:find(kw) then return true end
            end
        end
        return false
    end
    local function isDroppableTool(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local n = tool.Name:lower()
        if knownBad[n] then return false end
        for _, k in ipairs(gunKeywords) do if n:find(k) then return true end end
        return hasGunPart(tool)
    end
    local function getTools()
        local out = {}
        local function add(t) if t and t:IsA("Tool") and not isStored(t) then out[#out+1] = t end end
        local bp = pl:FindFirstChildOfClass("Backpack")
        if bp then for _, c in ipairs(bp:GetChildren()) do add(c) end end
        local ch = pl.Character
        if ch then for _, c in ipairs(ch:GetChildren()) do add(c) end end
        return out
    end

    -- ===== Dropped item tracking =====
    local function dropHandle(tool)
        local h = tool:FindFirstChild("Handle")
        if h and h:IsA("BasePart") then return h end
        return tool:FindFirstChildWhichIsA("BasePart", true)
    end
    local function heldByCharacter(inst)
        local p = inst.Parent
        while p and p ~= workspace and p ~= game do
            if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
            p = p.Parent
        end
        return false
    end
    local function isOnGround(tool)
        if not tool or not tool.Parent then return false end
        if not tool:IsDescendantOf(workspace) then return false end
        return not heldByCharacter(tool)
    end
    local function sane(p) return p ~= nil and p.Magnitude < 1e5 and p.Y > -200 end
    local function waitUntil(fn, timeout, step)
        local t0 = os.clock()
        while os.clock() - t0 < timeout do
            if fn() then return true end
            task.wait(step or .03)
        end
        return fn()
    end

    local savedDrops, activeDropNames, lastDropOrigin = {}, {}, nil
    local function addSavedDrop(tool, pos)
        if not tool then return end
        for _, e in ipairs(savedDrops) do
            if e.tool == tool then
                if pos and not e.pos then e.pos = pos end
                return
            end
        end
        savedDrops[#savedDrops+1] = { tool = tool, name = tool.Name, pos = pos, time = os.clock(), tries = 0 }
        log("SavedDrop: " .. sstr(tool) .. " pos=" .. tostring(pos))
    end
    bind(workspace.ChildAdded, function(ch)
        if not ch:IsA("Tool") then return end
        local t = activeDropNames[ch.Name]
        if not t or os.clock() - t > 30 then return end
        local h = dropHandle(ch)
        local p = h and h.Position or nil
        if p and lastDropOrigin and (p - lastDropOrigin).Magnitude > 80 then return end
        addSavedDrop(ch, p)
    end)
    local function dropOk(tool, nm, t0)
        if isOnGround(tool) then return true end
        if not tool.Parent then
            for _, e in ipairs(savedDrops) do
                if e.name == nm and e.time >= t0 then return true end
            end
        end
        return false
    end

    local dropping = false
    local function dropFast(reason)
        if dropping then return end
        dropping = true
        local candidates, skipped = {}, {}
        for _, t in ipairs(getTools()) do
            if isDroppableTool(t) then candidates[#candidates+1] = t else skipped[#skipped+1] = t.Name end
        end
        log("DropFast (" .. reason .. ") cand=" .. #candidates .. " skip=[" .. table.concat(skipped, ",") .. "]")
        if #candidates == 0 then dropping = false return end
        if not DropTool then log("DropTool nil") dropping = false return end
        local ch = pl.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local origin = hrp and hrp.Position or nil
        lastDropOrigin = origin
        for _, tool in ipairs(candidates) do
            if tool.Parent then
                local nm = tool.Name
                local t0 = os.clock()
                activeDropNames[nm] = t0
                if hum and tool.Parent ~= ch then
                    pcall(function() hum:EquipTool(tool) end)
                    task.wait(.05)
                end
                pcall(function() DropTool:FireServer(tool) end)
                waitUntil(function() return dropOk(tool, nm, t0) end, .6, .03)
                if not dropOk(tool, nm, t0) and tool.Parent then
                    local h = tool:FindFirstChild("Handle")
                    if h then
                        pcall(function() DropTool:FireServer(h) end)
                        waitUntil(function() return dropOk(tool, nm, t0) end, .4, .03)
                    end
                end
                if isOnGround(tool) then
                    local h = dropHandle(tool)
                    addSavedDrop(tool, h and h.Position or origin)
                elseif not dropOk(tool, nm, t0) then
                    log("Could not drop:", nm)
                    knownBad[nm:lower()] = true
                end
            end
        end
        task.wait(.05)
        log("DropFast done. left=" .. #getTools() .. " saved=" .. #savedDrops)
        dropping = false
    end

    -- ===== Teams / instant reset =====
    local function teamsFolder()
        local node = workspace
        for _, n in ipairs(GAME.teams_path) do node = node and node:FindFirstChild(n) end
        return node
    end
    local function currentTeam()
        local tm = Stats and Stats:FindFirstChild("Team")
        return tm and tm.Value or "nil"
    end
    local function hideTeamUI()
        local ui = pl.PlayerGui:FindFirstChild("UI")
        local pages = ui and ui:FindFirstChild("Pages")
        local tc = pages and pages:FindFirstChild("TeamChoice")
        if tc then pcall(function() tc.Visible = false end) end
    end
    -- name -> {count, max}. count = workspace.Game.Teams IntValue; max = UI "n/max" label (ancestor name == team) or MAX_FALLBACK.
    -- UI-to-team mapping is a heuristic (not verified); teams with unknown max are never fired at (a full team opens a Robux prompt).
    local function readCaps()
        local caps, lower = {}, {}
        local tf = teamsFolder()
        if tf then
            for _, c in ipairs(tf:GetChildren()) do
                if c:IsA("IntValue") then
                    caps[c.Name] = { count = c.Value }
                    lower[c.Name:lower()] = c.Name
                end
            end
        end
        local ui = pl.PlayerGui:FindFirstChild("UI")
        local tc = ui and ui:FindFirstChild("Pages") and ui.Pages:FindFirstChild("TeamChoice")
        if tc then
            for _, d in ipairs(tc:GetDescendants()) do
                if d:IsA("TextLabel") then
                    local n, mx = d.Text:match("^%s*(%d+)%s*/%s*(%d+)%s*$")
                    if mx then
                        local node = d
                        for _ = 1, 6 do
                            node = node.Parent
                            if not node or node == tc then break end
                            local key = lower[node.Name:lower()]
                            if key then caps[key].max = tonumber(mx) break end
                        end
                    end
                end
            end
        end
        for name, mx in pairs(MAX_FALLBACK) do
            if caps[name] and not caps[name].max then caps[name].max = mx end
        end
        return caps
    end
    -- Equipos que piden Game Pass: se consulta la lista del juego y si NO tienes el pase de un equipo (mismo nombre) no se le manda SetTeam.
    -- Ademas, un equipo que no te reemplaza tras 2 intentos se descarta 3 minutos (aprende solo por si el nombre no coincide).
    local Market = game:GetService("MarketplaceService")
    local function norm(n) return (tostring(n):lower():gsub("[^%w]", "")) end
    local passOwned, badTeams = {}, {}
    task.spawn(function()
        local url = string.format("https://apis.roblox.com/game-passes/v1/universes/%d/game-passes?passView=Full&pageSize=100", game.GameId)
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if not ok or type(res) ~= "string" then return end
        local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
        if not ok2 or type(data) ~= "table" then return end
        for _, gp in ipairs(data.gamePasses or data) do
            local id = tonumber(gp.id or gp.gamePassId)
            if id and gp.name then
                local okp, owns = pcall(function() return Market:UserOwnsGamePassAsync(pl.UserId, id) end)
                if okp then passOwned[norm(gp.name)] = (owns == true) end
            end
        end
    end)
    -- Equipos que se compran con pase (nombres confirmados por el usuario; ingles y como se ven en el juego en espanol)
    local TEAM_PASS = {
        military = "military", militar = "military",
        luxurycardealer = "luxurycardealer", luxurycar = "luxurycardealer",
        mi5 = "mi5",
        heavyarmsdealer = "heavyarmsdealer", vendedordearmaspesadas = "heavyarmsdealer",
    }
    local function teamBlocked(name)
        local pn = TEAM_PASS[norm(name)]
        if pn and passOwned[pn] ~= true then return true end -- sin pase confirmado: no se le manda SetTeam (evita el prompt de Robux)
        if passOwned[norm(name)] == false then return true end
        local until_ = badTeams[name]
        if until_ and os.clock() < until_ then return true end
        return false
    end
    local prevTeam, wantTeam
    local returning = false
    local function candidates()
        local caps, cur, out = readCaps(), currentTeam(), {}
        for name, c in pairs(caps) do
            local rankOk = DR.myRank < 0 or RANK_REQ[name] == nil or RANK_REQ[name] <= DR.myRank
            local nn = norm(name)
            local same = (cur and nn == norm(cur)) or (prevTeam and nn == norm(prevTeam))
            if not same and c.max and c.count < c.max and rankOk and not teamBlocked(name) then
                out[#out+1] = { name = name, free = c.max - c.count }
            end
        end
        table.sort(out, function(a, b)
            if a.free ~= b.free then return a.free > b.free end
            return a.name < b.name
        end)
        local names = {}
        for _, o in ipairs(out) do names[#names+1] = o.name end
        return names
    end

    local resetBusy = false
    -- Fires SetTeam at a non-full team every resetRetry seconds until the character is replaced.
    local function requestReset(reason)
        if resetBusy then return false end
        resetBusy = true
        if DR.keepTeam then wantTeam = wantTeam or prevTeam end
        local replaced = false
        local conn = pl.CharacterAdded:Connect(function() replaced = true end)
        local tries, fires = 0, {}
        while alive() and not replaced and tries < DR.resetTries do
            local list = candidates()
            if #list == 0 then
                log("Reset (" .. reason .. "): no team with known free space (see TEAMS INFO)")
                break
            end
            local team = list[tries % #list + 1]
            tries += 1
            pcall(function() SetTeam:FireServer(team) end)
            fires[team] = (fires[team] or 0) + 1
            if fires[team] >= 2 then badTeams[team] = os.clock() + 180 end
            log(string.format("Reset (%s) try %d/%d -> SetTeam(%s)", reason, tries, DR.resetTries, team))
            waitUntil(function() return replaced end, DR.resetRetry, .02)
        end
        conn:Disconnect()
        resetBusy = false
        log("Reset " .. (replaced and "OK (character replaced)" or "did not replace the character"))
        return replaced
    end
    -- Equipo al que volver: el que tenias antes del reset o de morir (si tiene espacio; si no, te quedas en el que el reset eligio)
    task.spawn(function()
        while alive() do
            local ch = pl.Character
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and not wantTeam and not returning then
                local t = currentTeam()
                if t and t ~= "nil" and t ~= "" then prevTeam = t end
            end
            task.wait(.5)
        end
    end)
    -- Volver a TU equipo: el cupo se libero cuando saliste (y si es de pase, ya es tuyo). Solo se descarta si se sabe que esta lleno.
    local function canReturn(name)
        local c = readCaps()[name]
        if not (c and c.max) then return true end
        local cnt = c.count
        local cur = currentTeam()
        if cur and norm(cur) == norm(name) then cnt = cnt - 1 end -- el conteo te incluye a ti
        return cnt < c.max
    end
    -- Salir del menu: SwitchPage("HUD") devuelve la camara (fix aportado por el usuario)
    local function exitMenu()
        local ok = pcall(function()
            local ui = pl:WaitForChild("PlayerGui"):WaitForChild("UI")
            local handler = require(ui:WaitForChild("UIHandler"))
            local deadline = os.clock() + 8
            while os.clock() < deadline do
                task.wait(.08)
                local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
                if pl:GetAttribute("Loaded") == true and h and h.Health > 0 then
                    handler.SwitchPage("HUD")
                    return
                end
            end
        end)
        if not ok then log("exitMenu fallo") end
    end
    local function spawnFlow(tag)
        log("spawnFlow (" .. tag .. ") Team=" .. currentTeam())
        if MenuFocus then pcall(function() MenuFocus:FireServer() end) end
        hideTeamUI()
        local want = wantTeam
        wantTeam = nil
        if DR.keepTeam and want and SetTeam then
            log("Volver a equipo: quiero=" .. tostring(want) .. " actual=" .. currentTeam() .. " lugar=" .. tostring(canReturn(want)))
            -- el juego tiene espera entre cambios de equipo ("Wait a moment..."): se reintenta rapido sin frenar el spawn
            returning = true
            task.spawn(function()
                local t0 = os.clock()
                while alive() and os.clock() - t0 < 10 do
                    if currentTeam() == want or not canReturn(want) then break end
                    pcall(function() SetTeam:FireServer(want) end)
                    waitUntil(function() return currentTeam() == want end, .3, .02)
                end
                log("Volver a equipo -> " .. currentTeam())
                returning = false
            end)
        end
        if OnSpawn then pcall(function() OnSpawn:FireServer(GAME.spawn_key) end) end
        task.spawn(exitMenu)
        task.wait(.06)
        local ch = pl.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.Position.Y < GAME.void_y then
            log("Still in SpawnBox, retrying OnSpawn")
            if MenuFocus then pcall(function() MenuFocus:FireServer() end) end
            hideTeamUI()
            if OnSpawn then pcall(function() OnSpawn:FireServer(GAME.spawn_key) end) end
            task.wait(.05)
        end
    end
    local function teamsInfo()
        local caps = readCaps()
        local names = {}
        for n in pairs(caps) do names[#names+1] = n end
        table.sort(names)
        for _, n in ipairs(names) do
            local c = caps[n]
            log(string.format("Team %s: %d/%s%s", n, c.count, c.max and tostring(c.max) or "?", RANK_REQ[n] and (" rank>=" .. RANK_REQ[n]) or ""))
        end
        log("Current=" .. currentTeam() .. " candidates=[" .. table.concat(candidates(), ",") .. "]")
    end

    -- ===== Recover =====
    local function pruneDrops()
        for i = #savedDrops, 1, -1 do
            local e = savedDrops[i]
            if not isOnGround(e.tool) or os.clock() - e.time > 180 then table.remove(savedDrops, i) end
        end
    end
    local function waitSettled(timeout)
        local t0 = os.clock()
        while os.clock() - t0 < timeout do
            local ch = pl.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            if hrp and hum and hum.Health > 0 and hrp.Position.Y > GAME.void_y then return hrp end
            task.wait(.05)
        end
        return nil
    end
    local function livePos(e)
        local h = e.tool.Parent and dropHandle(e.tool)
        if h then e.pos = h.Position end
        return e.pos
    end
    local function fireF(inst)
        if Interact and inst and inst.Parent then pcall(function() Interact:FireServer(inst, "F") end) end
    end
    local function pickupNarrow(e)
        local h = dropHandle(e.tool)
        if h then fireF(h) end
        fireF(e.tool)
    end
    local function pickupWide(e)
        local ch = pl.Character
        if not ch or not e.pos then return end
        local params = OverlapParams.new()
        params.FilterDescendantsInstances = {ch}
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ok, parts = pcall(function() return workspace:GetPartBoundsInRadius(e.pos, 14, params) end)
        if not ok or not parts then return end
        local cnt = 0
        for _, p in ipairs(parts) do
            if cnt >= 10 then break end
            fireF(p)
            cnt += 1
        end
    end
    local function storeHeld()
        if not Store then return end
        for _, t in ipairs(getTools()) do
            if isDroppableTool(t) then
                lastStoredAttemptName = t.Name
                pcall(function() Store:FireServer(t) end)
                task.wait(.03)
            end
        end
    end

    local recovering = false
    local function collectAndStore(reason)
        if recovering then log("Recover already running") return end
        pruneDrops()
        if #savedDrops == 0 then log("Recover: 0 drops") return end
        recovering = true
        local ok, err = pcall(function()
            log("Recover start (" .. tostring(reason or "?") .. ") drops=" .. #savedDrops)
            local t0, lastResettle, iter = os.clock(), 0, 0
            while alive() and #savedDrops > 0 and os.clock() - t0 < TUNE.recover_timeout do
                iter += 1
                if not waitSettled(3) then
                    log("Recover: character not ready (spawnbox or dead)")
                    if os.clock() - lastResettle > 2 then lastResettle = os.clock() spawnFlow("resettle") end
                    task.wait(.2)
                    continue
                end
                local pending = {}
                for _, e in ipairs(savedDrops) do
                    if isOnGround(e.tool) and sane(livePos(e)) then pending[#pending+1] = e end
                end
                if #pending == 0 then log("Drops without a valid position") task.wait(.3) end
                while #pending > 0 do
                    local e0 = table.remove(pending, 1)
                    local ch = pl.Character
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    if not hrp then break end
                    local center = e0.pos
                    hrp.CFrame = CFrame.new(center + Vector3.new(0, 2.2, 0))
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    task.wait(TUNE.dwell)
                    local group = { e0 }
                    for i = #pending, 1, -1 do
                        if (pending[i].pos - center).Magnitude <= TUNE.cluster_r then group[#group+1] = table.remove(pending, i) end
                    end
                    for _, e in ipairs(group) do e.tries += 1 pickupNarrow(e) end
                    task.wait(TUNE.pick_wait)
                    local still = {}
                    for _, e in ipairs(group) do
                        if isOnGround(e.tool) then still[#still+1] = e else log("Picked " .. e.name .. " (narrow) tries=" .. e.tries) end
                    end
                    if #still > 0 then
                        for _, e in ipairs(still) do pickupWide(e) end
                        task.wait(TUNE.pick_wait)
                        for _, e in ipairs(still) do
                            if not isOnGround(e.tool) then log("Picked " .. e.name .. " (wide) tries=" .. e.tries) end
                        end
                    end
                end
                storeHeld()
                pruneDrops()
                log("iter " .. iter .. " left=" .. #savedDrops .. (Stored and (" Stored=" .. #Stored:GetChildren()) or ""))
                task.wait(.05)
            end
            if #savedDrops > 0 then log("Recover timeout, " .. #savedDrops .. " left") end
        end)
        recovering = false
        if not ok then log("Recover error: " .. tostring(err)) end
    end

    -- ===== Inocente: guardar TODO al instante =====
    -- Si Store deja algo sin guardar (p. ej. estas buscado y el juego no deja), el flujo normal (soltar + reset) sigue aplicando.
    local storing = false
    local function wantedKnown() return Stats ~= nil and Stats:FindFirstChild("Wanted") ~= nil end
    local function wantedNow() local w = Stats and Stats:FindFirstChild("Wanted") return w ~= nil and w.Value == true end
    local function leftover()
        local n = 0
        for _, t in ipairs(getTools()) do
            if not knownBad[t.Name:lower()] then n += 1 end
        end
        return n
    end
    local function storeAll(reason)
        if not Store then return leftover() end
        if storing then waitUntil(function() return not storing end, 1.5, .05) return leftover() end
        storing = true
        lastStoredAttemptName = nil
        for _, t in ipairs(getTools()) do
            if not knownBad[t.Name:lower()] then
                pcall(function() Store:FireServer(t) end)
            end
        end
        waitUntil(function() return leftover() == 0 end, .5, .03)
        storing = false
        log("Store all (" .. tostring(reason) .. ") restantes=" .. leftover())
        return leftover()
    end

    -- ===== Hooks =====
    local droppedThisLife, storedThisLife = false, false
    local function hookChar(ch)
        droppedThisLife, storedThisLife = false, false
        local h = ch:WaitForChild("Humanoid", 5)
        if not h then return end
        local maxH = h.MaxHealth
        bind(h.HealthChanged, function(v)
            if not alive() or not DR.enabled or v <= 0 then return end
            if DR.innocent and not storedThisLife and not (wantedKnown() and wantedNow()) and v <= maxH * DR.innocentPct / 100 then
                storedThisLife = true
                task.spawn(storeAll, "inocente")
            end
            if not DR.autoDrop or droppedThisLife then return end
            if v <= maxH * DR.hpPct / 100 then
                droppedThisLife = true
                log(string.format("Poca vida (%d/%d, umbral %d%%)", math.floor(v), math.floor(maxH), DR.hpPct))
                task.spawn(function()
                    if DR.innocent and not (wantedKnown() and wantedNow()) then
                        storedThisLife = true
                        if storeAll("poca vida") == 0 then return end -- inocente y todo guardado: no hace falta soltar ni resetear
                    end
                    task.spawn(dropFast, "low hp")
                    if DR.resetOnLow then
                        task.delay(DR.resetDelay, function() if alive() then requestReset("low hp") end end)
                    end
                end)
            end
        end)
        bind(h.Died, function()
            if not alive() or not DR.enabled then return end
            if DR.keepTeam then wantTeam = wantTeam or prevTeam end
            if DR.autoDrop and not droppedThisLife then
                droppedThisLife = true
                task.spawn(dropFast, "died")
            end
            if DR.resetOnLow then
                task.delay(.02, function() if alive() then requestReset("died") end end)
            end
        end)
        log("hookChar " .. ch.Name .. " max=" .. math.floor(maxH))
    end
    if pl.Character then task.spawn(hookChar, pl.Character) end
    bind(pl.CharacterAdded, function(ch)
        task.wait(.02)
        hookChar(ch)
        if DR.enabled then
            task.spawn(function()
                ch:WaitForChild("HumanoidRootPart", 1)
                spawnFlow("respawn")
                if DR.autoRecover then collectAndStore("auto") end
            end)
        end
    end)

    -- ===== Window =====
    local win = makeWindow("dropreset", "SOLTAR / RESET", 360, 520)
    local body = win.body
    do
        local c = card(body, "a")
        label(c, "Como funciona", 13, F.bold, 0, {LayoutOrder = 1})
        label(c, "Cuando tu vida baje del porcentaje que elijas, el hub suelta tus armas y pide un reseteo lo mas rapido posible. Si no tienes nada que soltar, igual pide el reseteo porque es mas rapido. Reapareces en tu mismo equipo si tiene espacio; si esta lleno te quedas en uno libre. Al reaparecer trata de recuperar tus cosas. Con el modo inocente, si el juego te deja guardar, guarda todo al instante y no hace falta resetear. Empieza apagado: activalo abajo.", 11, F.reg, .2, {LayoutOrder = 2})
    end
    local function save() saveCfg() end
    local function switch(par, text, sub, key)
        return switchRow(par, text, sub, DR[key], function(v)
            DR[key] = v
            save()
            if key == "enabled" and PIA.syncModule then PIA.syncModule("dropreset") end
        end)
    end
    local function slider(par, text, key, min, max, step, fmt)
        local c = makeWideRow(par, text, nil, 32)
        Slider(c, min, max, step, DR[key], function(v) return string.format(fmt, v) end, function(v)
            DR[key] = math.floor(v * 1000 + .5) / 1000
        end, save)
    end
    local r1 = rows(body)
    local mainSw = switch(r1, "Soltar y resetear", "Interruptor general", "enabled")
    switch(r1, "Modo inocente", "Si no estas buscado guarda TODO al instante y no resetea", "innocent")
    switch(r1, "Volver a mi equipo", "Al reaparecer vuelves a tu equipo si tiene espacio", "keepTeam")
    switchRow(r1, "Soltar y recuperar armas", "Las suelta con poca vida y vuelve por ellas al reaparecer", DR.autoDrop and DR.autoRecover, function(v) DR.autoDrop = v DR.autoRecover = v save() end)
    switch(r1, "Reset con poca vida", "Pide el reseteo al llegar al porcentaje (tambien si mueres antes)", "resetOnLow")
    local r2 = rows(body)
    slider(r2, "Vida para activarse (%)", "hpPct", 1, 60, 1, "%d%%")
    slider(r2, "Inocente: guardar todo a (%)", "innocentPct", 5, 95, 5, "%d%%")
    local grid = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord(body)},body)
    new("UIGridLayout",{CellSize=UDim2.new(1/3,-4,0,30),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},grid)
    Button(grid,"SOLTAR YA",{size=UDim2.new(1/3,-4,0,30)},function() task.spawn(dropFast, "manual") end).LayoutOrder = 1
    Button(grid,"RESETEAR YA",{prim=true,size=UDim2.new(1/3,-4,0,30)},function() task.spawn(requestReset, "manual") end).LayoutOrder = 2
    Button(grid,"RECUPERAR YA",{size=UDim2.new(1/3,-4,0,30)},function() task.spawn(collectAndStore, "manual") end).LayoutOrder = 3
    logf = makeLog(body)
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "dropreset", group = "Supervivencia", title = "Soltar / Reset", desc = "Suelta armas con poca vida, resetea y recupera",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return DR.enabled end,
        enable = function(v) DR.enabled = v save() mainSw.set(v) end,
        destroy = function() DR.enabled = false end,
    }
end)()

-- ===== Modulo EXTRAS: anti-AFK, publicar en la app de anuncios, clave de logs =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    local KEY_HASH = 3245259103 -- hash de la clave (no se guarda en claro)
    local DEFAULTS = { afk = false, post = true, key = "", text = "😈😈😈", sig = true, custom = false, ctext = "" }
    if type(CFG.ex) ~= "table" then CFG.ex = {} end
    local EX = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.ex[k]
        EX[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    CFG.ex = EX

    -- Anti-AFK (solo evita la expulsion por inactividad de Roblox; no toca el reporte del juego)
    bind(pl.Idled, function()
        if not alive() or not EX.afk then return end
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end)

    local SIGNATURE = {"I always come back", "I'm here", "Second round?", "Let's begin", "I can't die. I think so.", "MR...?", "😈😈😈"}
    -- Mensaje a enviar: Signature (al azar) o personalizado; personalizado vacio = no envia nada
    local function pick()
        if EX.custom then
            local t = tostring(EX.ctext or "")
            return t:gsub("%s", "") ~= "" and t or nil
        end
        return SIGNATURE[math.random(#SIGNATURE)]
    end
    local function post()
        local msg = pick()
        if not msg then return false end
        local ad = RS:FindFirstChild("Adverts")
        local rm = ad and ad:FindFirstChild("Remotes")
        local rq = rm and rm:FindFirstChild("Request")
        if not rq then return false end
        return (pcall(function() return rq:InvokeServer("Post", msg) end))
    end
    if EX.post and EX.sig then task.spawn(function() task.wait(3) if alive() then post() end end) end

    -- Clave de logs
    local statusLbl
    local function setStatus(t) if statusLbl then statusLbl.Text = t end end
    local function applyLogs(on)
        UI.logOn = on
        for _, fn in ipairs(UI.logSubs) do pcall(fn, on) end
    end
    local function checkKey(k)
        k = tostring(k or ""):gsub("%s", "")
        if k == "" then return false, "Escribe la clave" end
        local h = 5381
        for i = 1, #k do h = (h * 33 + k:byte(i)) % 4294967296 end
        if h == KEY_HASH then return true end
        return false, "Clave incorrecta"
    end
    local function tryKey(k, silent)
        local ok, why = checkKey(k)
        applyLogs(ok)
        if ok then EX.key = k saveCfg() setStatus("Clave valida")
        elseif not silent then setStatus(why or "Clave incorrecta") end
        return ok
    end
    if EX.key ~= "" then task.spawn(tryKey, EX.key, true) end

    local win = makeWindow("extras", "EXTRAS", 330, 400)
    local body = win.body
    local function newPage(vis)
        local f = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=vis,LayoutOrder=2},body)
        list(f,{Padding=UDim.new(0,8)})
        return f
    end
    local pm, pk = newPage(true), newPage(false)
    local tabs = new("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,34),LayoutOrder=1},body)
    Segmented(tabs, {{"msg","Mensaje"},{"key","Clave"}}, "msg", function(id) pm.Visible = id == "msg" pk.Visible = id == "key" end)
    local r = rows(pm)
    local mb, modeLbl, sendLbl
    local function refreshMode()
        if modeLbl then modeLbl.Text = EX.custom and "Mensaje personalizado" or "Signature (al azar)" end
        if mb then mb.Visible = EX.custom end
        if sendLbl then sendLbl.Text = EX.custom and "ENVIAR MI MENSAJE" or "ENVIAR SIGNATURE" end
    end
    switchRow(r, "Signature", "Mensaje automatico al cargar", EX.sig, function(v) EX.sig = v saveCfg() end)
    local mr = makeWideRow(r, "Modo", nil, 30)
    modeLbl = label(mr, "", 12, F.reg, .1, {AnchorPoint = Vector2.new(0,.5), Position = UDim2.new(0,0,.5,0)})
    local arrow = Button(mr, ">", {size = UDim2.new(0,40,0,28)}, function() EX.custom = not EX.custom saveCfg() refreshMode() end)
    arrow.AnchorPoint = Vector2.new(1,.5)
    arrow.Position = UDim2.new(1,0,.5,0)
    mb = new("TextBox",{Size=UDim2.new(1,0,0,30),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text=EX.ctext,PlaceholderText="Tu mensaje (vacio = no envia)",PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=12,Font=F.reg,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord(pm)},pm)
    corner(mb,8)
    pad(mb,8,0)
    mb.FocusLost:Connect(function() EX.ctext = mb.Text saveCfg() end)
    local sb, sl = Button(pm, "ENVIAR SIGNATURE", {prim = true, size = UDim2.new(1,0,0,32)}, function() task.spawn(post) end)
    sb.LayoutOrder = ord(pm)
    sendLbl = sl
    refreshMode()
    label(pk, "Clave (logs y ajustes tecnicos)", 12, F.bold, 0, {LayoutOrder = ord(pk)})
    local tb = new("TextBox",{Size=UDim2.new(1,0,0,30),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text="",PlaceholderText="Clave...",PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=12,Font=F.reg,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=ord(pk)},pk)
    corner(tb,8)
    pad(tb,8,0)
    local ab = Button(pk, "ACTIVAR CLAVE", {prim = true, size = UDim2.new(1,0,0,32)}, function()
        task.spawn(function() setStatus("Comprobando...") tryKey(tb.Text, false) end)
    end)
    ab.LayoutOrder = ord(pk)
    statusLbl = label(pk, "", 11, F.reg, .28, {LayoutOrder = ord(pk)})
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "extras", group = "Sistema", title = "Extras", desc = "Mensaje al cargar y clave",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        destroy = function() EX.afk = false end,
    }
end)()

-- ===== Modulo ARMAS: cadencia rapida (script del usuario, con interruptor) =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    local Guns = RS:FindFirstChild("Guns")
    local sharedMod = Guns and Guns:FindFirstChild("Shared")
    local remotes = Guns and Guns:FindFirstChild("Remotes")
    local Notify = remotes and remotes:FindFirstChild("Notify")
    local Shared
    if sharedMod and Notify then
        local okS, sh = pcall(require, sharedMod)
        if okS and type(sh) == "table" then Shared = sh end
    end
    local clientF = Guns and Guns:FindFirstChild("Client")
    local fxMod = clientF and clientF:FindFirstChild("CameraFX")
    local CameraFX
    if fxMod then
        local okF, fx = pcall(require, fxMod)
        if okF and type(fx) == "table" then CameraFX = fx end
    end

    local DEFAULTS = { enabled = false, fireMult = .5, reloadCut = .1 }
    if type(CFG.gun) ~= "table" then CFG.gun = {} end
    local GC = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.gun[k]
        GC[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    GC.fireMult, GC.reloadCut = DEFAULTS.fireMult, DEFAULTS.reloadCut -- fijos: no se ajustan
    CFG.gun = GC

    -- sin calibrar: mismos valores del script del usuario
    local T = { startBurst = 99, idleReset = 1.0, minBurst = 2, backoff = 1.25, floorFire = .03, floorReload = .1 }
    local weapons = {}
    local s = { tool = nil, stats = nil, w = nil, conn = nil, lastAmmo = nil, count = 0, fast = true, lastShot = -10, lastFix = -10 }

    local function apply()
        local w, stats = s.w, s.stats
        if not (w and stats) then return end
        stats.Firerate = math.max(w.origFire * (s.fast and GC.fireMult or 1), T.floorFire)
        stats.ReloadLength = math.max(w.origReload - GC.reloadCut, T.floorReload)
    end
    local function restore()
        if s.conn then s.conn:Disconnect() s.conn = nil end
        if s.stats and s.w then
            pcall(function()
                s.stats.Firerate, s.stats.ReloadLength = s.w.origFire, s.w.origReload
            end)
        end
        s.tool, s.w, s.stats = nil, nil, nil
    end
    local function onAmmo(value)
        local prev = s.lastAmmo
        s.lastAmmo = value
        local now = os.clock()
        if prev == nil or now - s.lastFix < .2 or not s.w then return end
        if value < prev then
            if now - s.lastShot > T.idleReset then s.count = 0 end
            s.count += 1
            s.lastShot = now
            s.fast = s.count < s.w.burst
            apply()
        elseif value > prev then
            s.count, s.fast = 0, true
            apply()
        end
    end
    if Notify then bind(Notify.OnClientEvent, function(kind)
        if kind ~= "Ammo" or not s.w or not GC.enabled then return end
        s.lastFix = os.clock()
        if s.count <= T.minBurst then
            GC.fireMult = math.min(1, GC.fireMult * T.backoff)
        else
            s.w.burst = math.max(T.minBurst, s.count - 1)
        end
        s.fast = false
        apply()
    end) end
    local function bindTool(tool)
        if s.conn then s.conn:Disconnect() end
        local sv = tool:WaitForChild("Stats")
        local w = weapons[tool.Name]
        if not w then
            w = { origFire = sv:WaitForChild("Firerate").Value, origReload = sv:WaitForChild("ReloadLength").Value, burst = T.startBurst }
            weapons[tool.Name] = w
        end
        s.tool, s.w, s.stats = tool, w, Shared.GetStats(tool)
        s.count, s.fast = 0, true
        local ammo = sv:WaitForChild("Ammo")
        s.lastAmmo = ammo.Value
        s.conn = ammo.Changed:Connect(onAmmo)
        apply()
    end
    task.spawn(function()
        while alive() do
            if GC.enabled and Shared then
                local char = pl.Character
                local tool = char and char:FindFirstChildWhichIsA("Tool")
                if tool and tool ~= s.tool and Shared.IsGun(tool) then pcall(bindTool, tool) end
            end
            task.wait(.25)
        end
    end)

    -- Retroceso de camara (CameraFX.Kick): multiplicadores sobre el valor del arma (sin calibrar, del script del usuario)
    local RDEF = { enabled = false, climb = 0, up = 0, side = 0, push = 0, shake = 0, fov = 0 }
    if type(CFG.recoil) ~= "table" then CFG.recoil = {} end
    local RC = {}
    for k, v in pairs(RDEF) do
        local got = CFG.recoil[k]
        RC[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    for k, v in pairs(RDEF) do if k ~= "enabled" then RC[k] = v end end -- multiplicadores fijos
    CFG.recoil = RC
    local originalKick
    if CameraFX then
        genv.__orig_kick = genv.__orig_kick or CameraFX.Kick
        originalKick = genv.__orig_kick
        local function scale(recoil, key, mult, default)
            local value = recoil[key]
            if value == nil then value = default end
            if type(value) == "number" then return value * mult end
            return value
        end
        CameraFX.Kick = function(recoil, ...)
            if not RC.enabled or type(recoil) ~= "table" then return originalKick(recoil, ...) end
            local r = table.clone(recoil)
            r.Up = scale(recoil, "Up", RC.up)
            r.Side = scale(recoil, "Side", RC.side)
            r.Climb = scale(recoil, "Climb", RC.climb)
            r.Push = scale(recoil, "Push", RC.push, .5)
            r.Shake = scale(recoil, "Shake", RC.shake)
            r.Fov = scale(recoil, "Fov", RC.fov)
            return originalKick(r, ...)
        end
    end

    local win = makeWindow("guns", "ARMAS", 340, 560)
    local body = win.body
    local r = rows(body)
    switchRow(r, "Cadencia rapida", "Dispara mas rapido; se ajusta solo si el servidor corrige", GC.enabled, function(v)
        GC.enabled = v
        if not v then restore() end
        saveCfg()
    end)
    if CameraFX then
        switchRow(r, "Menos retroceso", "Reduce el retroceso de camara al disparar", RC.enabled, function(v) RC.enabled = v saveCfg() end)
    end
    local ab = Button(body, "AIMBOT (HUB)", {size = UDim2.new(1,0,0,32)}, function()
        pcall(function()
            loadstring(game:HttpGet("https://rscripts.net/raw/new-zumhub-aimbot-zab-og_1788575235771_FxNXhdyH2P.txt", true))()
        end)
    end)
    ab.LayoutOrder = ord(body)
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "guns", group = "Combate", title = "Armas", desc = "Cadencia rapida y recarga mas corta",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        destroy = function() GC.enabled = false restore() if CameraFX and originalKick then CameraFX.Kick = originalKick end end,
    }
end)()

-- ===== Modulo ARRESTO: auto arresto de buscados (script ArrestPreArm del usuario) =====
;(function()
    local function alive() return genv.PIA == PIA end
    local RS = game:GetService("ReplicatedStorage")
    local Events = RS:FindFirstChild("Events")
    local Arrest = Events and Events:FindFirstChild("Arrest")
    if not Arrest then warn("PIA arresto: no encontre Events.Arrest") return end

    -- Valores del script del usuario: Begin con Arrest:FireServer(p,"Begin"), Final con FireServer(p,nil,nil), buscado = Stats.Wanted.Value == true
    local MIN_HOLD = .89 -- minimo que el usuario ya probo (por debajo no se manda Final)
    local DEFAULTS = { enabled = false, manual = false, key = "", range = 50, hold = .92, dist = 6, confirm = .15, tp = true }
    if type(CFG.ar) ~= "table" then CFG.ar = {} end
    local AR = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.ar[k]
        AR[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    local TP_MAX = 40 -- el TP solo se usa si el buscado esta a 40 studs o menos
    local ARREST_R = 9.8 -- radio del circulo de arresto (diametro 19.7)
    AR.dist = math.min(AR.dist, ARREST_R)
    CFG.ar = AR
    local ARM_TIMEOUT = 6 -- sin calibrar: si el Final no sale en este tiempo, se suelta al objetivo y se reintenta

    local function rootOf(p) local c = p and p.Character return c and c:FindFirstChild("HumanoidRootPart") end
    local function humOf(p) local c = p and p.Character return c and c:FindFirstChildOfClass("Humanoid") end
    local function wantedOf(p)
        local st = p and p:FindFirstChild("Stats")
        local w = st and st:FindFirstChild("Wanted")
        return w ~= nil and w.Value == true
    end
    local function aliveOf(p) local h = humOf(p) return h ~= nil and h.Health > 0 end
    local function cuffs()
        local function scan(par)
            if not par then return nil end
            for _, t in ipairs(par:GetChildren()) do
                if t:IsA("Tool") then
                    local n = t.Name:lower()
                    if n:find("handcuff") or n:find("esposa") then return t end
                end
            end
        end
        return scan(pl.Character) or scan(pl:FindFirstChildOfClass("Backpack"))
    end

    local armed, target, armedAt, confirmStart = false, nil, 0, nil
    local manualGo, lastTP = false, 0
    local cool = {}
    local function disarm(coolSecs)
        if target and coolSecs then cool[target] = os.clock() + coolSecs end
        armed, target, confirmStart, manualGo = false, nil, nil, false
        local h = humOf(pl)
        if h then h:Move(Vector3.zero, false) end
    end
    local function nearestWanted()
        local me = rootOf(pl)
        if not me then return nil end
        local best, bd = nil, AR.range
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= pl and aliveOf(p) and wantedOf(p) and (cool[p] or 0) < os.clock() then
                local r = rootOf(p)
                local d = r and (r.Position - me.Position).Magnitude or 1e9
                if d <= bd then best, bd = p, d end
            end
        end
        return best
    end

    local function openAir(r)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {r.Parent, pl.Character}
        local hit = workspace:Raycast(r.Position, Vector3.new(0, 60, 0), rp)
        return hit == nil or not hit.Instance.CanCollide
    end

    -- Al menos una parte del buscado a la vista (sin pared de por medio)
    local function exposed(char)
        local mc = pl.Character
        local me = mc and mc:FindFirstChild("HumanoidRootPart")
        if not (char and me) then return false end
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {mc}
        local origin = me.Position + Vector3.new(0, 1.5, 0)
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") and part.Transparency < 1 then
                local hit = workspace:Raycast(origin, part.Position - origin, rp)
                if hit == nil or hit.Instance:IsDescendantOf(char) then return true end
            end
        end
        return false
    end

    task.spawn(function()
        while alive() do
            task.wait(.05)
            local hum, me = humOf(pl), rootOf(pl)
            if not (AR.enabled or manualGo) or not hum or not me or hum.Health <= 0 then
                if armed then disarm() end
            elseif not armed then
                local p = nearestWanted()
                if not p then manualGo = false end
                local tool = p and cuffs()
                if p and tool then
                    if tool.Parent ~= pl.Character then
                        pcall(function() hum:EquipTool(tool) end)
                        task.wait(.1)
                    end
                    if aliveOf(p) then
                        pcall(function() Arrest:FireServer(p, "Begin") end)
                        armed, target, armedAt, confirmStart = true, p, os.clock(), nil
                    end
                end
            else
                local tr = rootOf(target)
                if not (target and target.Parent and tr and aliveOf(target) and wantedOf(target)) then
                    disarm(2)
                else
                    local d = (me.Position - tr.Position).Magnitude
                    local el = os.clock() - armedAt
                    if d > AR.range * 1.5 or el > ARM_TIMEOUT then
                        disarm(3)
                    else
                        if d > AR.dist and AR.tp and d <= TP_MAX and openAir(tr) and os.clock() - lastTP >= .25 then
                            -- solo TP, y solo si no esta encerrado (sin techo); sin caminar
                            lastTP = os.clock()
                            me.CFrame = CFrame.new(tr.Position + tr.CFrame.RightVector * 3 + Vector3.new(0, 1, 0))
                            me.AssemblyLinearVelocity = Vector3.zero
                        end
                        local ready = d <= math.min(AR.dist, ARREST_R) and exposed(target.Character) and el >= math.max(AR.hold, MIN_HOLD)
                        if ready then
                            if not confirmStart then confirmStart = os.clock() end
                            if os.clock() - confirmStart >= AR.confirm then
                                pcall(function() Arrest:FireServer(target, nil, nil) end)
                                disarm(3)
                            end
                        else
                            confirmStart = nil
                        end
                    end
                end
            end
        end
    end)

    local win = makeWindow("arrest", "ARRESTO", 340, 520)
    local body = win.body
    do
        local c = card(body, "a")
        label(c, "Como funciona", 13, F.bold, 0, {LayoutOrder = 1})
        label(c, "Si hay alguien buscado cerca, se equipan las esposas, empieza el arresto, puede teletransportarte a su lado (hasta 40 studs, nunca si esta encerrado) y lo termina solo. Solo actua sobre buscados. Con Manual, lo haces tu con un boton o una tecla.", 11, F.reg, .2, {LayoutOrder = 2})
    end
    local function save() saveCfg() end
    local r1 = rows(body)
    local manualSw
    local mainSw = switchRow(r1, "Auto arresto", "Arresta buscados dentro del rango", AR.enabled, function(v)
        AR.enabled = v
        if v and AR.manual then AR.manual = false if manualSw then manualSw.set(false) end end
        if not v then disarm() end
        save()
        if PIA.syncModule then PIA.syncModule("arrest") end
    end)
    local proxBtn
    manualSw = switchRow(r1, "Manual", "Boton cuando hay un buscado cerca (celular) o tecla (PC); no va junto con el auto", AR.manual, function(v)
        AR.manual = v
        if v and AR.enabled then AR.enabled = false disarm() mainSw.set(false) if PIA.syncModule then PIA.syncModule("arrest") end end
        save()
    end)
    switchRow(r1, "Teletransporte al buscado", "Solo a 40 studs o menos y nunca si esta encerrado", AR.tp, function(v) AR.tp = v save() end)
    local DIG = {["0"]="Zero",["1"]="One",["2"]="Two",["3"]="Three",["4"]="Four",["5"]="Five",["6"]="Six",["7"]="Seven",["8"]="Eight",["9"]="Nine"}
    local function keyName(k)
        k = tostring(k or ""):gsub("%s", ""):upper()
        if #k ~= 1 then return nil end
        return DIG[k] or k
    end
    local ck = makeWideRow(r1, "Tecla manual (PC): una letra o numero", nil)
    local ktb = new("TextBox",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(44,26),BackgroundColor3=black,BackgroundTransparency=.72,TextColor3=white,Text=AR.key,PlaceholderText="-",PlaceholderColor3=Color3.fromRGB(170,170,180),TextSize=13,Font=F.bold,ClearTextOnFocus=false,MaxVisibleGraphemes=1},ck)
    corner(ktb,8)
    ktb.FocusLost:Connect(function()
        AR.key = keyName(ktb.Text) and ktb.Text:upper():gsub("%s","") or ""
        ktb.Text = AR.key
        save()
    end)
    local r2 = rows(body)
    local function slider(par, text, key, min, max, step, fmt)
        local c = makeWideRow(par, text, nil, 32)
        Slider(c, min, max, step, AR[key], function(v) return string.format(fmt, v) end, function(v) AR[key] = math.floor(v * 1000 + .5) / 1000 end, save)
    end
    slider(r2, "Rango de deteccion, auto y manual (studs)", "range", 10, 100, 5, "%d")
    local tech = rows(body)
    slider(tech, "Tiempo de arresto (s)", "hold", MIN_HOLD, 1.8, .01, "%.2f")
    slider(tech, "Distancia para terminar (max 9.8)", "dist", 2, ARREST_R, .1, "%.1f")
    slider(tech, "Confirmacion (s)", "confirm", 0, 1, .05, "%.2f")
    local note = label(body, "Tiempo, distancia y confirmacion se desbloquean con la clave (ventana Extras).", 11, F.reg, .28, {LayoutOrder = ord(body)})
    local function gate(on) tech.Visible = on note.Visible = not on end
    UI.logSubs[#UI.logSubs+1] = gate
    gate(UI.logOn)
    -- Boton de proximidad (manual): aparece con un buscado dentro del rango
    proxBtn = new("TextButton", {Text = "", AutoButtonColor = true, BackgroundColor3 = black, BackgroundTransparency = .25, Size = UDim2.fromOffset(190, 52), AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, .82, 0), Visible = false, ZIndex = 15}, root)
    corner(proxBtn, 12)
    local pbl = label(proxBtn, "ARRESTAR", 14, F.bold, 0, {Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = true, ZIndex = 16})
    local function manualStart()
        if armed or not AR.manual then return end
        if nearestWanted() then manualGo = true end
    end
    proxBtn.MouseButton1Click:Connect(manualStart)
    bind(UIS.InputBegan, function(io, gp)
        if gp or not alive() or not AR.manual or UIS:GetFocusedTextBox() then return end
        local kn = keyName(AR.key)
        if kn and io.KeyCode.Name == kn then manualStart() end
    end)
    task.spawn(function()
        while alive() do
            local p = (AR.manual and not armed and not AR.enabled) and nearestWanted() or nil
            proxBtn.Visible = p ~= nil
            if p then
                pbl.Text = "ARRESTAR " .. p.Name .. ((UIS.KeyboardEnabled and AR.key ~= "") and (" [" .. AR.key .. "]") or "")
            end
            task.wait(.2)
        end
    end)
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "arrest", group = "Combate", title = "Auto arresto", desc = "Arresta buscados cercanos",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return AR.enabled end,
        enable = function(v) AR.enabled = v if v and AR.manual then AR.manual = false if manualSw then manualSw.set(false) end end if not v then disarm() end saveCfg() mainSw.set(v) end,
        destroy = function() AR.enabled = false pcall(function() proxBtn:Destroy() end) disarm() end,
    }
end)()

-- ===== Modulo ESP: resaltado por equipo o por estado =====
;(function()
    local function alive() return genv.PIA == PIA end
    local DEFAULTS = { mode = "teams", active = false }
    if type(CFG.esp) ~= "table" then CFG.esp = {} end
    local E = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.esp[k]
        E[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    if E.mode ~= "teams" and E.mode ~= "state" then E.mode = "teams" end
    CFG.esp = E

    -- Colores por equipo (nombres normalizados, en ingles y como se ven en espanol). Equipos no listados: gris claro.
    local TEAM_COLORS = {
        civilian = Color3.fromRGB(255, 255, 255), civil = Color3.fromRGB(255, 255, 255),
        police = Color3.fromRGB(0, 40, 170), policia = Color3.fromRGB(0, 40, 170),
        military = Color3.fromRGB(20, 90, 30), militar = Color3.fromRGB(20, 90, 30),
        paramedic = Color3.fromRGB(255, 105, 180), paramedico = Color3.fromRGB(255, 105, 180),
        armsdealer = Color3.fromRGB(150, 80, 220), vendedordearmas = Color3.fromRGB(150, 80, 220),
        crook = Color3.fromRGB(140, 90, 40), criminal = Color3.fromRGB(140, 90, 40),
        luxurycardealer = Color3.fromRGB(230, 190, 40), luxurycar = Color3.fromRGB(230, 190, 40),
        heavyarmsdealer = Color3.fromRGB(110, 40, 160), vendedordearmaspesadas = Color3.fromRGB(110, 40, 160),
        mi5 = Color3.fromRGB(100, 110, 130),
    }
    local DEFAULT_COLOR = Color3.fromRGB(190, 190, 190)
    local C_INNOCENT, C_WANTED, C_FUGITIVE = Color3.fromRGB(120, 255, 140), Color3.fromRGB(230, 30, 30), Color3.fromRGB(255, 140, 0)
    -- Como se marca "fugitivo" NO esta verificado: se busca un valor con alguno de estos nombres en Stats del jugador
    local FUGITIVE_NAMES = { "fugitive", "fugitivo", "escaped" }
    local function norm(n) return (tostring(n):lower():gsub("[^%w]", "")) end

    local function teamNameOf(p)
        local st = p:FindFirstChild("Stats")
        local t = st and st:FindFirstChild("Team")
        if t and t.Value ~= nil and tostring(t.Value) ~= "" then return tostring(t.Value) end
        return p.Team and p.Team.Name or nil
    end
    local function wantedOf(p)
        local st = p:FindFirstChild("Stats")
        local w = st and st:FindFirstChild("Wanted")
        return w ~= nil and w.Value == true
    end
    local function fugitiveOf(p)
        local st = p:FindFirstChild("Stats")
        if st then
            for _, c in ipairs(st:GetChildren()) do
                if c:IsA("ValueBase") then
                    local n = c.Name:lower()
                    for _, fn in ipairs(FUGITIVE_NAMES) do
                        if n == fn and c.Value == true then return true end
                    end
                end
            end
        end
        for _, fn in ipairs(FUGITIVE_NAMES) do
            if p:GetAttribute(fn) == true then return true end
        end
        return false
    end
    local function colorFor(p)
        if E.mode == "state" then
            if fugitiveOf(p) then return C_FUGITIVE end
            if wantedOf(p) then return C_WANTED end
            return C_INNOCENT
        end
        local tn = teamNameOf(p)
        return (tn and TEAM_COLORS[norm(tn)]) or DEFAULT_COLOR
    end

    local host
    do
        local ok, h = pcall(function() return gethui and gethui() end)
        host = (ok and h) or game:GetService("CoreGui")
    end
    local folder = new("Folder", {Name = "PIA_ESP"}, host)
    local hls = {}
    local function clear()
        for p, h in pairs(hls) do pcall(function() h:Destroy() end) hls[p] = nil end
    end
    local function refresh()
        for p, h in pairs(hls) do
            if not p.Parent or not p.Character then pcall(function() h:Destroy() end) hls[p] = nil end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= pl and p.Character then
                local h = hls[p]
                if not h or not h.Parent then
                    h = new("Highlight", {FillTransparency = .55, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop}, folder)
                    hls[p] = h
                end
                if h.Adornee ~= p.Character then h.Adornee = p.Character end
                local c = colorFor(p)
                h.FillColor, h.OutlineColor = c, c
            end
        end
    end
    task.spawn(function()
        while alive() do
            if E.active then pcall(refresh) elseif next(hls) then clear() end
            task.wait(.3)
        end
    end)

    local win = makeWindow("esp", "ESP", 330, 280)
    local body = win.body
    local mainSw
    local r0 = rows(body)
    local c0 = makeWideRow(r0, "Que mostrar", "Equipos: color por equipo. Estado: inocente (verde), buscado (rojo), fugitivo (naranja). No se combinan.")
    Segmented(c0, {{"teams", "Equipos"}, {"state", "Estado"}}, E.mode, function(id) E.mode = id clear() saveCfg() end)
    local r1 = rows(body)
    mainSw = switchRow(r1, "ESP activo", nil, E.active, function(v)
        E.active = v
        if not v then clear() end
        saveCfg()
        if PIA.syncModule then PIA.syncModule("esp") end
    end)
    win.onClose = function() if PIA._refresh then PIA._refresh() end end

    PIA.registerModule{
        id = "esp", group = "Vision", title = "ESP", desc = "Resalta jugadores por equipo o estado",
        set = function(on) if on then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return E.active end,
        enable = function(v) E.active = v if not v then clear() end saveCfg() mainSw.set(v) end,
        destroy = function() E.active = false clear() pcall(function() folder:Destroy() end) end,
    }
end)()

-- ===== Modulo AUTO ELFOS: recorre 20 puntos con el TP de PIA, con espera entre cada uno =====
;(function()
    local function alive() return genv.PIA == PIA end
    local SPOTS = {
        Vector3.new(-64.9, 14.5, -63.6), Vector3.new(2288.2, 19.0, 1904.7), Vector3.new(-365.9, 26.0, 2204.9),
        Vector3.new(1979.6, 50.0, -977.1), Vector3.new(898.9, 24.2, 1485.4), Vector3.new(-1479.7, 70.0, -369.8),
        Vector3.new(2231.5, 42.6, 495.1), Vector3.new(-1171.7, 95.3, 829.5), Vector3.new(-196.5, 56.2, -979.1),
        Vector3.new(694.2, 153.9, 613.3), Vector3.new(767.8, 22.1, -360.2), Vector3.new(1322.1, 26.0, 2121.0),
        Vector3.new(1426.1, 179.1, 774.7), Vector3.new(1565.9, 42.0, 1438.4), Vector3.new(-375.9, 35.4, 498.4),
        Vector3.new(-799.6, 33.0, -762.6), Vector3.new(-613.3, 90.0, 1100.1), Vector3.new(1755.6, 42.0, -454.4),
        Vector3.new(2384.4, 38.0, -51.0), Vector3.new(-626.7, 16.8, -56.0),
    }
    local DEFAULTS = { delay = 5, counts = {} }
    if type(CFG.elves) ~= "table" then CFG.elves = {} end
    local EL = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.elves[k]
        EL[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    CFG.elves = EL
    -- contador por cuenta (se guarda con el UserId; otra cuenta empieza con el suyo)
    local uid = tostring(pl.UserId)
    local mine = type(EL.counts[uid]) == "table" and EL.counts[uid] or { cur = 0, tot = 20 }
    EL.counts[uid] = mine
    local function finished() return (mine.cur or 0) >= (mine.tot or 20) end

    local on, idx, done = false, 0, 0
    local stateLbl, sw, countLbl
    local function refreshCount()
        if countLbl then countLbl.Text = finished() and string.format("Ya obtuviste todos los elfos (%d/%d)", mine.cur, mine.tot) or string.format("Elfos de esta cuenta: %d/%d", mine.cur or 0, mine.tot or 20) end
    end
    local function setState(t) if stateLbl then stateLbl.Text = t end end

    local function stopAll()
        on = false
        if PIA.tp and PIA.tp.cancel then PIA.tp.cancel() end
    end
    -- el aviso del juego "Elf X/20 found" es la unica fuente fiable del conteo
    local RS = game:GetService("ReplicatedStorage")
    local ev = RS:FindFirstChild("Events")
    local notif = ev and ev:FindFirstChild("Notification")
    if notif then
        bind(notif.OnClientEvent, function(text)
            if type(text) ~= "string" then return end
            local cur, tot = text:match("[Ee]lf%s+(%d+)%s*/%s*(%d+)")
            if not cur then cur, tot = text:match("(%d+)%s*/%s*(%d+)%s*[Ff]ound") end
            if cur then
                mine.cur, mine.tot = tonumber(cur), tonumber(tot) or mine.tot
                saveCfg()
                refreshCount()
                if finished() then
                    if on then stopAll() end
                    setState("Ya obtuviste todos los elfos")
                end
            end
        end)
    end

    local function loop()
        while alive() and on and not finished() do
            idx = idx % #SPOTS + 1
            local dest = SPOTS[idx]
            setState(string.format("Elfo %d de %d", idx, #SPOTS))
            if not (PIA.tp and PIA.tp.runTP) then setState("TP no disponible") on = false break end
            local ok = PIA.tp.runTP(function() return dest end, "Elfo " .. idx, function() return not on or not alive() end, false)
            if not on then break end
            if ok then done += 1 end
            local t0 = os.clock()
            while on and alive() and os.clock() - t0 < EL.delay do task.wait(.1) end
        end
        if sw then sw.set(false) end
        on = false
        setState(finished() and "Completo" or "Apagado")
    end

    local function setOn(v)
        if v == on then return end
        if v and finished() then
            setState("Ya obtuviste todos los elfos")
            if sw then sw.set(false) end
            return
        end
        on = v
        if v then idx = 0 task.spawn(loop)
        elseif PIA.tp and PIA.tp.cancel then PIA.tp.cancel() end
        if PIA.syncModule then PIA.syncModule("elves") end
    end

    local win = makeWindow("elves", "AUTO ELFOS", 320, 300)
    local body = win.body
    local r1 = rows(body)
    sw = switchRow(r1, "Auto elfos", "Visita cada punto en orden, con espera entre uno y otro", false, function(v) setOn(v) end)
    local r2 = rows(body)
    local c = makeWideRow(r2, "Espera entre puntos (s)", nil, 32)
    Slider(c, 1, 30, .5, EL.delay, function(v) return string.format("%.1f", v) end, function(v) EL.delay = math.floor(v * 10 + .5) / 10 end, saveCfg)
    countLbl = label(body, "", 13, F.bold, 0, {LayoutOrder = ord(body)})
    refreshCount()
    stateLbl = label(body, "Apagado", 12, F.reg, .1, {LayoutOrder = ord(body)})

    Button(body, "REINICIAR CONTADOR", {size = UDim2.new(1,0,0,30)}, function() mine.cur = 0 saveCfg() refreshCount() setState("Apagado") end).LayoutOrder = ord(body)

    PIA.registerModule{
        id = "elves", group = "Autofarm", title = "Auto elfos", desc = "Recorre los puntos de los elfos solo",
        set = function(x) if x then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return on end,
        enable = function(v) setOn(v) sw.set(v) end,
        destroy = function() on = false end,
    }
end)()
-- ===== AUTO OVERCLOCK (parte del Autofarm): una impresora a la vez, con Begin del servidor y confirmacion End|Done =====
;(function()
    local function alive() return genv.PIA == PIA end
    local Rs = game:GetService("ReplicatedStorage")
    local ev = Rs:FindFirstChild("Events")
    local OC = ev and ev:FindFirstChild("Overclock")
    local buyEv = ev and ev:FindFirstChild("BuyTeamShopItem")
    local cfgT
    local cfgMod = Rs:FindFirstChild("Bitcoin") and Rs.Bitcoin:FindFirstChild("Config")
    if cfgMod then pcall(function() cfgT = require(cfgMod) end) end
    local TOOL = cfgT and cfgT.OVERCLOCKER or "Overclocker"
    local RANGE = cfgT and cfgT.UseRange or 14 -- el servidor tambien valida esta distancia
    local WAIT_END = (cfgT and cfgT.OverclockTime or 20) + 8

    local on, busy, done, status = false, false, 0, "Apagado"
    local beginAck, endDone = false, false
    local pending = setmetatable({}, {__mode = "k"})
    local lastFail = -99

    if OC and OC:IsA("RemoteEvent") then
        bind(OC.OnClientEvent, function(act, data)
            if act == "Begin" then beginAck = true
            elseif act == "End" and data == "Done" then endDone = true done += 1 end
        end)
    end

    local function installCancelBlock()
        if genv.__PIA_OC_HOOK or not (OC and hookmetamethod and getnamecallmethod) then return end
        genv.__PIA_OC_HOOK = true
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            if self == OC and getnamecallmethod() == "FireServer" and (...) == "Cancel" and on then return end
            return old(self, ...)
        end)
    end
    local function isMine(m)
        return m:GetAttribute("OwnerId") == pl.UserId or m.Name:find(pl.Name .. "'s", 1, true) ~= nil or m:GetAttribute("Owner") == pl.Name
    end
    local function findTool()
        local bp, c = pl:FindFirstChild("Backpack"), pl.Character
        return (c and c:FindFirstChild(TOOL)) or (bp and bp:FindFirstChild(TOOL))
    end
    local function equip()
        local c = pl.Character
        if not c then return false end
        if c:FindFirstChild(TOOL) then return true end
        local t = findTool()
        local h = c:FindFirstChildOfClass("Humanoid")
        if t and h then pcall(function() h:EquipTool(t) end) end
        task.wait(.15)
        return c:FindFirstChild(TOOL) ~= nil
    end
    local function dosh()
        local ls = pl:FindFirstChild("leaderstats")
        local d = ls and ls:FindFirstChild("Dosh")
        return d and d.Value or -1
    end
    -- el Overclocker se consume al usarlo: si falta, se intenta comprar (BuyTeamShopItem; el servidor rechaza en silencio por rango o dinero)
    local function ensureTool()
        if findTool() then return true end
        if not buyEv or os.clock() - lastFail < 15 then return false end
        local before = dosh()
        status = "Comprando " .. TOOL
        pcall(function() buyEv:FireServer(TOOL) end)
        local t0 = os.clock()
        while os.clock() - t0 < 1.8 do
            if findTool() then return true end
            task.wait(.1)
        end
        lastFail = os.clock()
        status = (dosh() >= before) and ("El servidor rechazo la compra de " .. TOOL .. " (rango o dinero)") or ("Compra sin tool: " .. TOOL)
        return false
    end

    -- un paso (como tu v7): Cancel bloqueado, Begin a todas las tuyas que esten a <= 14 studs; si ninguna esta cerca, se acerca a la mas cercana
    local function step()
        local f = workspace:FindFirstChild("Laptops")
        local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        local hum = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
        if not (f and OC and hrp and hum and hum.Health > 0) then status = OC and "Esperando" or "No disponible" return end
        local cand, mine = {}, 0
        for _, m in ipairs(f:GetChildren()) do
            if m:IsA("Model") and isMine(m) then
                mine += 1
                if m:GetAttribute("Overclocked") ~= true and m:GetAttribute("Locked") ~= true and not (pending[m] and os.clock() - pending[m] < WAIT_END) then
                    local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
                    if p then cand[#cand + 1] = { m = m, p = p, d = (p.Position - hrp.Position).Magnitude } end
                end
            end
        end
        if #cand == 0 then
            status = mine == 0 and "No veo impresoras tuyas" or "Todas tus impresoras tienen overclock (o estan bloqueadas)"
            return
        end
        table.sort(cand, function(x, y) return x.d < y.d end)
        if cand[1].d > RANGE - 1 then
            status = "Acercandome a la impresora"
            local api = PIA.tp
            if not (api and api.runTP) then status = "TP no disponible" return end
            local dest = cand[1].p.Position + Vector3.new(0, 3, 0)
            api.runTP(function() return dest end, "overclock", function() return not on or not alive() end, false)
            task.wait(.6)
            hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            for _, e in ipairs(cand) do e.d = (e.p.Position - hrp.Position).Magnitude end
            if cand[1].d > RANGE then status = "No pude acercarme a la impresora" return end
        end
        installCancelBlock()
        busy = true
        for _, e in ipairs(cand) do
            if not (on and alive()) then break end
            if (e.p.Position - hrp.Position).Magnitude <= RANGE then
                if not ensureTool() then
                    if not status:find("rechazo") and not status:find("Compra sin") then status = "No tienes el " .. TOOL end
                    break
                end
                if not equip() then status = "No pude equipar " .. TOOL break end
                pending[e.m] = os.clock()
                beginAck = false
                pcall(function() OC:FireServer("Begin", e.m) end)
                status = "Begin enviado a " .. e.m.Name
                task.wait(.4)
            end
        end
        busy = false
    end

    -- solo lo llama el Autofarm (dentro de su ciclo): sin autofarm activo no compra ni pone nada
    local function setOn(v)
        on = v == true
        if not on then status = "Apagado" end
    end
    local function run()
        if not on or busy then return end
        pcall(step)
    end

    PIA.oc = {
        set = setOn,
        run = run,
        get = function() return on end,
        stats = function() return done, status end,
    }
end)()
-- ===== Modulo VENTA INTELIGENTE: cuando te piden un item, lo compra si hace falta y lo vende con tu porcentaje =====
;(function()
    local function alive() return genv.PIA == PIA end
    local Rs = game:GetService("ReplicatedStorage")
    local ev = Rs:FindFirstChild("Events")
    local Notification = ev and ev:FindFirstChild("Notification")
    local SendTradeRequest = ev and ev:FindFirstChild("SendTradeRequest")
    local Unstore = ev and ev:FindFirstChild("Unstore")
    local Store = ev and ev:FindFirstChild("Store")
    local BuyTeamShopItem = ev and ev:FindFirstChild("BuyTeamShopItem")

    local DEFAULTS = { markup = 10, chat = true }
    if type(CFG.sale) ~= "table" then CFG.sale = {} end
    local SL = {}
    for k, v in pairs(DEFAULTS) do
        local got = CFG.sale[k]
        SL[k] = (got ~= nil and type(got) == type(v)) and got or v
    end
    CFG.sale = SL

    -- valores del script ATR4 del usuario (sin calibrar)
    local T = { cooldown = 3, tradeTimeout = 20, queueExpiry = 30, dedup = 5, maxQueue = 20, buyCooldown = 15, buyWait = 1.8 }
    local MSG = {
        noStock = {"No tenemos stock!", "Se los acabaron ;c", "Ya no hay en existencia"},
        noMoney = {"No hay dinero...", "Ando corto de efectivo ;c", "No me alcanza ahora"},
        cannotBuy = {"No puedo comprar eso", "No me deja ese item", "No lo puedo comprar"},
        bought = {"Listo, ya lo tengo", "Comprado, en un seg te lo mando", "Ya lo compre, espera"},
        sent = {"Te mande el trade", "Ahi va el trade", "Trade enviado, acepta"},
        accepted = {"Gracias por la compra!", "Listo, disfruta"},
        rejected = {"Rechazaste el trade :c", "No aceptaste..."},
        timeout = {"Te tardaste, lo guarde", "No respondiste, next"},
        escalation = {"Ya te dije que no se puede", "Por favor, ya no preguntes"},
    }

    local on, started = false, nil
    local queue, current, lastTradeAt = {}, nil, 0
    local recent, buyFails, failures, escAt = {}, {}, {}, {}
    local S = { sales = 0, revenue = 0, spent = 0, failed = 0 }
    local known = {}
    local sw, logf

    local function log(t) if logf then logf(t) end end
    local function clean(text)
        if type(text) ~= "string" then return "" end
        return (text:gsub("<.->", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    local function strip(s)
        return (s:gsub("^an%s+", ""):gsub("^a%s+", ""):gsub("^the%s+", ""):gsub("^el%s+", ""):gsub("^la%s+", ""):gsub("^los%s+", ""):gsub("^las%s+", ""))
    end
    local function resolvePlayer(name)
        if type(name) ~= "string" or name == "" then return nil end
        local low = name:lower()
        for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
            if p.Name:lower() == low or p.DisplayName:lower() == low then return p end
        end
        for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
            if p.Name:lower():find(low, 1, true) or p.DisplayName:lower():find(low, 1, true) then return p end
        end
        return nil
    end
    local function refreshKnown()
        table.clear(known)
        for _, c in ipairs({pl:FindFirstChild("Stored"), pl:FindFirstChild("Backpack"), pl.Character}) do
            if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") then known[t.Name] = true end end end
        end
    end
    local function matchKnown(name)
        name = strip(clean(name))
        if known[name] then return name end
        local nl = name:lower()
        for k in pairs(known) do if k:lower() == nl then return k end end
        for k in pairs(known) do if nl:find(k:lower(), 1, true) or k:lower():find(nl, 1, true) then return k end end
        return nil
    end
    local ASK = {
        "([%w_]+)%s+quiere%s+(.-)%s*$", "([%w_]+)%s+wants%s+to%s+buy%s+(.-)%s*$", "([%w_]+)%s+is%s+looking%s+to%s+buy%s+(.-)%s*$",
        "([%w_]+)%s+is%s+asking%s+for%s+(.-)%s*$", "([%w_]+)%s+asked%s+to%s+buy%s+(.-)%s*$", "([%w_]+)%s+is%s+buying%s+(.-)%s*$", "([%w_]+)%s+wants%s+(.-)%s*$",
    }
    local function parseAsk(text)
        local c = clean(text)
        for _, pat in ipairs(ASK) do
            local p, i = c:match(pat)
            if p and i and #p > 1 and #i > 1 then
                i = clean(i):gsub("%s+for%s+.*$", ""):gsub("%s*%([^%)]*%)%s*$", ""):gsub("%s*%$?%d+%s*$", "")
                return clean(p), clean(i)
            end
        end
        return nil
    end

    local function tradeable(tool)
        local st = tool:FindFirstChild("Stats")
        local sellable = st and st:FindFirstChild("Sellable")
        if sellable and sellable:IsA("ValueBase") and sellable.Value ~= true then return false end
        if tool:GetAttribute("NoTrade") == true or tool:GetAttribute("Storable") ~= nil or tool:GetAttribute("RobuxItem") ~= nil or tool:GetAttribute("CarryOnly") == true then return false end
        return true
    end
    local function allTools(name)
        local out = {}
        for _, pair in ipairs({{pl.Character, "character"}, {pl:FindFirstChild("Backpack"), "backpack"}, {pl:FindFirstChild("Stored"), "stored"}}) do
            if pair[1] then for _, c in ipairs(pair[1]:GetChildren()) do
                if c:IsA("Tool") and c.Name == name then out[#out+1] = {tool = c, where = pair[2]} end
            end end
        end
        return out
    end
    local function findTradeable(name)
        local all = allTools(name)
        for _, loc in ipairs({"stored", "backpack", "character"}) do
            for _, e in ipairs(all) do
                if e.where == loc and tradeable(e.tool) then return e.tool, e.where end
            end
        end
        return nil
    end
    local function tryUnstore(name)
        local stored = pl:FindFirstChild("Stored")
        local tool = stored and stored:FindFirstChild(name)
        if not (Unstore and tool) then return false end
        for _, fn in ipairs({
            function() Unstore:FireServer(tool) end, function() Unstore:FireServer(name) end,
            function() Unstore:FireServer(tool, "Take") end, function() Unstore:FireServer("Take", tool) end,
            function() Unstore:FireServer(name, tool) end,
        }) do
            pcall(fn)
            task.wait(.15)
            local bp, ch = pl:FindFirstChild("Backpack"), pl.Character
            if (bp and bp:FindFirstChild(name)) or (ch and ch:FindFirstChild(name)) then return true end
        end
        return false
    end
    local function basePrice(name)
        for _, e in ipairs(allTools(name)) do
            local st = e.tool:FindFirstChild("Stats")
            local pr = st and st:FindFirstChild("Price")
            if pr and pr:IsA("ValueBase") then return pr.Value end
        end
        return nil
    end
    local function storeBack(tool)
        if not (tool and tool.Parent) then return end
        if pl.Character and tool.Parent == pl.Character then
            local h = pl.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:UnequipTools() end) end
            task.wait(.1)
        end
        if Store then pcall(function() Store:FireServer(tool) end) end
    end
    local function dosh()
        local ls = pl:FindFirstChild("leaderstats")
        local d = ls and ls:FindFirstChild("Dosh")
        return d and d.Value or -1
    end

    -- compra: si el Dosh baja, se compro. Devuelve tool o (nil, motivo)
    local function autoBuy(name)
        if not BuyTeamShopItem then return nil, "cannotBuy" end
        if os.clock() - (buyFails[name] or 0) < T.buyCooldown then return nil, "cannotBuy" end
        local before = dosh()
        if before < 20 then buyFails[name] = os.clock() return nil, "noMoney" end
        pcall(function() BuyTeamShopItem:FireServer(name) end)
        task.wait(T.buyWait)
        local spent = before - dosh()
        if spent <= 0 then
            buyFails[name] = os.clock()
            log("compra fallida: " .. name)
            return nil, before < 50 and "noMoney" or "noStock"
        end
        S.spent += spent
        log("compra ok: " .. name .. " -" .. spent)
        task.wait(.4)
        local tool = findTradeable(name)
        if not tool then buyFails[name] = os.clock() return nil, "cannotBuy" end
        return tool, nil, spent
    end

    local function pick(cat) local l = MSG[cat] return l and l[math.random(#l)] end
    local function say(msg)
        if not (msg and SL.chat) then return end
        pcall(function()
            local ch = game:GetService("TextChatService").TextChannels:FindFirstChild("RBXGeneral")
            if ch then ch:SendAsync(msg) end
        end)
    end
    local function failMsg(pname, item, cat)
        local key = pname .. "|" .. item
        local n = (failures[key] or 0) + 1
        failures[key] = n
        if n >= 3 then
            if os.clock() - (escAt[key] or 0) < 30 then return end
            escAt[key] = os.clock()
            say(pick("escalation"))
        else
            say(pick(cat))
        end
    end

    local function process(req)
        local player = resolvePlayer(req.player)
        if not player then return end
        local item = req.item
        local tool, where = findTradeable(item)
        local boughtCost = 0
        local wasBought = false
        if not tool then
            local bt, why, spent = autoBuy(item)
            if not bt then failMsg(player.Name, item, why or "cannotBuy") return end
            tool, where, wasBought, boughtCost = bt, "backpack", true, spent or 0
            local _, w2 = findTradeable(item)
            where = w2 or where
        end
        if where == "stored" then
            if not tryUnstore(item) then S.failed += 1 return end
            tool = nil
            for _, e in ipairs(allTools(item)) do
                if (e.where == "backpack" or e.where == "character") and tradeable(e.tool) then tool = e.tool break end
            end
            if not tool then S.failed += 1 return end
        end
        local base = basePrice(item)
        if not base then return end
        local price = math.max(math.floor(base + base * (SL.markup / 100)), base)
        local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
        if h and tool.Parent == pl:FindFirstChild("Backpack") then
            pcall(function() h:EquipTool(tool) end)
            task.wait(.15)
            tool = pl.Character and pl.Character:FindFirstChild(item) or tool
        end
        local cur = { player = player, item = item, tool = tool, price = price, cost = wasBought and boughtCost or 0 }
        current = cur
        if not (SendTradeRequest and pcall(function() SendTradeRequest:FireServer(player, tool, price) end)) then
            storeBack(tool) current = nil S.failed += 1 return
        end
        log(string.format("trade enviado a %s: %s", player.Name, item))
        say(pick(wasBought and "bought" or "sent"))
        local deadline = os.clock() + T.tradeTimeout
        while current == cur and os.clock() < deadline do task.wait(.2) end
        if current == cur then
            if tool and tool.Parent and tradeable(tool) then storeBack(tool) end
            current = nil
            S.failed += 1
            failMsg(player.Name, item, "timeout")
        end
    end

    local ACC = {"ha%s+aceptado%s+tu%s+intercambio", "accepted%s+your%s+trade", "trade%s+accepted", "intercambio%s+aceptado", "has%s+accepted"}
    local REJ = {"rechazado%s+tu%s+intercambio", "rejected%s+your%s+trade", "trade%s+rejected", "intercambio%s+rechazado", "ha%s+cancelado", "trade%s+cancelled", "trade%s+expired", "declined", "denied",
        "can't%s+be%s+traded", "cannot%s+be%s+traded", "no%s+se%s+puede%s+intercambiar"}
    local function outcome(text)
        local cur = current
        if not cur then return end
        local low = clean(text):lower()
        for _, p in ipairs(ACC) do
            if low:find(p) then
                S.sales += 1
                S.revenue += cur.price
                current = nil
                failures[cur.player.Name .. "|" .. cur.item] = nil
                say(pick("accepted"))
                return
            end
        end
        for _, p in ipairs(REJ) do
            if low:find(p) then
                if cur.tool and cur.tool.Parent and tradeable(cur.tool) then storeBack(cur.tool) end
                current = nil
                S.failed += 1
                failMsg(cur.player.Name, cur.item, "rejected")
                return
            end
        end
    end
    local function handle(text)
        if not on or type(text) ~= "string" then return end
        local c = clean(text)
        if #c < 5 then return end
        if current then outcome(c) end
        local pname, iname = parseAsk(c)
        if not (pname and iname) then return end
        refreshKnown()
        iname = strip(clean(iname))
        iname = matchKnown(iname) or iname
        local player = resolvePlayer(pname)
        if not player or player == pl then return end
        local key = player.Name .. "|" .. iname
        if os.clock() - (recent[key] or 0) < T.dedup then return end
        recent[key] = os.clock()
        if #queue >= T.maxQueue then return end
        log(string.format("pedido: %s quiere %s", player.Name, iname))
        queue[#queue + 1] = { player = player.Name, item = iname, at = os.clock() }
    end

    if Notification and Notification:IsA("RemoteEvent") then
        bind(Notification.OnClientEvent, function(t) handle(t) end)
    end
    local pg = pl:FindFirstChild("PlayerGui")
    if pg then
        bind(pg.DescendantAdded, function(d)
            if not (d:IsA("TextLabel") or d:IsA("TextButton")) then return end
            task.defer(function() handle(d.Text) end)
            d:GetPropertyChangedSignal("Text"):Connect(function() handle(d.Text) end) -- muere con el label
        end)
    end

    task.spawn(function()
        while alive() do
            task.wait(.3)
            if on and not current and #queue > 0 and os.clock() - lastTradeAt >= T.cooldown then
                local req = table.remove(queue, 1)
                if os.clock() - req.at <= T.queueExpiry then
                    lastTradeAt = os.clock()
                    local ok, err = pcall(process, req)
                    if not ok then log("error: " .. tostring(err)) end
                end
            end
        end
    end)

    local function setOn(v)
        if v == on then return end
        on = v
        if v then started = os.clock() S.sales, S.revenue, S.spent, S.failed = 0, 0, 0, 0 queue = {} end
        if PIA.syncModule then PIA.syncModule("sale") end
    end

    local win = makeWindow("sale", "VENTA INTELIGENTE", 340, 520)
    local body = win.body
    local r = rows(body)
    sw = switchRow(r, "Venta inteligente", "Cuando te pidan algo, lo compra si hace falta y te manda el trade", false, function(v) setOn(v) end)
    switchRow(r, "Responder en el chat", nil, SL.chat, function(v) SL.chat = v saveCfg() end)
    local r2 = rows(body)
    local c1 = makeWideRow(r2, "Porcentaje de ganancia (%)", nil, 32)
    Slider(c1, 0, 100, 1, SL.markup, function(v) return string.format("%d%%", v) end, function(v) SL.markup = math.floor(v + .5) end, saveCfg)
    local c = card(body, "a")
    local l1 = label(c, "Ventas: 0", 13, F.bold, 0, {LayoutOrder = 1})
    local l2 = label(c, "Ingresos: 0", 12, F.reg, .1, {LayoutOrder = 2})
    local l3 = label(c, "Gastado en compras: 0", 12, F.reg, .1, {LayoutOrder = 3})
    local l4 = label(c, "Ganancia: 0", 13, F.bold, 0, {LayoutOrder = 4})
    local l5 = label(c, "Activo: --", 12, F.reg, .1, {LayoutOrder = 5})
    local l6 = label(c, "En espera: 0", 12, F.reg, .1, {LayoutOrder = 6})
    logf = makeLog(body)
    local function fmt(n) return tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") end
    task.spawn(function()
        while alive() do
            task.wait(.5)
            l1.Text = "Ventas: " .. S.sales
            l2.Text = "Ingresos: " .. fmt(S.revenue)
            l3.Text = "Gastado en compras: " .. fmt(S.spent)
            l4.Text = "Ganancia: " .. fmt(S.revenue - S.spent)
            l6.Text = "En espera: " .. #queue
            if on and started then
                local el = math.floor(os.clock() - started)
                l5.Text = string.format("Activo: %02d:%02d:%02d", el // 3600, el % 3600 // 60, el % 60)
            end
        end
    end)

    PIA.registerModule{
        id = "sale", group = "Autofarm", title = "Venta inteligente", desc = "Compra y vende lo que te pidan, con tu porcentaje",
        set = function(x) if x then win.open() else win.close() end end,
        isOpen = win.isOpen,
        get = function() return on end,
        enable = function(v) setOn(v) sw.set(v) end,
        destroy = function() on = false end,
    }
end)()
-- ===== DINERO DE IMPRESORAS: memoria + estimacion (como tu Money ESP v4), total para el Autofarm y ESP opcional =====
;(function()
    local function alive() return genv.PIA == PIA end
    local root = (gethui and gethui()) or game:GetService("CoreGui")
    local gui = Instance.new("Folder")
    gui.Name = "PIA_Money"
    gui.Parent = root
    local anchors = Instance.new("Folder") -- partes locales invisibles: el ESP sigue vivo aunque el juego descargue la impresora
    anchors.Name = "PIA_MoneyAnchors"
    anchors.Parent = workspace

    local esp = type(CFG.farm) == "table" and CFG.farm.esp == true
    local byKey, order = {}, {}
    local gRate = nil
    local totalV, totalN = 0, 0

    local function nowT()
        local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
        return (ok and t) or os.time()
    end
    local function parseMoney(txt)
        if type(txt) ~= "string" then return nil end
        local mult = 1
        local low = txt:lower()
        if low:find("k") then mult = 1000 elseif low:find("m") then mult = 1000000 end
        local n = tonumber((txt:gsub("[^%d%.]", "")))
        return n and n * mult or nil
    end
    local function partOf(m) return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true) end
    local function earnLabel(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("TextLabel") then
                local n = d.Name:lower()
                if n:find("earn") or n:find("money") or n:find("cash") or tostring(d.Text):find("£") then return d end
            end
        end
        return nil
    end
    local function isMine(m)
        return m:GetAttribute("OwnerId") == pl.UserId or m.Name:find(pl.Name .. "'s", 1, true) ~= nil or m:GetAttribute("Owner") == pl.Name
    end
    local function fmt(n) return tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") end
    local function keyOf(pos) return string.format("%.0f,%.0f,%.0f", pos.X, pos.Y, pos.Z) end

    local function dropVisual(e)
        if e.bb then pcall(function() e.bb:Destroy() end) e.bb, e.lbl = nil, nil end
        if e.anchor then pcall(function() e.anchor:Destroy() end) e.anchor = nil end
    end
    local function ensureVisual(e)
        if e.bb and e.bb.Parent then return end
        local a = Instance.new("Part")
        a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.Transparency = true, false, false, false, 1
        a.Size = Vector3.new(.2, .2, .2)
        a.CFrame = CFrame.new(e.pos)
        a.Parent = anchors
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.fromOffset(170, 46)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 100000
        bb.Adornee = a
        bb.Parent = gui
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = Color3.fromRGB(120, 255, 120)
        lbl.TextStrokeTransparency = .25
        lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
        lbl.TextScaled = true
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = bb
        e.anchor, e.bb, e.lbl = a, bb, lbl
    end

    local function scan()
        local f = workspace:FindFirstChild("Laptops")
        local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        local mp = hrp and hrp.Position or Vector3.zero
        local live = {}
        if f then
            for _, m in ipairs(f:GetChildren()) do
                if m:IsA("Model") and isMine(m) then
                    pcall(function()
                        local part = partOf(m)
                        if not part then return end
                        local k = keyOf(part.Position)
                        local e = byKey[k]
                        if not e then
                            e = { pos = part.Position, rate = nil, lastVal = nil }
                            byKey[k] = e
                            order[#order + 1] = e
                        end
                        live[e] = true
                        e.model, e.pos = m, part.Position
                        local b, ba = m:GetAttribute("Base"), m:GetAttribute("BaseAt")
                        if type(b) == "number" then e.base = b end
                        if type(ba) == "number" then e.baseAt = ba end
                        local lb = earnLabel(m)
                        local v = lb and parseMoney(lb.Text)
                        e.v = v
                        if v then
                            -- calibra solo si el contador se movio: una pantalla congelada (lejos) no enseña nada
                            if e.prevLive and v ~= e.prevLive and e.base and e.baseAt then
                                local el = nowT() - e.baseAt
                                if el > 10 and v > e.base then
                                    local r = (v - e.base) / el
                                    if r > 0 and r < 1000 then e.rate = e.rate and (e.rate * .7 + r * .3) or r end
                                end
                            end
                            e.prevLive = v
                            e.lastVal = v
                        end
                    end)
                end
            end
        end
        local rs = {}
        for _, e in ipairs(order) do if e.rate then rs[#rs + 1] = e.rate end end
        if #rs > 0 then table.sort(rs) gRate = rs[math.ceil(#rs / 2)] end
        -- las que el juego descargo se conservan con su ultima base (estimado); si ya estan cerca y no existen, se borran
        for i = #order, 1, -1 do
            local e = order[i]
            if not live[e] then
                e.model, e.v = nil, nil
                if (e.pos - mp).Magnitude < 120 then
                    dropVisual(e)
                    byKey[keyOf(e.pos)] = nil
                    table.remove(order, i)
                end
            end
        end
        local sum, n = 0, 0
        for _, e in ipairs(order) do
            -- Base + (ahora - BaseAt) * tasa: los atributos se replican siempre, la pantalla no (se congela lejos)
            local val, tag
            local r = e.rate or gRate
            if e.base and e.baseAt and r then
                val, tag = e.base + (nowT() - e.baseAt) * r, e.model and "" or " (est.)"
            elseif e.v then
                val, tag = e.v, " (sin tasa)"
            elseif e.lastVal then
                val, tag = e.lastVal, " (ultimo, sin tasa)"
            end
            if val then sum += val n += 1 end
            if esp then
                ensureVisual(e)
                e.lbl.Text = string.format("£%s%s\n%.0f studs", val and fmt(val) or "?", tag or "", (e.pos - mp).Magnitude)
            elseif e.bb then
                dropVisual(e)
            end
        end
        totalV, totalN = sum, n
    end

    task.spawn(function()
        while alive() do
            task.wait(.4)
            pcall(scan)
        end
        for _, e in ipairs(order) do dropVisual(e) end
        pcall(function() gui:Destroy() anchors:Destroy() end)
    end)

    PIA.money = {
        setEsp = function(v)
            esp = v == true
            if type(CFG.farm) ~= "table" then CFG.farm = {} end
            CFG.farm.esp = esp
            saveCfg()
        end,
        esp = function() return esp end,
        total = function() return totalV, totalN end,
    }
end)()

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
