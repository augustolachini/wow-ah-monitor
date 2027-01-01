-- Oportunidades: o que comprar para revender (coisas que vendem sempre, armas e armaduras), o que criar com a tua profissão e o que vender caro.
-- Cada oportunidade vem em faixas: gasta tanto, ganha tanto. Todas as contas já tiram os 5% da AH.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local floor, min, max = math.floor, math.min, math.max
local LIQ, OURO, ficha, faixas = 1 - R.CORTE, 10000, R.ficha, R.faixas
-- quanto do que vende dá para contar (metade: os outros também vendem) e por quantos dias
local METADE, SEMANA = .5, 7
local RET_ARMA = .25 -- arma e armadura demoram: só com mais folga

-- armas e armaduras: raridade, item level e lugar. O jogo só sabe do que já viu; a tabela cobre o resto
local eq
function D.equipe(r) -- só a tabela: raridade, item level, lugar (robe conta como peito) e tipo em uma letra
  if not eq then
    eq = {}; for l, s in pairs(D.equipes) do for i, a, b, t in s:gmatch("(%d+),(%d+),(%d+)(%a?)") do eq[tonumber(i)] = { tonumber(a), tonumber(b), l, t } end end
  end
  local x = eq[r]
  if x then return x[1], x[2], x[3] == "INVTYPE_ROBE" and "INVTYPE_CHEST" or x[3], x[4] end
end
function D.equip(id)
  local r = D.raiz(id); local _, _, q, il, _, _, _, _, lugar = GetItemInfo(r)
  if D.equipe(r) then local x = eq[r]; return x[1], x[2], x[3] end
  if q and lugar and D.equipes[lugar] then return q, il, lugar end
end

local function firme(e, lim) return e == true or type(e) == "number" and e <= lim end -- preço que não pula muito

local function alheias(id)
  local a = {}; for _, z in ipairs((D.anuncios(id))) do if not z.meu then a[#a + 1] = z end end
  return (R.linhas(a))
end
-- plano de comprar e revender de um item; lista: anúncios dele (sem ela, os últimos conhecidos); ouro: só o que cabe nele
function D.plano(id, lista, ouro)
  local x, v, e = R.ficha(id); local a = {}
  for _, z in ipairs(lista or (D.anuncios(id))) do if not z.meu then a[#a + 1] = z end end
  local ls, arma = R.linhas(a), D.equip(id) ~= nil
  -- arma vende pouco e muita gente pede caro sem vender: a venda fica no máximo no preço mais baixo que costuma aparecer (percentil 35)
  local ref = not x.prov and x.base or nil
  if ref and arma and x.q35 and x.q35 > 0 then ref = min(ref, x.q35) end
  return R.giro(ls, ref, v, R.tenho(id), ouro), ls, x, v, e, arma
end

-- menor preço de outro vendedor e de quando é
function D.menorAgora(id)
  local ls, t, vivo = alheias(id), select(2, D.anuncios(id))
  return ls[1] and ls[1].p, t, vivo
end
local cache, cacheT, cacheC
-- um item: entra em vende ou armas se o plano compensa, e em caro se está bem acima do normal
local function avalia(o, id)
  local g, ls, x, v, e, arma = D.plano(id)
  if not (x.base and v and x.base >= 100) then return end
  if g.un and v >= (arma and 1 / 21 or 1 / SEMANA) and firme(e, arma and 3 or 2) and g.lucro >= OURO and (not arma or g.lucro >= g.custo * RET_ARMA) then
    table.insert(arma and o.armas or o.vende, { id = id, nome = D.nome(id), x = x, v = v, g = g, fx = g.fx, ls = ls, tipo = arma and "arma" or "vende", estranho = ls[1].p < g.ref * R.PISO })
  end
  local s = ls[1] and x.v and R.sinal(x, ls[1].p)
  if s and s.tipo == "caro" then
    table.insert(o.caro, { id = id, nome = D.nome(id), x = x, v = v, ls = ls, tipo = "caro", p = ls[1].p, chance = s.chance, vezes = s.vezes, certo = s.certo, por = min(ls[1].p * .99, 3 * x.base), teto = ls[1].p * .99 > 3 * x.base })
  end
end
-- preço novo de um item só: refaz a conta dele sem passar pelos outros milhares
function D.refaz(id)
  cacheC, cacheD = nil, nil
  if not cache then return end
  for _, k in ipairs({ "vende", "armas", "caro" }) do local l = cache[k]; for i = #l, 1, -1 do if l[i].id == id then table.remove(l, i) end end end
  avalia(cache, id)
end
function D.oportunidades()
  local u = D.scan.ultimo()
  if not u then return { vende = {}, armas = {}, caro = {} } end
  if cache and cacheT == u.t then return cache end
  local o = { vende = {}, armas = {}, caro = {} }
  for id in pairs(u.itens) do avalia(o, id) end
  -- na tela quem manda é a coluna Vendas; aqui fica o desempate
  for _, l in ipairs({ o.vende, o.armas }) do table.sort(l, function(a, b) local p, q = a.fx[#a.fx].lucro, b.fx[#b.fx].lucro; if p ~= q then return p > q end; return a.nome < b.nome end) end
  table.sort(o.caro, function(a, b) return a.p / a.x.base * a.chance > b.p / b.x.base * b.chance end)
  cache, cacheT = o, u.t
  return o
end

-- quanto rende desencantar, com o preço cauteloso de cada material (o menor entre agora e o normal)
local function cauteloso(id) local ls, b = alheias(id), R.info(id).base; local p = ls[1] and ls[1].p; return p and b and min(p, b) or p or b end
local function renda(id)
  local v, m, q, sai = D.desencantar(D.item(id), id, cauteloso)
  if not v then return nil end
  local x, d = ficha(m); return v * LIQ, d and d * .25 / q or nil, x.base ~= nil and not x.prov, sai -- o 3o diz se o preço do material é de confiança
end
D.cauteloso = cauteloso
-- valor de desencantar um item, se a skill deixa: valor, quantos por dia, preço firme, o que sai
function D.renda(id, enc) local q, il = D.equip(id); if q and D.podeDesencantar(q, il, enc) then return renda(id) end end
-- itens da AH que valem mais desencantados do que custam
local cacheD, cacheDe
function D.dezAH(enc)
  if cacheD and cacheDe == enc then return cacheD end
  local o, u = {}, D.scan.ultimo(); cacheD, cacheDe = o, enc
  if u then for id in pairs(u.itens) do
    local q, il = D.equip(id)
    if q and D.podeDesencantar(q, il, enc) then
      local ls = alheias(id); local v, dia, conf, sai
      if ls[1] then v, dia, conf, sai = renda(id) end
      if v and ls[1].p < v * .9 then
        local fx = faixas(ls, v, 20, v); local z = fx[#fx]
        if z then o[#o + 1] = { id = id, nome = D.nome(id), fx = fx, ls = ls, tipo = "dez", dia = dia, conf = conf, sai = sai, rec = v, ordem = z.lucro } end
      end
    end
  end end
  return o
end
-- itens da bag que rendem mais desencantados do que vendidos inteiros (na AH ou no vendedor)
function D.dezBag(enc)
  local m, o = {}, {}
  for b = 0, 4 do for s = 1, GetContainerNumSlots(b) or 0 do
    local link = GetContainerItemLink(b, s); local id = D.id(link)
    local v, dia, conf, sai; if id then v, dia, conf, sai = D.renda(id, enc) end
    if v then
      local solto = D.vendavel(b, s); local k = id .. (solto and "" or "p")
      if m[k] then m[k].un = m[k].un + 1 else
        local na = solto and (cauteloso(id) or 0) * LIQ or 0; local npc = select(11, GetItemInfo(link)) or 0
        m[k] = { id = id, nome = link:match("%[(.-)%]") or D.nome(id), bag = true, preso = not solto, un = 1, dia = dia, conf = conf, sai = sai, rec = v, outro = max(na, npc), na = na > npc }
        if v > m[k].outro then o[#o + 1] = m[k] end
      end
    end
  end end
  return o
end
function D.criar() -- o que dá para fazer com as profissões deste personagem
  if cacheC then return cacheC end
  local m, enc, tem = {}, nil, false
  for _, x in ipairs(D.profissoes()) do if D.receitas[x[1]] then m[x[1]] = x[2]; tem = true end; if x[1] == "Enchanting" then enc = x[2] end end
  local o = {}; cacheC = o; o.tem, o.enc = tem, enc
  if not tem then return o end
  local function poe(d, vez, un, rec, dia)
    d.fx, d.dia = {}, dia
    local teto = max(1, floor((dia or .15) * SEMANA))
    for _, n in ipairs({ 1, 5, 10, 20, 50 }) do if n == 1 or n <= teto then d.fx[#d.fx + 1] = { un = n * un, vezes = n, custo = vez * n, rec = rec * n, venda = rec / un / LIQ, lucro = (rec - vez) * n } end end
    d.ordem = (rec - vez) * (dia or .1); o[#o + 1] = d
  end
  local function valor(id) return D.renda(id, enc) end
  for _, d in ipairs(D.oficina(m, true, enc and valor)) do
    if d.lucro >= .05 * d.custo then
      poe({ id = d.id, nome = d.r.sp == 31252 and TR"Prospectar " .. D.nome(d.r.reag[1][1]) or D.nomeDe(d.r), r = d.r, via = d.via, conf = d.conf, tipo = d.desenc and "criadez" or d.r.prof == "Mining" and "fundir" or d.r.sp == 31252 and "prosp" or d.r.prof == "Combinar" and "junta" or "cria" },
        d.custo, #d.r.outs == 1 and not d.desenc and d.r.outs[1][2] or 1, d.rec, d.dia)
    end
  end
  if enc then for _, d in ipairs(D.dezAH(enc)) do if d.ordem >= OURO / 2 then o[#o + 1] = d end end end
  table.sort(o, function(a, b) if a.ordem ~= b.ordem then return a.ordem > b.ordem end; return a.nome < b.nome end)
  return o
end
D.quer("precos", function() cache, cacheC, cacheD = nil, nil, nil end)
function D.semCache() cache, cacheC, cacheD = nil, nil, nil end -- mudou o ajuste da regra ou o que já foi comprado
D.quer("receitas", function() cacheC = nil end)
D.em("SKILL_LINES_CHANGED", function() cacheC = nil end)

local TIPO = D.tab({ dez = TR"Desencantar", criadez = TR"Criar e desencantar", fundir = TR"Fundir", prosp = TR"Prospectar", junta = TR"Juntar ou dividir", cria = TR"Criar" })
local tela, lista, det, tit, bcabe, pil, modo, sel, faixa, fbt = nil, nil, nil, nil, nil, {}, "vende", nil, nil, { t = {} }
local function virgula(v) return (string.format("%.1f", v):gsub("%.", ",")) end
local function ritmo(v)
  if not v or v <= 0 then return TR"vendas: sem dado" end
  if v >= 1 then return TR"vende todo dia, uns " .. (v >= 10 and D.num(floor(v + .5)) or virgula(v)) end
  if v * SEMANA >= 1 then return TR"vende toda semana, uns " .. floor(v * SEMANA + .5) end
  return TR"vende 1 a cada " .. math.ceil(1 / v) .. TR" dias"
end
local function porDia(v) return v >= 1 and TR"uns " .. D.num(floor(v + .5)) .. TR" por dia" or TR"1 a cada " .. math.ceil(1 / v) .. TR" dias" end
-- FILTROS de um clique: conc = no máximo tantos anúncios de outros depois da tua compra; gasta e ganha em ouro. nil = desligado
local FILTRO = { { "conc", "Concorrentes até", { 1, 3, 5 } }, { "gasta", "Gastar até", { 10, 50, 200 } }, { "ganha", "Ganhar no mínimo", { 5, 20, 100 } } }
local function fil(k) local c = D.db.cfg.opf; return c and c[k] end
local function filtrando() return fil("conc") or modo ~= "caro" and (fil("gasta") or fil("ganha")) end
-- anúncios de outros vendedores agora; nil quando o que se vende não é o próprio item (desencantar, prospectar)
local function anuncios(d)
  if d.fora or d.tipo == "dez" or d.tipo == "criadez" or d.r and #d.r.outs > 1 then return nil end
  if not d.an then local n = 0; for _, l in ipairs(d.ls or alheias(d.id)) do n = n + l.an end; d.an = n end
  return d.an
end
-- quantos sobram para concorrer contigo depois de comprar a faixa z
local function sobram(d, z)
  local n = anuncios(d)
  if n and z and z.k and d.ls then for k = 1, z.k do n = n - d.ls[k].an end end
  return n
end
-- a maior faixa que compensa e passa nos filtros; em criar, a menor. Com "Cabe no meu ouro", só o que dá para pagar
local function serve(d, z)
  local c, g, l = fil("conc"), fil("gasta"), fil("ganha")
  if D.db.cfg.cabe and z.custo > GetMoney() or g and z.custo > g * OURO or l and z.lucro < l * OURO then return false end
  if c then local n = sobram(d, z); return n ~= nil and n <= c end
  return true
end
local function melhor(d)
  if not d.fx then return nil end
  if d.r then for _, z in ipairs(d.fx) do if serve(d, z) then return z end end; return nil end
  for k = #d.fx, 1, -1 do if serve(d, d.fx[k]) then return d.fx[k] end end
end
local function menor(d) if d.fora then return d.fora ~= true and d.fora or nil end; return d.ls and d.ls[1] and d.ls[1].p or d.r and (D.menorAgora(d.id)) or nil end
local function demora(d, f) return max(1, math.ceil(f.un / (d.v * METADE))) end

local function papel(s) det.x:SetText((s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end -- a cor das moedas some em cima do papel
local function detalhe()
  local d = sel
  if not d then det:Hide(); det.vz:Show(); return end
  det:Show(); det.vz:Hide(); det.ic:SetTexture(D.icone(d.id)); det.t:SetText(d.nome)
  for _, b in ipairs(det.fx) do b:Hide() end
  det.q3:SetText("")
  for _, l in ipairs(det.l) do l.a:SetText(""); l.b:SetText(""); l.id = nil end
  local function linha(k, a, b, id) local l = det.l[k]; if l then l.a:SetText(a); l.b:SetText(b or ""); l.id = id end end
  local tres = d.r or d.g; det.b1:SetWidth(tres and 102 or 144); det.b2:SetWidth(tres and 72 or 118); if tres then det.b3:Show() else det.b3:Hide() end
  det.b3:Texto(d.r and TR"Ver na AH" or TR"Revender"); det.b3.dica = d.r and TR"Procura este item na Auction House e mostra por quanto cada um está vendendo." or TR"Abre o plano deste item: até que preço comprar, onde parar e por quanto revender."
  det.b1:Texto(d.r and TR"Buscar materiais" or d.tipo == "caro" and TR"Ver na AH" or TR"Comprar na AH")
  if d.tipo == "caro" then
    det.s:SetText("normal " .. D.din(d.x.base) .. " · " .. ritmo(d.v))
    local tem = GetItemCount(D.raiz(d.id), true) or 0
    papel(TR"Anuncie por " .. D.din(d.por) .. TR" cada.\nO menor preço agora é " .. D.din(d.p) .. ", " .. virgula(d.p / d.x.base) .. TR"x o normal.")
    det.q1:SetText(TR"Vale a pena?"); det.q2:SetText("")
    det.obs:SetText(TR"Chance de vender em 3 dias: " .. D.pct(d.chance) .. TR", pelo passado do item." .. (d.teto and TR" Acima de 3x o normal quase não vende." or "") .. "\n" .. (tem > 0 and H.bom .. TR"Tu tem " .. tem .. ".|r" or TR"Tu não tem nenhum na bag."))
    det.obs:ClearAllPoints(); det.obs:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -136); return
  end
  det.obs:ClearAllPoints(); det.obs:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, 45)
  if d.fora then
    det.s:SetText("normal " .. D.din(d.x.base) .. " · " .. ritmo(d.v)); det.q1:SetText(""); det.q2:SetText("")
    papel(d.fora == true and TR"Não tem mais ninguém vendendo agora." or TR"Menor preço agora: " .. D.din(d.fora) .. TR".\nNão compensa mais comprar para revender.")
    det.obs:SetText(TR"O preço que aparecia na lista era de antes. Quem estava barato já vendeu ou cancelou."); return
  end
  local f = faixa
  local an, so = anuncios(d), sobram(d, f)
  if an then det.q3:SetText(d.r and TR"concorrentes: " .. H.txt .. D.num(an) .. "|r" or D.num(an) .. TR" à venda, " .. (so == 0 and H.bom .. TR"fica só o teu|r" or TR"sobram " .. H.txt .. D.num(so) .. "|r")) end
  -- botões e linhas dividem a mesma altura: receita com muito material mostra menos botões; a lista de preços fica com o que sobra
  local alt = det:GetHeight() - 235
  local n = #d.fx; local m = min(n, d.r and max(1, floor((alt - 16 * #d.r.reag) / 25)) or 3, 5)
  local cabe = min(#det.l, max(1, floor((alt - 25 * m) / 16)))
  local ix = n; for k, z in ipairs(d.fx) do if z == f then ix = k end end
  local ini = min(max(0, ix - math.ceil((m + 1) / 2)), n - m) -- a escolhida sempre à vista, com as vizinhas ao lado
  det.q2:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -140 - 25 * m); det.q3:SetPoint("TOPRIGHT", det, "TOPRIGHT", -14, -140 - 25 * m)
  for k, l in ipairs(det.l) do
    local y = -156 - 25 * m - (k - 1) * 16
    l.a:SetPoint("TOPLEFT", det, "TOPLEFT", 14, y); l.b:SetPoint("TOPRIGHT", det, "TOPRIGHT", -14, y); l.z:SetPoint("TOPLEFT", det, "TOPLEFT", 12, y + 1)
  end
  for k, b in ipairs(det.fx) do
    local z = k <= m and d.fx[ini + k]
    if z then
      b.f = z; b:Liga(z == f); b.e:SetText(TR"Gasta " .. D.din(z.custo)); b.d:SetText(H.bom .. TR"ganha " .. D.din(z.lucro) .. "|r")
      b.m:SetText(z.vezes and z.vezes .. (z.vezes > 1 and TR" vezes" or TR" vez") or D.num(z.un) .. TR" un."); b:Show()
    end
  end
  det.q1:SetText(TR"Escolha quanto gastar"); local obs
  if d.r then
    det.s:SetText(TIPO[d.tipo] .. " · " .. (d.r.prof == "Combinar" and TR"sem profissão" or d.r.prof .. " " .. d.r.sk))
    papel(d.tipo == "criadez" and TR"Crie, desencante e venda o que sair.\nRende em média " .. D.din(f.rec / f.vezes) .. TR" cada vez." or #d.r.outs > 1 and TR"Venda o que sair.\nRende em média " .. D.din(f.rec / f.vezes) .. TR" cada vez."
      or TR"Crie " .. f.un .. (f.un > 1 and TR" un. e anuncie cada por " or TR" un. e anuncie por ") .. D.din(f.venda) .. TR".\nRecebe " .. D.din(f.rec) .. TR", já sem os 5%.")
    det.q2:SetText(TR"Compre os materiais")
    for k, x in ipairs(d.r.reag) do
      local v, q, tem = d.via[k], x[2] * f.vezes, GetItemCount(x[1], true) or 0
      if k < cabe or #d.r.reag <= cabe then linha(k, D.num(q) .. "x " .. D.nome(x[1]) .. (type(v.via) == "table" and TR" (tu faz)" or "") .. (tem > 0 and H.bom .. TR"  tem " .. tem .. "|r" or ""), D.din(v.c * q), x[1])
      elseif k == cabe then linha(k, TR"e mais " .. (#d.r.reag - k + 1) .. TR" materiais", "") end
    end
    obs = (d.dia and TR"Dá para vender " .. porDia(d.dia) .. "." or TR"Ainda não sei quanto vende por dia.")
      .. (d.r.sei == nil and d.r.prof ~= "Combinar" and " " .. TR"Abra a janela da profissão uma vez para eu saber se tu tem a receita." or "") .. (not d.conf and " " .. H.ruim .. TR"Confira o preço antes.|r" or "")
  else
    det.s:SetText(d.tipo == "dez" and TR"Desencantar" or "normal " .. D.din(d.x.base) .. " · " .. ritmo(d.v))
    if d.tipo == "dez" then
      papel(TR"Compre " .. f.un .. TR" un., desencante e venda o que sair.\nCada uma rende em média " .. D.din(f.venda) .. TR", já sem os 5%.")
      obs = TR"É uma média: às vezes sai mais, às vezes sai menos." .. (d.conf and "" or " " .. H.ruim .. TR"Confira o preço antes.|r")
    else
      local p, t = D.menorAgora(d.id)
      papel(TR"Menor preço (" .. (D.quando(t) == TR"agora" and TR"agora" or TR"há " .. D.quando(t)) .. "): " .. D.din(p or 0) .. "\n" .. TR"Compre " .. D.num(f.un) .. (f.un > 1 and TR" un. e anuncie cada por " or TR" un. e anuncie por ") .. D.din(f.venda) .. TR".\nRecebe " .. D.din(f.rec) .. TR", já sem os 5%.")
      do local n_ = demora(d, f); obs = TR"Tu fica o mais barato da AH. " .. (n_ > 1 and TR"Deve vender tudo em uns " .. n_ .. TR" dias." or TR"Deve vender tudo em 1 dia.") end
      if d.estranho then obs = H.ruim .. TR"Barato demais: confira se costuma vender mesmo por esse preço.|r " .. obs end
      if d.tipo == "arma" and not d.estranho and d.v < 1 then obs = obs .. TR" Arma e armadura demora mais: não ponha muito ouro." end
    end
    det.q2:SetText(TR"Compre estes")
    local falta, k, sobra, ns = f.un, 0, 0, 0
    for _, l in ipairs(d.ls) do
      if falta <= 0 then break end
      local q = min(falta, l.un); falta = falta - q; k = k + 1
      if k < cabe or falta <= 0 and k == cabe then linha(k, D.num(q) .. TR" un. de " .. D.din(l.p), D.din(q * l.p)) else ns = ns + 1; sobra = sobra + q * l.p end
    end
    if ns > 0 then linha(cabe, TR"e mais " .. ns .. TR" preços", D.din(sobra)) end
  end
  det.obs:SetText(obs)
end

local pinta
-- o escolhido acabou de ser conferido e não está mais na lista: fica à vista, avisado, até escolher outro
local function saiu(d)
  if not d or d.r or d.fora then return end
  for _, x in ipairs((d.tipo == "dez" and D.criar() or D.oportunidades()[modo]) or {}) do if x.id == d.id and x.tipo == d.tipo then return end end
  d.fora = (D.menorAgora(d.id)) or true
end
-- com a AH aberta, o item escolhido é procurado na hora: a tela mostra o menor preço de agora
local function olha()
  local d = sel
  if not d or d.r or d.fora or not D.naAH or D.scan.est ~= "parado" or select(3, D.anuncios(d.id)) then return end
  D.C.buscar(d.nome, d.id, "oport", function(l)
    if not l then return end
    D.viu(d.id, l, true)
    if D.aberta ~= "oport" then return end
    if sel == d then saiu(d) end
    pinta(true)
  end)
end
-- títulos de cada lista; f() é a faixa que aparece na linha
local function f(d) return melhor(d) or d.fx and d.fx[1] end
function pinta()
  local o = D.oportunidades()
  D.conta("oport", #o.vende > 0 and #o.vende or "")
  local c = modo == "criar" and D.criar() or nil
  local d = c or o[modo]
  if modo == "caro" and fil("conc") then local z = {}; for _, x in ipairs(d) do if anuncios(x) <= fil("conc") then z[#z + 1] = x end end; d = z
  elseif modo ~= "caro" and (D.db.cfg.cabe or filtrando()) then local z = {}; for _, x in ipairs(d) do if melhor(x) then z[#z + 1] = x end end; d = z end
  for _, b in ipairs(fbt) do b:Liga(fil(b.k) == b.v); if modo == "caro" and b.k ~= "conc" then b:Hide() else b:Show() end end
  for _, x in ipairs(fbt.t) do if modo == "caro" and x.k ~= "conc" then x:Hide() else x:Show() end end
  for k, b in pairs(pil) do b:Liga(k == modo) end
  bcabe:Liga(D.db.cfg.cabe and true or false); if modo == "caro" then bcabe:Hide() else bcabe:Show() end
  tit:SetText(modo == "vende" and TR"Para comprar e revender em 1 dia. Compre até o preço indicado e anuncie logo abaixo do próximo."
    or modo == "armas" and TR"Armas e armaduras com alguém vendendo bem abaixo do normal. Compre e revenda."
    or modo == "criar" and (c.tem and TR"Com as profissões deste personagem: compre o material, crie e venda." .. (c.enc and "" or TR" Desencantar aparece para quem tem Enchanting.") or TR"Este personagem não tem profissão que cria itens.")
    or TR"O menor preço está 1,5x o normal ou mais. Se tu tem o item, é hora de anunciar.")
  lista.vazio:SetText(not D.scan.ultimo() and TR"Escaneie a AH para ver as oportunidades." or filtrando() and TR"Nada passa nestes filtros agora. Clique no filtro aceso para desligar." or D.db.cfg.cabe and modo ~= "caro" and TR"Nada que caiba no teu ouro agora." or D.base.t == 0 and TR"Ainda juntando histórico: as oportunidades aparecem depois de 3 dias diferentes com scan ou preços do site." or TR"Nada aqui com os preços de agora.")
  if lista.qual ~= modo then lista.qual = modo; lista:Titulos(nil, lista[modo == "caro" and "tc" or modo == "criar" and "tk" or "tv"], nil, { modo == "caro" and 2 or 3, -1 }) end
  local velho, vf = sel, faixa; sel, faixa = nil, nil
  if velho and velho.fora then local z = {}; for k, x in ipairs(d) do z[k] = x end; z[#z + 1] = velho; d = z end -- fica à vista até escolher outro
  for _, x in ipairs(d) do if velho and x.id == velho.id and x.tipo == velho.tipo and x.r == velho.r then sel = x end end
  lista:Dados(d, true)
  if not sel then sel = lista.dados[1] end
  if sel then faixa = f(sel); if sel == velho and vf then faixa = vf end end
  lista:Mostra(); detalhe()
end

D.tela("oport", TR"Oportunidades", TR"Oportunidades", function(t)
  tela = t
  local x = 0
  for _, m in ipairs({ { "vende", TR"Vende sempre", 108 }, { "armas", TR"Armas e armaduras", 134 }, { "criar", TR"Criar e vender", 112 }, { "caro", TR"Vender caro", 96 } }) do
    local b = T.botao(t, m[3], 28, m[2], function() modo = m[1]; sel = nil; lista.ini = 1; pinta() end); b:SetPoint("TOPLEFT", t, "TOPLEFT", x, 0); pil[m[1]] = b; x = x + m[3] + 6
  end
  bcabe = T.botao(t, 132, 28, TR"Cabe no meu ouro", function() D.db.cfg.cabe = not D.db.cfg.cabe or nil; faixa = nil; sel = nil; lista.ini = 1; pinta() end); bcabe:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, 0)
  bcabe.dica = TR"Mostra só o que dá para pagar com o ouro que tu tem agora."
  tit = T.texto(t, 11.5, K.mudo, "LEFT", t.w - 10); tit:SetPoint("TOPLEFT", t, "TOPLEFT", 2, -37)
  local fx = 2
  for _, g in ipairs(FILTRO) do
    local l = T.texto(t, 11.5, K.mudo); l:SetPoint("LEFT", t, "TOPLEFT", fx, -67); l:SetText(TR(g[2])); l.k = g[1]; table.insert(fbt.t, l)
    fx = fx + math.ceil(l:GetStringWidth()) + 6
    for _, v in ipairs(g[3]) do
      local w = g[1] == "conc" and 30 or v >= 100 and 44 or 38
      local b = T.botao(t, w, 24, g[1] == "conc" and tostring(v) or D.num(v) .. "g", function(s)
        local o = D.db.cfg.opf or {}; D.db.cfg.opf = o
        if o[s.k] == s.v then o[s.k] = nil else o[s.k] = s.v end
        faixa, sel = nil, nil; lista.ini = 1; pinta(); olha()
      end); b:SetPoint("TOPLEFT", t, "TOPLEFT", fx, -55); b.k, b.v = g[1], v; fbt[#fbt + 1] = b; fx = fx + w + 3
      b.dica = g[1] == "conc" and TR"Mostra só o que fica com no máximo estes anúncios de outros, já sem os que tu compraria. Clique de novo para desligar."
        or g[1] == "gasta" and TR"Mostra só o que dá para comprar gastando até isso. Clique de novo para desligar." or TR"Mostra só o que rende isso ou mais, já sem os 5% da AH. Clique de novo para desligar."
    end
    fx = fx + 11
  end
  local LD, TOPO = 296, 86; local LL, A = t.w - LD - 10, t.a - TOPO
  local c = T.quadro(t, LL, A, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", t, "TOPLEFT", 0, -TOPO)
  local function nan(d) local n = anuncios(d); return n and H.txt .. D.num(n) .. "|r" .. TR" na AH · " or "" end
  lista = T.lista(c, LL - 16, A - 35, function() return 42 end, function(r)
    r.ic = T.icone(r, 30); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", LL - 158); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -7)
    r.s = T.texto(r, 11, K.mudo2, "LEFT", LL - 144); r.s:SetHeight(13); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -24)
    r.l = T.texto(r, 13, K.txt, "RIGHT"); r.l:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -7)
    r.c = T.texto(r, 11, K.mudo2, "RIGHT"); r.c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -24)
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome)
    if d.tipo == "caro" then
      r.s:SetText(nan(d) .. ritmo(d.v)); r.l:SetText(D.din(d.p)); r.c:SetText(H.roxo .. virgula(d.p / d.x.base) .. TR"x o normal|r")
    else
      local z = f(d)
      local p = menor(d); p = p and TR"menor " .. H.txt .. D.din(p) .. "|r · " or ""
      r.s:SetText(nan(d) .. p .. (TIPO[d.tipo] and TIPO[d.tipo] .. (d.dia and " · " .. porDia(d.dia) or "") or porDia(d.v)) .. (d.estranho and H.ruim .. TR" · barato demais|r" or ""))
      if d.fora then r.l:SetText(H.mudo .. TR"não compensa mais|r"); r.c:SetText("")
      else r.l:SetText(H.bom .. TR"ganha " .. D.din(z.lucro) .. "|r"); r.c:SetText(TR"gasta " .. D.din(z.custo)) end
    end
    if sel == d then r:Fundo(K.acentof) end
  end, function(d) sel = d; faixa = f(d); pinta(); olha() end)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -27)
  local R1 = LL - 30
  local item = { TR"Item", function(d) return d.nome end, 1, 44, "LEFT" }
  local gasta, ganha = { TR"Gasta", function(d) return f(d).custo end, 1, R1 - 46, "RIGHT" }, { TR"Ganha", function(d) return f(d).lucro end, -1, R1, "RIGHT" }
  local ret = { TR"Retorno", function(d) return f(d).lucro / f(d).custo end, -1, R1 - 92, "RIGHT", TR"Quanto ganha para cada ouro gasto." }
  local me = { TR"Menor preço", menor, 1, 128, "RIGHT", TR"Quanto custa agora a unidade mais barata." }
  local na = function(x) return { TR"Na AH", anuncios, 1, x, "RIGHT", TR"Quantos anúncios de outros tem agora. Menos anúncios, menos concorrência." } end
  lista.tv = { item, me, { TR"Vendas", function(d) return d.v end, -1, 190, "RIGHT", TR"Os que mais vendem primeiro." }, gasta, ganha, ret, na(232) }
  lista.tk = { item, { TR"Tipo", function(d) return TIPO[d.tipo] end, 1, 126, "RIGHT" }, { TR"Vendas", function(d) return d.dia end, -1, 194, "RIGHT", TR"Os que mais vendem primeiro." }, gasta, ganha, ret, na(238) }
  lista.tc = { item, { TR"Vendas", lista.tv[3][2], -1, 180, "RIGHT", TR"Os que mais vendem primeiro." }, { TR"Contra o normal", function(d) return d.p / d.x.base end, -1, R1 - 74, "RIGHT" }, { TR"Menor preço", function(d) return d.p end, -1, R1, "RIGHT" }, na(128) }

  det = T.quadro(t, LD, A, K.sup, K.linha, 12); det:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, -TOPO)
  det.vz = T.quadro(t, LD, A, K.sup, K.linha, 12); det.vz:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, -TOPO); det.vz:Hide() -- sem item escolhido fica o quadro vazio
  local w = LD - 24
  det.ic = T.icone(det, 34); det.ic:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -12)
  det.t = T.texto(det, 14, K.txt, "LEFT", w - 48); det.t:SetHeight(16); det.t:SetPoint("TOPLEFT", det, "TOPLEFT", 58, -12)
  D.zonaItem(det, 12, -10, w, 38, function() if sel then return sel.id, sel.nome end end)
  det.s = T.texto(det, 11, K.mudo, "LEFT", w - 48); det.s:SetHeight(13); det.s:SetPoint("TOPLEFT", det, "TOPLEFT", 58, -32)
  local cx = T.quadro(det, w, 58, K.acentof, nil, 9); T.papel(cx); cx:SetPoint("TOPLEFT", det, "TOPLEFT", 12, -54)
  det.x = T.texto(cx, 12, K.txt, "LEFT", w - 20); det.x:SetPoint("LEFT", cx, "LEFT", 10, 0)
  det.q1 = T.texto(det, 11.5, K.mudo); det.q1:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -119)
  det.fx = {}
  for k = 1, 5 do
    local b; b = T.botao(det, w, 22, "", function() faixa = b.f; detalhe() end); b:SetPoint("TOPLEFT", det, "TOPLEFT", 12, -135 - (k - 1) * 25); det.fx[k] = b
    b.e = T.texto(b, 12, K.txt); b.e:SetPoint("LEFT", b, "LEFT", 10, 0); b.d = T.texto(b, 12, K.txt, "RIGHT"); b.d:SetPoint("RIGHT", b, "RIGHT", -10, 0)
    b.m = T.texto(b, 11, K.mudo, "CENTER"); b.m:SetPoint("CENTER", b, "CENTER", -4, 0)
  end
  det.q2 = T.texto(det, 11.5, K.mudo); det.q2:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -265)
  det.q3 = T.texto(det, 11.5, K.mudo, "RIGHT"); det.q3:SetPoint("TOPRIGHT", det, "TOPRIGHT", -14, -265)
  det.l = {}
  for k = 1, 8 do
    local a = T.texto(det, 12, K.txt, "LEFT", w - 70); a:SetHeight(13); a:SetPoint("TOPLEFT", det, "TOPLEFT", 14, -281 - (k - 1) * 16)
    local b = T.texto(det, 12, K.txt, "RIGHT"); b:SetPoint("TOPRIGHT", det, "TOPRIGHT", -14, -281 - (k - 1) * 16); local l = { a = a, b = b }; det.l[k] = l; l.z = D.zonaItem(det, 12, -280 - (k - 1) * 16, w, 15, function() return l.id end)
  end
  det.obs = T.texto(det, 11, K.mudo2, "LEFT", w - 4)
  det.b1 = T.botao(det, 144, 28, "", function()
    if not sel.r then return D.pesquisar('"' .. D.nome(sel.id) .. '"', "marca") end
    local o = {}; for k, z in ipairs(sel.r.reag) do local n = D.nome(z[1]); if not D.vendedor[z[1]] and n ~= "?" then o[#o + 1] = n end end
    D.listaTemp(sel.nome, o)
  end, "cheio"); det.b1:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 14, 11)
  det.b2 = T.botao(det, w - 154, 28, TR"Detalhes", function() D.verItem(sel.id, D.nome(sel.id)) end); det.b2:SetPoint("BOTTOMRIGHT", det, "BOTTOMRIGHT", -14, 11)
  det.b3 = T.botao(det, 82, 28, TR"Ver na AH", function() if sel.r then D.pesquisar('"' .. D.nome(sel.id) .. '"', "lista") else D.revender(sel.id, sel.nome) end end); det.b3:SetPoint("RIGHT", det.b2, "LEFT", -6, 0)
end, function() if sel and sel.fora then sel = nil end; pinta(); olha() end)
-- as primeiras da lista se conferem sozinhas; em criar, também os materiais do que está escolhido
D.V.tela("oport", 600, function()
  local o = {}
  if sel and sel.r then for _, x in ipairs(sel.r.reag) do o[#o + 1] = { id = x[1], nome = D.nome(x[1]) } end end
  for i = 1, math.min(#lista.dados, 30) do local d = lista.dados[i]; if not d.fora then o[#o + 1] = d.r and { id = d.id, nome = D.nome(d.id) } or d end end
  return o
end)
D.quer("viu", function(id) if D.aberta == "oport" and lista and D.telas.oport.f:IsVisible() then if sel and sel.id == id then saiu(sel) end; pinta(true) end end)
