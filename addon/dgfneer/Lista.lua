-- Auction House anúncio por anúncio, como na janela original: categorias ao lado, filtros em cima e a comparação com o preço normal.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local floor = math.floor
local POR_VEZ = 10 -- páginas de 50 que vêm em cada busca; "Carregar mais" continua
local F = { classe = 0, sub = 0, inv = 0, qual = -1, uso = false, barato = false }
local ordem, desce = "rel", false
local res, vistos, total, pag, est, aviso, marcada, chave = {}, {}, 0, 0, "vazio", nil, nil, nil
local campo, nmin, nmax, bq, bu, bb, bj, bm, menu, arv, lista, tit, cabs, barra = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, {}, {}
local TEMPO, CURTO = D.tab({ TR"menos de 30 min", TR"até 2 h", TR"até 12 h", TR"até 48 h" }), { "30m", "2h", "12h", "48h" }
local vis = {} -- det: a Auction House está mostrando os detalhes em vez da lista de anúncios
-- rev: só o que compensa comprar para revender, com a parada de cada item. pl: plano por item, refeito quando a lista muda
local function planos()
  if vis.pl then return vis.pl end
  local m = {}; vis.pl = m
  if est ~= "fim" then return m end -- faltando página, o mais barato pode ainda não ter chegado
  local l = {}
  for _, a in ipairs(res) do if not l[a.id] then l[a.id] = {} end; table.insert(l[a.id], a) end
  for id, x in pairs(l) do local g = D.plano(id, x, D.db.cfg.cabe and GetMoney() or nil); if g.un then m[id] = g end end
  return m
end
local juntar = false -- junta numa linha os anúncios iguais (item, pilha, bid e buyout)

local function cor(q) local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]; return c and T.raro(c.hex) or H.txt end
local function qualNome(q) return q < 0 and TR"Raridade" or _G["ITEM_QUALITY" .. q .. "_DESC"] or tostring(q) end

-- o que aparece: filtro de barato e ordem valem só para o que já foi carregado
local function valor(a)
  if ordem == "nome" then return a.nome:lower() end
  if ordem == "lance" then return a.l > 0 and a.l / a.q or nil end
  if ordem == "compra" then return a.u end
  if ordem == "nivel" then return a.nivel end
  if ordem == "tempo" then return a.tempo end
  if ordem == "dono" then return a.dono and a.dono:lower() end
  if ordem == "total" then return a.b > 0 and a.b or a.l end
  if ordem == "normal" then return a.base end
  return a.rel
end
-- um item embaixo do outro: o que comprar, a parada e os próximos preços
local function emPlano(d)
  local o, m, g = {}, {}, planos()
  for _, a in ipairs(d) do
    if g[a.id] and a.u and not a.meu then
      if not m[a.id] then m[a.id] = { id = a.id, nome = a.nome, g = g[a.id] }; o[#o + 1] = m[a.id] end
      table.insert(m[a.id], a)
    end
  end
  table.sort(o, function(a, b) if a.g.lucro ~= b.g.lucro then return a.g.lucro > b.g.lucro end; return a.nome < b.nome end)
  local s = {}
  for _, x in ipairs(o) do
    table.sort(x, function(a, b) if a.u ~= b.u then return a.u < b.u end; return a.k < b.k end)
    local parou, n = false, 0
    for _, a in ipairs(x) do
      if not a.giro and not parou then parou = true; s[#s + 1] = { titulo = true, id = x.id, nome = x.nome, g = x.g } end
      if parou then n = n + 1 end
      if #o == 1 or n <= 2 then s[#s + 1] = a end
    end
    if not parou then s[#s + 1] = { titulo = true, id = x.id, nome = x.nome, g = x.g } end
  end
  return s, #o
end
local function mostra(fica)
  local d, itens = {}, nil
  local pl = planos()
  for _, a in ipairs(res) do local g = pl[a.id]; a.giro = g and a.u and not a.meu and a.u <= g.ate + .01 or nil end
  local pares = {}
  vis.nivel = false
  for _, a in ipairs(res) do
    a.iguais, a.varios = 1, nil; if (a.nivel or 0) > 1 then vis.nivel = true end
    if not F.barato or (a.rel and a.rel <= R.BARATO) then
      local k = juntar and a.nome .. ":" .. a.q .. ":" .. a.b .. ":" .. a.l .. (a.meu and "m" or "")
      local p = k and pares[k]
      if p then p.iguais = p.iguais + 1; if a.dono ~= p.dono then p.varios = true end; if a == marcada then marcada = p end else d[#d + 1] = a; if k then pares[k] = a end end
    end
  end
  for _, a in ipairs(d) do a.v = valor(a) end
  table.sort(d, function(a, b)
    if a.v ~= b.v then
      if a.v == nil then return false elseif b.v == nil then return true end
      if desce then return a.v > b.v end
      return a.v < b.v
    end
    return a.k < b.k
  end)
  if vis.rev then d, itens = emPlano(d) end
  if vis.nivel then cabs.nivel:Show() else cabs.nivel:Hide() end
  lista:Dados(d, fica)
  local t
  if est == "vazio" then t = ""
  elseif est == "erro" then t = H.ruim .. aviso .. "|r"
  else
    t = D.num(#res) .. TR" de " .. D.num(total) .. (total == 1 and TR" anúncio" or TR" anúncios")
    if itens then t = est == "fim" and itens .. (itens == 1 and TR" item compensa" or TR" itens compensam") or t
    elseif F.barato or juntar then t = D.num(#d) .. (F.barato and TR" baratos em " or TR" linhas de ") .. t end
    if est == "lendo" then t = t .. H.bom .. TR"  ·  carregando...|r" end
  end
  tit:SetText(t)
  if est == "pausa" and #res < total and not (vis.rev and #d > 0) then bm:Show() else bm:Hide() end
  lista.vazio:SetText(est == "vazio" and TR"Escolha uma categoria ao lado ou digite um nome e clique em Pesquisar."
    or est == "lendo" and TR"Procurando na AH..." or #res > 0 and vis.rev and (est == "fim" and TR"Nada aqui compensa comprar para revender agora." or TR"Clique em Carregar mais para ver tudo.") or #res > 0 and TR"Nada barato no que já carregou." or est == "erro" and "" or TR"Ninguém está vendendo isso agora.")
end

-- segue o plano: marca o próximo verde, primeiro do mesmo item
local function segue(id)
  marcada = nil
  for _, a in ipairs(lista.dados) do if a.giro and (a.id == id or not marcada) then if a.id == id then marcada = a; break end; marcada = marcada or a end end
end
local function pintaBarra()
  local a = marcada
  if not a then
    barra.t:SetText(H.mudo .. TR"Clique num anúncio.|r"); barra.s:SetText(barra.aviso or "")
    barra.campo:Hide(); barra.v:Show(); barra.v:Pode(false); barra.l:Pode(false); barra.c:Pode(false); barra.l:Texto("Bid"); barra.c:Texto("Buyout"); return
  end
  local n = a.nome; if #n > 25 then n = n:sub(1, 23) .. "..." end
  barra.t:SetText((a.q > 1 and a.q .. "x " or "") .. cor(a.quali) .. n .. "|r")
  local s
  if a.meu then s = H.mudo .. TR"Este anúncio é teu.|r"
  elseif a.b > 0 then
    s = (a.q > 1 and TR"Buyout da pilha" or "Buyout") .. " " .. D.din(a.b)
    local g = a.giro and planos()[a.id]
    if g then s = s .. TR"  revenda a " .. D.din(g.venda * a.q)
    elseif a.base then local u = R.lucro(a.u, a.base) * a.q; s = s .. "  " .. (u >= 0 and H.bom or H.ruim) .. TR"lucro " .. D.din(u, true) .. "|r" end
  else s = H.mudo .. TR"Sem buyout, só bid.|r" end
  barra.s:SetText(barra.aviso or s)
  local ok = D.naAH and not barra.espera and not a.meu
  barra.v:Pode(true); barra.c:Pode(ok and a.b > 0 and GetMoney() >= a.b); barra.l:Pode(ok and a.l > 0 and (a.b == 0 or a.l < a.b) and GetMoney() >= a.l)
  local dando = barra.pronto == "lance"
  if dando then barra.campo:Show(); barra.v:Hide() else barra.campo:Hide(); barra.v:Show() end
  if a.lider and not barra.aviso then barra.s:SetText(H.bom .. TR"O maior bid é teu.|r") end
  if a.lider then barra.l:Pode(false) end
  if a.meu then barra.l:Pode(false); barra.c:Pode(D.naAH and not barra.saindo); barra.c:Texto(barra.saindo and TR"Tirando..." or barra.pronto == "tirar" and TR"Confirmar" or TR"Tirar da AH"); return barra.l:Texto("Bid") end
  barra.c:Texto(barra.espera == "compra" and TR"Conferindo" or barra.pronto == "compra" and TR"Confirmar" or "Buyout")
  barra.l:Texto(barra.espera == "lance" and TR"Conferindo" or barra.pronto == "lance" and TR"Confirmar" or "Bid")
end

-- busca com aspas = nome exato; i200 = item level 200 ou mais; i200-213 = entre os dois
local function lerBusca(t)
  local r, o = {}, {}
  for p in t:gmatch("%S+") do
    local a, tr, b = p:match("^i(%d+)(%-?)(%d*)$")
    if a then r.ilmin, r.ilmax = tonumber(a), tr == "-" and tonumber(b) or nil else o[#o + 1] = p end
  end
  r.nome = table.concat(o, " ")
  local e = r.nome:match('^"(.-)"?$')
  if e then r.nome, r.exato = e, e:lower() end
  return r
end
local function serve(a, f)
  -- nível conferido aqui também: o servidor pode ignorar o "até" e itens sem nível
  if f.de and (a.nivel or 0) < f.de or f.ate and (a.nivel or 0) > f.ate then return false end
  if f.exato and a.nome:lower() ~= f.exato then return false end
  if f.ilmin then
    local il = select(4, GetItemInfo(a.link))
    if il and (il < f.ilmin or f.ilmax and il > f.ilmax) then return false end
  end
  return true
end
local function filtro() -- foto dos filtros da busca, para voltar à mesma página na hora de comprar
  local b = lerBusca(campo.e:GetText())
  local function n(c) local v = tonumber(c.e:GetText()); return v and v > 0 and v or nil end
  local de, ate = n(nmin), n(nmax); if de and ate and de > ate then de, ate = ate, de end -- escritos ao contrário
  -- para o servidor: só com o "até" ele não filtra nada, então vai também o nível 1
  return { nome = b.nome, exato = b.exato, ilmin = b.ilmin, ilmax = b.ilmax, de = de, ate = ate, min = de or ate and 1, max = ate, classe = F.classe, sub = F.sub, inv = F.inv, qual = F.qual, uso = F.uso }
end
local atual
local function pede(limite)
  local meu, p = atual, pag
  est = "lendo"
  D.C.pedir({ nome = meu.nome, filtro = meu, pag = p, dono = "lista", donos = true, chave = "L" .. chave .. ":" .. p,
    erro = function(m) if atual == meu then est, aviso = "erro", m; mostra(true); vis.itens() end end,
    ok = function(n, tot)
      if atual ~= meu then return end
      total, pag = tot, p + 1
      for i = 1, n do
        local a = D.C.ler(i)
        if a and serve(a, meu) then
          local x = R.info(a.id)
          a.pag, a.k = p, #res + 1
          a.u = a.b > 0 and a.b / a.q or nil
          a.base, a.prov = x.base, x.prov; a.rel = a.u and a.base and a.u / a.base or nil
          res[#res + 1] = a; vis.pl = nil
        end
      end
      local acabou = n == 0 or pag * 50 >= tot
      if acabou then est = "fim"; total = math.max(#res, acabou and #res or tot) elseif pag >= limite then est = "pausa" end
      if acabou then
        local f = meu; local limpo = not f.min and not f.max and not f.ilmin and f.classe == 0 and f.sub == 0 and f.inv == 0 and f.qual < 0 and not f.uso
        D.viuPesquisa(res, limpo and f.nome:lower() or nil, f.exato)
      end
      -- veio de Oportunidades: marca o mais barato que não é teu
      if vis.marca and est ~= "lendo" then
        for _, a in ipairs(res) do if a.u and not a.meu and (not marcada or a.u < marcada.u) then marcada = a end end
        vis.marca = nil
      end
      vis.pl = nil; mostra(true)
      if vis.rev and est == "fim" and not marcada then segue(); lista:Mostra() end
      pintaBarra()
      if est == "lendo" then pede(limite) end
      vis.itens()
    end })
end
-- cada pesquisa começa do zero: sem Revender, Juntar iguais nem Só baratos, na ordem de sempre
function vis.zera() vis.rev, juntar, F.barato, ordem, desce = nil, false, false, "rel", false; vis.filtros() end
local function pesquisar()
  if menu then menu:Hide() end
  if not vis.digitando then campo.e:ClearFocus(); nmin.e:ClearFocus(); nmax.e:ClearFocus() end
  vis.quando = nil
  D.C.cancelar("lista")
  vis.zera(); res, total, pag, marcada, aviso, vis.pl = {}, 0, 0, nil, nil, nil
  barra.espera, barra.pronto, barra.aviso, barra.compra = nil, nil, nil, nil
  chave = GetTime(); atual = filtro(); vis.novo = true
  if atual.nome ~= "" then D.recente(campo.e:GetText()) end
  if not D.naAH then est, aviso = "erro", TR"Abra a Auction House para pesquisar."
  elseif D.scan.est ~= "parado" then est, aviso = "erro", TR"Espere o scan terminar ou pause antes de pesquisar."
  else pede(POR_VEZ) end
  mostra(); pintaBarra(); vis.itens()
end

-- comprar ou dar lance: só paga se o anúncio da página for o mesmo (item, pilha, compra e lance)
local function acha(a)
  for i = 1, (GetNumAuctionItems("list")) do
    local z = D.C.ler(i)
    if z and z.id == a.id and z.nome == a.nome and z.q == a.q and z.b == a.b and z.l == a.l and not z.meu then return i end
  end
end
local function pagar(tipo)
  local a = marcada
  if not a or barra.espera or barra.compra then return end
  if a.meu then
    if tipo ~= "compra" or barra.saindo then return end
    if barra.pronto ~= "tirar" then barra.pronto = "tirar"; barra.aviso = TR"Cancelar este anúncio perde o depósito" .. (a.bid > 0 and TR" e mais 5% do bid que já tem" or "") .. "."; return pintaBarra() end
    local ok, erro = D.tirarMeu(a); barra.pronto, barra.aviso, barra.saindo = nil, erro and H.ruim .. erro .. "|r", ok and a or nil
    return pintaBarra()
  end
  local v = tipo == "compra" and a.b or a.l
  if tipo == "lance" and barra.pronto == tipo then -- o valor é o que está no campo, do mínimo até menos que o buyout
    v = D.lerDin(barra.campo.e:GetText()) or 0
    local ruim = v < a.l and TR"O menor bid aceito é " .. D.din(a.l) or a.b > 0 and v >= a.b and TR"Bid igual ou maior que o buyout. Use Buyout." or GetMoney() < v and TR"Falta ouro para esse bid."
    if ruim then barra.aviso = H.ruim .. ruim .. "|r"; return pintaBarra() end
  end
  if v <= 0 or GetMoney() < v then return end
  if est == "lendo" then D.C.cancelar("lista"); est = "pausa"; mostra(true) end
  local meu, pg = atual, D.C.pagina
  local i = pg and pg.filtro == meu and acha(a)
  if i and (barra.pronto == tipo or tipo == "compra" and not D.db.cfg.confirma) then
    barra.compra = { a = a, v = v, antes = GetMoney(), t = GetTime(), tipo = tipo }
    barra.espera, barra.pronto, barra.aviso = tipo, nil, nil
    PlaceAuctionBid("list", i, v)
    return pintaBarra()
  end
  local function pede2() -- segundo clique, mostrando o valor
    barra.espera, barra.pronto = nil, tipo
    if tipo == "lance" then barra.campo:Texto(D.exato(a.l)); barra.aviso = TR"Bid mínimo " .. D.din(a.l) .. TR". Ajuste e confirme."
    else barra.aviso = TR"Buyout de " .. D.din(a.b) .. TR". Clique em Confirmar." end
    pintaBarra()
  end
  if i then return pede2() end
  local tent, k = { a.pag, a.pag - 1, a.pag + 1 }, 0
  barra.espera, barra.aviso = tipo, nil; pintaBarra()
  local function tenta()
    k = k + 1
    if k == 2 and tent[2] < 0 then k = 3 end
    if k > 3 then
      barra.espera, barra.pronto = nil, nil
      for j, z in ipairs(res) do if z == a then table.remove(res, j); break end end
      marcada = nil; barra.aviso = H.ruim .. TR"Esse anúncio já saiu ou mudou de preço.|r"; mostra(true); return pintaBarra()
    end
    D.C.pedir({ nome = meu.nome, filtro = meu, pag = tent[k], dono = "lista", chave = "P" .. GetTime(),
      erro = function(m) barra.espera = nil; barra.aviso = H.ruim .. m .. "|r"; pintaBarra() end,
      ok = function()
        if atual ~= meu or marcada ~= a then barra.espera = nil; return pintaBarra() end
        if acha(a) then pede2() else tenta() end
      end })
  end
  tenta()
end
-- o servidor respondeu ao pedido de tirar um anúncio da AH
D.quer("saiu", function(d)
  local a = barra.saindo; if not a then return end
  barra.saindo = nil
  if d then
    for j, z in ipairs(res) do if z == a then table.remove(res, j); total = math.max(0, total - 1); break end end
    if marcada == a then marcada = nil end
    barra.aviso = H.bom .. TR"Saiu da AH. O item volta pelo correio.|r"; mostra(true)
  else barra.aviso = H.ruim .. TR"Não saiu da AH. Veja em Meus anúncios.|r" end
  pintaBarra(); barra.aviso = nil
end)
local function conferir()
  local c = barra.compra
  if not c then return end
  if GetMoney() <= c.antes - c.v then
    barra.compra, barra.espera, barra.pronto = nil, nil, nil
    for j, z in ipairs(res) do if z == c.a then table.remove(res, j); total = math.max(0, total - 1); break end end
    vis.pl = nil
    if c.tipo == "compra" then R.comprou(c.a.id, c.a.q); D.levou(c.a.id, c.a) end
    D.msg((c.tipo == "compra" and TR"Comprou " or TR"Deu bid em ") .. c.a.q .. "x " .. c.a.nome .. TR" por " .. D.din(c.v) .. ".")
    if marcada == c.a then marcada = nil end
    barra.aviso = H.bom .. (c.tipo == "compra" and TR"Comprado. O item chega pelo correio.|r" or TR"Bid feito. Se alguém cobrir, o ouro volta pelo correio.|r")
    mostra(true)
    if vis.rev then segue(c.a.id); lista:Mostra(); if marcada then barra.aviso = H.bom .. TR"Comprado. Já marquei o próximo.|r" end end
    pintaBarra(); barra.aviso = nil
  elseif GetTime() - c.t > 6 then
    barra.compra, barra.espera = nil, nil; barra.aviso = H.ruim .. TR"O servidor não confirmou. Pesquise de novo antes de tentar.|r"; pintaBarra()
  end
end

-- categorias do próprio jogo: classe > tipo > parte do corpo
local ALT, AREA = 20, 440
local function galhos()
  local d = { { t = TR"Tudo", n = 0, c = 0, s = 0, i = 0 } }
  for c, nome in ipairs({ GetAuctionItemClasses() }) do
    d[#d + 1] = { t = nome, n = 0, c = c, s = 0, i = 0 }
    if c == F.classe then
      for s, ns in ipairs({ GetAuctionItemSubClasses(c) }) do
        d[#d + 1] = { t = ns, n = 1, c = c, s = s, i = 0 }
        if s == F.sub then
          local v = { GetAuctionInvTypes(c, s) } -- vem em pares: nome interno, mostrar
          for k = 1, #v, 2 do
            if type(v[k]) == "string" and v[k + 1] and v[k + 1] ~= 0 then d[#d + 1] = { t = _G[v[k]] or v[k], n = 2, c = c, s = s, i = (k + 1) / 2 } end
          end
        end
      end
    end
  end
  ALT = math.max(11, math.min(20, floor(AREA / #d)))
  return d
end
local function pintaFiltros()
  bq:Texto(F.qual >= 0 and cor(F.qual) .. qualNome(F.qual) .. "|r" or TR"Raridade"); bu:Liga(F.uso); bb:Liga(F.barato); bj:Liga(juntar); vis.br:Liga(vis.rev and true or false)
  for k, b in pairs(cabs) do b.t:SetText((ordem == k and not vis.rev and H.kpi or H.mudo) .. b.nome .. "|r"); if ordem == k and not vis.rev then b.s:SetTexture("Interface\\AddOns\\dgfneer\\img\\" .. (desce and "desce" or "sobe") .. ".tga"); local w = b.t:GetStringWidth() + 2; b.s:ClearAllPoints(); b.s:SetPoint(b.e and "LEFT" or "RIGHT", b, b.e and "LEFT" or "RIGHT", b.e and w or -w, 0); b.s:Show() else b.s:Hide() end end
end

vis.filtros = pintaFiltros
function D.ahDetalhe() return vis.det end
function vis.pinta()
  vis.bt:Liga(vis.det and true or false)
  if vis.det then vis.ca:Hide(); vis.c:Hide() else vis.ca:Show(); vis.c:Show() end
  if D.aberta == "ah" then D.corpoVe(vis.det) end
end
-- a lista de itens ao lado dos detalhes: o que a pesquisa achou; sem pesquisa, os mais baratos do último scan
function vis.itens(novo)
  if not vis.det then return end
  local c, sel = D.corpo()
  if est == "vazio" then return c.filtra("") end
  if est == "erro" then return c.itens({}, aviso) end
  local o = D.porItem(res)
  c.itens(o, est == "lendo" and TR"Procurando na AH..." or nil)
  if est == "lendo" or not vis.novo or #o == 0 then return end
  -- acabou de pesquisar: abre sozinho o item procurado (o de nome igual; senão, o primeiro da lista)
  vis.novo = nil
  local d, n = o[1], atual and atual.nome:lower()
  for _, z in ipairs(o) do if z.nome:lower() == n then d = z end end
  if not sel or sel.id ~= d.id or novo then D.detalhe(d.id, d.nome) end
end
function vis.troca(det)
  if barra.espera or barra.compra then return end -- no meio de uma compra
  vis.det = det or nil; vis.pinta()
  if not det then return mostra(true) end
  if marcada then
    if est == "lendo" then D.C.cancelar("lista"); est = "pausa" end
    vis.novo = nil; vis.itens(); D.detalhe(marcada.id, marcada.nome, marcada.u)
  else vis.novo = est ~= "vazio"; vis.itens() end
end

D.tela("ah", TR"Comprar", "Auction House", function(f)
  local W, LW = f.w, 128
  -- saiu da tela (outro menu ou janela fechada): desliga os três filtros, para na volta a pesquisa estar toda à vista
  f:SetScript("OnHide", function()
    if not (vis.rev or juntar or F.barato) then return end
    vis.rev, juntar, F.barato = nil, false, false; pintaFiltros(); mostra(); pintaBarra()
  end)
  local x = 0
  local function poe(b, w, vao) b:SetPoint("TOPLEFT", f, "TOPLEFT", x, 0); x = x + w + (vao or 6) end
  campo = T.campo(f, 150, 28, TR"Nome do item", pesquisar); poe(campo, 150)
  nmin = T.campo(f, 44, 28, TR"Nív.", pesquisar); poe(nmin, 44, 3)
  nmax = T.campo(f, 44, 28, TR"até", pesquisar); poe(nmax, 44)
  -- mudou o nível com uma pesquisa na tela: refaz sozinha, um segundo depois da última tecla
  for _, c in ipairs({ nmin, nmax }) do
    c.e:SetNumeric(true); c.e:SetMaxLetters(2); c.e.explica = TR"Nível que o personagem precisa ter para usar o item. Dá para preencher só um dos dois. Para item level, escreva i200 ou i200-213 no nome."
    c.e.muda = function(_, pessoa) if pessoa and est ~= "vazio" then vis.quando = GetTime() + 1 end end
  end
  CreateFrame("Frame", nil, f):SetScript("OnUpdate", function()
    if not vis.quando or GetTime() < vis.quando then return end
    vis.quando = nil
    if est == "vazio" or not D.naAH or barra.espera or barra.compra or D.scan.est ~= "parado" then return end
    vis.digitando = true; pesquisar(); vis.digitando = nil
  end)
  bq = T.botao(f, 84, 28, TR"Raridade", function() if menu:IsShown() then menu:Hide() else menu:Show() end end); poe(bq, 84)
  bu = T.botao(f, 88, 28, TR"Que eu uso", function() F.uso = not F.uso; pintaFiltros(); if est ~= "vazio" then pesquisar() end end); poe(bu, 88)
  bu.dica = TR"Só o que teu personagem consegue usar."
  local bp = T.botao(f, 86, 28, TR"Pesquisar", pesquisar, "cheio"); poe(bp, 86)
  local bz = T.botao(f, 66, 28, TR"Limpar", function()
    campo:Texto(""); nmin:Texto(""); nmax:Texto(""); F.classe, F.sub, F.inv, F.qual, F.uso, F.barato = 0, 0, 0, -1, false, false
    D.C.cancelar("lista"); res, total, est, marcada, atual = {}, 0, "vazio", nil, nil; barra.espera, barra.pronto, barra.aviso = nil, nil, nil
    vis.zera(); arv:Dados(galhos()); mostra(); pintaBarra(); vis.itens(true) end); poe(bz, 66)
  vis.bt = T.botao(f, f.w - x, 28, TR"Detalhes", function() vis.troca(not vis.det) end); poe(vis.bt, 0)
  vis.bt.dica = TR"Troca entre a lista de anúncios e os detalhes de cada item: todos os preços, o lucro e o histórico."

  -- raridade: menu que abre embaixo do botão
  menu = T.quadro(f, 120, 8 + 8 * 24, K.s3, K.linha2, 10); menu:SetPoint("TOPLEFT", bq, "BOTTOMLEFT", 0, -4); menu:SetFrameLevel(f:GetFrameLevel() + 40); menu:EnableMouse(true); menu:Hide()
  for k = -1, 6 do
    local b = CreateFrame("Button", nil, menu); b:SetWidth(112); b:SetHeight(24); b:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -4 - (k + 1) * 24); b:SetFrameLevel(menu:GetFrameLevel() + 2)
    b.t = T.texto(b, 12); b.t:SetPoint("LEFT", b, "LEFT", 8, 0); b.t:SetText(k < 0 and TR"Todas" or cor(k) .. qualNome(k) .. "|r")
    b:SetScript("OnClick", function() F.qual = k; menu:Hide(); pintaFiltros(); if est ~= "vazio" then pesquisar() end end)
  end

  local ca = T.quadro(f, LW, f.a - 36, K.sup, K.linha, 12); vis.ca = ca; ca:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -36)
  AREA = f.a - 36 - 16
  -- cada nível entra mais para dentro, com um fio que desce ao lado dele; o risco de baixo só separa as categorias grandes
  local REC = { [0] = 6, 17, 30 }
  arv = T.lista(ca, LW - 12, f.a - 36 - 16, function() return ALT end, function(r)
    r.t = T.texto(r, 12, K.txt, "LEFT", LW - 26); r.t:SetHeight(13)
    r.fio = {}
    for n = 1, 2 do local x = T.risco(r, K.linha2); x:SetWidth(1); x:SetPoint("TOPLEFT", r, "TOPLEFT", REC[n] - 7, 0); x:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", REC[n] - 7, 0); x:SetAlpha(.7); r.fio[n] = x end
    r.ab = T.img(r, "desce", 8, K.kpi); r.ab:SetPoint("RIGHT", r, "RIGHT", -5, 0)
  end, function(r, d, i)
    local on = d.c == F.classe and d.s == F.sub and d.i == F.inv
    local px = arv.dados[i + 1]
    local abre = px and px.n > d.n -- está aberta: o que vem embaixo é dela
    r.t:ClearAllPoints(); r.t:SetPoint("LEFT", r, "LEFT", REC[d.n], 0); r.t:SetWidth(LW - 18 - REC[d.n] - (abre and 10 or 0))
    local tam = (ALT >= 18 and 12 or ALT >= 15 and 11 or 10) - (d.n == 2 and ALT >= 15 and 1 or 0)
    r.t:SetFont(T.FONTE, tam); r.t:SetHeight(tam)
    r.t:SetText(((on or abre) and H.kpi or d.n > 0 and H.mudo or H.txt) .. d.t .. "|r")
    for n = 1, 2 do if d.n >= n then r.fio[n]:Show() else r.fio[n]:Hide() end end
    if abre then r.ab:Show() else r.ab:Hide() end
    if px and px.n == 0 then r.li:Show() else r.li:Hide() end
    r:Fundo(on and K.acentof or d.n > 0 and K.s2 or K.nada)
  end, function(d)
    -- clicar de novo no que está aberto volta um nível
    if d.c == F.classe and d.s == F.sub and d.i == F.inv then
      if d.i > 0 then F.inv = 0 elseif d.s > 0 then F.sub = 0 else F.classe = 0 end
    else F.classe, F.sub, F.inv = d.c, d.s, d.i end
    arv:Dados(galhos(), true); pesquisar()
  end)
  arv:SetPoint("TOPLEFT", ca, "TOPLEFT", 6, -8)

  local DW = W - LW - 8
  local c = T.quadro(f, DW, f.a - 36, K.sup, K.linha, 12); vis.c = c; c:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -36)
  tit = T.texto(c, 11.5, K.mudo); tit:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -13)
  bb = T.botao(c, 86, 22, TR"Só baratos", function() F.barato = not F.barato; pintaFiltros(); mostra() end); bb:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -8)
  bb.dica = TR"Mostra só o que está 20% ou mais abaixo do preço normal de 30 dias."
  bj = T.botao(c, 92, 22, TR"Juntar iguais", function() juntar = not juntar; pintaFiltros(); mostra(); pintaBarra() end); bj:SetPoint("RIGHT", bb, "LEFT", -6, 0)
  bj.dica = TR"Mostra numa linha só os anúncios com o mesmo item, pilha, bid e buyout."
  -- comprar para revender: pinta até onde vale, mostra a parada e já deixa o próximo marcado
  vis.br = T.botao(c, 80, 22, TR"Revender", function()
    if barra.espera or barra.compra then return end
    if est == "vazio" then return D.abrir("giro") end
    vis.rev = not vis.rev; marcada, barra.pronto, barra.aviso = nil, nil, nil
    if vis.rev and est == "pausa" then vis.pl = nil; pede(999) end
    pintaFiltros(); mostra(); if vis.rev then segue(); lista:Mostra() end; pintaBarra()
  end); vis.br:SetPoint("RIGHT", bj, "LEFT", -6, 0)
  vis.br.dica = TR"Mostra o que comprar para revender em 1 dia: em verde até onde vale, e a linha onde parar. Cada compra já marca o próximo. Sem pesquisa, abre a lista dos melhores."
  bm = T.botao(c, 104, 22, TR"Carregar mais", function() if est == "pausa" then pede(pag + POR_VEZ); mostra(true) end end); bm:SetPoint("RIGHT", vis.br, "LEFT", -6, 0); bm:Hide()
  local TW = DW - 20
  -- uma linha fina por anúncio: borda direita de cada coluna
  local XN = { nivel = TW - 400, dono = TW - 324, tempo = TW - 280, lance = TW - 226, compra = TW - 168, normal = TW - 110, rel = TW - 71, total = TW - 10 }
  -- com a coluna do nível o nome aperta: "of the Bear" vira "(Bear)", senão some justo o que diferencia
  local function curto(n) return vis.nivel and #n > 21 and n:gsub(" of the (.+)$", " (%1)"):gsub(" of (%u.+)$", " (%1)") or n end
  local NW = TW - 400 - 22 - 24 -- sem item com nível na lista, o nome ocupa a coluna do nível
  -- dois grupos com nome em cima: o que é de cada unidade e o que é da pilha inteira
  for _, g in ipairs({ { TR"Preço de cada unidade", TW - 276, TW - 68, K.acentof }, { TR"Pilha toda", TW - 64, TW, K.s3 } }) do
    local q = T.quadro(c, g[3] - g[2], 16, g[4], nil, 5); q:SetPoint("TOPLEFT", c, "TOPLEFT", 10 + g[2], -34)
    local t = T.texto(q, 10.5, K.txt, "CENTER"); t:SetPoint("CENTER", q, "CENTER", 0, 0); t:SetText(g[1])
  end
  for i, z in ipairs({ { "nome", "Item" }, { "nivel", TR"Nív." }, { "dono", TR"Vendedor" }, { "tempo", TR"Tempo" }, { "lance", "Bid" }, { "compra", "Buyout" }, { "total", "Total" }, { "normal", "Normal" }, { "rel", "%" } }) do
    local b = CreateFrame("Button", nil, c); b.nome = z[2]; b:SetWidth(i == 1 and 120 or 44); b:SetHeight(16); cabs[z[1]] = b
    b.t = T.texto(b, 10.5, K.mudo2, i == 1 and "LEFT" or "RIGHT"); b.t:SetPoint(i == 1 and "LEFT" or "RIGHT", b, i == 1 and "LEFT" or "RIGHT", 0, 0)
    b.s = T.img(b, "sobe", 7, K.kpi); b.e = i == 1
    if i == 1 then b:SetPoint("TOPLEFT", c, "TOPLEFT", 10 + 24, -51) else b:SetPoint("TOPRIGHT", c, "TOPLEFT", 10 + XN[z[1]], -51) end
    local aj = ({ dono = TR"Quem está vendendo. Clique para juntar os anúncios da mesma pessoa.", lance = TR"Menor bid aceito, por unidade.", compra = TR"Preço para levar na hora, por unidade.", total = TR"O que tu paga pelo anúncio inteiro: o preço de cada uma vezes a quantidade entre colchetes.", normal = TR"Preço que cada unidade costuma ter: o do meio dos últimos 30 dias.", rel = TR"Quanto o buyout está acima ou abaixo do normal. Negativo é mais barato." })[z[1]]
    b:SetScript("OnEnter", function() if aj then GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(aj, 1, 1, 1, 1, 1); GameTooltip:Show() end end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function() if vis.rev then vis.rev, ordem, desce = nil, z[1], false elseif ordem == z[1] then desce = not desce else ordem, desce = z[1], false end; pintaFiltros(); mostra() end)
  end
  lista = T.lista(c, TW, f.a - 36 - 69 - 60, function(d) return d.titulo and 20 or 16 end, function(r)
    r.ic = T.icone(r, 14); r.ic:SetPoint("LEFT", r, "LEFT", 5, 0)
    r.n = T.texto(r, 11, K.txt, "LEFT", NW); r.n:SetHeight(12); r.n:SetPoint("LEFT", r, "LEFT", 24, 0)
    r.a = {}
    for k, px in pairs(XN) do r.a[k] = T.texto(r, 11, (k == "lance" or k == "compra") and K.txt or K.mudo, "RIGHT"); r.a[k]:SetPoint("RIGHT", r, "LEFT", px, 0) end
    r.a.dono:SetWidth(74); r.a.dono:SetHeight(12)
  end, function(r, a)
    if a.titulo then
      local g = a.g; r.ic:SetTexture(D.icone(a.id)); for _, t in pairs(r.a) do t:SetText("") end; r:Fundo(K.pare); r.n:SetWidth(TW - 36)
      r.n:SetText(H.txt .. TR"PARE AQUI|r  " .. D.num(g.un) .. TR" un. até " .. D.din(g.ate) .. TR" · gasta " .. D.din(g.custo) .. TR" · revenda a " .. D.din(g.venda) .. " · " .. H.bom .. TR"lucro " .. D.din(g.lucro) .. " (" .. D.pct(g.lucro / g.custo) .. ")|r")
      function r.entra(s) if s.dado ~= a then return end; GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(TR"Pare aqui: " .. D.porquePara(g) .. ".", 1, 1, 1, 1, 1); GameTooltip:AddLine(TR"Clique para ver o plano deste item."); GameTooltip:Show() end
      return
    end
    if a.giro then r:Fundo(K.compra) end
    r.ic:SetTexture(D.icone(a.id)); r.n:SetText((a.iguais > 1 and H.kpi .. a.iguais .. "x|r " or "") .. (a.meu and H.roxo .. TR"teu|r " or a.lider and H.bom .. TR"teu bid|r " or "") .. (a.q > 1 and "[" .. a.q .. "] " or "") .. cor(a.quali) .. curto(a.nome) .. "|r")
    r.n:SetWidth(vis.nivel and NW or NW + 26); r.a.dono:SetText(a.varios and TR"vários" or a.dono or "")
    r.a.nivel:SetText((a.nivel or 0) > 1 and a.nivel or ""); r.a.tempo:SetText(CURTO[a.tempo or 0] or "")
    r.a.lance:SetText(a.l > 0 and D.din(a.l / a.q) or "-"); r.a.compra:SetText(a.u and D.din(a.u) or "-")
    r.a.total:SetText(D.din(a.b > 0 and a.b or a.l))
    r.a.normal:SetText(a.base and D.din(a.base) or "?")
    local n, g
    if a.rel then
      n, g = R.nivel(a.u, a.base)
      r.a.rel:SetText((g == 1 and H.bom or g == 3 and H.ruim or H.txt) .. (a.rel >= 10 and floor(a.rel + .5) .. "x" or string.format("%+d%%", floor((a.rel - 1) * 100 + .5))) .. "|r")
    else r.a.rel:SetText("") end
    if marcada == a then r:Fundo(K.acentof) end
    function r.entra(s)
      if s.dado ~= a or not a.link then return end
      GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink(a.link)
      if n then GameTooltip:AddLine(n .. ": " .. (a.prov and TR"mediana de agora " or TR"normal de 30 dias ") .. D.din(a.base), 1, 1, 1) end
      GameTooltip:AddLine(TR"Acaba em " .. (TEMPO[a.tempo or 0] or "?"):gsub(TR"^até ", ""), .77, .79, .78)
      if a.bid > 0 then GameTooltip:AddLine(TR"Bid atual: " .. D.din(a.bid) .. (a.lider and TR" (teu)" or ""), .77, .79, .78) end
      if a.dono then GameTooltip:AddLine(TR"Vendedor: " .. a.dono, .77, .79, .78) end; GameTooltip:Show()
    end
  end, function(a)
    if barra.espera then return end
    if a.titulo then return D.revender(a.id, a.nome) end
    marcada = a; barra.pronto, barra.aviso = nil, nil; lista:Mostra(); pintaBarra()
  end)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -69)

  local b = T.quadro(c, DW - 20, 46, K.s3, nil, 10); b:SetPoint("BOTTOM", c, "BOTTOM", 0, 10)
  barra.t = T.texto(b, 13); barra.t:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -8)
  barra.s = T.texto(b, 11, K.mudo); barra.s:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -26); T.par(b, barra.t, barra.s, 12, -8)
  barra.c = T.botao(b, 88, 30, "Buyout", function() pagar("compra") end, "cheio"); barra.c:SetPoint("RIGHT", b, "RIGHT", -8, 0)
  barra.l = T.botao(b, 84, 30, "Bid", function() pagar("lance") end); barra.l:SetPoint("RIGHT", barra.c, "LEFT", -6, 0)
  barra.v = T.botao(b, 84, 30, TR"Detalhes", function() if marcada then vis.troca(true) end end); barra.v:SetPoint("RIGHT", barra.l, "LEFT", -6, 0)
  barra.campo = T.campo(b, 104, 30, TR"Teu bid", function() pagar("lance") end); barra.campo:SetPoint("RIGHT", barra.l, "LEFT", -6, 0); barra.campo:Hide()
  barra.v.dica = TR"Abre todos os preços deste item, com lucro, histórico e a quantidade para comprar."
  f:SetScript("OnUpdate", conferir)
end, function() vis.pinta(); pintaFiltros(); arv:Dados(galhos(), true); mostra(true); pintaBarra(); if vis.det then vis.itens(); D.corpoPinta() end end)
D.quer("ah", function(aberta) if not aberta then barra.espera, barra.pronto, barra.compra, barra.saindo = nil, nil, nil, nil; if est == "lendo" then est = "pausa" end end end)

-- o nome do vendedor às vezes chega depois do anúncio: completa enquanto a página ainda é a mesma
D.quer("lista", function()
  local pg = D.C.pagina
  if not pg or not atual or pg.filtro ~= atual then return end
  local mudou
  for _, a in ipairs(res) do
    if a.pag == pg.pag and not a.dono then
      local z = D.C.ler(a.i)
      if z and z.dono and z.id == a.id and z.q == a.q and z.b == a.b and z.l == a.l then a.dono, a.meu, mudou = z.dono, z.meu, true end
    end
  end
  if mudou then mostra(true); pintaBarra() end
end)

-- procurar um texto na tela Auction House, vindo de qualquer lugar
-- modo "lista": sai dos detalhes e mostra os anúncios; "marca": além disso, já deixa marcado o mais barato
function D.pesquisar(t, modo)
  if modo then vis.det = nil end
  D.abrir("ah"); campo:Texto(t); vis.marca = modo == "marca"
  F.classe, F.sub, F.inv, F.qual, F.uso, F.barato = 0, 0, 0, -1, false, false; nmin:Texto(""); nmax:Texto("")
  pintaFiltros(); arv:Dados(galhos()); pesquisar()
end
-- shift+clique num item (bag, chat, listas) com o dgfneer aberto: o nome vai para a busca. Com o chat aberto para escrever, vai para o chat.
hooksecurefunc("ChatEdit_InsertLink", function(link)
  if not link or not D.J:IsVisible() then return end
  if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then return end
  local nome = link:match("|h%[(.-)%]|h")
  if not nome then return end
  if D.aberta == "comprar" then return D.verItem(D.id(link), nome) end
  D.pesquisar(nome)
end)
