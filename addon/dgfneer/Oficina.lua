-- Oficina: o que dá lucro criar com as tuas profissões, com os preços da AH. As contas são as da Oficina do site:
-- material pelo MAIOR entre o preço de agora e o normal (ou vendedor, ou feito por ti); venda pelo MENOR entre os dois, menos 5%.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local PROF = { "Engineering", "Mining", "Blacksmithing", "Jewelcrafting", "Alchemy", "Tailoring", "Leatherworking", "Enchanting", "Inscription", "Cooking" }
local AH, NPC, LIQ, FATIA = 1, 2, 1 - R.CORTE, .25

-- profissões do personagem: { nome = skill }
local function minhas()
  local m = {}; for _, x in ipairs(D.profissoes()) do if D.receitas[x[1]] then m[x[1]] = x[2] end end
  return m
end
-- receitas que tu sabe: lidas quando a janela da profissão abre
local function sei() D.r.chars = D.r.chars or {}; local c = D.r.chars[D.eu] or {}; D.r.chars[D.eu] = c; c.sei = c.sei or {}; return c.sei end
local esperando
local function ler()
  if not D.r or IsTradeSkillLinked and IsTradeSkillLinked() then return end
  local p = GetTradeSkillLine(); if p == "Smelting" then p = "Mining" end
  if not p or not D.receitas[p] then return end
  local s = sei(); local m, n = s[p] or {}, 0
  for i = 1, GetNumTradeSkills() do
    local l = GetTradeSkillRecipeLink(i); local id = l and tonumber(l:match("enchant:(%d+)"))
    if id and not m[id] then m[id] = true; n = n + 1 end
  end
  if next(m) then s[p] = m end
  if n > 0 then D.avisa("receitas") end
end
-- a janela avisa várias vezes seguidas: lê uma vez, meio segundo depois
local q = CreateFrame("Frame"); q:Hide()
q:SetScript("OnUpdate", function(s, dt) esperando = esperando - dt; if esperando <= 0 then s:Hide(); ler() end end)
local function depois() esperando = .5; q:Show() end
D.em("TRADE_SKILL_SHOW", depois); D.em("TRADE_SKILL_UPDATE", depois)

local lidas = {}
local function receitas(p)
  if lidas[p] then return lidas[p] end
  local o = {}
  local function par(s) local t = {}; for i, n in s:gmatch("(%d+):([%d%.]+)") do t[#t + 1] = { tonumber(i), tonumber(n) } end return t end
  for l in (D.receitas[p] .. "|"):gmatch("(.-)|") do
    local sp, tr, sk, cria, reag = l:match("^(%d+),(%d),(%d+),([^,]*),(.*)$")
    o[#o + 1] = { sp = tonumber(sp), tr = tr == "1", sk = tonumber(sk), outs = par(cria), reag = par(reag), prof = p }
  end
  lidas[p] = o; return o
end

-- tudo que dá lucro nas profissões pedidas; só = só as receitas que tu sabe
-- desenc(id): valor de desencantar e quantos por dia; com ela entram também os itens que valem mais desencantados
local function calcula(profs, so, desenc)
  local conhece = sei()
  local function ativa(r)
    if r.prof == "Combinar" then r.sei = nil; return true end
    local sk = profs[r.prof]; if not sk then return false end
    local c = conhece[r.prof]; r.sei = c and (c[r.sp] or r.sp == 31252) and true or false; if not c then r.sei = nil end -- nil: ainda não li essa profissão
    if so and c then return r.sei end
    return r.sei or r.sk <= sk
  end
  local todas, faz = {}, {}
  local function junta(p)
    for _, r in ipairs(receitas(p)) do if ativa(r) then
      todas[#todas + 1] = r
      if #r.outs == 1 then local i = r.outs[1][1]; faz[i] = faz[i] or {}; table.insert(faz[i], r) end
    end end
  end
  for p in pairs(profs) do junta(p) end
  junta("Combinar")
  local agora, memo = {}, {}
  local function menor(i)
    if agora[i] == nil then
      local m = false
      for _, a in ipairs((D.anuncios(i))) do if a.b > 0 and a.q > 0 and not a.meu and (not m or a.b / a.q < m) then m = a.b / a.q end end
      agora[i] = m
    end
    return agora[i]
  end
  -- jeito mais barato de conseguir 1 unidade, sem andar em círculo
  local pilha = {}
  local function obter(i)
    if memo[i] then return memo[i] end
    local p, b = menor(i), R.info(i).base
    local m = p and { c = math.max(p, b or 0), via = AH } or { c = math.huge }
    local v, podado = D.vendedor[i], false
    if v and v <= m.c then m = { c = v, via = NPC } end
    pilha[i] = true
    for _, r in ipairs(faz[i] or {}) do
      local c, preso = 0, false
      for _, x in ipairs(r.reag) do if pilha[x[1]] then preso = true end end
      if preso then podado = true else
        for _, x in ipairs(r.reag) do c = c + obter(x[1]).c * x[2] end
        c = c / r.outs[1][2]; if c < m.c * .98 then m = { c = c, via = r } end
      end
    end
    pilha[i] = nil
    if not podado or not next(pilha) then memo[i] = m end
    return m
  end
  local o = {}
  for _, r in ipairs(todas) do
    local custo, rec, dia, conf = 0, 0, nil, true
    for _, x in ipairs(r.reag) do custo = custo + obter(x[1]).c * x[2] end
    if custo < math.huge then
      for _, x in ipairs(r.outs) do
        local f, p = R.info(x[1]), menor(x[1])
        local v = f.base and p and math.min(p, f.base) or f.base or 0
        rec = rec + v * x[2]
        if v > 0 then
          if f.v then dia = math.min(dia or 1e9, f.v * FATIA / x[2]) end
          if f.prov or not f.v then conf = false end
        end
      end
      rec = rec * LIQ
      if desenc and #r.outs == 1 then
        local v, vd, firme, sai = desenc(r.outs[1][1])
        if v and v * r.outs[1][2] - custo >= 100 then
          local d = { r = r, id = r.outs[1][1], custo = custo, rec = v * r.outs[1][2], lucro = v * r.outs[1][2] - custo, dia = vd and vd / r.outs[1][2], conf = firme, desenc = true, sai = sai, via = {} }
          for k, x in ipairs(r.reag) do d.via[k] = obter(x[1]) end
          d.ordem = d.lucro * (d.dia or .1); o[#o + 1] = d; if d.rec > rec then rec = 0 end
        end
      end
      if rec - custo >= 100 and (not dia or dia > 0) then
        local d = { r = r, id = r.outs[1][1], custo = custo, rec = rec, lucro = rec - custo, dia = dia, conf = conf, via = {} }
        for k, x in ipairs(r.reag) do d.via[k] = obter(x[1]) end
        -- sem vendas por dia conhecidas, conta como uma a cada 10 dias: não passa na frente do que se sabe que vende
        d.ordem = d.lucro * (dia or .1); o[#o + 1] = d
      end
    end
  end
  table.sort(o, function(a, b) if a.ordem ~= b.ordem then return a.ordem > b.ordem end return a.r.sp < b.r.sp end)
  return o
end
D.oficina = calcula

local f, lista, det, chips, bsei, dica, sel, qual, so = nil, nil, nil, {}, nil, nil, nil, nil, nil
function D.nomeDe(r)
  if r.sp == 31252 then return TR"Prospectar " .. D.nome(r.reag[1][1]) end
  local n = D.nome(r.outs[1][1]); if n == "?" then n = r.sp > 0 and GetSpellInfo(r.sp) or "?" end
  return n
end
local function ritmo(v) return not v and TR"vendas: sem dado" or v >= 1 and TR"dá para vender " .. math.floor(v + .5) .. TR" por dia" or TR"vende 1 a cada " .. math.ceil(1 / v) .. TR" dias" end
-- limite: os que estão na bag
local function quantos() return math.max(1, math.min(sel and sel.un or 999, math.floor(tonumber(det.n.e:GetText()) or 1))) end
local function nomeD(d) return d.r and D.nomeDe(d.r) or d.nome end
local function jeito(d) return d.bag and TR"Desencantar da tua bag" or d.desenc and TR"Criar e desencantar" or nil end
local function mesmo(a, b) return a.r == b.r and a.id == b.id and a.desenc == b.desenc and a.bag == b.bag and a.preso == b.preso end
local function media(v) return (("%.1f"):format(v):gsub("%.0$", ""):gsub("%.", ",")) end
-- o material que mais pesa no que sai: { material, média }
local function vira(d)
  local m, mv
  for _, x in ipairs(d.sai) do local v = (D.cauteloso(x[1]) or 0) * x[2]; if not m or v > mv then m, mv = x, v end end
  return m
end
-- o que já é teu e rende mais desencantado, no mesmo formato das receitas
local function daBag(enc)
  local o = D.dezBag(enc)
  for _, d in ipairs(o) do d.desenc, d.custo, d.lucro = true, 0, d.rec end
  return o
end

local function detalhe()
  local d = sel
  if not d then det:Hide(); det.vz:Show(); return end
  det:Show(); det.vz:Hide()
  local r, n = d.r, quantos()
  det.ic:SetTexture(D.icone(d.id)); det.t:SetText(nomeD(d) .. (r and #r.outs == 1 and r.outs[1][2] > 1 and " x" .. r.outs[1][2] or ""))
  det.s:SetText(not r and jeito(d) .. "  ·  " .. TR"tu tem " .. d.un or d.desenc and jeito(d) .. "  ·  " .. r.prof .. " " .. r.sk or r.prof == "Combinar" and TR"Sem profissão: é só clicar no item" or r.prof .. " " .. r.sk .. "  ·  " .. (r.sei and H.bom .. TR"tu sabe|r" or r.tr and TR"ensina no treinador" or TR"receita fora do treinador"))
  local passo = (r and #r.reag or 1) + (d.desenc and #d.sai or 0) > 8 and 28 or 31 -- 9 linhas só cabem mais juntas
  for k = 1, 9 do
    local x, l = r and r.reag[k], det.m[k]
    l:SetHeight(passo - 1); l:SetPoint("TOPLEFT", det, "TOPLEFT", 10, -54 - (k - 1) * passo)
    local s = d.desenc and d.sai[k - (r and #r.reag or 1)]
    if x then
      local v, tem = d.via[k], GetItemCount(x[1], true) or 0; local quer = x[2] * n
      l.id = x[1]; l.ic:SetTexture(D.icone(x[1])); l.t:SetText(quer .. "x " .. D.nome(x[1])); l.p:SetText(D.din(v.c * quer))
      l.s:SetText((v.via == AH and TR"comprar na AH" or v.via == NPC and TR"comprar no vendedor" or v.via.prof == "Combinar" and TR"juntar ou dividir" or TR"tu mesmo faz")
        .. "  ·  " .. (tem >= quer and H.bom or "") .. TR"tenho " .. tem .. (tem >= quer and "|r" or ""))
      l:Show()
    elseif k == 1 and not r then
      l.id = d.id; l.ic:SetTexture(D.icone(d.id)); l.t:SetText(n .. "x " .. d.nome); l.p:SetText(TR"já é teu")
      l.s:SetText((d.na and TR"vender inteiro na AH renderia " or TR"o vendedor pagaria ") .. D.din(d.outro * n)); l:Show()
    elseif s then
      local q = s[2] * (r and r.outs[1][2] or 1) * n; local p = D.cauteloso(s[1])
      l.id = s[1]; l.ic:SetTexture(D.icone(s[1])); l.t:SetText(media(q) .. "x " .. D.nome(s[1])); l.p:SetText(p and H.bom .. D.din(p * q) .. "|r" or "?"); l.s:SetText(TR"sai ao desencantar, em média"); l:Show()
    else l:Hide() end
  end
  det.q:SetText(r and TR"Quantas vezes criar" or TR"Quantos desencantar")
  det.bm:Texto(r and TR"Buscar materiais" or TR"Ver materiais")
  det.bm.dica = r and TR"Busca na AH o preço de agora de cada material, para comprar." or TR"Busca na AH por quanto estão vendendo o que sai deste item."
  local cu = d.custo * n; local lu = d.rec * n - cu
  local v = { d.bag and TR"já é teu" or D.din(cu), D.din(d.rec * n), H.bom .. D.din(lu) .. (cu > 0 and "  (" .. math.floor(lu / cu * 100 + .5) .. "%)" or "") .. "|r" }
  for i, x in ipairs(det.v) do x:SetText(v[i]) end
  det.r:SetText(ritmo(d.dia) .. (not d.conf and "  ·  " .. H.ruim .. TR"confira o preço antes|r" or ""))
end
local function pinta()
  local m = minhas(); local ps, tem = {}, false
  for _, p in ipairs(PROF) do if m[p] then ps[#ps + 1] = p end end
  if qual and not m[qual] then qual = nil end
  local s = sei(); for _, p in ipairs(ps) do if (not qual or p == qual) and s[p] then tem = true end end
  local filtra = so == nil and tem or so
  local x = 0
  for i = 0, #PROF do
    local b, p = chips[i], ps[i]
    if i > 0 and not p or i == 0 and #ps < 2 then b:Hide() else
      b.p = p; b:Texto(p and p .. " " .. m[p] or TR"Todas"); b:Liga(p == qual or #ps == 1); b:ClearAllPoints(); b:SetPoint("TOPLEFT", f, "TOPLEFT", x, 0)
      local w = p and 122 or 60; b:SetWidth(w); b:Show(); x = x + w + 6
    end
  end
  bsei:Liga(filtra)
  local d = {}
  if #ps > 0 then 
    local enc = m.Enchanting
    if enc and (not qual or qual == "Enchanting") then for _, z in ipairs(daBag(enc)) do d[#d + 1] = z end end
    for _, z in ipairs(calcula(m, filtra, enc and function(id) return D.renda(id, enc) end)) do if not qual or z.r.prof == qual or z.desenc and qual == "Enchanting" then d[#d + 1] = z end end
  end
  lista.vazio:SetText(#ps == 0 and TR"Este personagem não tem profissão que cria itens." or not D.scan.ultimo() and TR"Escaneie a AH ou atualize pelo site para ver o que dá lucro." or TR"Nada dá lucro aqui com os preços de agora.")
  local falta; for _, p in ipairs(ps) do if (not qual or p == qual) and not s[p] then falta = falta or p end end
  dica:SetText(falta and TR"Abra a janela de " .. falta .. TR" uma vez para o dgfneer saber quais receitas tu tem." or m.Enchanting and qual ~= "Tailoring" and TR"Criar e vender, criar e desencantar ou desencantar o que tu tem na bag. Já sem os 5% da AH." or TR"Do que mais rende por dia para o que menos rende, já sem os 5% da AH.")
  local velho = sel; sel = nil
  for _, z in ipairs(d) do if velho and mesmo(z, velho) then sel = z end end
  sel = sel or d[1]
  lista:Dados(d, true); detalhe()
end
D.tela("oficina", TR"Oficina", TR"Oficina", function(tela)
  f = tela
  for i = 0, #PROF do chips[i] = T.botao(f, 100, 28, "", function(b) qual = b.p; so = nil; lista.ini = 1; pinta() end) end
  bsei = T.botao(f, 140, 28, TR"Só as que eu sei", function(b) so = not b.on; lista.ini = 1; pinta() end); bsei:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  bsei.dica = TR"Mostra só as receitas que o teu personagem já aprendeu. Desligado, mostra também as do teu nível que faltam aprender."
  dica = T.texto(f, 11.5, K.mudo, "LEFT", f.w - 10); dica:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -37)
  local LD = 296; local LL, A = f.w - LD - 10, f.a - 58
  local c = T.quadro(f, LL, A, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -58)
  lista = T.lista(c, LL - 16, A - 35, function() return 42 end, function(r)
    r.ic = T.icone(r, 30); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", LL - 176); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -7)
    r.s = T.texto(r, 11, K.mudo2, "LEFT", LL - 176); r.s:SetHeight(13); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -24)
    r.ic2 = T.icone(r, 30); r.ic2:SetPoint("LEFT", r, "LEFT", 54, 0) -- desencantar: o item > o que sai dele
    r.v = T.texto(r, 14, K.ouro, "CENTER"); r.v:SetPoint("CENTER", r, "LEFT", 45, 0); r.v:SetText(">")
    r.l = T.texto(r, 13, K.txt, "RIGHT"); r.l:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -7)
    r.c = T.texto(r, 11, K.mudo2, "RIGHT"); r.c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -24)
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(nomeD(d)); r.l:SetText(H.bom .. TR"Lucro " .. D.din(d.lucro) .. "|r"); r.c:SetText(d.bag and TR"já é teu" or TR"custa " .. D.din(d.custo))
    local z = d.desenc and vira(d); local dx = z and 48 or 0
    if z then r.ic2:SetTexture(D.icone(z[1])); r.ic2:Show(); r.v:Show() else r.ic2:Hide(); r.v:Hide() end
    r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 44 + dx, -7); r.n:SetWidth(LL - 176 - dx); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 44 + dx, -24); r.s:SetWidth(LL - (z and 138 or 176) - dx)
    if z then r.s:SetText((d.bag and TR"da tua bag, vira " or TR"cria e vira ") .. media(z[2] * (d.r and d.r.outs[1][2] or 1)) .. "x " .. D.nome(z[1])) else r.s:SetText((d.r and d.r.sei == false and H.ruim .. TR"falta aprender|r  ·  " or "") .. ritmo(d.dia)) end
    if sel and mesmo(sel, d) then r:Fundo(K.acentof) end
  end, function(d) sel = d; det.n:Texto("1"); lista:Mostra(); detalhe() end)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -27)
  local R1 = LL - 30
  lista:Titulos("oficina", { { TR"Item", function(d) return nomeD(d) end, 1, 6, "LEFT" }, { TR"Vendas por dia", function(d) return d.dia end, -1, 196, "RIGHT" }, { TR"Custo", function(d) return d.custo end, 1, R1 - 46, "RIGHT" }, { TR"Lucro", function(d) return d.lucro end, -1, R1, "RIGHT" }, { TR"Por dia", function(d) return d.dia and d.lucro * d.dia end, -1, R1 - 92, "RIGHT", TR"Lucro de cada vez que cria, vezes o que dá para vender por dia." } })

  det = T.quadro(f, LD, A, K.sup, K.linha, 12); det:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -58)
  det.vz = T.quadro(f, LD, A, K.sup, K.linha, 12); det.vz:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -58); det.vz:Hide()
  local w = LD - 28
  det.ic = T.icone(det, 34); det.ic:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -12)
  det.t = T.texto(det, 14, K.txt, "LEFT", w - 46); det.t:SetHeight(16); det.t:SetPoint("TOPLEFT", det, "TOPLEFT", 58, -12)
  D.zonaItem(det, 12, -10, w, 38, function() if sel then return sel.id end end)
  det.s = T.texto(det, 11, K.mudo, "LEFT", w - 46); det.s:SetHeight(13); det.s:SetPoint("TOPLEFT", det, "TOPLEFT", 58, -32)
  det.m = {}
  for k = 1, 9 do
    local l = CreateFrame("Button", nil, det); l:SetWidth(w + 8); l:SetHeight(30); l:SetPoint("TOPLEFT", det, "TOPLEFT", 10, -54 - (k - 1) * 31); det.m[k] = l
    l.ic = T.icone(l, 24); l.ic:SetPoint("LEFT", l, "LEFT", 4, 0)
    l.t = T.texto(l, 12, K.txt, "LEFT", w - 106); l.t:SetHeight(13); l.t:SetPoint("TOPLEFT", l, "TOPLEFT", 36, -3)
    l.s = T.texto(l, 10.5, K.mudo2, "LEFT", w - 40); l.s:SetHeight(12); l.s:SetPoint("TOPLEFT", l, "TOPLEFT", 36, -17)
    l.p = T.texto(l, 12, K.txt, "RIGHT"); l.p:SetPoint("TOPRIGHT", l, "TOPRIGHT", -4, -3)
    l:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    l:SetScript("OnClick", function(s, bt) if bt == "RightButton" then D.naLista(s.id) else D.verItem(s.id, D.nome(s.id)) end end)
    l:SetScript("OnEnter", function(s) D.dicaItem(s, s.id, nil, nil, function(tt) tt:AddLine(TR"Clique para ver todos os preços.", .37, .82, .81) end) end)
    l:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  det.v = {}
  for i, n in ipairs({ TR"Custo", TR"Venda, sem os 5%", TR"Lucro" }) do
    local y = 128 - (i - 1) * 17
    local a = T.texto(det, 12, K.mudo); a:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, y); a:SetText(n)
    det.v[i] = T.texto(det, 12.5, K.txt, "RIGHT"); det.v[i]:SetPoint("BOTTOMRIGHT", det, "BOTTOMRIGHT", -14, y)
  end
  det.r = T.texto(det, 11, K.mudo2, "LEFT", w); det.r:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, 77)
  local a = T.texto(det, 12, K.mudo); a:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, 51); det.q = a
  det.n = T.campo(det, 60, 24, ""); det.n:SetPoint("BOTTOMRIGHT", det, "BOTTOMRIGHT", -14, 45); det.n.e:SetNumeric(true); det.n.e:SetMaxLetters(3); det.n:Texto("1")
  det.n.e.muda = function(_, pessoa) if pessoa and sel then detalhe() end end
  local bm = T.botao(det, 102, 28, TR"Buscar materiais", function()
    if not sel.r then
      local o = {}; for _, x in ipairs(sel.sai) do local n = D.nome(x[1]); if n ~= "?" then o[#o + 1] = n end end
      D.listaTemp(sel.nome, o); return
    end
    local o = {}; for k, x in ipairs(sel.r.reag) do local n = D.nome(x[1]); if sel.via[k].via ~= NPC and n ~= "?" then o[#o + 1] = n end end
    D.listaTemp(D.nomeDe(sel.r), o)
  end, "cheio"); bm:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, 11); det.bm = bm
  local bv = T.botao(det, w - 196, 28, TR"Detalhes", function() D.verItem(sel.id, D.nome(sel.id)) end); bv:SetPoint("BOTTOMRIGHT", det, "BOTTOMRIGHT", -14, 11)
  local ba = T.botao(det, 82, 28, TR"Ver na AH", function() if sel then D.naLista(sel.id) end end); ba:SetPoint("RIGHT", bv, "LEFT", -6, 0)
  ba.dica = TR"Procura este item na Auction House e mostra por quanto cada um está vendendo."
end, function() pinta() end)
D.quer("receitas", function() local t = D.telas.oficina; if t.f and t.f:IsVisible() then pinta() end end)
D.V.tela("oficina", 600, function()
  local o = {}; for i = 1, math.min(#lista.dados, 30) do local d = lista.dados[i]
    o[#o + 1] = { id = d.id, nome = D.nome(d.id) }
    if i <= 5 and d.r then for _, x in ipairs(d.r.reag) do o[#o + 1] = { id = x[1], nome = D.nome(x[1]) } end end
    if i <= 5 and d.sai then for _, x in ipairs(d.sai) do o[#o + 1] = { id = x[1], nome = D.nome(x[1]) } end end
  end
  return o
end)
D.quer("viu", function() local t = D.telas.oficina; if t.f and t.f:IsVisible() then pinta() end end)
-- desencantou, comprou ou vendeu: a bag mudou, refaz a lista (uma vez, meio segundo depois)
local qb, tb = CreateFrame("Frame"), 0; qb:Hide()
qb:SetScript("OnUpdate", function(s, dt) tb = tb - dt; if tb <= 0 then s:Hide(); local t = D.telas.oficina; if t.f and t.f:IsVisible() then pinta() end end end)
D.em("BAG_UPDATE", function() tb = .5; qb:Show() end)
