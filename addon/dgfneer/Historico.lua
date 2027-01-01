-- Histórico de um item: menor preço de cada dia guardado e o que tu já anunciou dele.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex

-- guarda cada anúncio teu: hora, pilha, quantas pilhas e buyout da pilha (0 = só bid)
function D.anotar(id, q, n, b, l)
  local p = D.r.postei[id] or {}
  table.insert(p, 1, { t = time(), q = q, n = n, b = b, l = l })
  while #p > 20 do table.remove(p) end
  D.r.postei[id] = p
end
-- Série longa do item (dgfneer_historico/Series.lua, se existir): 11 letras por ponto = hora, menor, mediana e unidades
local function num(s, i, n) local v = 0; for k = i, i + n - 1 do local b = s:byte(k); v = v * 90 + b - (b > 92 and 36 or 35) end; return v end
local function preco(v) return v > 0 and math.exp(v / 30000) or nil end
local function pontos(id)
  local o, s = {}, DGFNEER_SERIE and DGFNEER_SERIE.itens[id]
  if s then for i = 1, #s - 10, 11 do
    local m = preco(num(s, i + 3, 3))
    o[#o + 1] = { t = DGFNEER_SERIE.ini + num(s, i, 3) * 3600, p = m, m = preco(num(s, i + 6, 3)), q = math.floor(math.exp(num(s, i + 9, 2) / 500) - .5) }
  end end
  local fim = #o > 0 and o[#o].t or 0
  -- o que veio depois disso são os teus scans; por último, o preço de agora
  local meu = {}
  for dia, p, q in (D.r.hist[id] or ""):gmatch("(%d+):(%d+):(%d+)") do
    local t = math.min(tonumber(dia) * 86400 + 43200, time())
    if t > fim + 43200 then meu[#meu + 1] = { t = t, p = tonumber(p), q = tonumber(q) } end
  end
  table.sort(meu, function(a, b) return a.t < b.t end)
  local l, t, vivo = D.anuncios(id)
  if vivo then
    local ls, un, med = R.linhas(l)
    if ls[1] then
      while #meu > 0 and meu[#meu].t > t - 43200 do table.remove(meu) end
      if t > fim then meu[#meu + 1] = { t = t, p = ls[1].p, m = med > 0 and med or nil, q = un } end
    end
  end
  for _, x in ipairs(meu) do o[#o + 1] = x end
  return o
end
D.pontos = pontos

local PER = { { "Tudo", 0 }, { "1 ano", 365 }, { "90 dias", 90 }, { "30 dias", 30 }, { "7 dias", 7 } }
local EIXO, PASSO, ALTO, BARRA = 46, 2, 138, 26
local function curto(c) -- preço em pouco espaço, para o eixo
  local G, S, C = unpack(D.moeda)
  if c >= 1e6 then return D.num(c / 1e4) .. G elseif c >= 1e4 then return (("%.1f"):format(c / 1e4):gsub("%.0$", "")) .. G
  elseif c >= 100 then return math.floor(c / 100 + .5) .. S end
  return math.floor(c + .5) .. C
end
-- gráfico: menor preço, mediana e unidades à venda, com o ponto de cada dia no mouse
local function grafico(pai, w)
  local G = CreateFrame("Frame", nil, pai); G:SetWidth(w); G:SetHeight(248)
  local bt, tudo, vis = {}, {}, {}
  local larg = (w - 5 * 4) / 6
  local res = T.texto(G, 11.5, K.mudo, "LEFT"); res:SetPoint("TOPLEFT", G, "TOPLEFT", 0, -24)
  local P = CreateFrame("Frame", nil, G); P:SetWidth(w - EIXO); P:SetHeight(ALTO + BARRA + 6); P:SetPoint("TOPLEFT", G, "TOPLEFT", EIXO, -46); P:EnableMouse(true)
  local W = w - EIXO; local N = math.floor(W / PASSO)
  local eixo, traco = {}, {}
  for i = 0, 3 do
    local r = T.risco(P, K.linha, "BACKGROUND"); r:SetHeight(1); r:SetPoint("TOPLEFT", P, "TOPLEFT", 0, -ALTO * i / 3); r:SetWidth(W)
    eixo[i] = T.texto(G, 10.5, K.mudo2, "RIGHT"); eixo[i]:SetPoint("RIGHT", P, "TOPLEFT", -5, -ALTO * i / 3)
  end
  local function serie(cor, camada) local o = {}; for k = 1, N do local x = T.risco(P, cor, camada); x:SetWidth(PASSO); x:Hide(); o[k] = x end; return o end
  local qt, md, mn = serie(K.linha2, "BORDER"), serie(K.roxo, "ARTWORK"), serie(K.acento, "OVERLAY")
  for _, x in ipairs(qt) do x:SetWidth(1) end
  local dx = {}; for i = 1, 3 do dx[i] = T.texto(G, 10.5, K.mudo2, i == 1 and "LEFT" or i == 3 and "RIGHT" or "CENTER") end
  dx[1]:SetPoint("TOPLEFT", P, "BOTTOMLEFT", 0, -3); dx[2]:SetPoint("TOP", P, "BOTTOM", 0, -3); dx[3]:SetPoint("TOPRIGHT", P, "BOTTOMRIGHT", 0, -3)
  local lx = 2
  for i, z in ipairs({ { K.acento, TR"Menor preço" }, { K.roxo, TR"Mediana" }, { K.linha2, TR"Unidades à venda" } }) do
    local c = T.risco(G, z[1]); c:SetWidth(12); c:SetHeight(i == 3 and 8 or 3); c:SetPoint("LEFT", G, "TOPLEFT", lx, -240)
    local s = T.texto(G, 11, K.mudo, "LEFT"); s:SetPoint("LEFT", c, "RIGHT", 5, 0); s:SetText(z[2]); lx = lx + ({ 104, 84, 0 })[i]
  end
  local vz = T.texto(G, 12, K.mudo2, "CENTER", W - 30); vz:SetPoint("CENTER", P, "TOPLEFT", W / 2, -ALTO / 2)
  local mira = T.risco(P, K.mudo2, "OVERLAY"); mira:SetWidth(1); mira:SetHeight(ALTO + BARRA + 6); mira:Hide()
  local bola = T.risco(P, K.txt, "OVERLAY"); bola:SetWidth(6); bola:SetHeight(6); bola:Hide()
  local ini, fim, topo
  local function xis(t) return fim > ini and (t - ini) / (fim - ini) * W or W / 2 end
  local function alt(v) return math.max(0, math.min(1, v / topo)) * ALTO end
  -- cada coluna vai do valor de entrada ao de saída, passando pelos pontos que caem nela
  local function linha(tx, campo)
    local p = {}; for _, z in ipairs(vis) do if z[campo] then p[#p + 1] = { xis(z.t), alt(z[campo]) } end end
    local k = 1
    local function em(x) -- valor na posição x; x só cresce
      while p[k + 1] and p[k + 1][1] < x do k = k + 1 end
      local a, b = p[k], p[k + 1]
      if not b or x <= a[1] then return a[2] end
      return b[1] == a[1] and b[2] or a[2] + (b[2] - a[2]) * math.min(1, (x - a[1]) / (b[1] - a[1]))
    end
    local j = 1
    for c = 1, N do
      local x, x2 = (c - 1) * PASSO, c * PASSO
      if #p == 0 or x2 < p[1][1] or x > p[#p][1] then tx[c]:Hide() else
        local a = em(x); local b = em(x2); local lo, hi = math.min(a, b), math.max(a, b)
        while p[j] and p[j][1] <= x2 do if p[j][1] >= x then lo, hi = math.min(lo, p[j][2]), math.max(hi, p[j][2]) end; j = j + 1 end
        tx[c]:ClearAllPoints(); tx[c]:SetPoint("BOTTOMLEFT", P, "TOPLEFT", x, lo - ALTO - 1); tx[c]:SetHeight(math.max(2, hi - lo + 1)); tx[c]:Show()
      end
    end
  end
  local function desenha()
    local dias = PER[D.db.cfg.graf or 3][2]
    mira:Hide(); bola:Hide(); vis = {}
    local corte = dias > 0 and time() - dias * 86400 or 0
    for _, z in ipairs(tudo) do if z.p and z.t >= corte then vis[#vis + 1] = z end end
    local v = {}; for i, z in ipairs(vis) do v[i] = z.p end
    local maxi = 0; for _, x in ipairs(v) do maxi = math.max(maxi, x) end
    local mini = v[1] or 0; for _, x in ipairs(v) do mini = math.min(mini, x) end
    local med = R.mediana(v)
    -- de 90 dias para cima, junta o que cai no mesmo lugar: senão os últimos dias viram um borrão. O último ponto fica como é
    if #vis > 2 and (dias == 0 or dias >= 90) then
      local g = (vis[#vis].t - vis[1].t) / 90
      local o, a, id = {}, nil, nil
      local function fecha()
        if not a then return end
        local P1, M1, q = {}, {}, 0; for _, z in ipairs(a) do P1[#P1 + 1] = z.p; if z.m then M1[#M1 + 1] = z.m end; q = q + (z.q or 0) end
        o[#o + 1] = { t = a[math.ceil(#a / 2)].t, p = R.mediana(P1), m = R.mediana(M1), q = math.floor(q / #a + .5), junto = #a > 1 }
      end
      for i = 1, #vis - 1 do local k = math.floor((vis[i].t - vis[1].t) / g); if k ~= id then fecha(); a, id = {}, k end; a[#a + 1] = vis[i] end
      fecha(); o[#o + 1] = vis[#vis]; vis = o
      v = {}; for i, z in ipairs(vis) do v[i] = z.p end
    end
    for i = 1, 3 do dx[i]:SetText("") end; for i = 0, 3 do eixo[i]:SetText("") end
    if #vis < 2 then
      for c = 1, N do qt[c]:Hide(); md[c]:Hide(); mn[c]:Hide() end
      res:SetText(""); vz:SetText(#tudo > 1 and TR"Sem preços neste período. Escolha um período maior." or TR"Ainda sem histórico para desenhar. Cada scan guarda um dia."); return
    end
    vz:SetText("")
    table.sort(v)
    local alto = v[math.max(1, math.ceil(#v * .95))]
    topo = math.min(v[#v], alto * 2.5) * 1.08 -- um pico isolado não achata o resto
    local mm = {}; for _, z in ipairs(vis) do if z.m then mm[#mm + 1] = z.m end end; table.sort(mm)
    if #mm > 0 then topo = math.max(topo, math.min(mm[math.max(1, math.ceil(#mm * .9))], alto * 2) * 1.05) end -- a mediana também cabe
    local corta = maxi > topo
    ini, fim = vis[1].t, vis[#vis].t
    res:SetText(TR"Mín " .. H.txt .. D.din(mini) .. "|r   " .. TR"Mediana " .. H.txt .. D.din(med) .. "|r   " .. TR"Máx " .. H.txt .. D.din(maxi) .. "|r" .. (corta and TR" (fora do quadro)" or ""))
    for i = 0, 3 do eixo[i]:SetText(i == 3 and "0" or curto(topo * (3 - i) / 3)) end
    local f = fim - ini > 200 * 86400 and "%m/%Y" or "%d/%m"
    dx[1]:SetText(date(f, ini)); dx[2]:SetText(date(f, math.floor((ini + fim) / 2))); dx[3]:SetText(date(f, fim))
    linha(md, "m"); linha(mn, "p")
    local mq = 1; for _, z in ipairs(vis) do mq = math.max(mq, z.q or 0) end
    local k = 1
    for c = 1, N do
      local x = (c - .5) * PASSO
      while vis[k + 1] and math.abs(xis(vis[k + 1].t) - x) <= math.abs(xis(vis[k].t) - x) do k = k + 1 end
      local h = (vis[k].q or 0) / mq * BARRA
      if h <= 0 then qt[c]:Hide() else qt[c]:ClearAllPoints(); qt[c]:SetPoint("BOTTOMLEFT", P, "BOTTOMLEFT", (c - 1) * PASSO, 0); qt[c]:SetHeight(math.max(1, h)); qt[c]:Show() end
    end
  end
  function G.noX(x) -- ponto mais perto do mouse
    if #vis < 2 then return end
    local m, d
    for _, z in ipairs(vis) do local e = math.abs(xis(z.t) - x); if not d or e < d then m, d = z, e end end
    local px = xis(m.t)
    mira:ClearAllPoints(); mira:SetPoint("TOPLEFT", P, "TOPLEFT", px, 0); mira:Show()
    bola:ClearAllPoints(); bola:SetPoint("CENTER", P, "TOPLEFT", px, alt(m.p) - ALTO); bola:Show()
    if G.em ~= m then
      G.em = m; GameTooltip:SetOwner(P, "ANCHOR_TOP"); GameTooltip:SetText(date(not m.junto and time() - m.t < 11 * 86400 and "%d/%m/%Y  %H:%M" or "%d/%m/%Y", m.t), 1, 1, 1)
      GameTooltip:AddDoubleLine(TR"Menor preço", D.din(m.p), .77, .79, .78, 1, 1, 1)
      if m.m then GameTooltip:AddDoubleLine(TR"Mediana", D.din(m.m), .77, .79, .78, 1, 1, 1) end
      GameTooltip:AddDoubleLine(TR"Unidades à venda", D.num(m.q or 0), .77, .79, .78, 1, 1, 1); GameTooltip:Show()
    end
  end
  P:SetScript("OnEnter", function() P.dentro = true end)
  P:SetScript("OnLeave", function() P.dentro, G.em = nil, nil; mira:Hide(); bola:Hide(); GameTooltip:Hide() end)
  P:SetScript("OnUpdate", function() if P.dentro then G.noX((GetCursorPosition()) / P:GetEffectiveScale() - P:GetLeft()) end end)
  -- períodos e, por último, a lista dia a dia no lugar do gráfico
  for i = 1, 6 do
    bt[i] = T.botao(pai, i == 6 and larg + 10 or larg - 2, 20, i == 6 and TR"Dia a dia" or TR(PER[i][1]), function() D.db.cfg.graf = i; G.em = nil; G.troca() end); bt[i]:SetPoint("TOPLEFT", G, "TOPLEFT", (i - 1) * (larg + 2), 0)
  end
  T.muda(function() bt[6].t:SetFont(T.FONTE, 12) end)
  function G.troca()
    local k = D.db.cfg.graf or 3
    for i, b in ipairs(bt) do b:Liga(i == k) end
    if k == 6 then G:Hide(); G.lista:Show() else G.lista:Hide(); G:Show(); desenha() end
  end
  function G:Dados(o) tudo = o; G.em = nil; G.troca() end
  return G
end

local function listaDias(pai, w, a)
  local base, topo, maior
  local F = T.lista(pai, w, a, function(d) return d.titulo and 24 or 20 end, function(r)
    r.a = T.texto(r, 12, K.mudo); r.a:SetPoint("LEFT", r, "LEFT", 8, 0)
    r.v = T.risco(r, K.acento); r.v:SetHeight(9); r.v:SetPoint("LEFT", r, "LEFT", 62, 0)
    r.p = T.texto(r, 12, K.txt, "RIGHT"); r.p:SetPoint("RIGHT", r, "RIGHT", -112, 0)
    r.d = T.texto(r, 11, K.mudo2, "RIGHT"); r.d:SetPoint("RIGHT", r, "RIGHT", -66, 0)
    r.q = T.texto(r, 11, K.mudo2, "RIGHT"); r.q:SetPoint("RIGHT", r, "RIGHT", -8, 0)
  end, function(r, d)
    r.v:Hide(); r.p:SetText(""); r.d:SetText(""); r.q:SetText("")
    if d.titulo then r.a:SetText(H.txt .. d.titulo .. "|r"); return end
    if d.post then
      r.a:SetText(date("%d/%m", d.post.t) .. "   " .. d.post.n .. "x " .. (d.post.q > 1 and TR"pilha de " .. d.post.q or TR"avulso"))
      r.p:SetText(d.post.b > 0 and D.din(d.post.b / d.post.q) or TR"só bid"); r.q:SetText(d.post.b > 0 and TR"cada" or ""); return
    end
    r.a:SetText(date("%d/%m", d.dia * 86400 + 43200)); r.p:SetText(D.din(d.p)); r.q:SetText(D.num(d.q) .. TR" un.")
    local c = K.mudo2
    if base then local g = R.grupo(d.p, base); c = g == 1 and K.acento or g == 3 and K.ruim or K.mudo2
      r.d:SetText((g == 1 and H.bom or g == 3 and H.ruim or H.mudo) .. string.format("%+d%%", math.floor((d.p / base - 1) * 100 + .5)) .. "|r") end
    r.v:SetTexture(c[1], c[2], c[3], 1); r.v:SetWidth(math.max(2, (w - 62 - 200) * math.min(1, d.p / maior))); r.v:Show()
  end)
  F.vazio:SetText(TR"Ainda sem histórico deste item. Cada scan guarda um dia.")
  F:Titulos("hist", { { TR"Dia", function(d) return d.post and d.post.t / 86400 or d.dia end, -1, 8, "LEFT" }, { TR"Preço", function(d) if d.post then return d.post.b > 0 and d.post.b / d.post.q or nil end; return d.p end, 1, w - 118, "RIGHT" },
    { "%", function(d) return base and d.p and d.p / base or nil end, 1, w - 72, "RIGHT", TR"Quanto está acima ou abaixo do normal." }, { TR"Un.", function(d) if d.post then return d.post.q * d.post.n end; return d.q end, -1, w - 14, "RIGHT" } })
  function F:Item(id, b, pts)
    base, maior = b, 1
    -- um valor por dia, o último de cada um, nos 90 dias mais novos
    local o, d, v, ult = {}, {}, {}, nil
    for i = #pts, 1, -1 do
      local x = pts[i]; if #o >= 90 or time() - x.t > 90 * 86400 then break end
      local dia = math.floor(x.t / 86400)
      if x.p and dia ~= ult then ult = dia; o[#o + 1] = { dia = dia, p = x.p, q = x.q or 0 }; v[#o] = x.p end
    end
    local m = R.mediana(v); for _, x in ipairs(o) do if x.p <= m * 3 then maior = math.max(maior, x.p) end end -- um dia maluco não achata os outros
    local ps = D.r.postei[id] or {}
    if #ps > 0 then d[1] = { titulo = TR"O que tu anunciou" }; for _, x in ipairs(ps) do d[#d + 1] = { post = x } end end
    if #o > 0 then d[#d + 1] = { titulo = TR"Menor preço por dia" }; for _, x in ipairs(o) do d[#d + 1] = x end end
    self:Dados(d)
  end
  return F
end

-- aba Histórico: o gráfico ou a lista dia a dia
function D.telaHist(pai, w, a)
  local C = CreateFrame("Frame", nil, pai); C:SetWidth(w); C:SetHeight(a)
  local g = grafico(C, w); g:SetPoint("TOPLEFT", C, "TOPLEFT", 0, 0); C.g = g
  local l = listaDias(C, w, a - 46); l:SetPoint("TOPLEFT", C, "TOPLEFT", 0, -46); l:Hide(); g.lista = l
  function C:Item(id, b) local p = pontos(id); l:Item(id, b, p); g:Dados(p) end
  return C
end
