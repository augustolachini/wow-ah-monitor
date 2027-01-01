-- Imitação mínima do cliente 3.3.5a: janelas, eventos e uma Auction House com anúncios reais.
AGORA, OURO = 1000, 34700000
local HORA = HORA0
function time() return math.floor(HORA + AGORA - 1000) end
date = os.date
function GetTime() return AGORA end
function GetMoney() return OURO end
UISpecialFrames, SlashCmdList, LOG, TODOS = {}, {}, {}, {}
ITEM_SOULBOUND = "Soulbound"
function GetRealmName() return "Lordaeron" end
function UnitFactionGroup() return "Alliance" end
function UnitName() return "Teste" end
function PlaySound() end
function CloseAuctionHouse() evento("AUCTION_HOUSE_CLOSED") end
function ReloadUI() RELOAD = (RELOAD or 0) + 1 end
function InCombatLockdown() return COMBATE end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) LOG[#LOG + 1] = m end }

local M = {}; M.__index = M
local function novo(tipo, nome, pai)
  local f = setmetatable({ tipo = tipo, pts = {}, scr = {}, pai = pai, vis = true, fil = {}, ev = {}, nivel = (pai and pai.nivel or 0) + (tipo ~= "Texture" and tipo ~= "FontString" and 1 or 0), ligado = true, txt = "" }, M)
  if pai then pai.fil[#pai.fil + 1] = f end
  if nome then _G[nome] = f end
  TODOS[#TODOS + 1] = f
  return f
end
function CreateFrame(t, n, p) return novo(t, n, p) end
UIParent = novo("Frame"); UIParent.w, UIParent.h = 1365, 768; UIParent.raiz = true
GameTooltip = novo("GameTooltip", nil, UIParent); ItemRefTooltip = novo("GameTooltip", nil, UIParent); GameTooltip.vis = false; ItemRefTooltip.vis = false
AuctionFrame = novo("Frame", "AuctionFrame", UIParent); AuctionFrame.vis = false; AuctionFrame.w, AuctionFrame.h = 832, 447;
AuctionFrameBrowse = novo("Frame", nil, AuctionFrame)
function M:SetPoint(p, rel, rp, x, y)
  assert(type(p) == "string" and (rel == nil or type(rel) == "table") , "SetPoint errado")
  self.pts[p] = { rel or self.pai, rp or p, x or 0, y or 0 }
end
function M:SetAllPoints(o) o = o or self.pai; self.pts = {}; self:SetPoint("TOPLEFT", o, "TOPLEFT", 0, 0); self:SetPoint("BOTTOMRIGHT", o, "BOTTOMRIGHT", 0, 0) end
function M:ClearAllPoints() self.pts = {} end
function M:SetWidth(w) assert(type(w) == "number"); self.w = w end
function M:SetHeight(h) assert(type(h) == "number"); self.h = h end
function M:Show() local a = self.vis; self.vis = true; if not a and self.scr.OnShow then self.scr.OnShow(self) end end
function M:Hide() local a = self.vis; self.vis = false; if a then local function d(f) if f.scr.OnHide then f.scr.OnHide(f) end; for _, c in ipairs(f.fil) do if c.vis then d(c) end end end; d(self) end end
function M:IsShown() return self.vis end
function M:IsVisible() local f = self; while f do if not f.vis then return false end; f = f.pai end; return true end
function M:SetScript(e, f) self.scr[e] = f end
function M:HookScript(e, f) local o = self.scr[e]; self.scr[e] = function(...) if o then o(...) end; f(...) end end
function M:RegisterEvent(e) self.ev[e] = true end
function M:UnregisterEvent(e) self.ev[e] = nil end
function M:CreateTexture(n, cam) local t = novo("Texture", n, self); t.cam = cam or "ARTWORK"; return t end
function M:CreateFontString(n, cam) local t = novo("FontString", n, self); t.cam = cam or "OVERLAY"; return t end
function M:SetTexture(a, g, b, al) if type(a) == "number" then self.tex = nil; self.cor = { a, g, b, al or 1 } else self.tex = a; self.cor = self.cor or { 1, 1, 1, 1 } end end
function M:SetVertexColor(r, g, b, a) assert(r and g and b); self.cor = { r, g, b, a or 1 } end
-- largura de verdade (LARG vem de testar.py); no jogo as letras saem até 16% mais largas que na fonte (medido num print, 01/01/2027)
function M:GetStringWidth() local t=(self.txt or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
  local f=LARG and (LARG[((self.fonte or ''):match('([%w_]+)%.%a+$') or ''):upper()] or LARG.ARIALN) if not f then return #t*(self.tam or 11)*.52 end
  local m=0 for l in (t..'\n'):gmatch('(.-)\n') do local s=0 for c in l:gmatch('[%z\1-\127\194-\244][\128-\191]*') do s=s+(f[c] or .55) end if s>m then m=s end end
  return m*(self.tam or 11)*(f.esc or 1) end
function M:SetTexCoord(a, b, c, d, ...) self.uv = not ... and { a, b, c, d } or nil; self.uv8 = ... and { a, b, c, d, ... } or nil end
function M:SetDrawLayer(c) self.cam = c end
function M:SetFont(f, t) assert(t and f); self.fonte = f; self.tam = t end
function M:SetText(t) assert(t ~= nil or self.tipo == "GameTooltip" or true); local s = t == nil and "" or tostring(t); self.txt = s
  if self.tipo == "EditBox" and self.scr.OnTextChanged then self.scr.OnTextChanged(self) end; if self.tipo == "GameTooltip" then self.dica = { s } end end
function M:SetBackdrop(b) self.bd = b; self.bdc, self.bdb = { 1, 1, 1, 1 }, { 1, 1, 1, 1 } end
function M:SetBackdropColor(r, g, b, a) assert(self.bd, "sem backdrop"); self.bdc = { r, g, b, a or 1 } end
function M:SetBackdropBorderColor(r, g, b, a) assert(self.bd, "sem backdrop"); self.bdb = { r, g, b, a or 1 } end
function M:SetBlendMode(m) self.modo = m end
function M:SetShadowOffset() end
function M:SetShadowColor(_, _, _, a) self.som = a end
unpack = unpack or table.unpack
function M:GetText() return self.txt end
function M:SetTextColor(r, g, b) self.ct = { r, g, b } end
function M:SetJustifyH(j) self.jh = j end
function M:Enable() self.ligado = true end
function M:Disable() self.ligado = false end
function M:IsEnabled() return self.ligado and 1 or 0 end
function M:GetFrameLevel() return self.nivel end
function M:SetFrameLevel(n) self.nivel = n end
function M:AddLine(t) self.dica = self.dica or {}; table.insert(self.dica, t) end
function M:AddDoubleLine(a, b) self:AddLine(a .. " = " .. b) end
function M:NumLines() return 0 end
function M:SetOwner(o) self.dono = o; self.dica = nil; if self.scr.OnTooltipCleared then self.scr.OnTooltipCleared(self) end end
function M:IsOwned(o) return self.dono == o end
function M:ClearLines() self.dica = nil; if self.scr.OnTooltipCleared then self.scr.OnTooltipCleared(self) end end
function M:SetHyperlink(l) if type(l) == "string" and l:find("^spell:%d") then self.dica = { l } return end; assert(type(l) == "string" and l:find("item:%d"), "link ruim: " .. tostring(l)); self.link = l; self.dica = { "ITEM " .. l:match("item:%d+") }; if self.scr.OnTooltipSetItem then self.scr.OnTooltipSetItem(self) end end
function M:GetItem() return "x", self.link end
for _, n in ipairs({ "SetFrameStrata", "SetToplevel", "EnableMouse", "SetMovable", "SetClampedToScreen", "SetClampRectInsets", "RegisterForDrag", "StartMoving", "StopMovingOrSizing", "SetJustifyV", "SetAutoFocus", "ClearFocus", "SetCursorPosition", "EnableMouseWheel", "RegisterForClicks", "SetBagItem", "SetInventoryItem", "SetSpacing", "SetFocus", "HighlightText" }) do M[n] = function() end end

function M:SetScale(s) assert(s > 0); self.esc = s end
function M:GetScale() return self.esc or 1 end
function M:SetAlpha(x) self.al = x end
function M:Raise() end
function M:GetParent() return self.pai end
function M:GetID() return self.idn or 0 end
function M:GetWidth() return self.w end
function M:GetLeft() local p, r = self.pts.TOPLEFT, self.pts.TOPRIGHT; if self.raiz then return 0 end; local e = (p or r) and (p or r)[1]:GetLeft(); return e and (p and p[3] + e or e + (r[1].w or 0) + r[3] - (self.w or 0)) end
function M:GetTop() local p = self.pts.TOPLEFT or self.pts.TOPRIGHT; return self.raiz and 0 or p and p[4] + (p[1]:GetTop() or 0) end
function M:GetRight() local e = self:GetLeft(); return e and e + self.w end
AuctionFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, -104)
function evento(e, ...) for i = 1, #TODOS do local f = TODOS[i]; if f.ev[e] and f.scr.OnEvent then f.scr.OnEvent(f, e, ...) end end end
function passo(dt) AGORA = AGORA + dt; if AH.resp and AGORA >= AH.resp then AH.resp = nil; AH.pag = AH.prox; evento("AUCTION_ITEM_LIST_UPDATE") end
  for i = 1, #TODOS do local f = TODOS[i]; if f.scr.OnUpdate and f:IsVisible() then f.scr.OnUpdate(f, dt) end end end
function rodar(s, dt) dt = dt or .1; for _ = 1, s / dt do passo(dt) end end
function hooksecurefunc(n, f, g) if g then local t, k = n, f; local o = t[k]; t[k] = function(...) o(...); g(...) end return end local o = _G[n]; _G[n] = function(...) local r = { o(...) }; f(...); return table.unpack(r) end end

-- AH: ANUN = { {id, nome, pilha, lance, buyout, dono}, ... } em cobre
DONO = "Fulano" -- vendedor de quem não tem um escrito; nil = o nome ainda não chegou
AH = { pag = {}, meus = {}, consultas = 0, rapido = true }
function CanSendAuctionQuery() local p = not AH.resp and AGORA - (AH.ult or 0) >= 1.2; return p, p and AH.rapido end
CLASSES = { "Weapon", "Armor", "Container", "Consumable", "Glyph", "Trade Goods", "Projectile", "Quiver", "Recipe", "Gem", "Miscellaneous", "Quest" }
function GetAuctionItemClasses() return table.unpack(CLASSES) end
function GetAuctionItemSubClasses(c) return table.unpack(SUBS[CLASSES[c]] or {}) end
INVTYPE_HEAD, INVTYPE_NECK, INVTYPE_SHOULDER = "Head", "Neck", "Shoulder"
for k, v in pairs({ CHEST = "Chest", WAIST = "Waist", LEGS = "Legs", FEET = "Feet", WRIST = "Wrist", HAND = "Hands", FINGER = "Finger", TRINKET = "Trinket", WEAPON = "One-Hand", SHIELD = "Off Hand", RANGED = "Ranged", CLOAK = "Back", ["2HWEAPON"] = "Two-Hand", WEAPONMAINHAND = "Main Hand", WEAPONOFFHAND = "Off Hand", HOLDABLE = "Held In Off-hand", THROWN = "Thrown", RELIC = "Relic" }) do _G["INVTYPE_" .. k] = v end
function GetAuctionInvTypes(c) if c == 2 then return "INVTYPE_HEAD", 1, "INVTYPE_NECK", nil, "INVTYPE_SHOULDER", 1 end end
SUFIXO = SUFIXO or {}
function IsAltKeyDown() return ALTK end
function ContainerFrameItemButton_OnModifiedClick() end
function GetCursorInfo() if CURSOR then return "item", CURSOR.id, "|Hitem:" .. CURSOR.id .. ":0:0:0:0:0:" .. (CURSOR.suf or 0) .. ":0:80|h[" .. CURSOR.nome .. "]|h" end end
function GetAuctionItemTimeLeft(_, i) return i % 4 + 1 end
ITEM_QUALITY_COLORS = {}; for i, h in ipairs({ "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80" }) do ITEM_QUALITY_COLORS[i - 1] = { hex = "|cff" .. h } end
for i, n in ipairs({ "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Artifact" }) do _G["ITEM_QUALITY" .. (i - 1) .. "_DESC"] = n end
function IsModifiedClick() return SHIFT end
function ChatEdit_GetActiveWindow() return CHAT end
function ChatEdit_InsertLink(l) if CHAT then NOCHAT = l end return true end
function HandleModifiedItemClick(l) return ChatEdit_InsertLink(l) end
function QueryAuctionItems(nome, lmin, lmax, inv, cl, sub, pag, _, qual, tudo)
  local function serve(a) local x = INFO[a[1]]; if not x then return cl == 0 and qual < 0 and not lmin and not lmax end
    return (cl == 0 or x[1] == CLASSES[cl]) and (sub == 0 or x[2] == SUBS[CLASSES[cl]][sub]) and x[4] >= qual and (not lmin or x[5] >= lmin) and (not lmin or lmin == 0 or not lmax or x[5] <= lmax) and (inv == 0 or x[3] == inv) end
  assert(AGORA - (AH.ult or 0) >= 1.2, "consulta rápida demais"); AH.ult = AGORA; AH.consultas = AH.consultas + 1
  assert(not tudo, "getAll derruba a conexão"); nome = nome:lower(); local r = {}
  if tudo then r = ANUN; AH.prox = r; AH.total = #r
  else local n = 0
    for _, a in ipairs(ANUN) do if (nome == "" or a[2]:lower():find(nome, 1, true)) and serve(a) then n = n + 1; if n > pag * 50 and n <= pag * 50 + 50 then r[#r + 1] = a end end end
    AH.prox, AH.total = r, n end
  AH.resp = AGORA + .4
end
AH.bids = {}
local function L(t) return t == "owner" and AH.meus or t == "bidder" and AH.bids or AH.pag end
function GetBidderAuctionItems() evento("AUCTION_BIDDER_LIST_UPDATE") end
function GetNumAuctionItems(t) if t ~= "list" then return #L(t), #L(t) end; return #AH.pag, AH.total or 0 end
function GetAuctionItemInfo(t, i) local a = L(t)[i]; if not a then return nil end; local x = INFO[a[1]] or { "", "", 0, 1, 1 }; return a[2], "", a[3], x[4], 1, x[5], a[4], 1, a[5], a[8] or 0, a[9], a[6] or DONO, a[7] or 0 end
function GetAuctionItemLink(t, i) local a = L(t)[i]; return a and "|cffffffff|Hitem:" .. a[1] .. ":0:0:0:0:0:" .. (SUFIXO[a[1] .. a[2]] or 0) .. ":0:80|h[" .. a[2] .. "]|h|r" end
function PlaceAuctionBid(t, i, v)
  if t == "bidder" then local a = AH.bids[i]; assert(a and OURO >= v and v >= a[8] + 1 and v <= a[5]); OURO = OURO - v; BIDOU = v
    if v == a[5] then table.remove(AH.bids, i) else a[8], a[9] = v, 1 end; evento("PLAYER_MONEY"); evento("AUCTION_BIDDER_LIST_UPDATE"); return end
  local a = AH.pag[i]; assert(a and (a[5] == v or v >= a[4] and (a[5] == 0 or v < a[5])) and OURO >= v); COMPROU = (COMPROU or 0) + 1; OURO = OURO - v
  for k, z in ipairs(ANUN) do if z == a then table.remove(ANUN, k); break end end; table.remove(AH.pag, i); evento("PLAYER_MONEY"); evento("AUCTION_ITEM_LIST_UPDATE")
end
function GetOwnerAuctionItems() evento("AUCTION_OWNED_LIST_UPDATE") end
function CancelAuction(i) if AH.trava then return end; local a = table.remove(AH.meus, i); for k, z in ipairs(ANUN) do if z == a then table.remove(ANUN, k); break end end; if not AH.mudo then evento("AUCTION_OWNED_LIST_UPDATE") end end
-- dungeons
INSTANCIA = { "Kalimdor", "none" }; TECLAS = {}; NUMMAPA = 0
function GetInstanceInfo() return INSTANCIA[1], INSTANCIA[2], INSTANCIA[3] end
WorldMapFrame = novo("Frame", "WorldMapFrame", UIParent); WorldMapFrame.vis = false; WorldMapFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0); WorldMapFrame.w, WorldMapFrame.h = 1002, 668
function ToggleFrame(f) if f.vis then f:Hide() else f:Show() end end
function GetBindingKey(n) if n == "TOGGLEWORLDMAP" then return "M" end end
function ClearOverrideBindings() TECLAS = {} end
function SetOverrideBindingClick(_, _, k, b) TECLAS[k] = b end
function SetMapToCurrentZone() NUMMAPA = NUMMAPA + 1 end
function GetPlayerMapPosition() return EUX or 0, EUY or 0 end
function GetCurrentMapDungeonLevel() return EUN or 0 end
function GetMapInfo() return MAPAEU end
function GetPlayerFacing() return 1 end
QLOG, QFEITAS = {}, {}
function GetNumQuestLogEntries() return #QLOG, #QLOG end
function GetQuestLogTitle(i) local q = QLOG[i]; return q[1], q[2], nil, nil, nil, nil, nil, nil, q[3] end
function QueryQuestsCompleted() evento("QUEST_QUERY_COMPLETE") end
function GetQuestsCompleted() return QFEITAS end
-- minimapa e página de Interface
Minimap = novo("Frame", "Minimap", UIParent); Minimap.w, Minimap.h = 140, 140; Minimap:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 1200, -20)
function M:GetCenter() if self.cen then return self.cen[1], self.cen[2] end; return 1270, 678 end
function M:GetName() return self.nome end
function M:GetChildren() return unpack(self.botoes or {}) end
unpack = unpack or table.unpack
function M:SetHitRectInsets() end
function MouseIsOver(f) return MOUSE == f end
function GetCursorPosition() return CX, CY end
math.atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
InterfaceOptionsFrame = novo("Frame", "InterfaceOptionsFrame", UIParent); InterfaceOptionsFrame.vis = false
function InterfaceOptions_AddCategory(p) assert(p.name); PAGINA = p; p.pai = UIParent end
MAGIA = MAGIA or {}
function GetSpellInfo(i) local x = MAGIA[i]; if x then return x[1], "", "Interface\\Icons\\" .. x[2] end end
function M:SetNumeric() end
function M:SetMaxLetters() end
-- personagem
bit = bit or { bxor = load("return function(a,b) return a ~ b end")() }
function M:GetEffectiveScale() return 1 end
function GetScreenResolutions() return "1024x768", "1365x768" end
function GetCurrentResolution() return 2 end
function UnitLevel() return 80 end
function UnitClass() return "Death Knight", "DEATHKNIGHT" end
function GetNumTalentGroups() return 2 end
function GetActiveTalentGroup() return 2 end
function GetTalentTabInfo(a, _, _, g) return "x", "y", ({ { 51, 0, 20 }, { 0, 18, 53 } })[g][a] end
PROFS = { { "Professions", 1 }, { "Mining", nil, 450 }, { "Engineering", nil, 412 }, { "Cooking", nil, 75 }, { "Plate Mail", nil, 1 } }
function GetNumSkillLines() return #PROFS end
function GetSkillLineInfo(i) local x = PROFS[i]; return x[1], x[2], 1, x[3] end
function GetInventoryItemLink(_, i) return i ~= 17 and "|Hitem:" .. (50000 + i) .. ":3832:3518:3520:0:0:" .. (i == 11 and -7 or 0) .. ":0:80|h[x]|h" or nil end
function BankButtonIDToInvSlotID(s) return s + 39 end
BANCO = {}
-- bag
BAG, SLOT, CURSOR = {}, nil, nil
function GetContainerNumSlots(b) return b == 0 and #BAG or b == -1 and #BANCO or 0 end
function GetContainerItemLink(b, s) local a = (b == -1 and BANCO or BAG)[s]; return a and a.q > 0 and "|Hitem:" .. a.id .. ":0:0:0:0:0:" .. (a.suf or 0) .. ":0:80|h[" .. a.nome .. "]|h" or nil end
function GetContainerItemInfo(b, s) return "", (b == -1 and BANCO or BAG)[s].q end
IL = IL or {}
function GetItemInfo(l) local id = tonumber(l) or tonumber(tostring(l):match("item:(%d+)")); local x = IL[id] or {}; return nil, nil, x[1], x[2], 1, "", "", 20, x[3], "", 1234 end
function GetItemCount(id) local n = 0; for _, a in ipairs(BAG) do if a.id == id then n = n + a.q end end; return n end
function PickupContainerItem(b, s) CURSOR = BAG[s] end
function CursorHasItem() return CURSOR ~= nil end
function CursorHasSpell() return false end
function ClearCursor() CURSOR = nil end
function ClickAuctionSellItemButton() CURSOR, SLOT = SLOT, CURSOR; evento("NEW_AUCTION_UPDATE") end
function GetAuctionSellItemInfo() if SLOT then return SLOT.nome, "", SLOT.q end end
function CalculateAuctionDeposit(d) return 100 * SLOT.q * d end
function StartAuction(l, b, d, q, n) assert(SLOT and l >= 1 and (b == 0 or l <= b) and l == math.floor(l) and b == math.floor(b) and d >= 1 and d <= 3); POSTOU = { l, b, d, q, n, SLOT.id }; local f = q * n
  for _, a in ipairs(BAG) do if a.id == SLOT.id and a.nome == SLOT.nome and f > 0 then local k = math.min(f, a.q); a.q = a.q - k; f = f - k end end; SLOT = nil; evento("BAG_UPDATE") end
function GetItemIcon(id) return "Interface\\Icons\\" .. (ICONE[id] or "INV_Misc_QuestionMark") end

-- posição de cada peça, para desenhar fora do jogo
local FX = { LEFT = 0, RIGHT = 1, TOPLEFT = 0, BOTTOMLEFT = 0, TOPRIGHT = 1, BOTTOMRIGHT = 1 }
local FY = { TOP = 0, TOPLEFT = 0, TOPRIGHT = 0, BOTTOM = 1, BOTTOMLEFT = 1, BOTTOMRIGHT = 1 }
local function ret(f)
  if f.raiz then return 0, 0, f.w, f.h end
  local x0, x1, y0, y1, cx, cy
  for p, a in pairs(f.pts) do
    local l, t, r, b = ret(a[1]); local ax = l + (r - l) * (FX[a[2]] or .5) + a[3]; local ay = t + (b - t) * (FY[a[2]] or .5) - a[4]
    local fx, fy = FX[p], FY[p]
    if fx == 0 then x0 = ax elseif fx == 1 then x1 = ax else cx = ax end
    if fy == 0 then y0 = ay elseif fy == 1 then y1 = ay else cy = ay end
  end
  local w, h = f.w or (x0 and x1 and x1 - x0) or 0, f.h or (y0 and y1 and y1 - y0) or 0
  local l = x0 or x1 and x1 - w or (cx or 0) - w / 2; local t = y0 or y1 and y1 - h or (cy or 0) - h / 2
  return l, t, x0 and x1 or l + w, y0 and y1 or t + h
end
RET = ret
local CAM = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3 }
RET = ret
function M:GetHeight() return self.h or 0 end
function desenho()
  local o = {}
  for i, f in ipairs(TODOS) do
    if f.bd and f:IsVisible() and f ~= AuctionFrame then
      local l, t, r, b = ret(f); local c, d, e = f.bdc, f.bdb, f.bd
      o[#o + 1] = table.concat({ "Backdrop", l, t, r - l, b - t, f.nivel * 10, c[1], c[2], c[3], c[4], e.edgeFile or "", table.concat(d, ","), e.insets and e.insets.left or 0, e.edgeSize or 0, "", 0, 0, "" }, "\t")
    end
    if (f.tipo == "Texture" or f.tipo == "FontString" or f.tipo == "EditBox") and f:IsVisible() and f.pai ~= AuctionFrame and f.pai.pai ~= AuctionFrame then
      local l, t, r, b = ret(f); local px, py = "L", "T"
      if f.tipo ~= "Texture" then for p in pairs(f.pts) do px = FX[p] == 1 and "R" or FX[p] == nil and "C" or px; py = FY[p] == 1 and "B" or FY[p] == nil and "C" or py end end
      local c = f.tipo == "Texture" and f.cor or f.ct or { 1, 1, 1 }
      if f.tipo ~= "Texture" or f.cor then
        o[#o + 1] = table.concat({ f.tipo, l, t, r - l, b - t, (f.pai.nivel * 10 + (CAM[f.cam] or 3)), c[1], c[2], c[3], c[4] or 1, f.tex or "", f.uv and table.concat(f.uv, ",") or "", f.modo or px, py, (f.jh or "LEFT") .. (f.fonte or ""):gsub(".*\\", ","), f.tam or 12, f.w or 0, (((f.som == 1 and "\1" or "") .. f.txt):gsub("[\t\n]", " ")) }, "\t") end
    end
  end
  return table.concat(o, "\n")
end


function IsShiftKeyDown() return SHIFT end

HideUIPanel = HideUIPanel or function(f) f:Hide() end
INSTANCE_RESET_SUCCESS = "%s has been reset."
-- grupo, debuffs e avisos de boss
CHAT, DEBUFFS, GRUPO, MORTO = {}, {}, { raid = 0, party = 0, onde = "none" }, false
function SendChatMessage(t, c) CHAT[#CHAT + 1] = c .. ": " .. t end
function UnitDebuff(u, i) local d = DEBUFFS[i]; if d then return d[1], "", "", 0, nil, d[3], d[3] > 0 and GetTime() + d[3] or 0, nil, nil, nil, d[2] end end
function GetNumRaidMembers() return GRUPO.raid end
function GetNumPartyMembers() return GRUPO.party end
function IsInInstance() return GRUPO.onde ~= "none" and 1 or nil, GRUPO.onde end
UnitIsDeadOrGhost = function() return MORTO end
UnitGUID = UnitGUID or function() return "0x0000000000000001" end
ADDONS = {}
local antes = IsAddOnLoaded; function IsAddOnLoaded(n) return ADDONS[n] or antes and antes(n) or nil end
-- andar: teclas, velocidade, direção e área (Posicao.lua)
for _, n in ipairs({ "MoveForward", "MoveBackward", "StrafeLeft", "StrafeRight", "TurnLeft", "TurnRight", "CameraOrSelectOrMove", "TurnOrAction", "MoveAndSteer" }) do _G[n .. "Start"] = function() end; _G[n .. "Stop"] = function() end end
function ToggleAutoRun() end
function GetUnitSpeed() return VELO or 0 end
function GetPlayerFacing() return FACE or 1 end
function GetSubZoneText() return AREA or "" end
function GetMinimapZoneText() return AREA or INSTANCIA and INSTANCIA[1] or "" end
function IsOutdoors() return ABERTO and 1 or nil end
function IsIndoors() return not ABERTO and 1 or nil end
function CheckInteractDistance(u, n) return DIST and DIST <= (n == 2 and 11 or n == 3 and 10 or 28) end
function IsMouselooking() return false end
for n, v in pairs({ UnitExists = function(u) return ALVO and ALVO[u] and true or false end, UnitIsPlayer = function() return false end, UnitIsDead = function() return false end, UnitAffectingCombat = function() return false end }) do _G[n] = _G[n] or v end
local guid0 = UnitGUID; function UnitGUID(u) return ALVO and ALVO[u] or guid0 and guid0(u) end

-- ping do minimapa: o jogo devolve onde ele está em relação ao jogador, em parte da largura que o minimapa mostra
RX, RY, ABERTOZ = 0, 0, false
local PX, PY, ZM = nil, nil, 1
function Minimap:GetZoom() return ZM end
function Minimap:PingLocation(x, y) if SEMPING then return end PX, PY = RX, RY evento("MINIMAP_PING", "player", x, y) end
function PINGA(x, y) if SEMPING then return end PX, PY = x, y evento("MINIMAP_PING", "party1", 0, 0) end
function Minimap:GetPingPosition() if not PX then return 0, 0 end local d = ABERTOZ and 400 or 240 return (RY - PY) / d, (PX - RX) / d end
