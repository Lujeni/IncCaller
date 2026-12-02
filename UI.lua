-- IncCaller - interface : une ligne par base, 5 boutons sécurisés par ligne
--   [icône] BASE  | INC | 2 | 3+ | URGENT | SAFE |
-- Les boutons sont des "SecureActionButton" qui jouent une macro "/i ..." :
-- c'est le jeu qui envoie le message, donc Blizzard ne le bloque pas en BG.
-- Contrepartie : la fenêtre ne peut pas s'ouvrir / se fermer / bouger en combat.
local ADDON, ns = ...

local MAX_ROWS = 5
local ROW_H = 32
local LABEL_W = 70
local KINDS = {
  { kind = "inc1",   w = 38, label = function() return ns:T("menuInc") end },
  { kind = "inc2",   w = 24, label = function() return "2" end },
  { kind = "inc3",   w = 28, label = function() return "3+" end },
  { kind = "urgent", w = 56, label = function() return ns:T("menuUrg") end },
  { kind = "clear",  w = 44, label = function() return ns:T("menuOk") end },
}
local COLORS = {
  none   = { 0.12, 0.12, 0.15 },
  inc1   = { 0.85, 0.45, 0.05 },
  inc2   = { 0.85, 0.25, 0.05 },
  inc3   = { 0.80, 0.05, 0.05 },
  urgent = { 0.80, 0.00, 0.60 },
  clear  = { 0.10, 0.55, 0.15 },
}
local SHORT = { inc1 = "INC", inc2 = "INC 2", inc3 = "INC 3+", urgent = "URGENT", clear = "SAFE" }
local STATE_TTL = 45

local BACKDROP = {
  bgFile = "Interface\\Buttons\\WHITE8x8",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = false, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 },
}

local main, minimapBtn
local rows = {}
local flagRow

local function ItemIcon(itemID)
  if not itemID then return end
  local tex = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(itemID)
  if not tex and GetItemIcon then tex = GetItemIcon(itemID) end
  return tex
end

local function Tooltip(widget, getText)
  widget:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(getText(), 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:HookScript("OnLeave", GameTooltip_Hide)
end

local function Box(frame, color)
  frame:SetBackdrop(BACKDROP)
  frame:SetBackdropColor(unpack(color))
  frame:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)
end

-- bouton sécurisé : joue la macro stockée dans l'attribut "macrotext"
local function SecureBtn(parent, w, color, onClick)
  local b = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate,BackdropTemplate")
  b:SetSize(w, 24)
  Box(b, color)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b:SetAttribute("type", "macro")
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  b.text:SetPoint("CENTER")
  b.text:SetTextColor(1, 1, 1)
  if onClick then
    -- simple post-hook (pas sécurisé) pour colorer la ligne, une seule fois par clic
    b:HookScript("OnClick", function(_, _, down)
      if down == nil or down == GetCVarBool("ActionButtonUseKeyDown") then onClick() end
    end)
  end
  return b
end

---------------------------------------------------------------------------
-- Lignes
---------------------------------------------------------------------------
local function BuildRow(i)
  local r = CreateFrame("Frame", nil, main, "BackdropTemplate")
  r:SetSize(10, ROW_H)
  r:SetPoint("TOPLEFT", main, "TOPLEFT", 6, -26 - (i - 1) * (ROW_H + 2))
  r:SetPoint("RIGHT", main, "RIGHT", -6, 0)
  Box(r, COLORS.none)

  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(24, 24)
  r.icon:SetPoint("LEFT", 4, 0)
  r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

  r.label = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.label:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 5, 1)
  r.label:SetWidth(LABEL_W); r.label:SetJustifyH("LEFT")
  r.status = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.status:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 5, -1)

  -- zone survolable pour l'infobulle (nom complet)
  local hover = CreateFrame("Frame", nil, r)
  hover:SetPoint("TOPLEFT", r.icon, "TOPLEFT")
  hover:SetSize(24 + 5 + LABEL_W, 24)
  hover:EnableMouse(true)
  Tooltip(hover, function() return r.node and (ns:FullLabel(r.node) .. "\n" .. ns:UIT("tipNode")) or "" end)

  r.buttons = {}
  local x = 4 + 24 + 5 + LABEL_W
  for _, k in ipairs(KINDS) do
    local b = SecureBtn(r, k.w, COLORS[k.kind], function() if r.node then ns:Mark(r.node.key, k.kind) end end)
    b:SetPoint("LEFT", r, "LEFT", x, 0)
    b.def = k
    r.buttons[#r.buttons + 1] = b
    x = x + k.w + 2
  end
  r.width = x + 4
  return r
end

local function BuildFlagRow()
  local r = CreateFrame("Frame", nil, main, "BackdropTemplate")
  r:SetSize(10, ROW_H)
  r:SetPoint("RIGHT", main, "RIGHT", -6, 0)
  Box(r, { 0.35, 0.30, 0.05 })
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(24, 24)
  r.icon:SetPoint("LEFT", 4, 0)
  r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  r.label = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.label:SetPoint("LEFT", r.icon, "RIGHT", 5, 0)
  r.us = SecureBtn(r, 80, COLORS.clear)
  r.us:SetPoint("LEFT", r, "LEFT", 4 + 24 + 5 + LABEL_W, 0)
  r.them = SecureBtn(r, 80, COLORS.inc3)
  r.them:SetPoint("LEFT", r.us, "RIGHT", 2, 0)
  return r
end

---------------------------------------------------------------------------
-- Application du BG courant (hors combat uniquement)
---------------------------------------------------------------------------
function ns:ApplyBG()
  if not main then return end
  local id = self.currentID
  local bg = id and self.BGS[id]
  if not bg then main:Hide(); return end

  main.title:SetText("|cffff4040IncCaller|r  " .. bg.title[self.db.lang])
  main.langBtn.text:SetText(self.db.lang == "fr" and "FR" or "EN")

  local n = 0
  for i = 1, MAX_ROWS do
    local r, node = rows[i], bg.nodes[i]
    r.node = node
    if node then
      n = i
      local tex = ItemIcon(node.iconItem)
      r.icon:SetTexture(tex); r.icon:SetShown(tex ~= nil)
      r.label:SetText(self:Label(node))
      for _, b in ipairs(r.buttons) do
        b.text:SetText(b.def.label())
        b:SetAttribute("macrotext", self:Macro(self:Message(node, b.def.kind)))
      end
      r:Show()
    else
      r:Hide()
    end
  end

  local h = 26 + n * (ROW_H + 2)
  if bg.flag then
    flagRow:ClearAllPoints()
    flagRow:SetPoint("TOPLEFT", main, "TOPLEFT", 6, -h)
    flagRow:SetPoint("RIGHT", main, "RIGHT", -6, 0)
    local tex = ItemIcon(bg.flag.iconItem)
    flagRow.icon:SetTexture(tex); flagRow.icon:SetShown(tex ~= nil)
    flagRow.label:SetText(self:T("flagBtn"))
    flagRow.us.text:SetText(self:T("flagUsBtn"))
    flagRow.them.text:SetText(self:T("flagThemBtn"))
    flagRow.us:SetAttribute("macrotext", self:Macro(self:FlagMessage(true)))
    flagRow.them:SetAttribute("macrotext", self:Macro(self:FlagMessage(false)))
    flagRow:Show()
    h = h + ROW_H + 2
  else
    flagRow:Hide()
  end
  main:SetHeight(h + 4)

  if not self.db.hidden then main:Show() end
  self:RefreshUI()
end

---------------------------------------------------------------------------
-- Couleurs / chronos (pas protégé, marche en combat)
---------------------------------------------------------------------------
function ns:RefreshUI()
  if not main or not main:IsShown() then return end
  local now = GetTime()
  for _, r in ipairs(rows) do
    if r.node then
      local st = self.state[r.node.key]
      if st and now - st.t > STATE_TTL then self.state[r.node.key] = nil; st = nil end
      if st then
        r:SetBackdropColor(unpack(COLORS[st.kind] or COLORS.none))
        r.status:SetText(("%s %ds"):format(SHORT[st.kind] or "", now - st.t))
      else
        r:SetBackdropColor(unpack(COLORS.none))
        r.status:SetText("")
      end
    end
  end
end

---------------------------------------------------------------------------
-- Affichage
---------------------------------------------------------------------------
function ns:TogglePanel()
  self:Safely("toggle", function()
    if main:IsShown() then
      main:Hide(); ns.db.hidden = true
    else
      ns.db.hidden = false
      if ns.currentID then ns:ApplyBG() else ns:Print(ns:UIT("notInBG")) end
    end
  end)
end

function ns:ApplyScale() main:SetScale(self.db.scale or 1) end

function ns:RestorePos()
  main:ClearAllPoints()
  local pos = self.db.pos
  if pos then main:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
  else main:SetPoint("RIGHT", UIParent, "RIGHT", -220, 60) end
end

---------------------------------------------------------------------------
-- Bouton minimap
---------------------------------------------------------------------------
local function MinimapPos()
  local a = math.rad(ns.db.minimap.angle or 200)
  minimapBtn:ClearAllPoints()
  minimapBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

function ns:UpdateMinimapButton()
  if self.db.minimap.hide then minimapBtn:Hide() else minimapBtn:Show(); MinimapPos() end
end

local function BuildMinimapButton()
  minimapBtn = CreateFrame("Button", "IncCallerMinimapButton", Minimap)
  minimapBtn:SetSize(31, 31)
  minimapBtn:SetFrameStrata("MEDIUM")
  minimapBtn:SetFrameLevel(8)
  local icon = minimapBtn:CreateTexture(nil, "BACKGROUND")
  icon:SetTexture(ItemIcon(25) or 134400)
  icon:SetSize(20, 20)
  icon:SetPoint("CENTER")
  local border = minimapBtn:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
  minimapBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  minimapBtn:RegisterForDrag("LeftButton")
  minimapBtn:SetScript("OnClick", function() ns:TogglePanel() end)
  minimapBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local s = Minimap:GetEffectiveScale()
      ns.db.minimap.angle = math.deg(math.atan2(cy / s - my, cx / s - mx))
      MinimapPos()
    end)
  end)
  minimapBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  Tooltip(minimapBtn, function() return ns:UIT("tipMini") end)
  ns:UpdateMinimapButton()
end

---------------------------------------------------------------------------
-- Construction (au chargement, hors combat)
---------------------------------------------------------------------------
function ns:BuildUI()
  main = CreateFrame("Frame", "IncCallerFrame", UIParent, "BackdropTemplate")
  Box(main, { 0.03, 0.06, 0.10, 0.88 })
  main:SetMovable(true)
  main:EnableMouse(true)
  main:SetClampedToScreen(true)
  main:RegisterForDrag("LeftButton")
  main:SetScript("OnDragStart", function(fr)
    if not ns.db.locked and not InCombatLockdown() then fr:StartMoving() end
  end)
  main:SetScript("OnDragStop", function(fr)
    fr:StopMovingOrSizing()
    local p1, _, p2, x, y = fr:GetPoint()
    ns.db.pos = { p1, p2, x, y }
  end)

  main.title = main:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  main.title:SetPoint("TOPLEFT", 10, -8)

  local close = CreateFrame("Button", nil, main, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)
  close:SetScale(0.8)
  close:SetScript("OnClick", function() ns:TogglePanel() end)

  local langBtn = CreateFrame("Button", nil, main, "BackdropTemplate")
  langBtn:SetSize(30, 18)
  Box(langBtn, COLORS.none)
  langBtn.text = langBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  langBtn.text:SetPoint("CENTER")
  langBtn:SetPoint("RIGHT", close, "LEFT", -2, 0)
  langBtn:SetScript("OnClick", function() ns:SetLang(ns.db.lang == "en" and "fr" or "en") end)
  Tooltip(langBtn, function()
    return ns.db.lang == "fr" and "Langue des annonces : Français\nClic : passer en anglais"
                              or "Call language: English\nClick: switch to French"
  end)
  main.langBtn = langBtn

  for i = 1, MAX_ROWS do rows[i] = BuildRow(i) end
  flagRow = BuildFlagRow()
  main:SetWidth(rows[1].width + 12)
  main:SetHeight(26 + MAX_ROWS * (ROW_H + 2) + 4)

  local acc = 0
  main:SetScript("OnUpdate", function(_, e)
    acc = acc + e
    if acc > 0.5 then acc = 0; ns:RefreshUI() end
  end)

  self:ApplyScale()
  self:RestorePos()
  main:Hide()
  BuildMinimapButton()
end
