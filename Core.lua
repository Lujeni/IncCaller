-- IncCaller - logique : détection du BG, construction des messages, écoute du chat
--
-- En match PvP, Blizzard bloque tout message envoyé par du code d'addon, même via la
-- barre de chat. Les annonces passent donc par des boutons sécurisés (macro "/i ...")
-- cliqués par le joueur : c'est le jeu qui envoie, pas l'addon.
local ADDON, ns = ...

local defaults = {
  lang = "en",         -- langue des annonces : "en" (défaut) ou "fr"
  abbr = true,         -- abréviations anglaises : ST, GM, BS, LM, FARM
  icons = true,        -- {rt8} autour des annonces
  tag = true,          -- préfixe "[IncCaller]" devant chaque annonce
  raidWarning = false, -- annoncer en /rw (chef ou assistant seulement)
  scale = 1,
  locked = false,
  listen = true,       -- colorer les bases quand les autres annoncent (hors instance)
  minimap = { angle = 200, hide = false },
}

ns.state = {}

local function isSecret(v) return issecretvalue and issecretvalue(v) end

function ns:Print(msg) print("|cffff4040IncCaller|r: " .. tostring(msg)) end
function ns:T(key) local t = ns.L[ns.db.lang] or ns.L.en; return t[key] or key end
function ns:UIT(key) -- textes d'aide : langue du client
  local t = ns.L[GetLocale() == "frFR" and "fr" or "en"]; return t[key] or key
end

-- nom court utilisé dans les annonces et sur la fenêtre
function ns:Label(node)
  if ns.db.lang == "en" and ns.db.abbr and node.abbr then return node.abbr end
  return node[ns.db.lang] or node.en
end
-- nom complet (infobulle)
function ns:FullLabel(node) return node[ns.db.lang] or node.en end

---------------------------------------------------------------------------
-- Actions qui touchent aux boutons sécurisés : impossibles en combat,
-- on les repousse à la sortie du combat.
---------------------------------------------------------------------------
local pending = {}
function ns:Safely(key, fn)
  if InCombatLockdown() then
    if not pending[key] then self:Print(self:UIT("afterCombat")) end
    pending[key] = fn
    return
  end
  fn()
end

local function flushPending()
  for k, fn in pairs(pending) do pending[k] = nil; fn() end
end

function ns:SetLang(lang)
  ns.db.lang = lang
  ns:Safely("labels", function() ns:ApplyBG() end)
  ns:Print(lang == "fr" and "Langue des annonces : Français" or "Call language: English")
end

---------------------------------------------------------------------------
-- Messages
---------------------------------------------------------------------------
-- kind = "inc1" | "inc2" | "inc3" | "urgent" | "clear"
local ICONS = { inc1 = "{rt8}", inc2 = "{rt8}", inc3 = "{rt8}", urgent = "{rt7}{rt8}", clear = "{rt4}" }

local function decorate(msg, icon)
  if ns.db.icons and icon then msg = icon .. " " .. msg .. " " .. icon end
  if ns.db.tag then msg = "[IncCaller] " .. msg end
  return msg
end

function ns:Message(node, kind)
  return decorate(self:T(kind):format(self:Label(node)), ICONS[kind])
end

function ns:FlagMessage(us)
  return decorate(self:T(us and "flagUs" or "flagThem"), "{rt1}")
end

-- Texte de la macro jouée par le bouton sécurisé
function ns:Macro(text)
  local prefix
  if ns.db.raidWarning then prefix = "/rw "
  elseif IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then prefix = "/i "
  elseif IsInRaid() then prefix = "/raid "
  elseif IsInGroup() then prefix = "/p " end
  if prefix then return prefix .. text end
  -- hors groupe (test) : simple affichage local
  return "/run print([[|cffff4040IncCaller|r (test): " .. text .. "]])"
end

function ns:Mark(key, kind)
  self.state[key] = { kind = kind, t = GetTime() }
  if self.RefreshUI then self:RefreshUI() end
end

---------------------------------------------------------------------------
-- Détection du BG
---------------------------------------------------------------------------
function ns:DetectBG()
  if self.forced then return self.BGS[self.forced], self.forced end
  local name, itype, _, _, _, _, _, instID = GetInstanceInfo()
  if itype ~= "pvp" then return end
  if isSecret(name) then name = "" end
  local lname = (name or ""):lower()
  for id, bg in pairs(self.BGS) do
    if bg.mapIDs[instID] then return bg, id end
    for _, w in ipairs(bg.match) do
      if lname:find(w, 1, true) then return bg, id end
    end
  end
  self:Print(self:UIT("unknownBG"):format(tostring(name), tostring(instID)))
end

function ns:UpdateZone()
  local bg, id = self:DetectBG()
  if id ~= self.currentID then wipe(self.state) end
  self.current, self.currentID = bg, id
  self:Safely("zone", function() ns:ApplyBG() end)
end

---------------------------------------------------------------------------
-- Écoute des annonces des autres joueurs.
-- En instance, Blizzard cache le contenu du chat aux addons : ne marche que dehors.
---------------------------------------------------------------------------
local function wordIn(text, w)
  if w:find("[\128-\255]") then return text:find(w, 1, true) ~= nil end
  return text:find("%f[%w]" .. w .. "s?%f[^%w]") ~= nil
end

function ns:OnChat(msg)
  if not ns.db.listen or not self.current then return end
  if type(msg) ~= "string" or isSecret(msg) then return end
  local text = msg:lower()
  local kind
  if text:find("urgent", 1, true) or text:find("help", 1, true) or text:find("aide", 1, true) then kind = "urgent"
  elseif wordIn(text, "inc") then
    if text:find("3%+") or text:find("%f[%d][3-9]%f[%D]") then kind = "inc3"
    elseif text:find("%f[%d]2%f[%D]") then kind = "inc2"
    else kind = "inc1" end
  elseif wordIn(text, "clear") or wordIn(text, "safe") or wordIn(text, "ok") or wordIn(text, "bon") then kind = "clear"
  end
  if not kind then return end
  for _, n in ipairs(self.current.nodes) do
    for _, w in ipairs(n.words) do
      if wordIn(text, w) then self:Mark(n.key, kind) return end
    end
  end
end

---------------------------------------------------------------------------
-- Événements
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED",
                     "GROUP_ROSTER_UPDATE", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
                     "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING",
                     "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER" }) do
  f:RegisterEvent(e)
end

f:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 ~= ADDON then return end
    IncCallerDB = IncCallerDB or {}
    for k, v in pairs(defaults) do if IncCallerDB[k] == nil then IncCallerDB[k] = v end end
    IncCallerDB.mode = nil -- ancienne option, plus utilisée
    ns.db = IncCallerDB
    ns:BuildUI()
  elseif not ns.db then
    return
  elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
    ns:UpdateZone()
  elseif event == "PLAYER_REGEN_ENABLED" then
    flushPending()
  elseif event == "GROUP_ROSTER_UPDATE" then
    -- le canal (/i, /raid, /p) peut changer : on met les macros à jour
    if ns.currentID then ns:Safely("macros", function() ns:ApplyBG() end) end
  else
    pcall(ns.OnChat, ns, arg1)
  end
end)

---------------------------------------------------------------------------
-- Commandes
---------------------------------------------------------------------------
SLASH_INCCALLER1 = "/inc"
SLASH_INCCALLER2 = "/inccaller"
SlashCmdList.INCCALLER = function(input)
  local cmd, arg = (input or ""):lower():match("^(%S*)%s*(.-)$")
  local db = ns.db
  if cmd == "" then ns:TogglePanel()
  elseif cmd == "lock" then db.locked = not db.locked; ns:Print("lock: " .. tostring(db.locked))
  elseif cmd == "lang" then ns:SetLang((arg == "fr" or arg == "en") and arg or (db.lang == "en" and "fr" or "en"))
  elseif cmd == "abbr" then db.abbr = not db.abbr; ns:Safely("labels", function() ns:ApplyBG() end); ns:Print("abbreviations: " .. tostring(db.abbr))
  elseif cmd == "rw" then db.raidWarning = not db.raidWarning; ns:Safely("macros", function() ns:ApplyBG() end); ns:Print("/rw: " .. tostring(db.raidWarning))
  elseif cmd == "icons" then db.icons = not db.icons; ns:Safely("macros", function() ns:ApplyBG() end); ns:Print("icons: " .. tostring(db.icons))
  elseif cmd == "tag" then db.tag = not db.tag; ns:Safely("macros", function() ns:ApplyBG() end); ns:Print("[IncCaller] tag: " .. tostring(db.tag))
  elseif cmd == "listen" then db.listen = not db.listen; ns:Print("listen: " .. tostring(db.listen))
  elseif cmd == "scale" and tonumber(arg) then db.scale = tonumber(arg); ns:Safely("scale", function() ns:ApplyScale() end)
  elseif cmd == "minimap" then db.minimap.hide = not db.minimap.hide; ns:UpdateMinimapButton()
  elseif cmd == "reset" then db.pos = nil; db.scale = 1; ns:Safely("pos", function() ns:ApplyScale(); ns:RestorePos() end)
  elseif cmd == "test" then
    ns.forced = (arg == "ab" and "AB") or (arg == "di" and "DI") or nil
    if ns.forced then db.hidden = false end
    ns:UpdateZone()
  else
    ns:Print("/inc | lock | lang en|fr | abbr | rw | icons | tag | listen | scale 1.2 | minimap | reset | test ab|di|off")
  end
end
