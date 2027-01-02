-- Na AH agora: quem mais vende o item escolhido em Vender, onde o teu anúncio entra na fila e se compensa comprar o barato para revender.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex

-- de quem são os anúncios de um preço: nome, quantos são ou "?" quando o preço veio do scan, que não guarda vendedor
local function quem(l)
  if l.meu == l.an then return TR"Tu", true end
  local nome, n, visto = nil, 0, {}
  for _, a in ipairs(l.lista) do if a.dono and not visto[a.dono] then visto[a.dono] = true; nome = a.dono; n = n + 1 end end
  return n > 1 and n .. TR" vendedores" or nome or "?"
end
local function dica(s, l)
  GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(D.din(l.p) .. TR" cada", 1, 1, 1)
  for k, a in ipairs(l.lista) do
    if k > 8 then GameTooltip:AddLine("...", .6, .6, .6); break end
    GameTooltip:AddDoubleLine((a.meu and TR"Tu" or a.dono or TR"Vendedor não informado") .. ((a.n or 1) > 1 and "  x" .. a.n or ""), TR"pilha de " .. a.q .. "  " .. D.din(a.b), .77, .79, .78, 1, 1, 1)
  end
  GameTooltip:AddLine(l.meu == l.an and TR"Clique para usar este mesmo preço." or TR"Clique para anunciar logo abaixo deste preço.", .37, .82, .81); GameTooltip:Show()
end

-- usa(p): põe o preço no formulário
function D.telaConcorrentes(pai, w, a, usa)
  local c = T.quadro(pai, w, a, K.sup, K.linha, 12); local item
  local tit = T.texto(c, 13, K.txt); tit:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -10); tit:SetText(TR"Na AH agora")
  local hora = T.texto(c, 11, K.mudo2, "RIGHT"); hora:SetPoint("TOPRIGHT", c, "TOPRIGHT", -14, -12)
  local l1 = T.texto(c, 11.5, K.mudo, "LEFT", w - 28); l1:SetHeight(13); l1:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -29)
  local l2 = T.texto(c, 11.5, K.mudo, "LEFT", w - 28); l2:SetHeight(13); l2:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -45)
  local lis = T.lista(c, w - 14, a - 84 - 46, function() return 21 end, function(r)
    r.p = T.texto(r, 12.5, K.txt); r.p:SetPoint("LEFT", r, "LEFT", 7, 0)
    r.u = T.texto(r, 12, K.mudo, "RIGHT"); r.u:SetPoint("RIGHT", r, "LEFT", 124, 0)
    r.d = T.texto(r, 12, K.mudo, "LEFT", 96); r.d:SetHeight(13); r.d:SetPoint("LEFT", r, "LEFT", 140, 0)
    r.n = T.texto(r, 12, K.mudo, "RIGHT"); r.n:SetPoint("RIGHT", r, "LEFT", w - 28, 0)
  end, function(r, d)
    local nome, meu = nil, d.eu; if not d.eu then nome, meu = quem(d) end
    local cor = d.eu and K.ouro or meu and K.acento or K.mudo
    r.p:SetText(D.din(d.p)); r.u:SetText(D.num(d.un)); r.d:SetText(d.eu and TR"Teu preço aqui" or nome); r.d:SetTextColor(cor[1], cor[2], cor[3], 1)
    local b = item.x.base; local k = b and not d.eu and R.grupo(d.p, b) or 2
    r.n:SetText(b and (k == 1 and H.bom or k == 3 and H.ruim or H.mudo) .. math.floor(d.p / b * 100 + .5) .. "%|r" or "-")
    if d.eu then r:Fundo(K.acentof) end
    r.entra = function(s) if d.eu then GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(TR"Onde o teu anúncio entra com o preço escrito ao lado.", 1, 1, 1, 1, 1); GameTooltip:Show() else dica(s, d) end end
  end, function(d) if not d.eu then usa(d.meu == d.an and d.p or R.baixar(d.p)) end end)
  lis:SetPoint("TOPLEFT", c, "TOPLEFT", 7, -84)
  lis:Titulos("concorrentes", { { TR"Cada", function(d) return d.p end, 1, 7, "LEFT", TR"Preço de cada unidade." }, { TR"Un.", function(d) return d.un end, -1, 124, "RIGHT", TR"Quantas unidades estão à venda neste preço." },
    { TR"Vendedor", function(d) return d.eu and TR"Teu preço aqui" or (quem(d)) end, 1, 140, "LEFT", TR"Quem está vendendo. Passe o mouse na linha para ver cada pilha. O scan não guarda quem vende: aí aparece ?." }, { TR"% do normal", function(d) return d.p end, 1, w - 28, "RIGHT", TR"Quanto o preço é do normal de 30 dias. 100% é o próprio normal." } })
  local av = T.texto(c, 11.5, K.mudo, "LEFT", w - 168); av:SetPoint("LEFT", c, "BOTTOMLEFT", 14, 23)
  local b = T.botao(c, 130, 26, TR"Comprar e revender", function() if item and item.vai then item.vai() end end); b:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -12, 10)
  b.dica = TR"Abre o plano em Revender: o que comprar e por quanto anunciar depois. Nada é comprado antes de tu confirmar."

  -- s: item escolhido; ls: preços; p: preço do formulário; un: unidades que tu vai anunciar
  function c:Item(s, ls, p, un, buscando)
    if not s then
      item = nil; l1:SetText(TR"Escolha um item para ver os concorrentes."); l2:SetText(TR"Clicar num concorrente põe o teu preço logo abaixo."); hora:SetText(""); av:SetText(""); b:Hide(); lis.vazio:SetText(""); lis:Dados({}); return
    end
    local troca = not item or item.id ~= s.id
    item = { id = s.id, x = s.x }
    local lista, t, vivo = D.anuncios(s.id)
    hora:SetText(buscando and TR"buscando..." or vivo and H.bom .. TR"ao vivo|r" or t > 0 and (D.quando(t) == TR"agora" and TR"agora" or TR"há " .. D.quando(t)) or "")
    tit:SetText((vivo or buscando) and TR"Na AH agora" or TR"No último scan")
    local an, tot, gente, n, meus = 0, 0, {}, 0, 0
    for _, l in ipairs(ls) do an = an + l.an - l.meu; for _, a in ipairs(l.lista) do local q = a.q * (a.n or 1); if a.meu then meus = meus + q else tot = tot + q end; if a.dono and not a.meu and not gente[a.dono] then gente[a.dono] = true; n = n + 1 end end end
    local bids = 0; for _, a in ipairs(lista) do if (a.b or 0) <= 0 then bids = bids + (a.n or 1) end end
    local dia = s.x.v or 0
    l1:SetText(an == 0 and (bids > 0 and TR"Ninguém com buyout. Só com bid: " .. D.num(bids) .. "." or #ls > 0 and TR"Só tu está vendendo." or TR"Ninguém está vendendo este item.")
      or D.num(tot) .. TR" un. em " .. D.num(an) .. (an > 1 and TR" anúncios" or TR" anúncio") .. (meus > 0 and TR", mais " .. D.num(meus) .. TR" tuas" or n > 0 and TR" de " .. n .. (n > 1 and TR" vendedores" or TR" vendedor") or "")
      .. (dia > 0 and " · " .. (dia >= 20 and D.num(dia) or (string.format("%.1f", dia):gsub("%.", ","))) .. TR"/dia" or ""))
    -- o que mudou desde o último scan
    local m0, t0 = D.menorScan(s.id); local m = ls[1] and ls[1].p; local tx = ""
    if t0 > 0 and t - t0 > 1800 then
      local u0 = 0; for _, z in ipairs(D.scan.lista(s.id) or {}) do if z.b > 0 then u0 = u0 + z.q * (z.n or 1) end end
      local r = m and m0 and m / m0 - 1
      tx = TR"Há " .. D.quando(t0) .. ": " .. (m0 and TR"menor " .. D.din(m0) .. ", " .. D.num(u0) .. TR" un." or TR"ninguém vendia")
        .. (r and (math.abs(r) < .03 and TR" · igual" or r > 0 and " · " .. H.bom .. TR"subiu " .. D.pct(r) .. "|r" or " · " .. H.ruim .. TR"caiu " .. D.pct(-r) .. "|r") or "")
    elseif s.x.base then tx = TR"Preço normal: " .. D.din(s.x.base) end
    l2:SetText(tx)
    local d, pos = {}, p and p > 0
    for _, l in ipairs(ls) do if pos and l.p > p then d[#d + 1] = { eu = true, p = p, un = un }; pos = nil end; d[#d + 1] = l end
    if pos then d[#d + 1] = { eu = true, p = p, un = un } end
    lis.vazio:SetText(""); lis:Dados(d, not troca)
    -- comprar o barato e revender
    local g = D.plano(s.id, lista, D.db.cfg.cabe and GetMoney() or nil)
    b:Hide()
    if g and g.un then
      av:SetText(TR"Compra " .. D.num(g.un) .. TR" un." .. TR" por " .. D.din(g.custo) .. ".\n" .. H.bom .. TR"Revende e lucra " .. D.din(g.lucro) .. "|r")
      b:Show(); item.vai = function() D.revender(s.id, s.nome) end
    else -- por que não compensa
      local m = ls[1]; local barato = m and m.meu < m.an and s.x.base and m.p <= s.x.base * R.BARATO; local q = g and g.motivo
      av:SetText(#ls == 0 and "" or H.mudo .. (not s.x.base and TR"Sem histórico: não dá para saber se está barato." or not barato and TR"Nada barato para revender agora."
        or q == "dia" and TR"Barato, mas tem mais do que vende em um dia." or q == "ouro" and TR"Barato, mas não cabe no teu ouro."
        or q == "sem" and TR"Barato, mas sem vendas anotadas." or TR"Barato, mas revender rende menos de " .. D.db.cfg.giro.roi .. "%.") .. "|r")
    end
  end
  c:Item(nil); return c
end
