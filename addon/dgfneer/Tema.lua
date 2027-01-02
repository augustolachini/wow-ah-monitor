-- Peças visuais de todas as telas: cores, botões, listas ordenáveis e ícones, nos visuais Blizzard e dgfneer.
local _, D = ...
local T = {}; D.T = T
local IMG = "Interface\\AddOns\\dgfneer\\img\\"
T.FONTE = "Fonts\\ARIALN.TTF"
local function h(s) return { tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255, 1 } end
T.cor = { fundo = h "111615", sup = h "171e1d", s2 = h "1b2423", s3 = h "222b2a", linha = h "2c3635", linha2 = h "3a4645", txt = h "f2f2f2", mudo = h "c4c9c8", mudo2 = h "8f9796",
  acento = h "2fb8b6", acentof = h "14302f", ruim = h "ff7a66", teal = h "0b7f7e", faixa = h "0b5e5d", kpi = h "5fd0ce", ouro = h "c9b49f", roxo = h "b07cd0", compra = h "12463a", pare = h "57251c", nada = { 0, 0, 0, 0 } }
T.hex = { bom = "|cff2fb8b6", ruim = "|cffff7a66", mudo = "|cff8f9796", txt = "|cfff2f2f2", kpi = "|cff5fd0ce", roxo = "|cffb07cd0" }
local K = T.cor

-- Visual Blizzard (Opções): mesmas telas com as cores e as texturas que já vêm no jogo. Nada da Blizzard vai no addon.
-- A opção só é conhecida depois dos arquivos: o que já foi criado se inscreve em T.muda e troca de roupa ali.
local W = "Interface\\"
local PAPEL, PEDRA = W .. "AchievementFrame\\UI-Achievement-Parchment-Horizontal", W .. "AchievementFrame\\UI-Achievement-Parchment-Horizontal-Desaturated"
local BLI = { fundo = h "0b0906", sup = h "15110b", s2 = h "241c11", s3 = h "2b2114", linha = h "4a3a20", linha2 = h "9a7a3e", txt = h "f7f0e0", mudo = h "dccba6", mudo2 = h "ab9870",
  acento = h "ffd100", acentof = h "3d2b0c", ruim = h "ff5040", teal = h "2e6b1e", faixa = h "5a4310", kpi = h "ffd100", ouro = h "ffd100", roxo = h "c58aff", compra = h "1d4a17", pare = h "5e1a10" }
local BLH = { bom = "|cff40d03c", ruim = "|cffff5040", mudo = "|cffab9870", txt = "|cfff7f0e0", kpi = "|cffffd100", roxo = "|cffc58aff" }
local espera = {}
function T.muda(fn) if T.blizz then fn() elseif espera then table.insert(espera, fn) end end
D.em("ADDON_LOADED", function(nome)
  if nome ~= "dgfneer" or not espera then return end
  local l = espera; espera = nil
  if not D.db.cfg.blizz then return end
  T.blizz, T.TITULO = true, "Fonts\\FRIZQT__.TTF"
  for k, c in pairs(BLI) do for i = 1, 4 do K[k][i] = c[i] end end
  for k, c in pairs(BLH) do T.hex[k] = c end
  D.moeda = { "|cffffd700g|r", "|cffc7c7cfs|r", "|cffeda55fc|r" }
  for _, fn in ipairs(l) do fn() end
end)
-- textura do jogo cobrindo a caixa, tingida
function T.pele(f, tex, r, g, b, m)
  local x = f:CreateTexture(nil, "BACKGROUND"); x:SetTexture(tex); x:SetTexCoord(.03, .97, .06, .94); x:SetVertexColor(r, g, b, 1)
  x:SetPoint("TOPLEFT", f, "TOPLEFT", m, -m); x:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -m, m); return x
end
function T.pedra(f, r, g, b, m) return T.pele(f, PEDRA, r, g, b, m) end
-- caixa de pergaminho com letra escura, como o texto das quests
function T.papel(f)
  f.papel = true
  T.muda(function() T.pele(f, PAPEL, 1, 1, 1, 3):SetTexCoord(.14, .86, .22, .78)
    local cl = f:CreateTexture(nil, "BORDER"); cl:SetTexture(1, .92, .7, .38); cl:SetPoint("TOPLEFT", f, "TOPLEFT", 3, -3); cl:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
    f:SetBackdropColor(0, 0, 0, 0); f:SetBackdropBorderColor(.6, .45, .2, 1) end)
end
local function veste(f)
  for _, l in ipairs({ f.fu or {}, f.bo or {} }) do for i = 1, 9 do if l[i] then l[i]:Hide() end end end
  local beira = f.cb or (f.ra or 0) >= 9
  if f.ouro then f:SetBackdrop({ bgFile = W .. "Tooltips\\UI-Tooltip-Background", edgeFile = W .. "DialogFrame\\UI-DialogBox-Gold-Border", tile = true, tileSize = 16, edgeSize = 24, insets = { left = 5, right = 5, top = 5, bottom = 5 } })
  elseif beira then f:SetBackdrop({ bgFile = W .. "Tooltips\\UI-Tooltip-Background", edgeFile = W .. "Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  else f:SetBackdrop({ bgFile = W .. "Tooltips\\UI-Tooltip-Background", tile = true, tileSize = 16 }) end
  f:Pinta(f.cc, f.cb or K.linha)
end

-- retângulo arredondado em 9 pedaços; muda de cor com :Cor(c)
local function nove(f, camada, r, d)
  local t, c = {}, 24 / 64
  local xs = { { 0, c }, { c, 1 - c }, { 1 - c, 1 } }
  for i = 1, 9 do
    local col, lin = (i - 1) % 3 + 1, math.floor((i - 1) / 3) + 1
    local x = f:CreateTexture(nil, camada); t[i] = x
    x:SetTexture(IMG .. "redondo.tga")
    x:SetTexCoord(xs[col][1], xs[col][2], xs[lin][1], xs[lin][2])
    -- cantos: um ponto e tamanho fixo; bordas e miolo: presos pelas duas pontas
    local v = lin == 1 and "TOP" or lin == 3 and "BOTTOM"
    local h = col == 1 and "LEFT" or col == 3 and "RIGHT"
    local dx, dy = col == 3 and -d or d, lin == 3 and d or -d
    if v and h then x:SetPoint(v .. h, f, v .. h, dx, dy); x:SetWidth(r); x:SetHeight(r)
    elseif v then x:SetPoint(v .. "LEFT", f, v .. "LEFT", r + d, dy); x:SetPoint(v .. "RIGHT", f, v .. "RIGHT", -(r + d), dy); x:SetHeight(r)
    elseif h then x:SetPoint("TOP" .. h, f, "TOP" .. h, dx, -(r + d)); x:SetPoint("BOTTOM" .. h, f, "BOTTOM" .. h, dx, r + d); x:SetWidth(r)
    else x:SetPoint("TOPLEFT", f, "TOPLEFT", r + d, -(r + d)); x:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -(r + d), r + d) end
  end
  function t:Cor(k) for i = 1, 9 do self[i]:SetVertexColor(k[1], k[2], k[3], k[4] or 1) end end
  return t
end
function T.caixa(f, cor, borda, raio)
  raio = raio or 10; f.cc, f.cb, f.ra = cor or K.sup, borda, raio
  function f:Pinta(c, b)
    if T.blizz then
      if self.papel then return end
      self:SetBackdropColor(c[1], c[2], c[3], 1)
      if self.ouro then self:SetBackdropBorderColor(1, 1, 1, 1) elseif b then self:SetBackdropBorderColor(b[1], b[2], b[3], 1) end
    else self.fu:Cor(c); if b and self.bo then self.bo:Cor(b) end end
  end
  if T.blizz then veste(f); return f end
  if borda then f.bo = nove(f, "BACKGROUND", raio, 0); f.bo:Cor(borda) end
  f.fu = nove(f, "BORDER", borda and raio - 1 or raio, borda and 1 or 0); f.fu:Cor(cor or K.sup)
  T.muda(function() if not f.semcaixa then veste(f) end end)
  return f
end
function T.quadro(pai, w, a, cor, borda, raio)
  local f = CreateFrame("Frame", nil, pai); f:SetWidth(w); f:SetHeight(a)
  if cor then T.caixa(f, cor, borda, raio) end
  return f
end
function T.texto(f, tam, cor, just, w)
  local s = f:CreateFontString(nil, "OVERLAY")
  s:SetFont(T.FONTE, tam or 12); s:SetJustifyH(just or "LEFT"); s:SetJustifyV("TOP")
  local c = cor or K.txt; s:SetTextColor(c[1], c[2], c[3], 1)
  s:SetShadowColor(0, 0, 0, 0)
  T.muda(function()
    if f.papel then -- letra escura no pergaminho
      local antes = s.SetTextColor
      s.SetTextColor = function(o, r, g, b) antes(o, r * .13, g * .05, b * .02, 1) end
    else s:SetShadowColor(0, 0, 0, 1); s:SetShadowOffset(1, -1) end
    if (tam or 12) == 15 or tam == 16 then s:SetFont(T.TITULO, tam - 1) end
    s:SetTextColor(c[1], c[2], c[3], 1)
  end)
  if w then s:SetWidth(w) end
  return s
end
function T.risco(f, cor, camada)
  local x = f:CreateTexture(nil, camada or "ARTWORK"); local c = cor or K.linha
  x:SetTexture(c[1], c[2], c[3], c[4] or 1)
  T.muda(function() x:SetTexture(c[1], c[2], c[3], c[4] or 1) end); return x
end
function T.img(f, nome, tam, cor)
  local x = f:CreateTexture(nil, "ARTWORK"); x:SetTexture(IMG .. nome .. ".tga"); x:SetWidth(tam); x:SetHeight(tam)
  if cor then x:SetVertexColor(cor[1], cor[2], cor[3], 1) end
  return x
end
function T.icone(f, tam)
  local x = f:CreateTexture(nil, "ARTWORK"); x:SetWidth(tam); x:SetHeight(tam); x:SetTexCoord(.07, .93, .07, .93)
  if tam >= 20 then T.muda(function() -- moldura de item do jogo
    local m = f:CreateTexture(nil, "OVERLAY"); m:SetTexture(W .. "Buttons\\UI-Quickslot2"); m:SetWidth(tam * 1.75); m:SetHeight(tam * 1.75); m:SetPoint("CENTER", x, "CENTER", 0, 0)
    local function some() if x:IsShown() then m:Show() else m:Hide() end end
    hooksecurefunc(x, "Hide", some); hooksecurefunc(x, "Show", some)
  end) end
  return x
end

-- brilho verde em volta do ícone: esta peça melhora a build (o mesmo que o jogo põe no item equipado)
function T.brilho(f, ic, tam)
  local x = f:CreateTexture(nil, "OVERLAY"); x:SetTexture("Interface\\Buttons\\UI-ActionButton-Border"); x:SetBlendMode("ADD"); x:SetVertexColor(.2, 1, .2, 1); x:SetWidth(tam * 1.8); x:SetHeight(tam * 1.8); x:SetPoint("CENTER", ic, "CENTER", 0, 0); return x
end

-- botão do jogo em 3 pedaços. Vermelho faz algo; caixa escura que acende em dourado é escolha (quem usa :Liga); cinza está desligado
local BU = { { 0, .09375 }, { .09375, .53125 }, { .53125, .625 } }
-- a arte do botão vermelho tem uma borda vazia em cima e uma sombra embaixo: cresce um tanto para ficar da altura das outras caixas da fila
local function altura(b, folga)
  if b.folga == folga then return end
  b.folga = folga
  for i, x in ipairs(b.pz) do
    x:ClearAllPoints()
    if i == 2 then x:SetPoint("TOPLEFT", b, "TOPLEFT", 10, folga); x:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -10, -folga)
    else local s = i == 1 and "LEFT" or "RIGHT"; x:SetPoint("TOP" .. s, b, "TOP" .. s, 0, folga); x:SetPoint("BOTTOM" .. s, b, "BOTTOM" .. s, 0, -folga) end
  end
end
local function tresp(b)
  b.pz = {}
  for i, u in ipairs(BU) do
    local x = b:CreateTexture(nil, "BACKGROUND"); x:SetTexCoord(u[1], u[2], 0, .6875); b.pz[i] = x
    if i ~= 2 then x:SetWidth(10) end
  end
  altura(b, b:GetHeight() / 24)
  b.luz = b:CreateTexture(nil, "BORDER"); b.luz:SetTexture(W .. "QuestFrame\\UI-QuestTitleHighlight"); b.luz:SetBlendMode("ADD"); b.luz:SetVertexColor(.7, .7, .7, 1); b.luz:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3); b.luz:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3); b.luz:Hide()
end
-- caixa das categorias de Achievements, também em 3 pedaços: é a cara de uma escolha desligada
local CAIXA, CU = W .. "AchievementFrame\\UI-Achievement-Category-Background", { { 7 / 256, 17 / 256 }, { 17 / 256, 153 / 256 }, { 153 / 256, 163 / 256 } }
-- centro do que se vê: a textura do botão vermelho é meio pixel mais baixa (1 de 22 linhas em cima, nenhuma embaixo) e a letra do jogo cai .23
function T.meio(h, caixa) return .23 - (caixa and 0 or h / 44) end
local function estadoBlizz(b, estilo)
  local pode = b:IsEnabled() and b:IsEnabled() ~= 0
  local on, escolha = pode and b.on, b.escolha and estilo == "leve" and not b.acao
  local tex = W .. "Buttons\\UI-Panel-Button-" .. (pode and "Up" or "Disabled")
  altura(b, escolha and 0 or b:GetHeight() / 24)
  for i = 1, 3 do
    local x = b.pz[i]
    if estilo == "liso" or escolha and on then x:Hide()
    elseif escolha then local k = pode and 1 or .55; x:SetTexture(CAIXA); x:SetTexCoord(CU[i][1], CU[i][2], .125, .75); x:SetVertexColor(k, k, k, 1); x:Show()
    else x:SetTexture(tex); x:SetTexCoord(BU[i][1], BU[i][2], 0, .6875); x:SetVertexColor(1, 1, 1, 1); x:Show() end
  end
  if escolha and on ~= b.cx then
    b.cx = on
    if on then b:SetBackdrop({ bgFile = W .. "Tooltips\\UI-Tooltip-Background", edgeFile = W .. "Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
      b:SetBackdropColor(.36, .25, .03, 1); b:SetBackdropBorderColor(K.acento[1], K.acento[2], K.acento[3], 1)
    else b:SetBackdrop(nil) end
  end
  local y = T.meio(b:GetHeight(), escolha or estilo == "liso")
  if not b.ic and b.ty ~= y then b.ty = y; b.t:ClearAllPoints(); b.t:SetPoint("CENTER", b, "CENTER", 0, y) end
  if pode and (b.em or on) then b.luz:Show() else b.luz:Hide() end
  local c = not pode and { .55, .55, .55 } or (on or b.em) and { 1, 1, 1 } or (estilo == "liso" or escolha) and K.mudo or K.acento
  b.t:SetTextColor(c[1], c[2], c[3], 1)
  if b.ic then c = on and K.acento or c; b.ic:SetVertexColor(c[1], c[2], c[3], 1) end
end

-- botão em pílula: estilo "cheio" (teal), "leve", "forte" (destaque do menu) ou "liso" (sem caixa)
function T.botao(pai, w, a, txt, fn, estilo)
  local b = CreateFrame("Button", nil, pai); b:SetWidth(w); b:SetHeight(a)
  estilo = estilo or "leve"
  if not T.blizz then T.caixa(b, K.s2, K.linha2, math.min(a / 2, 13)); b.semcaixa = true end
  b.t = T.texto(b, 12, K.txt, "CENTER"); b.t:SetPoint("CENTER", b, "CENTER", 0, 0)
  function b:Texto(s) self.t:SetText(s) end
  function b:Estado()
    if T.blizz then if self.pz then estadoBlizz(self, estilo) end; return end
    if not self:IsEnabled() or self:IsEnabled() == 0 then self:Pinta(K.s2, K.linha); self.t:SetTextColor(K.mudo2[1], K.mudo2[2], K.mudo2[3], 1); return end
    local on = self.on or estilo == "cheio"
    if on then self:Pinta(self.em and K.acento or K.teal, K.teal)
    elseif estilo == "forte" then self:Pinta(self.em and K.faixa or K.acentof, K.acento)
    elseif estilo == "liso" then self:Pinta(self.em and K.s3 or K.fundo, self.em and K.s3 or K.fundo)
    else self:Pinta(self.em and K.acentof or K.s2, self.em and K.acento or K.linha2) end
    local c = (on or self.em or estilo ~= "liso") and K.txt or K.mudo
    self.t:SetTextColor(c[1], c[2], c[3], 1)
    if self.ic then c = on and K.txt or estilo == "forte" and K.kpi or K.mudo2; self.ic:SetVertexColor(c[1], c[2], c[3], 1) end
  end
  function b:Liga(v) self.on = v; self.escolha = true; self:Estado() end
  function b:Pode(v) if v then self:Enable() else self:Disable() end; self:Estado() end
  b:SetScript("OnEnter", function(s) s.em = true; s:Estado(); if s.dica then GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(D.L(s.dica), 1, 1, 1, 1, 1); GameTooltip:Show() end end)
  b:SetScript("OnLeave", function(s) s.em = nil; s:Estado(); GameTooltip:Hide() end)
  b:SetScript("OnClick", function(s, ...) if fn then fn(s, ...) end end)
  b:Texto(txt or ""); b:Estado()
  T.muda(function()
    if b.fu then for i = 1, 9 do b.fu[i]:Hide(); b.bo[i]:Hide() end end
    tresp(b)
    if w >= 48 and estilo == "leve" or estilo == "cheio" then b.t:SetFont(T.TITULO, a >= 33 and 11 or 10) end
    b:Estado()
  end)
  return b
end
-- título e linha de baixo numa barra: sem a linha de baixo, o título vai para o meio
function T.par(q, t, s, x, y, dy)
  local antes, so = s.SetText, nil
  function s.SetText(o, txt)
    antes(o, txt); local v = (txt or "") == ""
    if v ~= so then so = v; t:ClearAllPoints(); if v then t:SetPoint("LEFT", q, "LEFT", x, dy or 0) else t:SetPoint("TOPLEFT", q, "TOPLEFT", x, y) end end
  end
end
-- botão vermelho do jogo, igual nos dois visuais (página de Interface)
function T.nativo(pai, w, a, txt, fn)
  local b = CreateFrame("Button", nil, pai); b:SetWidth(w); b:SetHeight(a); tresp(b); b.luz:SetTexture(W .. "Buttons\\UI-Panel-Button-Highlight"); b.luz:SetTexCoord(0, .625, 0, .6875); b.luz:SetAllPoints(b)
  for i = 1, 3 do b.pz[i]:SetTexture(W .. "Buttons\\UI-Panel-Button-Up") end
  b.t = b:CreateFontString(nil, "OVERLAY"); b.t:SetFont("Fonts\\FRIZQT__.TTF", 11); b.t:SetTextColor(1, .82, 0); b.t:SetPoint("CENTER", b, "CENTER", 0, T.meio(a))
  function b:Texto(s) b.t:SetText(s) end
  b:Texto(txt); b:SetScript("OnClick", fn)
  return b
end
-- explicação ao passar o mouse num texto parado
function T.ajuda(pai, s, txt)
  local a = CreateFrame("Frame", nil, pai); a:SetPoint("TOPLEFT", s, "TOPLEFT", -4, 4); a:SetPoint("BOTTOMRIGHT", s, "BOTTOMRIGHT", 4, -4); a:SetFrameLevel(pai:GetFrameLevel() + 5); a:EnableMouse(true)
  a:SetScript("OnEnter", function() GameTooltip:SetOwner(a, "ANCHOR_TOP"); GameTooltip:SetText(D.L(txt), 1, 1, 1, 1, 1); GameTooltip:Show() end)
  a:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
-- Tab vai para o próximo campo da tela (Shift+Tab volta): de cima para baixo, da esquerda para a direita
local campos = {}
local function outro(s)
  local o, k = {}, 1
  for i, e in ipairs(campos) do if e:IsVisible() then o[#o + 1] = { e = e, i = i, y = -math.floor((e:GetTop() or 0) / 12 + .5), x = e:GetLeft() or 0 } end end
  table.sort(o, function(a, b) if a.y ~= b.y then return a.y < b.y elseif a.x ~= b.x then return a.x < b.x end; return a.i < b.i end)
  for i, z in ipairs(o) do if z.e == s then k = i end end
  local z = o[(k - 1 + (IsShiftKeyDown() and -1 or 1)) % #o + 1]
  if z and z.e ~= s then s:ClearFocus(); z.e:SetFocus(); z.e:HighlightText() end
end
function T.campo(pai, w, a, dica, fn)
  local c = T.quadro(pai, w, a, K.fundo, K.linha2, math.min(a / 2, 12))
  local e = CreateFrame("EditBox", nil, c)
  e:SetPoint("TOPLEFT", c, "TOPLEFT", 11, 0); e:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -8, 0)
  e:SetFont(T.FONTE, 13); e:SetTextColor(1, 1, 1, 1); e:SetAutoFocus(false)
  e.d = T.texto(c, 13, K.mudo2); e.d:SetPoint("LEFT", c, "LEFT", 11, 0); e.d:SetText(dica or "")
  local function ve(s) if s:GetText() == "" then s.d:Show() else s.d:Hide() end end
  e:SetScript("OnTextChanged", function(s, ...) ve(s); if s.muda then s.muda(s:GetText(), ...) end end)
  e:SetScript("OnEscapePressed", function(s) s:ClearFocus() end)
  e:SetScript("OnTabPressed", outro); campos[#campos + 1] = e
  e:SetScript("OnEnter", function(s) if s.explica then GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(s.explica, 1, 1, 1, 1, 1); GameTooltip:Show() end end)
  e:SetScript("OnLeave", function(s) if s.explica then GameTooltip:Hide() end end)
  e:SetScript("OnEnterPressed", function(s) s:ClearFocus(); if fn then fn(s:GetText()) end end)
  e:SetScript("OnEditFocusGained", function() c:Pinta(K.fundo, K.acento) end)
  e:SetScript("OnEditFocusLost", function(s) s:HighlightText(0, 0); c:Pinta(K.fundo, K.linha2); if s.saiu then s.saiu(s:GetText()) end end)
  c.e = e
  function c:Texto(t) e:SetText(t or ""); e:SetCursorPosition(0); ve(e) end
  return c
end

-- valor em três campos: gold, silver e copper. Para quem usa é um campo só: GetText devolve "6g 50s 0c", ou "" com os três vazios
function T.dinheiro(pai, w, a, nome)
  local c, e, cs, x = CreateFrame("Frame", nil, pai), {}, {}, 0
  c:SetWidth(w); c:SetHeight(a); c.din, c.e, c.cs = nome, e, cs
  for i, lw in ipairs({ w - 96, 44, 44 }) do
    local q = T.campo(c, lw, a, ""); q:SetPoint("TOPLEFT", c, "TOPLEFT", x, 0); x = x + lw + 4; cs[i] = q.e
    q.e:SetNumeric(true); q.e:SetMaxLetters(i == 1 and 6 or 2); q.e:ClearAllPoints(); q.e:SetPoint("TOPLEFT", q, "TOPLEFT", 8, 0); q.e:SetPoint("BOTTOMRIGHT", q, "BOTTOMRIGHT", -18, 0)
    local m = T.texto(q, 12, K.mudo, "RIGHT"); m:SetPoint("RIGHT", q, "RIGHT", -8, 0); m:SetText(D.moeda[i])
    q.e.muda = function(_, pessoa) if e.muda and not c.pondo then e.muda(e:GetText(), pessoa) end end
    q.e.saiu = function() if e.saiu then e.saiu(e:GetText()) end end
  end
  function e:GetText()
    local g, s, k = cs[1]:GetText(), cs[2]:GetText(), cs[3]:GetText()
    if g .. s .. k == "" then return "" end
    return (tonumber(g) or 0) .. "g " .. (tonumber(s) or 0) .. "s " .. (tonumber(k) or 0) .. "c"
  end
  function c:Texto(t)
    local n = D.lerDin(t); c.pondo = true
    for i, v in ipairs({ n and math.floor(n / 10000) or "", n and math.floor(n / 100) % 100 or "", n and n % 100 or "" }) do cs[i]:SetText(v == "" and "" or string.format("%d", v)); cs[i]:SetCursorPosition(0) end
    c.pondo = nil; if e.muda then e.muda(e:GetText()) end
  end
  return c
end

local function fundo(x, c)
  if T.blizz and c == K.acentof then x:SetTexture(W .. "QuestFrame\\UI-QuestTitleHighlight"); x:SetBlendMode("ADD"); x:SetVertexColor(.55, .55, .55, 1); return end
  if T.blizz then x:SetBlendMode("BLEND"); x:SetVertexColor(1, 1, 1, 1) end
  x:SetTexture(c[1], c[2], c[3], c[4] or 1)
end
-- cor de raridade: azul e roxo do jogo somem em letra pequena no fundo escuro
function T.raro(hex) return T.blizz and ({ ["|cff0070dd"] = "|cff3d9bff", ["|cffa335ee"] = "|cffc06bff" })[hex] or hex end

-- lista com rolagem. alt(dado) = altura; nova(linha) cria as peças; pinta(linha, dado, i) preenche; clica(dado, linha)
function T.lista(pai, w, a, alt, nova, pinta, clica)
  local L = CreateFrame("Frame", nil, pai); L:SetWidth(w); L:SetHeight(a); L:EnableMouseWheel(true)
  L.ini, L.dados, L.linhas = 1, {}, {}
  L.tr = T.risco(L, K.s3); L.tr:SetWidth(3); L.tr:SetPoint("TOPRIGHT", L, "TOPRIGHT", 0, 0); L.tr:SetHeight(a)
  L.ba = T.risco(L, K.linha2, "OVERLAY"); L.ba:SetWidth(3)
  L.vazio = T.texto(L, 12, K.mudo2, "CENTER", w - 40); L.vazio:SetPoint("TOP", L, "TOP", 0, -26)
  local function linha(k)
    local r = L.linhas[k]
    if r then return r end
    r = CreateFrame("Button", nil, L); r:SetWidth(w - 6); L.linhas[k] = r
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.f = T.risco(r, K.nada, "BACKGROUND"); r.f:SetAllPoints(r)
    r.li = T.risco(r, K.linha, "BORDER"); r.li:SetHeight(1); r.li:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0); r.li:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, 0)
    function r:Fundo(c) self.cf = c; fundo(self.f, c) end
    r:SetScript("OnClick", function(s, bt)
      local d = s.dado
      if bt == "RightButton" then if d and d.id and not d.titulo then D.naLista(d.id, d.nome) end; return end
      if L.solta and CursorHasItem() then return L.solta() end
      -- shift+clique: nome para a busca ou link no chat; ctrl+clique: provador
      if d and d.id and IsModifiedClick() then
        local link = d.link or select(2, GetItemInfo(D.item(d.id)))
        if link then return HandleModifiedItemClick(link) end
      end
      if clica and d then clica(d, s) end
    end)
    r:SetScript("OnReceiveDrag", function() if L.solta then L.solta() end end)
    r:SetScript("OnEnter", function(s) if clica and not (s.dado and s.dado.titulo) then fundo(s.f, K.acentof) end; local d = s.dado; if s.entra then s.entra(s) elseif d and d.id then D.dicaItem(s, d.id, d.nome, d.link) end end)
    r:SetScript("OnLeave", function(s) fundo(s.f, s.cf or K.nada); GameTooltip:Hide() end)
    nova(r); return r
  end
  local function maximo()  -- última posição de início que ainda enche a tela
    local s, i = 0, #L.dados
    while i >= 1 do s = s + alt(L.dados[i]); if s > a then break end; i = i - 1 end
    return math.max(1, i + 1)
  end
  function L:Mostra()
    local n, m = #self.dados, maximo()
    if self.ini > m then self.ini = m end
    local y, k, i, vis = 0, 0, self.ini, 0
    while i <= n do
      local d = self.dados[i]; local q = alt(d)
      if y + q > a then break end
      k = k + 1; vis = vis + 1
      local r = linha(k); r.dado, r.i = d, i
      r:SetHeight(q); r:ClearAllPoints(); r:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -y)
      r:Fundo(K.nada); pinta(r, d, i); r:Show()
      y = y + q; i = i + 1
    end
    for j = k + 1, #self.linhas do self.linhas[j]:Hide() end
    if m > 1 then
      local t = math.max(24, a * vis / n)
      self.ba:SetHeight(t); self.ba:ClearAllPoints(); self.ba:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, -(a - t) * (self.ini - 1) / (m - 1)); self.ba:Show(); self.tr:Show()
    else self.ba:Hide(); self.tr:Hide() end
    if n == 0 then self.vazio:Show() else self.vazio:Hide() end
  end
  -- põe na ordem escolhida sem mexer na tabela original; cada grupo com título é ordenado por dentro
  local function arruma(d)
    local o = L.ord; local c = o and L.cols and L.cols[o[1]]
    if not c then return d end
    local r, g = {}, {}
    local function solta()
      table.sort(g, function(a, b)
        if a.v ~= b.v then
          if a.v == nil then return false elseif b.v == nil then return true end
          if o[2] < 0 then return a.v > b.v end
          return a.v < b.v
        end
        return a.k < b.k
      end)
      for _, x in ipairs(g) do r[#r + 1] = x.d end; g = {}
    end
    for k, x in ipairs(d) do
      if x.titulo then solta(); r[#r + 1] = x
      else local v = c[2](x); if type(v) == "string" then v = v:lower() elseif v ~= v then v = nil end; g[#g + 1] = { d = x, v = v, k = k } end
    end
    solta(); return r
  end
  -- títulos clicáveis em cima da lista: 1º clique ordena, 2º inverte, 3º volta à ordem normal.
  -- cols: { nome, valor(dado), 1ª direção, x, lado, dica }; chave guarda a escolha; refaz: monta de novo em vez de só reordenar
  -- padrao: { coluna, direção } que vale quando ninguém escolheu outra
  function L:Titulos(chave, cols, refaz, padrao)
    self.padrao = padrao
    local cfg = D.db.cfg; cfg.ord = cfg.ord or {}
    self.cols, self.ord, self.cb = cols, chave and cfg.ord[chave] or padrao, self.cb or {}
    if not self.fx then self.fx = T.risco(self, K.s2, "BORDER"); self.fx:SetHeight(18); self.fx:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 1); self.fx:SetPoint("BOTTOMRIGHT", self, "TOPRIGHT", 0, 1) end
    local function ve()
      for i, b in ipairs(self.cb) do
        local c = cols[i]
        if not c then b:Hide() else
          local on, e = self.ord and self.ord[1] == i, c[5] == "LEFT"
          local q = (on or b.em) and K.kpi or K.mudo; b.t:SetTextColor(q[1], q[2], q[3], 1)
          b.t:ClearAllPoints(); b.t:SetPoint(c[5], b, c[5], 0, 0); b.t:SetText(D.L(c[1])); b:SetWidth(b.t:GetStringWidth() + 14)
          b:ClearAllPoints(); b:SetPoint(e and "BOTTOMLEFT" or "BOTTOMRIGHT", self, "TOPLEFT", c[4], 1)
          b.s:ClearAllPoints(); local w = b.t:GetStringWidth() + 3; b.s:SetPoint(c[5], b, c[5], e and w or -w, 0)
          if on then b.s:SetTexture("Interface\\AddOns\\dgfneer\\img\\" .. (self.ord[2] > 0 and "sobe" or "desce") .. ".tga"); b.s:Show() else b.s:Hide() end
          b:Show()
        end
      end
    end
    for i in ipairs(cols) do if not self.cb[i] then
      local b = CreateFrame("Button", nil, self); self.cb[i] = b; b:SetHeight(18); b:SetFrameLevel(self:GetFrameLevel() + 3)
      b.t = T.texto(b, 11, K.mudo); b.s = T.img(b, "sobe", 8, K.kpi)
      b:SetScript("OnClick", function() b.clica() end)
      b:SetScript("OnEnter", function() b.em = true; b.ve(); GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(D.L(b.dica or "Clique para ordenar."), 1, 1, 1, 1, 1); if b.dica then GameTooltip:AddLine(D.L("Clique para ordenar."), .37, .82, .81) end; GameTooltip:Show() end)
      b:SetScript("OnLeave", function() b.em = nil; b.ve(); GameTooltip:Hide() end)
    end end
    for i, b in ipairs(self.cb) do b.ve, b.dica = ve, cols[i] and cols[i][6]
      b.clica = function()
        local o, d = self.ord, cols[i][3]
        if not o or o[1] ~= i then o = { i, d } elseif o[2] == d then o = { i, -d } else o = nil end
        self.ord = o or padrao; if chave then cfg.ord[chave] = o end
        ve(); self.ini = 1; if refaz then refaz() else self:Dados(self.cru or {}) end
      end
    end
    ve()
  end
  function L:Dados(d, fica) self.cru = d; self.dados = arruma(d); if not fica then self.ini = 1 end; self:Mostra() end
  L:SetScript("OnMouseWheel", function(s, d) s.ini = math.max(1, s.ini - d * 3); s:Mostra() end)
  return L
end
