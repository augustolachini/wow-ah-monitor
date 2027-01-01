-- Janela principal: faixa do título, menu ao lado e uma tela por vez, como no site.
local _, D = ...
local TR = D.L
local T, K = D.T, D.T.cor
local W, A, LADO = 900, 606, 176
local J = CreateFrame("Frame", "dgfneerJanela", UIParent); D.J = J
J:SetWidth(W); J:SetHeight(A); J:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 34, -84)
J:SetFrameStrata("MEDIUM"); J:SetToplevel(true); J:EnableMouse(true); J:SetMovable(true); J:SetClampedToScreen(true); J:SetClampRectInsets(-22, 0, 22, 0); J:Hide()
J.ouro = true; T.caixa(J, K.fundo, K.linha2, 14)
T.muda(function() T.pedra(J, .24, .19, .14, 5) end)
D.telas, D.ordem = {}, {}

local faixa = T.quadro(J, W - 2, 50, K.faixa, nil, 13); faixa:SetPoint("TOPLEFT", J, "TOPLEFT", 1, -1)
local emenda = T.risco(faixa, K.faixa, "BORDER"); emenda:SetHeight(16); emenda:SetPoint("BOTTOMLEFT", faixa, "BOTTOMLEFT", 0, 0); emenda:SetPoint("BOTTOMRIGHT", faixa, "BOTTOMRIGHT", 0, 0)
faixa:EnableMouse(true); faixa:RegisterForDrag("LeftButton")
faixa:SetScript("OnDragStart", function() J:StartMoving() end); faixa:SetScript("OnDragStop", function() J:StopMovingOrSizing(); D.encaixa() end)
local marca = T.texto(faixa, 26); marca:SetPoint("TOPLEFT", faixa, "TOPLEFT", 88, -5); marca:SetText("DGFNEER")
local sobre = T.texto(faixa, 12, K.txt); sobre:SetPoint("TOPLEFT", faixa, "TOPLEFT", 89, -32)
T.muda(function()
  -- faixa de pedra marrom, título com a letra das quests, X vermelho do jogo
  faixa:SetBackdrop(nil); emenda:Hide(); faixa:ClearAllPoints(); faixa:SetPoint("TOPLEFT", J, "TOPLEFT", 6, -6); faixa:SetWidth(W - 12); faixa:SetHeight(45)
  T.pedra(faixa, .62, .45, .27, 0)
  marca:SetFont("Fonts\\MORPHEUS.TTF", 25); marca:SetTextColor(1, .82, 0, 1); marca:ClearAllPoints(); marca:SetPoint("TOPLEFT", J, "TOPLEFT", 88, -6)
  sobre:SetFont(T.TITULO, 11); sobre:ClearAllPoints(); sobre:SetPoint("TOPLEFT", J, "TOPLEFT", 89, -36)
end)
local fecha = CreateFrame("Button", nil, faixa); fecha:SetWidth(26); fecha:SetHeight(26); fecha:SetPoint("RIGHT", faixa, "RIGHT", -12, 0)
local xis = T.img(fecha, "xis", 20, K.txt); xis:SetPoint("CENTER", fecha, "CENTER", 0, 0)
T.muda(function() xis:SetTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up"); xis:SetVertexColor(1, 1, 1, 1); xis:SetWidth(32); xis:SetHeight(32) end)
-- acende ao passar o mouse e afunda ao clicar
local XB, brilho = "Interface\\Buttons\\UI-Panel-MinimizeButton-", fecha:CreateTexture(nil, "OVERLAY")
brilho:SetTexture(XB .. "Highlight"); brilho:SetBlendMode("ADD"); brilho:SetWidth(32); brilho:SetHeight(32); brilho:SetPoint("CENTER", fecha, "CENTER", 0, 0); brilho:Hide()
local function xisEstado(em, baixo)
  if T.blizz then xis:SetTexture(XB .. (baixo and "Down" or "Up")); if em then brilho:Show() else brilho:Hide() end
  else local c = em and K.ruim or K.txt; xis:SetVertexColor(c[1], c[2], c[3], 1) end
end
fecha:SetScript("OnEnter", function(s) s.em = true; xisEstado(true); GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(TR"Fechar", 1, 1, 1); GameTooltip:Show() end)
fecha:SetScript("OnLeave", function(s) s.em = nil; xisEstado(); GameTooltip:Hide() end)
fecha:SetScript("OnMouseDown", function(s) xisEstado(s.em, true) end); fecha:SetScript("OnMouseUp", function(s) xisEstado(s.em) end)
fecha:SetScript("OnHide", function(s) s.em = nil; xisEstado() end)
fecha:SetScript("OnClick", function() J:Hide(); if D.naAH then CloseAuctionHouse() end end)
local orig = T.botao(faixa, 112, 32, TR"Janela original", function() J:Hide() end); orig:SetPoint("RIGHT", fecha, "LEFT", -8, 0)
orig.dica = TR"Mostra a Auction House normal do jogo. Para voltar, clique na aba dgfneer ou digite /dgf."

local sub = T.risco(J, K.s2, "ARTWORK"); sub:SetPoint("TOPLEFT", J, "TOPLEFT", 1, -51); sub:SetWidth(W - 2); sub:SetHeight(24)
T.muda(function() sub:SetPoint("TOPLEFT", J, "TOPLEFT", 6, -51); sub:SetWidth(W - 12) end)
local fonte = T.texto(J, 11.5, K.mudo); fonte:SetPoint("TOPLEFT", J, "TOPLEFT", 90, -57)
-- medalha do goblin: sai pelo topo e pela lateral, mas para antes dos textos e do primeiro botão
local topo = CreateFrame("Frame", nil, J); topo:SetWidth(104); topo:SetHeight(104); topo:SetPoint("TOPLEFT", J, "TOPLEFT", -21, 20); topo:SetFrameLevel(faixa:GetFrameLevel() + 3)
local gob = T.img(topo, "goblin", 100); gob:SetPoint("CENTER", topo, "CENTER", 0, 0)
T.muda(function() gob:SetTexture("Interface\\AddOns\\dgfneer\\img\\goblin_redondo.tga"); gob:SetWidth(104); gob:SetHeight(104) end)

-- menu
local lado = T.quadro(J, LADO - 26, 1); lado:SetPoint("TOPLEFT", J, "TOPLEFT", 14, -88)
local bts = {}
local function ouro() return GetMoney() end
local cart = T.quadro(J, LADO - 26, 98, K.sup, K.linha, 12); cart:SetPoint("BOTTOMLEFT", J, "BOTTOMLEFT", 14, 14)
local ct1 = T.texto(cart, 11, K.mudo2); ct1:SetPoint("TOPLEFT", cart, "TOPLEFT", 12, -10); ct1:SetText(TR"Meu ouro")
local ct2 = T.texto(cart, 19, K.kpi); ct2:SetPoint("TOPLEFT", cart, "TOPLEFT", 12, -24)
local bw = T.botao(cart, LADO - 50, 28, TR"Atualizar preços", function() D.abrir("scan") end); bw:SetPoint("BOTTOM", cart, "BOTTOM", 0, 12)
bw.acao = true; bw.dica = TR"Abre a tela para escanear a AH."

-- D.tela("id", "Nome no menu", "Título", montar(f), mostrar(f)): cada tela é criada na primeira vez que abre
-- ordem do menu: os quatro de todo dia em destaque; embaixo do risco, o resto. 
local MENU = { ah = 1, vender = 2, meus = 3, bids = 4, giro = 5, oport = 6, comprar = 7, oficina = 8, listas = 9, scan = 10 }
-- o dgfneer tem três partes, escolhidas no alto. Só a da Auction House tem menu ao lado; as outras usam a janela inteira
local PARTES = { { "ah", "Auction House", "ic_ah", 122 }, { "dungeons", TR"Dungeons e Raids", "ic_dungeons", 134 }, { "perfil", TR"Personagem", "ic_perfil", 104 } }
local SEC, ultima, pts = { dungeons = "dungeons", perfil = "perfil", opcoes = "opcoes" }, {}, {}
function D.parte(id) return SEC[id or D.aberta or "ah"] or "ah" end
do local x = 306
  for _, p in ipairs(PARTES) do
    local b = T.botao(faixa, p[4], 32, p[2], function() D.abrir(ultima[p[1]] or p[1]) end); b:SetPoint("LEFT", faixa, "LEFT", x, 0); x = x + p[4] + 6; pts[p[1]] = b
    b.ic = T.img(b, p[3], 17); b.ic:SetPoint("CENTER", b, "LEFT", 17, 0); b.t:ClearAllPoints(); b.t:SetPoint("LEFT", b, "LEFT", 30, 0); T.muda(function() b.t:SetFont(T.TITULO, 11); b.t:SetPoint("LEFT", b, "LEFT", 30, T.meio(32, true)) end)
    b.dica = p[1] == "ah" and TR"Comprar, vender, oportunidades e preços." or p[1] == "dungeons" and TR"Mapa com o caminho, bosses, loot e quests." or TR"O teu personagem e o código para o site."; b:Liga(false)
  end
  local e = T.botao(faixa, 30, 32, "", function() D.abrir("opcoes") end); e:SetPoint("LEFT", faixa, "LEFT", x, 0); e.ic = T.img(e, "ic_opcoes", 17); e.ic:SetPoint("CENTER", e, "CENTER", 0, 0); e.dica = TR"Opções"; pts.opcoes = e; e:Liga(false)
end
local div = T.risco(lado, K.linha2); div:SetHeight(1); div:SetPoint("TOPLEFT", lado, "TOPLEFT", 4, -190); div:SetPoint("TOPRIGHT", lado, "TOPRIGHT", -4, -190)
function D.tela(id, menu, tit, montar, mostrar)
  local t = { id = id, menu = menu, tit = tit, montar = montar, mostrar = mostrar }
  D.telas[id] = t; table.insert(D.ordem, id)
  local n = MENU[id]
  if not n then return end
  local alto = n <= 4
  local b = T.botao(lado, LADO - 26, alto and 40 or 26, "", function() D.abrir(id) end, alto and "forte" or "liso"); bts[id] = b
  b:SetPoint("TOPLEFT", lado, "TOPLEFT", 0, alto and -(n - 1) * 46 or -196 - (n - 5) * 26)
  b.ic = T.img(b, "ic_" .. id, alto and 21 or 17); b.ic:SetPoint("CENTER", b, "LEFT", 19, 0)
  b.t:ClearAllPoints(); b.t:SetPoint("LEFT", b, "LEFT", 35, 0); b.t:SetFont(T.FONTE, alto and 14 or 12); T.muda(function() b.t:SetFont(T.TITULO, alto and 12 or 11)
    if alto then b.t:SetPoint("LEFT", b, "LEFT", 35, T.meio(40)); b.ic:SetPoint("CENTER", b, "LEFT", 19, -40 / 44) end end); b:Texto(menu); b:Estado()
  b.n = T.texto(b, 11, K.mudo, "RIGHT"); b.n:SetPoint(alto and "TOPRIGHT" or "RIGHT", b, alto and "TOPRIGHT" or "RIGHT", -8, alto and -4 or 0) -- no canto de cima: ao lado, encostava no nome
  t.bt = b
end
function D.conta(id, n) if bts[id] then bts[id].n:SetText(n or "") end end

function D.cabeca()
  ct2:SetText(D.din(ouro()))
  local a = D.telas[D.aberta or "ah"]
  sobre:SetText(((D.reino or ""):gsub("%-", " · ")))
  if a and a.frase and D.parte() ~= "ah" and D.scan.est == "parado" then return fonte:SetText(a.frase()) end
  local u, t = D.scan.ultimo(), ""
  t = u and (u.pronto and TR"Preços que vieram no addon: há " or u.site and TR"Preços do site: há " or TR"Preços do teu scan: há ") .. D.quando(u.t):gsub(TR"^agora$", TR"instantes") or D.semDados and T.hex.ruim .. TR"Falta a pasta dgfneer_historico em Interface/AddOns, ou ela está desligada na lista de AddOns|r" or TR"Ainda sem preços: clique em Atualizar preços"
  bw:Liga(not u or time() - u.t > 6 * 3600)
  if u or not D.semDados then t = t .. (D.base.t > 0 and TR"    ·    Preço normal até " .. date("%d/%m %H:%M", D.base.t) or TR"    ·    Sem preços de base: o normal vai sair dos teus scans") end
  if D.scan.est ~= "parado" then t = T.hex.bom .. D.scan.txt .. "|r" end
  if not D.naAH then t = t .. TR"    ·    |cffff7a66Abra a Auction House para comprar e vender|r" end
  if T.blizz then t = t:gsub("|cffff7a66", T.hex.ruim) end
  fonte:SetText(t)
end
function D.abrir(id)
  local t = D.telas[id]
  if id == "comprar" and D.aberta ~= id then D.volta = D.aberta end
  local sec = D.parte(id); local largo = sec ~= "ah"; ultima[sec] = id
  for k, b in pairs(pts) do b:Liga(k == sec) end
  if largo then lado:Hide(); cart:Hide(); orig:Hide() else lado:Show(); cart:Show(); orig:Show() end
  if not t.f then
    t.f = CreateFrame("Frame", nil, J); t.f:SetPoint("TOPLEFT", J, "TOPLEFT", largo and 14 or LADO, -88); t.f:SetPoint("BOTTOMRIGHT", J, "BOTTOMRIGHT", -14, 14)
    t.f.w, t.f.a = W - (largo and 14 or LADO) - 14, A - 88 - 14
    t.montar(t.f)
  end
  for k, x in pairs(D.telas) do if x.f then if k == id then x.f:Show() else x.f:Hide() end end; if bts[k] then bts[k]:Liga(k == id) end end
  D.aberta = id; D.corpoVe(id == "comprar" or id == "giro" or id == "ah" and D.ahDetalhe()); J:Show(); D.cabeca()
  if t.mostrar then t.mostrar(t.f) end
end
function D.alternar() if J:IsShown() then J:Hide() else D.abrir(D.aberta or "ah") end end
local function atual() if J:IsShown() and D.aberta then D.cabeca(); local t = D.telas[D.aberta]; if t.mostrar then t.mostrar(t.f) end end end

D.em("PLAYER_MONEY", function() if J:IsShown() then D.cabeca() end end)
D.quer("scan", function() if J:IsShown() then D.cabeca() end end)
D.quer("precos", atual)

-- o que foi escrito antes de saber o idioma
-- cada botão do tamanho do próprio texto, com a mesma folga dos dois lados, nos dois idiomas
local function larguras()
  -- as letras mudam de largura conforme a tela: a fila termina sempre a 8 da "Janela original" e cresce para a esquerda
  orig:SetWidth(math.max(104, math.ceil(orig.t:GetStringWidth()) + 24))
  local x = W - 12 - 12 - 26 - 8 - orig:GetWidth() - 8 - 30
  pts.opcoes:ClearAllPoints(); pts.opcoes:SetPoint("LEFT", faixa, "LEFT", x, 0)
  for i = #PARTES, 1, -1 do local p = PARTES[i]; local b = pts[p[1]]; local w = math.ceil(b.t:GetStringWidth()); w = w > 20 and 30 + w + 12 or p[4]; x = x - w - 6; b:SetWidth(w); b:ClearAllPoints(); b:SetPoint("LEFT", faixa, "LEFT", x, 0) end
end
D.quer("pronto", function()
  if not D.db.cfg.en then return larguras() end
  ct1:SetText(D.L(ct1:GetText()))
  for _, b in ipairs({ orig, bw }) do b:Texto(D.L(b.t:GetText())) end
  for id, b in pairs(bts) do b:Texto(D.L(D.telas[id].menu)) end
  for _, b in pairs(pts) do b:Texto(D.L(b.t:GetText())) end
  larguras()
end)

-- com o dgfneer aberto, a janela original some (fechar de verdade encerraria a conversa com o leiloeiro)
local antes
local function original(mostra)
  if not AuctionFrame then return end
  if mostra then
    if antes then AuctionFrame:SetScale(antes); AuctionFrame:SetAlpha(1); antes = nil end
  elseif D.naAH and not antes then
    antes = AuctionFrame:GetScale(); AuctionFrame:SetScale(.001); AuctionFrame:SetAlpha(0)
  end
end
-- o jogo reserva a largura da janela original, menor que a nossa: empurra a vizinha (Mining, personagem...) para o lado
function D.encaixa()
  if not (J:IsShown() and D.naAH and GetUIPanel) or InCombatLockdown() then return end
  for _, lugar in ipairs({ "left", "center", "right" }) do
    local f = GetUIPanel(lugar)
    if f and f ~= AuctionFrame and f:IsShown() and f:GetLeft() and J:GetRight() then
      local e = f:GetScale(); local esq, dir, larg = J:GetLeft(), J:GetRight(), f:GetWidth() * e
      if f:GetLeft() * e < dir and f:GetRight() * e > esq then
        local x = math.min(dir - 8, UIParent:GetWidth() - larg) -- sem espaço: encosta na borda da tela, por cima
        f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x / e, -84 / e); f:Raise()
      end
    end
  end
end
J:SetScript("OnShow", function() original(false); D.encaixa() end)
J:SetScript("OnHide", function() original(true); if D.naAH and UpdateUIPanelPositions and not InCombatLockdown() then UpdateUIPanelPositions(AuctionFrame) end end)
for _, n in ipairs({ "ShowUIPanel", "UpdateUIPanelPositions" }) do if _G[n] then hooksecurefunc(n, function() D.encaixa() end) end end

-- faixa no alto da tela quando os preços pedidos online chegam (o jogo só relê os arquivos com um clique)
local av
function D.chegou()
  if not av then
    av = T.quadro(UIParent, 420, 48, K.sup, K.linha2, 12); av:SetPoint("TOP", UIParent, "TOP", 0, -24); av:SetFrameStrata("DIALOG"); av:EnableMouse(true)
    local t = T.texto(av, 13, K.txt); t:SetPoint("LEFT", av, "LEFT", 16, 0); t:SetText(TR"Já dá para carregar os preços.")
    local b = T.botao(av, 130, 28, TR"Carregar agora", function()
      if InCombatLockdown() then return D.msg(TR"Espere sair do combate para carregar.") end
      if D.scan.est ~= "parado" then return D.msg(TR"Espere o scan terminar ou pause antes de carregar.") end
      ReloadUI()
    end, "cheio"); b:SetPoint("RIGHT", av, "RIGHT", -46, 0)
    local x = CreateFrame("Button", nil, av); x:SetWidth(24); x:SetHeight(24); x:SetPoint("RIGHT", av, "RIGHT", -12, 0)
    T.img(x, "xis", 16, K.mudo):SetPoint("CENTER", x, "CENTER", 0, 0); x:SetScript("OnClick", function() av:Hide() end)
  end
  av:Show()
end

-- aba na janela original, sem mexer nas abas do jogo
local aba
D.quer("ah", function(aberta)
  if not aberta then J:Hide(); original(true); return end
  if not aba and AuctionFrame then
    aba = T.botao(AuctionFrame, 86, 24, "dgfneer", function() D.abrir(ultima.ah or "ah") end, "cheio")
    aba:SetPoint("TOPRIGHT", AuctionFrame, "TOPRIGHT", -40, -13); aba:SetFrameLevel(AuctionFrame:GetFrameLevel() + 20)
  end
  if D.db.cfg.abrir then D.abrir(ultima.ah or "ah") end
  if J:IsShown() then original(false); D.encaixa() end
end)
-- Esc fecha a janela quando a AH não está aberta
table.insert(UISpecialFrames, "dgfneerJanela")
