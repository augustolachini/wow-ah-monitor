-- Dois jeitos de abrir fora da AH: o goblin no minimapa e a página em Interface > AddOns.
local _, D = ...
local TR = D.L

-- minimapa: a peça fica em UIParent, e não dentro do minimapa, para addons como o SexyMap não mexerem nela
local b = CreateFrame("Button", "dgfneerMini", UIParent)
b:SetWidth(31); b:SetHeight(31); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(20); b:SetClampedToScreen(true); b:Hide()
-- mesmas medidas e mesmo aro dos outros botões do minimapa
local im = b:CreateTexture(nil, "ARTWORK"); im:SetTexture("Interface\\AddOns\\dgfneer\\img\\goblin_mini.tga"); im:SetPoint("CENTER", b, "TOPLEFT", 17, -15); im:SetWidth(22); im:SetHeight(22)
local aro = b:CreateTexture(nil, "OVERLAY"); aro:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); aro:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0); aro:SetWidth(53); aro:SetHeight(53)
-- o SexyMap diz ao jogo que o minimapa quadrado é redondo; por isso a posição vem da conta dele mesmo
local function sexy(g)
  local s = SexyMap; if not s or not s.GetModule then return end
  local ok, a, c = pcall(function() return s:GetModule("Shapes"):GetPosition(g, Minimap:GetWidth() / 2 + s:GetModule("Buttons").db.profile.radius) end)
  if ok and a and c then return a, c end
end
local function ponto(g) -- g em graus, a partir da direita, contra o relógio
  local x, y = sexy(g); if x then return x, y end
  local a = math.rad(g); x, y = math.cos(a), math.sin(a)
  local r = Minimap:GetWidth() / 2
  if GetMinimapShape and GetMinimapShape() == "SQUARE" then local m = math.max(math.abs(x), math.abs(y)); return x / m * (r + 4), y / m * (r + 4) end
  return x * (r + 10), y * (r + 10)
end
-- o lado mais livre: longe de todos os botões, inclusive dos que só aparecem às vezes (carta, fila de dungeon)
local function livre()
  local cx, cy = Minimap:GetCenter(); if not cx then return 180 end
  local e, o = Minimap:GetEffectiveScale(), {}
  for _, pai in ipairs({ Minimap, MinimapBackdrop or false, MinimapCluster or false }) do if pai then
    for _, f in ipairs({ pai:GetChildren() }) do
      local w, h = f:GetWidth() or 0, f:GetHeight() or 0
      local x, y = f:GetCenter()
      if f:GetName() and x and w >= 20 and w <= 100 and h >= 20 and h <= 100 then
        local z = f:GetEffectiveScale() / e; o[#o + 1] = { x * z - cx, y * z - cy, w * z / 2, h * z / 2 }
      end
    end
  end end
  local melhor, folga = 180, -1e9
  for k = 0, 71 do
    local g = (180 + k * 5) % 360; local x, y = ponto(g); local m = y > Minimap:GetWidth() * .4 and -1e8 or 1e9 -- em cima ficam o N e o nome da zona
    for _, p in ipairs(o) do m = math.min(m, math.max(math.abs(x - p[1]) - p[3], math.abs(y - p[2]) - p[4])) end
    if m > folga + .5 then melhor, folga = g, m end
  end
  return melhor
end
local function lugar()
  -- mesma escala do minimapa: cresce e diminui junto com os outros
  b:SetScale(Minimap:GetEffectiveScale() / UIParent:GetEffectiveScale())
  local x, y = ponto(D.db.cfg.miniGraus or livre()); b:ClearAllPoints(); b:SetPoint("CENTER", Minimap, "CENTER", x, y)
end
local puxa
b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:RegisterForDrag("LeftButton")
b:SetScript("OnDragStart", function() puxa = true; GameTooltip:Hide() end)
b:SetScript("OnDragStop", function() puxa = nil end)
b:SetScript("OnClick", function(_, bt) if bt == "RightButton" then D.abrir("opcoes") else D.alternar() end end)
b:SetScript("OnEnter", function(s)
  if puxa then return end
  GameTooltip:SetOwner(s, "ANCHOR_LEFT"); GameTooltip:AddLine("dgfneer", 1, .82, 0)
  GameTooltip:AddLine(TR"Clique: abrir ou fechar", 1, 1, 1); GameTooltip:AddLine(TR"Botão direito: opções", 1, 1, 1); GameTooltip:AddLine(TR"Arraste: mudar de lugar", 1, 1, 1); GameTooltip:Show()
end)
b:SetScript("OnLeave", function() GameTooltip:Hide() end)
local vigia, t, saiu = CreateFrame("Frame"), 0, 9
vigia:Hide()
vigia:SetScript("OnUpdate", function(_, dt)
  if puxa then
    local e = Minimap:GetEffectiveScale(); local cx, cy = Minimap:GetCenter(); local x, y = GetCursorPosition()
    D.db.cfg.miniGraus = math.deg(math.atan2(y / e - cy, x / e - cx)) % 360; lugar(); return
  end
  t = t + dt; if t < .1 then return end
  local como = D.db.cfg.mini
  -- meio segundo de folga para o mouse passar do minimapa para o ícone
  if MouseIsOver(Minimap) or b:IsShown() and MouseIsOver(b) then saiu = 0 else saiu = saiu + t end
  t = 0
  local ve = Minimap:IsVisible() and (como == "sempre" or como == "mouse" and saiu < .5)
  if ve and not b:IsShown() then lugar(); b:Show() elseif not ve and b:IsShown() then b:Hide() end
end)
D.quer("pronto", function() local c = D.db.cfg; c.mini = c.mini or "mouse"; c.miniAng = nil; saiu = 9; t = -3; vigia:Show() end)

-- página em Interface > AddOns, com as peças e as letras das páginas do jogo
local p = CreateFrame("Frame", "dgfneerInterface", UIParent); p.name = "dgfneer"; p:Hide()
local function letra(tam, r, g, bl) local x = p:CreateFontString(nil, "ARTWORK"); x:SetFont("Fonts\\FRIZQT__.TTF", tam); x:SetTextColor(r, g, bl); x:SetShadowOffset(1, -1); x:SetShadowColor(0, 0, 0, 1); x:SetJustifyH("LEFT"); return x end
local function sair() InterfaceOptionsFrame:Hide(); if GameMenuFrame and GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end end
local function dica(f, o)
  f:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOPLEFT"); GameTooltip:SetText(o.tit, 1, .82, 0); GameTooltip:AddLine(o.exp, 1, 1, 1, 1); GameTooltip:Show() end)
  f:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local pecas
local function pinta() for _, x in ipairs(pecas) do x() end end
local function monta()
  pecas = {}
  local a = letra(16, 1, .82, 0); a:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -16); a:SetText("dgfneer")
  local d = letra(10, 1, 1, 1); d:SetPoint("TOPLEFT", p, "TOPLEFT", 16, -38); d:SetText(TR"Auction House com preço normal, histórico e sinais de compra e venda.")
  for i, x in ipairs({ { TR"Abrir dgfneer", function() D.abrir(D.aberta or "ah") end }, { TR"Meu perfil", function() D.abrir("perfil") end }, { TR"Atualizar preços", function() D.abrir("scan") end } }) do
    local bt = D.T.nativo(p, 150, 24, x[1], function() sair(); x[2]() end); bt:SetPoint("TOPLEFT", p, "TOPLEFT", 16 + (i - 1) * 158, -62)
  end
  local y = -100
  local ops = D.opcoes()
  for _, o in ipairs(ops) do if o.sn then
    local c = CreateFrame("Button", nil, p); c:SetWidth(26); c:SetHeight(26); c:SetPoint("TOPLEFT", p, "TOPLEFT", 14, y); c:SetHitRectInsets(0, -260, 0, 0)
    local f = c:CreateTexture(nil, "BACKGROUND"); f:SetTexture("Interface\\Buttons\\UI-CheckBox-Up"); f:SetAllPoints(c)
    local v = c:CreateTexture(nil, "ARTWORK"); v:SetTexture("Interface\\Buttons\\UI-CheckBox-Check"); v:SetAllPoints(c)
    local l = letra(12, 1, 1, 1); l:SetPoint("LEFT", c, "RIGHT", 4, 1); l:SetText(o.tit)
    c:SetScript("OnClick", function() o.troca(D.db.cfg); pinta() end); dica(c, o)
    pecas[#pecas + 1] = function() if select(2, o.ler(D.db.cfg)) then v:Show() else v:Hide() end end
    y = y - 29
  end end
  y = y - 10
  for _, o in ipairs(ops) do if not o.sn then
    local l = letra(12, 1, .82, 0); l:SetPoint("TOPLEFT", p, "TOPLEFT", 18, y - 6); l:SetText(o.tit)
    local bt; bt = D.T.nativo(p, 150, 24, "", function() o.troca(D.db.cfg); pinta() end); bt:SetPoint("TOPLEFT", p, "TOPLEFT", 250, y); dica(bt, o)
    pecas[#pecas + 1] = function() bt:Texto((o.ler(D.db.cfg))) end
    y = y - 31
  end end
end
p:SetScript("OnShow", function() if not D.db or not D.r then return end; if not pecas then monta() end; pinta() end)
InterfaceOptions_AddCategory(p)
