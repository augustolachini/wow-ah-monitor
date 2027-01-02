-- As contas do site (regras.py, livro.py e sinal_venda.py), em cobre por unidade.
local _, D = ...
local TR = D.L
local floor, min, max = math.floor, math.min, math.max
local R = {}; D.R = R
R.CORTE, R.DEPOSITO, R.LIQ = .05, .03, .95
R.BARATO, R.PISO, R.CAROG, R.CARO = .80, .30, 1.2, 1.5
R.MEDIA, R.MINIMO, R.PESO, R.PERDA = { barato = .78, caro = .47 }, { barato = .60, caro = .30 }, 6, .26
R.DIAS, R.FATIA, R.PACIENCIA = 14, .25, 3
R.GRUPO = D.tab({ TR"Barato", "Normal", TR"Caro" })

local function mediana(v)
  table.sort(v); local n = #v
  if n == 0 then return nil end
  return n % 2 == 1 and v[(n + 1) / 2] or (v[n / 2] + v[n / 2 + 1]) / 2
end
R.mediana = mediana

-- ficha do item: junta a base que vem no addon com o histórico dos teus scans
local cache = {}
function R.limpar() cache = {} end
function R.info(id)
  if cache[id] then return cache[id] end
  local x, s = { id = id }, D.base.itens[id]
  if s then
    local c, n = {}, 0
    for p in (s .. "|"):gmatch("(.-)|") do n = n + 1; c[n] = p end
    local f = function(k) return tonumber(c[k]) or 0 end
    x.nome, x.base, x.v, x.okb, x.okc = c[1], f(2), f(3), c[4] == "1", c[5] == "1"
    x.bv, x.bc, x.cv, x.cc = f(6), f(7), f(8), f(9)
    x.q35, x.q80, x.alvo, x.teto = f(10), f(11), f(12), f(13)
    x.med30 = x.base
  end
  -- pontos próprios dos últimos 30 dias
  local h, hoje, v = D.r and D.r.hist[id], floor(time() / 86400), {}
  if h then for d, p in h:gmatch("(%d+):(%d+):%d+") do if hoje - tonumber(d) <= 30 and tonumber(p) > 0 then v[#v + 1] = tonumber(p) end end end
  x.pontos = #v
  local velha = time() - (D.base.t or 0) > 10 * 86400
  if #v >= 7 and (velha or not x.base or x.base == 0) or (#v >= 3 and not (x.base and x.base > 0)) then
    x.base = mediana(v); x.minha = true
  end
  if x.base and x.base <= 0 then x.base = nil end
  -- sem histórico nenhum: serve a mediana do que está à venda agora, se tiver anúncio bastante
  local l = not x.base and D.scan.lista(id)
  if l then
    local ls, _, med = R.linhas(l); local an = 0
    for _, z in ipairs(ls) do an = an + z.an end
    if an >= 5 and med > 0 then x.base, x.prov = med, true end
  end
  cache[id] = x
  return x
end

function R.grupo(p, ref) if ref <= 0 then return 2 end; return p <= ref * R.BARATO and 1 or p < ref * R.CAROG and 2 or 3 end
function R.nivel(p, m)
  local d, q = m > 0 and p / m - 1 or 0, R.grupo(p, m)
  if q == 1 then return d <= -.6 and TR"Muito barato" or d <= -.4 and TR"Bem barato" or TR"Barato", q end
  if q == 2 then return d < -.05 and TR"Normal, pra baixo" or d > .05 and TR"Normal, pra cima" or TR"No normal", q end
  return d >= 2 and TR"Caro, absurdo" or d >= 1 and TR"Muito caro" or d >= .5 and TR"Bem caro" or TR"Caro", q
end

-- anúncios {q=pilha, b=buyout da pilha, l=lance da pilha, n=quantos iguais, meu=bool} -> uma linha por preço, do menor ao maior
-- cada linha: p, un, an, q1, q2, outro (menor lance), ac (un. até aqui), gasto (até aqui)
function R.linhas(lista, porLance)
  local m, o = {}, {}
  for _, a in ipairs(lista) do
    local tot = porLance and a.l or a.b
    if tot and tot > 0 and a.q > 0 then
      local p = tot / a.q
      local k = floor(p * 100 + .5)
      local x = m[k]
      if not x then x = { p = p, un = 0, an = 0, q1 = a.q, q2 = a.q, meu = 0, lista = {} }; m[k] = x; o[#o + 1] = x end
      local n, ou = a.n or 1, porLance and a.b or a.l
      x.un, x.an = x.un + a.q * n, x.an + n
      x.q1, x.q2 = min(x.q1, a.q), max(x.q2, a.q)
      if ou and ou > 0 then x.outro = min(x.outro or 1e15, ou / a.q) end
      if a.meu then x.meu = x.meu + n end
      x.lista[#x.lista + 1] = a
    end
  end
  table.sort(o, function(a, b) return a.p < b.p end)
  local ac, g = 0, 0
  for _, x in ipairs(o) do ac = ac + x.un; g = g + x.un * x.p; x.ac, x.gasto = ac, g end
  -- sem histórico, o normal é a mediana do que está à venda agora
  local med = 0
  for _, x in ipairs(o) do if x.ac >= ac / 2 then med = x.p; break end end
  return o, ac, med
end

-- lucro de revender no normal: por unidade, margem (sobre a venda) e retorno (sobre o que pagou)
function R.lucro(p, normal)
  local u = normal * R.LIQ - p
  return u, u / normal, p > 0 and u / p or 0
end

-- sinal de compra ("barato") ou de venda ("caro") para o menor preço p; nil se não vale
function R.sinal(x, p)
  if not x.base or x.base <= 500 or not p or not x.v then return nil end
  local r = p / x.base
  local t = r > R.PISO and r <= R.BARATO and "barato" or r >= R.CARO and "caro"
  if not t then return nil end
  local vezes, certo = x.bv, x.bc
  if t == "caro" then vezes, certo = x.cv, x.cc end
  if not (t == "barato" and x.okb or t == "caro" and x.okc) then return nil end
  local ch = (certo + R.PESO * R.MEDIA[t]) / (vezes + R.PESO)
  if ch < R.MINIMO[t] then return nil end
  return { tipo = t, chance = ch, vezes = vezes, certo = certo }
end

-- vendas por dia: a do site; sem ela, estima pelo que sumiu entre os teus próprios dias guardados. O 3o valor diz se o preço é firme
function R.ficha(id)
  local x = R.info(id)
  if x.v or not x.base or x.prov then return x, x.v, x.okb or x.q80 and x.q80 > 0 and x.q35 > 0 and x.q80 / x.q35 or nil end
  local caiu, a, b, ult, lo, hi, n = 0, nil, nil, nil, 1e15, 0, 0
  for d, p, q in (D.r.hist[id] or ""):gmatch("(%d+):(%d+):(%d+)") do
    d, p, q = tonumber(d), tonumber(p), tonumber(q); a = a or d; b = d; n = n + 1
    if ult and q < ult then caiu = caiu + ult - q end; ult = q
    if p > 0 then lo, hi = min(lo, p), max(hi, p) end
  end
  if n < 3 or b <= a then return x end
  return x, .5 * caiu / (b - a), hi / lo
end

-- COMPRAR E REVENDER. Compra do mais barato para cima, um preço (degrau) de cada vez, e revende logo abaixo do próximo que ficou.
-- Para quando: passa do que vende em um dia, o degrau rende menos que o mínimo, ou o preço já está no normal.
-- cfg.giro = { roi = % mínimo de cada degrau, dia = % das vendas do dia, teto = nunca revender acima do normal }
-- tem: unidades que tu já comprou hoje para revender. Contam no limite do dia e também vendem pelo preço novo.
-- faixas que valem a pena, da menor para a maior; a última é onde parar. fixo: valor que cada unidade rende de outro jeito (desencantar)
function R.faixas(ls, base, lote, fixo, tem)
  local o, c = {}, D.db.cfg.giro
  local teto = c.teto or fixo; tem = tem or 0
  local function preco(k) -- preço de revenda com k degraus comprados
    if fixo then return fixo end
    local v = ls[k + 1] and R.baixar(ls[k + 1].p) or base
    return teto and min(v, base) or v
  end
  local liq = fixo and 1 or 1 - R.CORTE
  local antes = ls[1] and tem * preco(0) * liq or 0
  for k, l in ipairs(ls) do
    if l.ac + tem > lote or teto and l.p >= (fixo or base) then break end
    local venda = preco(k)
    local rec = (l.ac + tem) * venda * liq - antes; local lucro = rec - l.gasto
    local a = o[#o]
    -- só sobe de degrau se o ouro a mais também rende o mínimo
    if lucro > 0 and lucro - (a and a.lucro or 0) >= c.roi / 100 * (l.gasto - (a and a.custo or 0)) then
      -- gasto quase igual ao da faixa anterior: fica só a melhor
      local de = a and l.gasto < a.de * 1.25 and a.de
      o[de and #o or #o + 1] = { k = k, un = l.ac, custo = l.gasto, venda = venda, rec = rec, lucro = lucro, de = de or l.gasto }
    end
  end
  return o
end
-- o plano de um item. ls: preços dos outros vendedores; ref: preço normal (nas armas, o que costuma aparecer mais barato)
-- motivo de parar: "sem" dado, "caro" (já no normal), "dia" (passa das vendas de um dia), "ouro" (não cabe), "roi" (rende pouco) ou "fim" (acabou)
function R.giro(ls, ref, v, tem, ouro)
  local g = { fx = {}, motivo = "sem", ref = ref, v = v, tem = tem or 0 }
  if not ref or not v or v <= 0 or not ls[1] then return g end
  local c = D.db.cfg.giro
  g.lim = max(1, floor(v * c.dia / 100))
  g.fx = R.faixas(ls, ref, g.lim, nil, g.tem)
  local m, falta = nil, nil
  for _, f in ipairs(g.fx) do if not ouro or f.custo <= ouro then m = f else falta = true end end
  if m then g.un, g.custo, g.venda, g.lucro, g.ate, g.k = m.un, m.custo, m.venda, m.lucro, ls[m.k].p, m.k end
  local n = ls[(g.k or 0) + 1]
  g.motivo = not n and "fim" or falta and "ouro" or c.teto and n.p >= ref and "caro" or n.ac + g.tem > g.lim and "dia" or "roi"
  if not m and g.tem > 0 then g.venda = min(R.baixar(ls[1].p), c.teto and ref or 1e15) end
  return g
end
-- a compra de hoje fica guardada por 24 h: o plano não manda comprar de novo o que tu já levou
function R.comprou(id, un)
  local c = D.r.comprei; local x = c[id]
  if not x or time() - x.t > 86400 then x = { t = time(), un = 0 }; c[id] = x end
  x.un = x.un + un
end
function R.tenho(id)
  local x = D.r and D.r.comprei[id]
  return x and time() - x.t <= 86400 and x.un or 0
end

-- quanto ficar abaixo do concorrente, conforme as opções
function R.baixar(p)
  local b = D.db and D.db.cfg.baixa or 1
  if b == 2 then return p elseif b == 3 then return p - 1 elseif b == 4 then return p * .99 elseif b == 5 then return p * .95 end
  return p < 100 and p * .99 or p * .999
end
-- pouca coisa muito barata na frente e o resto já no preço de sempre: esse barato não é o preço do item.
-- devolve até qual linha vai o barato, quantas unidades tem e o preço que vem depois. Só vale se vende em um dia e ninguém ali és tu
function R.solto(ls, x)
  local b = x.base; if not b or x.prov then return nil end
  for k = 1, #ls do
    local l, n = ls[k], ls[k + 1]
    if l.meu > 0 or l.p > b * R.BARATO or l.ac > max(1, x.v or 0) then return nil end
    if not n then return k, l.ac, b, true end -- não tem mais ninguém: o próximo preço é o normal
    if n.p >= b * R.BARATO then if n.p >= l.p * 1.15 then return k, l.ac, n.p end; return nil end
  end
end
-- por quanto anunciar: logo abaixo de um degrau, pesando quantas unidades mais baratas ficam na frente
function R.anunciar(x, linhas)
  local k0, pula = R.solto(linhas, x); k0, pula = k0 or 0, pula or 0 -- o barato solto não segura o teu preço
  if k0 > 0 and k0 == #linhas then return x.base, 0, 0 end
  if #linhas == 0 then return x.alvo and x.alvo > 0 and x.alvo or x.base, 0, 0 end
  local v, teto = max(x.v or 0, .3), max(x.teto and x.teto > 0 and x.teto or (x.base or 0) * 1.5, linhas[1].p)
  local melhor, val, fr = linhas[k0 + 1], -1, 0
  for k = k0 + 1, #linhas do
    local l = linhas[k]; local f = l.ac - l.un - pula
    local z = l.p <= teto and l.p * math.exp(-f / (v * R.PACIENCIA)) or 0
    if z > val then melhor, val, fr = l, z, f end
  end
  if melhor.meu == melhor.an then return melhor.p, fr, fr / v end -- já é teu: iguala, sem baixar
  return max(1, R.baixar(melhor.p)), fr, fr / v
end

-- o que fazer com o que já está na bag, pelo menor preço de agora
function R.bag(x, p, naAH)
  if not x.base or not p or not x.q80 or x.q80 == 0 then return "SEM DADOS" end
  if p >= x.q80 and p >= 1.10 * x.base then
    if p > 3 * x.base or (p > 2 * x.base and (x.v or 0) < 10) or (p > 1.5 * x.base and (naAH or 0) < 10) then return "TESTAR" end
    return "VENDER"
  end
  if p < x.q35 or p <= .92 * x.base then return "SEGURAR" end
  return "NORMAL"
end
