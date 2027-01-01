-- Preço na dica de qualquer item e lucro na janela de profissão.
local _, D = ...
local TR = D.L
local R, H = D.R, D.T.hex

local function dica(tt)
  if tt.dgf or not D.r then return end
  local _, link = tt:GetItem(); local id = D.id(link)
  if not id then return end
  tt.dgf = true
  local cfg = D.db.cfg
  if cfg.dPreco then D.dicaPreco(tt, id) end
  local ok, porque = D.combinaItem(link)
  if ok ~= nil and cfg.dStats then tt:AddLine(D.corCombina(ok)); tt:AddLine(porque, .77, .79, .78, 1) end
  local vend = cfg.dVend and select(11, GetItemInfo(link))
  if vend and vend > 0 then tt:AddDoubleLine(TR"Vendedor paga", D.din(vend), .77, .79, .78, 1, 1, 1) end
  local de = cfg.dDes and D.desencantar(link)
  if de then tt:AddDoubleLine(TR"Desencantar rende uns", D.din(de), .77, .79, .78, 1, 1, 1) end
  tt:Show()
end
function D.dicaPreco(tt, id)
  local x, l, t = R.info(id), D.anuncios(id)
  local ls = R.linhas(l); local p = ls[1] and ls[1].p
  local est = D.estima(id)
  if not x.base and not p and not est then return end
  local cor = D.T.hex.bom
  tt:AddLine(cor .. "dgfneer|r")
  if x.base then tt:AddDoubleLine(x.prov and TR"Mediana de agora" or TR"Normal de 30 dias", D.din(x.base), .77, .79, .78, 1, 1, 1) end
  if est then tt:AddDoubleLine(TR"Esta peça, com qualquer stat", TR"uns " .. D.din(est), .77, .79, .78, 1, 1, 1) end
  if p then
    local d = ""
    if x.base then local n, g = R.nivel(p, x.base); d = "  " .. (g == 1 and H.bom or g == 3 and H.ruim or H.mudo) .. n:lower() .. "|r" end
    tt:AddDoubleLine(TR"Menor na AH (" .. (D.quando(t) == TR"agora" and TR"agora" or TR"há " .. D.quando(t)) .. ")", D.din(p) .. d, .77, .79, .78, 1, 1, 1)
  end
  local g = D.plano(id)
  if g.un and g.lucro >= 100 then tt:AddLine(H.bom .. TR"Compre " .. D.num(g.un) .. TR" un. até " .. D.din(g.ate) .. H.bom .. TR" e revenda a " .. D.din(g.venda) .. "|r") end
end
for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
  tt:HookScript("OnTooltipSetItem", dica)
  tt:HookScript("OnTooltipCleared", function(s) s.dgf = nil end)
end

-- a dica completa do jogo (atributos, nível, descrição) com os nossos preços embaixo; mais(): linhas extras
-- procura um item exato na Auction House, de qualquer tela
function D.naLista(id, nome)
  nome = nome or id and D.nome(id)
  if nome and nome ~= "?" then GameTooltip:Hide(); D.pesquisar('"' .. nome .. '"', "lista") end
end
local vigia = CreateFrame("Frame"); vigia:Hide()
function D.dicaItem(s, id, nome, link, mais)
  local tt = GameTooltip; vigia:Hide()
  if not id then return end
  local function monta()
    local l = link or select(2, GetItemInfo(D.item(id)))
    tt:SetOwner(s, "ANCHOR_RIGHT")
    if l then tt:SetHyperlink(l)
    else
      -- item que este jogo ainda não viu: pede ao servidor e completa quando chegar
      local x = D.item(id); tt:SetHyperlink(type(x) == "number" and "item:" .. x .. ":0:0:0:0:0:0:0" or x)
      tt:ClearLines(); tt:SetText(nome or D.nome(id)); tt:AddLine(TR"Carregando os detalhes...", .77, .79, .78)
      if D.r and D.db.cfg.dPreco then D.dicaPreco(tt, id) end
    end
    if mais then mais(tt) end
    tt:AddLine(TR"Botão direito: ver na AH", .37, .82, .81)
    tt:Show(); return l
  end
  if monta() then return end
  local t, passo = 0, 0
  vigia:SetScript("OnUpdate", function(v, e)
    t, passo = t + e, passo + e
    if t > 8 or not tt:IsShown() or not tt:IsOwned(s) then return v:Hide() end
    if passo < .2 then return end
    passo = 0
    if select(2, GetItemInfo(D.item(id))) then v:Hide(); monta() end
  end)
  vigia:Show()
end
-- área que mostra a dica do item em cima de um ícone ou nome parado e leva para a AH no clique; qual() devolve id, nome
function D.zonaItem(pai, x, y, w, a, qual)
  local z = CreateFrame("Button", nil, pai); z:RegisterForClicks("LeftButtonUp", "RightButtonUp"); z:SetPoint("TOPLEFT", pai, "TOPLEFT", x, y); z:SetWidth(w); z:SetHeight(a); z:SetFrameLevel(pai:GetFrameLevel() + 5); z:EnableMouse(true)
  z:SetScript("OnEnter", function(s) local id, nome = qual(); if id then D.dicaItem(s, id, nome) end end)
  z:SetScript("OnLeave", function() GameTooltip:Hide() end)
  z:SetScript("OnClick", function() local id, nome = qual(); if id then D.naLista(id, nome) end end)
  return z
end

-- melhor preço conhecido de um material: o vendedor comum não entra na conta
function D.preco(id) local ls = R.linhas((D.anuncios(id))); return ls[1] and ls[1].p or R.info(id).base end
function D.receita(i)
  local id = D.id(GetTradeSkillItemLink(i))
  if not id then return nil end
  local custo, falta = 0, 0
  for k = 1, GetTradeSkillNumReagents(i) do
    local _, _, q = GetTradeSkillReagentInfo(i, k); local p = D.preco(D.id(GetTradeSkillReagentItemLink(i, k)) or 0)
    if p then custo = custo + p * q else falta = falta + 1 end
  end
  local a, b = GetTradeSkillNumMade(i); local un = ((a or 1) + (b or a or 1)) / 2
  local x, agora = R.info(id), D.preco(id)
  local vende = x.base and agora and math.min(x.base, agora) or agora or x.base -- o menor entre o normal e o de agora
  return { custo = custo, falta = falta, vende = vende and vende * un, lucro = vende and vende * un * R.LIQ - custo }
end
local s, bt
local function materiais() -- receita aberta -> lista de compras com o item e os materiais
  local i = GetTradeSkillSelectionIndex()
  if not i or i < 1 then return end
  local n, o = GetTradeSkillInfo(i), {}
  if D.id(GetTradeSkillItemLink(i)) then o[1] = n end
  for k = 1, GetTradeSkillNumReagents(i) do local r = GetTradeSkillReagentInfo(i, k); if r then o[#o + 1] = r end end
  D.listaTemp(n, o)
end
local function mostra(i)
  if not bt then
    -- barra pendurada embaixo da janela do jogo (a moldura termina uns 72 acima do fim do quadro): não cobre nada dela
    local g = D.T.quadro(TradeSkillFrame, 340, 42, D.T.cor.sup, D.T.cor.linha2, 10); g:SetPoint("TOPLEFT", TradeSkillFrame, "BOTTOMLEFT", 12, 70); g:EnableMouse(true)
    bt = D.T.botao(g, 112, 26, TR"Buscar materiais", materiais, "cheio"); bt:SetPoint("RIGHT", g, "RIGHT", -8, 0)
    s = D.T.texto(g, 12, D.T.cor.txt, "LEFT", 204); s:SetPoint("LEFT", g, "LEFT", 10, 0)
    bt.dica = TR"Procura na AH o item e tudo que a receita usa."
  end
  local r = i and i > 0 and D.r and D.receita(i)
  if not r or not r.vende then return s:SetText("") end
  s:SetText(TR"Materiais " .. D.din(r.custo) .. (r.falta > 0 and H.ruim .. " + " .. r.falta .. TR" sem preço|r" or "") .. TR"  vende " .. D.din(r.vende) .. "\n" .. (r.lucro >= 0 and H.bom .. TR"Lucro de " or H.ruim .. TR"Prejuízo de ") .. D.din(math.abs(r.lucro)) .. "|r")
end
local feito
local function engata() if not feito and TradeSkillFrame_SetSelection then feito = true; hooksecurefunc("TradeSkillFrame_SetSelection", mostra) end end
D.em("ADDON_LOADED", function(n) if n == "Blizzard_TradeSkillUI" then engata() end end)
D.quer("pronto", engata)
