-- Scan da AH inteira. Guarda os 3 últimos completos (prontos para enviar) e um ponto por dia de cada item.
local _, D = ...
local TR = D.L
local S = { est = "parado" }; D.scan = S
local floor = math.floor
local acc, lidos, total, ini, pagTot

local function soma(a)
  local x = acc[a.id]
  if not x then x = { nome = a.nome, m = {}, o = {} }; acc[a.id] = x end
  local k = a.q .. ":" .. a.l .. ":" .. a.b
  if x.m[k] then x.m[k] = x.m[k] + 1 else x.m[k] = 1; x.o[#x.o + 1] = k end
end
local function estado(e, t, p) S.est, S.txt, S.prog = e, t, p or S.prog or 0; D.avisa("scan") end

-- um ponto por dia de cada item; o mais novo do dia fica
local function ponto(id, dia, menor, q)
  if not menor or floor(menor) <= 0 then return end
  local h, ps = D.r.hist[id] or "", {}
  for d, r in h:gmatch("(%d+):(%d+:%d+)") do if tonumber(d) ~= dia then ps[#ps + 1] = d .. ":" .. r end end
  ps[#ps + 1] = dia .. ":" .. floor(menor) .. ":" .. q
  while #ps > 45 do table.remove(ps, 1) end
  D.r.hist[id] = table.concat(ps, ";")
end

-- até a 0.5 os itens com sufixo ficavam misturados num número só: apaga essa mistura quando se sabe quais são
local function separar(itens)
  local r = D.r
  if r.v then return end
  r.v = 2; r.meio = nil
  for id in pairs(itens) do
    local z = type(id) == "string" and D.raiz(id)
    if z and not itens[z] then
      r.hist[z] = nil
      for _, s in ipairs(r.scans) do s.itens[z] = nil end
      if r.parcial then r.parcial.itens[z] = nil end
    end
  end
end

local function terminar()
  local itens, n, hoje = {}, 0, floor(time() / 86400)
  local completo = total > 0 and lidos >= total * .95
  for id, x in pairs(acc) do
    local t, menor, q = {}, nil, 0
    for i, k in ipairs(x.o) do
      local c = x.m[k]; t[i] = c > 1 and k .. "x" .. c or k
      local pq, _, pb = k:match("(%d+):(%d+):(%d+)")
      pq, pb = tonumber(pq), tonumber(pb)
      q = q + pq * c
      if pb > 0 then local u = pb / pq; if not menor or u < menor then menor = u end end
    end
    itens[id] = x.nome .. "|" .. table.concat(t, ","); n = n + 1
    if completo then ponto(id, hoje, menor, q) end
  end
  local novo = { t = time(), dur = time() - ini, n = lidos, total = total, completo = completo, versao = D.versao, itens = itens }
  if completo then
    separar(itens)
    table.insert(D.r.scans, 1, novo)
    while #D.r.scans > 3 do table.remove(D.r.scans) end
    D.r.parcial = nil
  else D.r.parcial = novo end
  acc = nil; D.R.limpar(); S.cache = {}
  estado("parado", completo and TR"Scan salvo: " .. D.num(lidos) .. TR" anúncios de " .. D.num(n) .. TR" itens."
    or TR"Só vieram " .. D.num(lidos) .. TR" de " .. D.num(total) .. TR" anúncios. Tente de novo.", 1)
  for id, v in pairs(D.r.vistos) do if completo and v.t < ini then D.r.vistos[id], D.vivo[id] = nil, nil end end
  D.semCache(); D.msg(S.txt); D.avisa("precos")
end

-- D.r.meio guarda o scan enquanto ele anda: cancelar, fechar a AH, cair ou dar /reload não perde o que já leu
local VALE = 3600
function S.meio()
  local m = D.r and D.r.meio
  if m and time() - m.t < VALE and m.pag > 0 then return m end
end
local function falhou(m)
  acc = nil
  local g = S.meio()
  if g then m = m .. TR" Salvo até a página " .. g.pag .. " (" .. D.num(g.lidos) .. TR" anúncios). Dá para continuar." end
  estado("parado", m, g and g.pag / math.max(1, g.paginas) or 0); D.msg(m)
end

local desde, pagIni
local function paginas(p)
  D.C.pedir({ nome = "", pag = p, dono = "scan", chave = "scan" .. p, erro = falhou, ok = function(n, tot)
    if not acc then return end
    total, pagTot = tot, math.ceil(tot / 50)
    for i = 1, n do local a = D.C.ler(i); if a then soma(a); lidos = lidos + 1 end end
    local passou, feitas = time() - desde, p + 1 - pagIni
    local g = D.r.meio
    g.pag, g.paginas, g.lidos, g.total, g.t, g.dur = p + 1, pagTot, lidos, tot, time(), time() - ini
    local resta = feitas > 3 and floor(passou / feitas * (pagTot - p - 1) / 60 + .5) or nil
    estado("lendo", TR"Lendo página " .. (p + 1) .. TR" de " .. pagTot .. " · " .. D.num(lidos) .. TR" anúncios" .. (resta and TR" · faltam uns " .. resta .. " min" or ""), (p + 1) / math.max(1, pagTot))
    if n > 0 and p + 1 < pagTot then paginas(p + 1) else D.r.meio = nil; terminar() end
  end })
end

-- Só por páginas: pedir a AH inteira de uma vez (getAll) derruba a conexão no Lordaeron.
function S.iniciar(doZero)
  if not D.naAH then return falhou(TR"Abra a Auction House para escanear.") end
  if S.est ~= "parado" then return end
  local g = not doZero and S.meio()
  if not g then g = { acc = {}, pag = 0, paginas = 1, lidos = 0, total = 0, dur = 0, t = time() }; D.r.meio = g end
  acc, lidos, total, S.prog = g.acc, g.lidos, g.total, g.pag / math.max(1, g.paginas)
  desde, pagIni, ini = time(), g.pag, time() - g.dur
  estado("lendo", g.pag > 0 and TR"Continuando da página " .. (g.pag + 1) .. "..." or TR"Abrindo a primeira página..."); paginas(g.pag)
end
function S.parar()
  if S.est == "parado" then return end
  D.C.cancelar("scan"); falhou(TR"Scan pausado.")
end

-- leitura do último scan completo
S.cache = {}
-- vale o mais novo entre o teu scan e o arquivo do site
function S.ultimo()
  local a, b = D.r and D.r.scans[1], D.r and D.site
  if a and b then return b.t > a.t and b or a end
  return a or b
end

-- o jogo só relê o Site.lua ao recarregar a tela
function S.pelosite()
  if InCombatLockdown() then return D.msg(TR"Espere sair do combate para atualizar.") end
  if S.est ~= "parado" then return D.msg(TR"Espere o scan terminar ou pause antes de atualizar.") end
  -- recarregar grava o pedido no disco: o "Jogar com dgfneer" vê, busca online, e o botão "Carregar agora" recarrega de novo
  D.db.buscar = time()
  D.db.pedido = { de = D.site and D.site.t or 0, tela = D.aberta, em = D.db.buscar, n = 0 }
  ReloadUI()
end
-- D.ajuda, D.siteVisto e D.siteFalhou vêm do Site.lua: hora em que o ajudante estava aberto, buscou bem e falhou
local function buscando(p)
  if not p.em or p.n >= 2 or not D.ajuda or time() - D.ajuda > 9000 then return false end
  if D.siteVisto and D.siteVisto >= p.em or D.siteFalhou and D.siteFalhou >= p.em then return false end
  p.n = p.n + 1; D.db.pedido = p
  local falta = p.n == 1 and 10 or 25
  D.msg(p.n == 1 and TR"Buscando os preços online. Em uns 10 segundos aparece o botão Carregar agora." or TR"O site está demorando. Mais 25 segundos.")
  CreateFrame("Frame"):SetScript("OnUpdate", function(s, dt)
    falta = falta - dt
    if falta <= 0 then s:SetScript("OnUpdate", nil); D.chegou() end
  end)
  return true
end
D.quer("pronto", function()
  local s, p = D.site, D.db.pedido
  -- o que já foi visto na AH depois do último scan continua valendo ao recarregar a tela
  local u = S.ultimo()
  for id, v in pairs(D.r.vistos) do if u and v.t > u.t and time() - v.t < 86400 then D.vivo[id] = v else D.r.vistos[id] = nil end end
  D.db.pedido = nil
  if s then separar(s.itens) end
  if not D.r.v then D.r.meio = nil end
  -- arquivo novo do site também entra no histórico (só se não houver scan teu mais novo no mesmo dia)
  if s and s.t > (D.r.site or 0) then
    local dia, meu = floor(s.t / 86400), D.r.scans[1]
    if not (meu and meu.t > s.t and floor(meu.t / 86400) >= dia) then
      for id, x in pairs(s.itens) do
        local menor, q = nil, 0
        for pq, pb, c in x:gmatch("(%d+):%d+:(%d+)x?(%d*)") do
          pq, pb = tonumber(pq), tonumber(pb); q = q + pq * (tonumber(c) or 1)
          if pb > 0 and (not menor or pb / pq < menor) then menor = pb / pq end
        end
        ponto(id, dia, menor, q)
      end
    end
    D.r.site = s.t; D.R.limpar()
  end
  if not p or buscando(p) then return end
  D.aberta = p.tela
  local como = TR" Abra o \"Jogar com dgfneer\" (pode ser com o jogo aberto), deixe a janela dele aberta e clique aqui de novo. A primeira vez é na pasta Interface/AddOns/dgfneer."
  if s and s.t > p.de then D.msg(TR"Dados do site atualizados: " .. date("%d/%m %H:%M", s.t) .. ", " .. D.num(s.n) .. TR" anúncios. Fale com o leiloeiro de novo.")
  elseif D.siteErro then D.msg(TR"O arquivo de preços veio incompleto." .. como)
  elseif p.em and D.siteFalhou and D.siteFalhou >= p.em then D.msg(TR"Não deu para acessar o ah.nerfed.net agora. Seguem os preços que já estavam aqui.")
  elseif p.em and p.n >= 2 and (D.siteVisto or 0) < p.em then D.msg(TR"A busca online demorou demais. Veja se a janela do \"Jogar com dgfneer\" está aberta e clique de novo.")
  elseif D.siteVisto and time() - D.siteVisto < 1800 then D.msg(TR"Busquei online: o site ainda não tem scan mais novo" .. (s and TR" que o de " .. date("%d/%m %H:%M", s.t) or "") .. ".")
  else D.msg((s and TR"O arquivo na pasta ainda é o de " .. date("%d/%m %H:%M", s.t) .. "." or TR"Ainda não tem preços do site na pasta.") .. como) end
end)
function S.lista(id)
  local u = S.ultimo()
  local s = u and u.itens[id]
  if not s then return nil end
  if S.cache[id] then return S.cache[id] end
  local out = {}
  for q, l, b, c in (s:match("|([^|]*)$") .. ","):gmatch("(%d+):(%d+):(%d+)x?(%d*),") do
    out[#out + 1] = { q = tonumber(q), l = tonumber(l), b = tonumber(b), n = tonumber(c) or 1 }
  end
  S.cache[id] = out
  return out
end
-- o que se sabe agora do item: a última busca na AH ou o último scan, o que for mais novo. O 3o valor diz se é de agora (até 10 min)
D.vivo = {}
-- toda busca de um item passa por aqui: a lista de oportunidades se corrige na hora
function D.viu(id, lista, quieto)
  D.vivo[id] = { t = time(), lista = lista }
  local g = {}; for k, a in ipairs(lista) do g[k] = { q = a.q, b = a.b, l = a.l, n = a.n, meu = a.meu } end -- sem vendedor nem link
  D.r.vistos[id] = { t = time(), lista = g }
  D.refaz(id); if not quieto then D.avisa("viu", id) end
end
-- pesquisa da tela Auction House que chegou ao fim: cada item que veio está completo. so: nome procurado sem outro filtro;
-- quem tem esse nome no scan e não veio já não está à venda
function D.viuPesquisa(res, so, exato)
  local m = {}
  for _, a in ipairs(res) do if not m[a.id] then m[a.id] = {} end; table.insert(m[a.id], a) end
  local u = S.ultimo()
  if so and so ~= "" and u then for id, s in pairs(u.itens) do
    if not m[id] then local n = (s:match("^(.*)|") or ""):lower(); if exato and n == exato or not exato and n:find(so, 1, true) then m[id] = {} end end
  end end
  for id, l in pairs(m) do D.viu(id, l, true) end
  D.avisa("viu")
end
-- comprou um anúncio: ele sai do que se sabe do item, venha da busca ou do scan
function D.levou(id, a)
  local v, l = D.vivo[id], {}
  local velha, t = D.anuncios(id)
  if not v or v.lista ~= velha then t = t + 1 end -- veio do scan: continua com a hora do scan
  local foi
  for _, z in ipairs(velha) do
    if not foi and (z == a or z.q == a.q and z.b == a.b and not z.meu) then
      foi = true
      if (z.n or 1) > 1 then local c = {}; for k, x in pairs(z) do c[k] = x end; c.n = z.n - 1; l[#l + 1] = c end
    else l[#l + 1] = z end
  end
  D.viu(id, l); D.vivo[id].t, D.r.vistos[id].t = t, t
end
-- menor preço de um item no último scan
function D.menorScan(id)
  local m; for _, z in ipairs(S.lista(id) or {}) do if z.b > 0 and (not m or z.b / z.q < m) then m = z.b / z.q end end
  local u = S.ultimo(); return m, u and u.t or 0
end
function D.anuncios(id)
  local v = D.vivo[id]
  if v and time() - v.t < 600 then return v.lista, v.t, true end
  local u = S.ultimo()
  if v and v.t > (u and u.t or 0) then return v.lista, v.t, false end
  return S.lista(id) or {}, u and u.t or 0, false
end
function D.nome(id)
  local x = D.R.info(id)
  if x.nome then return x.nome end
  local u = S.ultimo(); local s = u and u.itens[id]
  return s and s:match("^(.*)|") or GetItemInfo(D.item(id)) or "?"
end
