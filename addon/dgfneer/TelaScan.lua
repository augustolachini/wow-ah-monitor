-- Scan: pegar a AH inteira, ver o andamento e os scans guardados.
local _, D = ...
local TR = D.L
local T, K, H = D.T, D.T.cor, D.T.hex
local aj
local tx, ba, fu, b1, b2, b3, b4, lista, W, largura

local function pinta()
  largura(D.extra())
  -- só dá para saber do ajudante pelo que ele gravou antes da tela carregar
  local viu = D.ajuda and time() - D.ajuda < 9000
  aj:SetText(viu and H.bom .. TR"O \"Jogar com dgfneer\" estava aberto. Pode clicar.|r" or TR"Antes, abra o programa \"Jogar com dgfneer\", na pasta do addon.")
  local s = D.scan; local on = s.est ~= "parado"
  tx:SetText(s.txt or (D.naAH and TR"Pronto para escanear." or TR"Abra a Auction House para escanear."))
  ba:SetWidth(math.max(1, W * math.min(1, s.prog or 0))); if (s.prog or 0) > 0 then ba:Show() else ba:Hide() end
  b4:Pode(not on); b1:Pode(D.naAH and not on); if on then b3:Show() else b3:Hide() end
  local g = not on and s.meio()
  b1:Texto(g and TR"Continuar scan" or TR"Escanear AH"); if g then b2:Show(); b2:Pode(D.naAH) else b2:Hide() end
  if g and not s.txt then tx:SetText(TR"Scan pausado na página " .. g.pag .. TR" de " .. g.paginas .. TR", com " .. D.num(g.lidos) .. TR" anúncios salvos."); s.prog = g.pag / g.paginas end
  local d = {}
  for i, x in ipairs(D.r.scans) do d[i] = x end
  if D.r.parcial then d[#d + 1] = D.r.parcial end
  if D.site then d[#d + 1] = D.site end
  local a = lista.cru or {}
  if #d ~= #a or d[1] ~= a[1] or #d == 0 or d[#d] ~= a[#d] then lista:Dados(d) end
end
D.tela("scan", TR"Atualizar preços", TR"Atualizar preços", function(f)
  -- escanear é o principal: cartão grande, com o andamento dentro; o site fica ao lado, pequeno
  local A, SW = 212, 196; local cw = f.w - SW - 12
  W = cw - 36
  local a = T.quadro(f, cw, A, K.sup, K.acento, 12); a:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  local at = T.texto(a, 19); at:SetPoint("TOPLEFT", a, "TOPLEFT", 18, -14); at:SetText(TR"Escanear a AH")
  local an = T.texto(a, 12, K.kpi, "RIGHT"); an:SetPoint("TOPRIGHT", a, "TOPRIGHT", -18, -20); an:SetText(TR"uns 20 minutos")
  local ae = T.texto(a, 12, K.mudo, "LEFT", W); ae:SetPoint("TOPLEFT", a, "TOPLEFT", 18, -44)
  ae:SetText(TR"Lê todos os anúncios de agora, página por página. Enquanto isso não dá para pesquisar nem comprar. Pode pausar e continuar em até 1 hora.")
  tx = T.texto(a, 13, K.txt, "LEFT", W); tx:SetPoint("TOPLEFT", a, "TOPLEFT", 18, -96)
  fu = T.quadro(a, W, 14, K.s3, nil, 5); fu:SetPoint("TOPLEFT", a, "TOPLEFT", 18, -130)
  ba = T.risco(fu, K.acento, "OVERLAY"); ba:SetHeight(10); ba:SetPoint("LEFT", fu, "LEFT", 2, 0)
  b1 = T.botao(a, 190, 38, TR"Escanear AH", function() D.scan.iniciar() end, "cheio"); b1:SetPoint("BOTTOMLEFT", a, "BOTTOMLEFT", 18, 14)
  b3 = T.botao(a, 96, 38, TR"Pausar", function() D.scan.parar() end); b3:SetPoint("LEFT", b1, "RIGHT", 8, 0)
  b2 = T.botao(a, 136, 38, TR"Começar de novo", function() D.scan.iniciar(true) end); b2:SetPoint("LEFT", b1, "RIGHT", 8, 0)
  local s = T.quadro(f, SW, A, K.sup, K.linha, 12); s:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  local st = T.texto(s, 12.5, K.mudo); st:SetPoint("TOPLEFT", s, "TOPLEFT", 14, -17); st:SetText(TR"Extra: pelo site")
  local se = T.texto(s, 11, K.mudo2, "LEFT", SW - 28); se:SetPoint("TOPLEFT", s, "TOPLEFT", 14, -44); se:SetText(TR"Traz em segundos os preços de um scan já pronto. A tela do jogo recarrega.")
  aj = T.texto(s, 11, K.mudo2, "LEFT", SW - 28); aj:SetPoint("TOPLEFT", s, "TOPLEFT", 14, -104)
  b4 = T.botao(s, SW - 28, 26, TR"Atualizar pelo site", function() D.scan.pelosite() end); b4:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", 14, 14)
  W = W - 4
  -- sem o extra, escanear ocupa a tela toda
  function largura(extra)
    local q = extra and cw or f.w; W = q - 40
    a:SetWidth(q); fu:SetWidth(W + 4); ae:SetWidth(W + 4); tx:SetWidth(W + 4); if extra then s:Show() else s:Hide() end
  end
  local g = T.quadro(f, f.w, f.a - A - 12, K.sup, K.linha, 12); g:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -A - 12)
  local t = T.texto(g, 11, K.mudo2); t:SetPoint("TOPLEFT", g, "TOPLEFT", 16, -11); t:SetText(TR"Teus 3 últimos scans e o que veio pronto. Tudo é salvo sozinho.")
  lista = T.lista(g, f.w - 20, f.a - A - 12 - 57, function() return 38 end, function(r)
    r.n = T.texto(r, 13); r.n:SetPoint("LEFT", r, "LEFT", 8, 0); r.s = T.texto(r, 12, K.mudo, "RIGHT"); r.s:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.q = T.texto(r, 12, K.mudo, "RIGHT"); r.q:SetPoint("RIGHT", r, "LEFT", f.w - 190, 0)
  end, function(r, d)
    r.n:SetText(date("%d/%m/%Y %H:%M", d.t)); r.q:SetText(D.num(d.n)); r.s:SetText((d.pronto and TR"veio no addon" or d.site and TR"do site" or TR"levou " .. (d.dur < 90 and d.dur .. " s" or math.floor(d.dur / 60 + .5) .. " min")) .. (d.completo and "" or " · " .. H.ruim .. TR"incompleto|r"))
  end)
  lista:SetPoint("TOPLEFT", g, "TOPLEFT", 10, -49)
  lista:Titulos("scan", { { TR"Quando", function(d) return d.t end, -1, 8, "LEFT" }, { TR"Anúncios", function(d) return d.n end, -1, f.w - 190, "RIGHT" }, { TR"Demora", function(d) return d.dur end, 1, f.w - 36, "RIGHT" } }); lista.vazio:SetText(TR"Nenhum scan ainda.")
end, pinta)
D.quer("scan", function() local t = D.telas.scan; if t.f and t.f:IsVisible() then pinta() end end)
