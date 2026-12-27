-- Comprar: procura um item, mostra cada preço numa linha (lucro só daquela linha, custo acumulado) e compra um anúncio por clique.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local tela, sel, linhas, normal, marcada, porLance, buscando
local lista, tab, busca, cab, barra = nil, nil, nil, {}, {}
local querP
local plano -- até onde comprar para revender o item aberto
local GC = { K.acento, K.mudo2, K.ruim }

local function achar(txt)
  txt = (txt or ""):lower()
  local out, u, visto = {}, D.scan.ultimo(), {}
  local function por(id)
    if visto[id] then return end
    visto[id] = true
    local nome = D.nome(id)
    if txt == "" or nome:lower():find(txt, 1, true) then
      local x, l = R.info(id), D.scan.lista(id)
      local ls = l and R.linhas(l)
      out[#out + 1] = { id = id, nome = nome, p = ls and ls[1] and ls[1].p, un = ls and ls[1] and ls[#ls].ac or 0, base = x.base, v = x.v or 0 }
    end
  end
  if txt == "" then -- sem texto: o que compensa comprar para revender, do mais barato contra o normal para o menos
    local b, op = {}, D.oportunidades()
    for _, l in ipairs({ op.vende, op.armas }) do for _, d in ipairs(l) do visto[d.id] = nil; por(d.id) end end
    for _, d in ipairs(out) do if d.p and d.base then b[#b + 1] = d end end
    table.sort(b, function(a, c) return a.p / a.base < c.p / c.base end)
    return b
  end
  if u then for id in pairs(u.itens) do por(id) end end
  for id in pairs(D.base.itens) do por(id) end
  table.sort(out, function(a, b)
    local x, y = a.nome:lower():find(txt, 1, true) == 1, b.nome:lower():find(txt, 1, true) == 1
    if x ~= y then return x end
    if (a.un > 0) ~= (b.un > 0) then return a.un > 0 end
    if a.v ~= b.v then return a.v > b.v end
    return a.nome < b.nome
  end)
  while #out > 80 do table.remove(out) end
  return out
end

-- tabela: grupos (Barato, Normal, Caro), nome do nível quando muda e uma linha por preço
local soK -- faixa escolhida: mostra só os preços dela; nil mostra todos
local faixas = {}
local function montarTab(fica)
  local d, lista0 = {}, D.anuncios(sel.id)
  local ls, tot, med = R.linhas(lista0, porLance)
  linhas, normal = ls, sel.x.base or med
  plano = not porLance and D.plano(sel.id, lista0, D.db.cfg.cabe and GetMoney() or nil) or nil
  local ate = plano and plano.ate; local para = ate and not tab.ord and not soK
  for _, l in ipairs(ls) do l.giro = ate and l.p <= ate + .01 and l.meu < l.an end
  for k = 1, 3 do faixas[k] = { un = 0, an = 0 } end
  for _, l in ipairs(ls) do
    local n, k = R.nivel(l.p, normal); local g = faixas[k]
    l.k, l.nivel = k, n; g.un, g.an, g.de, g.ate = g.un + l.un, g.an + l.an, g.de or l.p, l.p
    if not soK or soK == k then
      if para and l.p > ate + .01 then d[#d + 1] = { titulo = true, pare = true, k = 3 }; para = nil end
      d[#d + 1] = l
    end
  end
  if para then d[#d + 1] = { titulo = true, pare = true, k = 3 } end
  tab:Dados(d, fica)
  cab.faixas()
  local an = faixas[1].an + faixas[2].an + faixas[3].an
  tab.vazio:SetText(soK and an > 0 and TR"Nenhum nesta faixa. Clique nela de novo para ver todos." or TR"Ninguém está vendendo este item.")
  cab.k[1]:Poe(an > 0 and D.din(ls[1].p) or "-", an > 0 and D.num(tot) .. " un." or TR"ninguém vende")
end

-- por quanto conta revender: o preço do plano; sem plano, o normal
local function temPlano() return plano and plano.un and not porLance end
local function venda() return temPlano() and plano.venda or normal end
local function pintaBarra()
  local l = marcada
  if not l and temPlano() then
    local _, _, vivo = D.anuncios(sel.id)
    barra.t:SetText(TR"Comprar as " .. D.num(plano.un) .. TR" por " .. D.din(plano.custo)); barra.b:Texto(TR"Começar"); barra.b:Pode(D.naAH and vivo and not buscando)
    barra.s:SetText(not D.naAH and H.ruim .. TR"Abra a Auction House para comprar.|r" or not vivo and H.mudo .. TR"Preço do último scan. Clique em Atualizar para ver o de agora.|r" or barra.aviso or H.bom .. TR"lucro " .. D.din(plano.lucro) .. "|r"); return end
  if not l then barra.t:SetText(H.mudo .. TR"Escolha um preço na lista.|r"); barra.s:SetText(""); barra.b:Pode(false); barra.b:Texto("Buyout"); return end
  if porLance then barra.t:SetText(TR"Bid de " .. D.din(l.p) .. TR" por unidade"); barra.s:SetText(H.mudo .. TR"O bid é dado na tela Auction House.|r"); barra.b:Texto(TR"Dar bid"); barra.b:Pode(D.naAH); return end
  -- a linha grande é sempre o total do que vai ser pago, não o de uma pilha
  local an, un, custo = 0, 0, 0
  local quer = barra.pronto and barra.quer - barra.feitos or math.max(1, math.floor(tonumber(barra.q.e:GetText()) or 1))
  for _, z in ipairs(l.lista) do if an >= quer then break end; if not z.meu then an, un, custo = an + 1, un + z.q, custo + z.b end end
  if an == 0 then local z = l.lista[1]; an, un, custo = 1, z.q, z.b end
  local u = R.lucro(l.p, venda()) * un
  local txt = TR"Paga " .. D.din(custo)
  if barra.plano then txt = txt .. H.mudo .. TR"  de " .. D.din(plano.custo) .. TR" do plano|r"
  elseif sel.x.base then txt = txt .. "  " .. (u >= 0 and (temPlano() and H.bom or H.mudo) .. TR"lucro " or H.ruim .. TR"prejuízo ") .. D.din(math.abs(u)) .. "|r" end
  barra.t:SetText(txt)
  local _, _, vivo = D.anuncios(sel.id)
  if not D.naAH then barra.s:SetText(H.ruim .. TR"Abra a Auction House para comprar.|r"); barra.b:Pode(false)
  elseif not vivo then barra.s:SetText(H.mudo .. TR"Preço do último scan. Clique em Atualizar para ver o de agora.|r"); barra.b:Pode(false)
  elseif l.meu >= l.an then barra.s:SetText(H.mudo .. TR"Este anúncio é teu.|r"); barra.b:Pode(false)
  elseif GetMoney() < custo then barra.s:SetText(H.ruim .. TR"Falta ouro para isso.|r"); barra.b:Pode(false)
  else
    barra.s:SetText(barra.aviso or H.mudo .. an .. TR" de " .. (l.an - l.meu) .. (l.an - l.meu > 1 and TR" anúncios" or TR" anúncio") .. "\n= " .. D.num(un) .. " un.|r")
    barra.b:Pode(not barra.espera and not buscando)
  end
  barra.b:Texto(barra.espera and TR"Conferindo..." or barra.pronto and (barra.feitos > 0 and TR"Continuar" or TR"Confirmar compra") or "Buyout")
end

local function cabecalho()
  local x = sel.x
  cab.ic:SetTexture(D.icone(sel.id)); cab.nome:SetText(sel.nome)
  local t = {}
  if x.prov then t[1] = TR"Mediana de agora " .. H.txt .. D.din(x.base) .. "|r"
  elseif x.base then t[1] = TR"Normal " .. H.txt .. D.din(x.base) .. "|r" .. (x.minha and TR" (teus scans)" or "") else t[1] = TR"Sem histórico" end
  if x.v and x.v > 0 then t[2] = TR"vende uns " .. H.txt .. string.format("%.1f", x.v):gsub("%.", ",") .. TR"|r por dia" end
  cab.sub:SetText(table.concat(t, "  ·  "))
  local s = linhas and linhas[1] and not porLance and R.sinal(x, linhas[1].p)
  local ok = plano and plano.un and not porLance
  if ok then cab.si:SetText("")
    cab.k[2]:Poe(D.din(plano.ate), D.num(plano.un) .. " un. · " .. D.din(plano.custo)); cab.k[3]:Poe(D.din(plano.venda), H.bom .. TR"lucro " .. D.din(plano.lucro) .. "|r")
  elseif plano and plano.tem > 0 and plano.venda then cab.si:SetText(H.bom .. TR"Já comprou " .. D.num(plano.tem) .. TR" hoje. Agora é revender a " .. D.din(plano.venda) .. H.bom .. TR" cada.|r")
  elseif s and s.tipo == "caro" then cab.si:SetText(H.roxo .. TR"Está " .. string.format("%.1f", linhas[1].p / x.base):gsub("%.", ",") .. TR"x o normal: se tu tem, é hora de vender. Não é para comprar.|r")
  elseif plano and plano.motivo ~= "sem" then
    local era = D.menorScan(sel.id); local p = linhas[1] and linhas[1].p; local _, _, vivo = D.anuncios(sel.id)
    cab.si:SetText(H.txt .. TR"Agora não compensa comprar para revender: |r" .. D.porquePara(plano, true) .. "."
      .. (vivo and era and p and era < p * .99 and H.mudo .. TR"\nNo último scan tinha a " .. D.din(era) .. H.mudo .. TR", mas esse já saiu da AH.|r" or ""))
  elseif x.base then cab.si:SetText(H.mudo .. TR"Vendendo no normal tu recebe " .. D.din(x.base * R.LIQ) .. H.mudo .. TR" (menos 5% da AH).|r") else cab.si:SetText("") end
  if ok then cab.cx:Hide(); cab.k[2]:Show(); cab.k[3]:Show() else cab.cx:Show(); cab.k[2]:Hide(); cab.k[3]:Hide() end
  local _, t0, vivo = D.anuncios(sel.id)
  cab.at:SetText(buscando or vivo and H.bom .. TR"ao vivo|r, " .. (D.quando(t0) == TR"agora" and TR"agora" or TR"há " .. D.quando(t0)) or t0 > 0 and TR"preço de há " .. D.quando(t0) or TR"sem anúncios guardados")
end
local function pintaTudo(fica) if not sel then return end; montarTab(fica); cabecalho(); pintaBarra() end

-- por que o plano para ali
function D.porquePara(g, nada)
  if not g then return "" end
  local m = g.motivo
  if m == "caro" and nada and linhas and linhas[1] then return TR"o menor preço, " .. D.din(linhas[1].p) .. TR", já está no normal ou acima"
  elseif m == "caro" then return TR"o próximo já está no preço normal"
  elseif m == "dia" then return TR"o próximo passa do que vende em um dia (" .. D.num(g.lim) .. ")"
  elseif m == "ouro" then return TR"o próximo não cabe no teu ouro"
  elseif m == "fim" then return TR"não tem mais nenhum à venda" end
  return nada and TR"rende menos de " .. D.db.cfg.giro.roi .. "%" or TR"o próximo rende menos de " .. D.db.cfg.giro.roi .. "%"
end
-- segue o plano: marca a linha verde mais barata que falta, com todos os anúncios dela
local function proximo()
  marcada = nil
  if barra.plano and plano and plano.ate then
    for _, l in ipairs(linhas) do if l.giro then marcada = l; break end end
  end
  if marcada then barra.q:Texto(tostring(marcada.an - marcada.meu)); return true end
  barra.plano = nil
end
function D.planoLiga()
  if not sel or porLance or barra.espera then return end
  barra.plano, barra.pronto, barra.aviso = true, nil, nil
  proximo(); tab:Mostra(); pintaBarra()
end

local function aoVivo()
  if not sel or not D.naAH then return pintaTudo() end
  local id = sel.id
  buscando = TR"buscando..."; barra.pronto, barra.aviso = nil, nil; pintaTudo()
  D.C.buscar(sel.nome, id, "comprar", function(l, erro)
    buscando = nil
    if l then D.viu(id, l) elseif erro then barra.aviso = H.ruim .. erro .. "|r" end
    if sel and sel.id == id then marcada = nil; pintaTudo(); 
      for _, z in ipairs(linhas) do if z.meu < z.an and (not marcada or querP and math.abs(z.p - querP) < .01) then marcada = z end end
      querP = nil; if D.aberta == "giro" then if plano and plano.un then barra.plano = true; proximo() else marcada = nil; tab:Mostra(); pintaBarra(); (D.corpo()).sozinha() end end; if marcada then tab:Mostra(); pintaBarra() end end
  end, function(p, t) if sel and sel.id == id and t > 1 then buscando = TR"página " .. p .. TR" de " .. t; cab.at:SetText(buscando) end end)
end

local corpo -- lista de itens + detalhes; a mesma peça aparece na tela Detalhes e dentro da Auction House
local montarCorpo
local function pegaCorpo() if not corpo then montarCorpo() end; return corpo end
-- mostra o item na tela que já está aberta
function D.detalhe(id, nome, p) -- p: preço por unidade que já vem marcado
  pegaCorpo(); corpo.para(); querP = p
  sel = { id = id, nome = nome or D.nome(id), x = R.info(id) }
  marcada, porLance, barra.plano, soK = nil, false, nil, nil; barra.pronto, barra.aviso, barra.espera = nil, nil, nil
  cab.modo(1); cab.f:Show(); cab.v:Hide(); barra.q:Texto("1"); barra.quer, barra.feitos, barra.compra = 1, 0, nil
  lista:Mostra(); aoVivo()
end
function D.verItem(id, nome, p) D.abrir("comprar"); D.detalhe(id, nome, p) end

-- Compra: garante a página certa carregada e, no clique, confere nome, pilha e preço antes de pagar.
-- Com quantidade maior que 1, cada clique leva todos os que estão na página aberta.
local function querem() -- anúncios da linha que ainda faltam comprar
  local o, falta = {}, barra.quer - barra.feitos
  for _, z in ipairs(marcada.lista) do if #o >= falta then break end; if not z.meu then o[#o + 1] = z end end
  return o
end
local function naPagina(al)
  local usado, o = {}, {}
  for i = 1, (GetNumAuctionItems("list")) do
    local z = D.C.ler(i)
    if z and z.id == sel.id and not z.meu then
      for k, a in ipairs(al) do if not usado[k] and a.q == z.q and a.b == z.b then usado[k] = true; o[#o + 1] = { i = i, a = a }; break end end
    end
  end
  return o
end
local function comprar()
  local l = marcada
  if not l and temPlano() then return D.planoLiga() end
  if not l or barra.espera then return end
  corpo.para() -- a conferência trocaria a página no meio da compra
  if porLance then return D.pesquisar('"' .. sel.nome .. '"', "lista") end
  if not barra.pronto then barra.quer = math.max(1, math.min(math.floor(tonumber(barra.q.e:GetText()) or 1), l.an - l.meu)); barra.feitos = 0; barra.q:Texto(tostring(barra.quer)) end
  local al = querem(); local a = al[1]
  if not a then return end
  local custo, un = 0, 0; for _, z in ipairs(al) do custo, un = custo + z.b, un + z.q end
  local function pede2()
    barra.espera, barra.pronto = nil, true
    if barra.feitos == 0 then barra.aviso = #al .. (#al > 1 and TR" anúncios, " or TR" anúncio, ") .. un .. TR" un. Confirme."
    else barra.aviso = TR"Comprou " .. barra.feitos .. TR" de " .. barra.quer .. TR". Clique em Continuar." end
    pintaBarra()
  end
  if GetMoney() < custo then barra.pronto = nil; barra.aviso = H.ruim .. TR"Falta ouro: isso custa " .. D.din(custo) .. H.ruim .. ".|r"; pintaBarra(); barra.aviso = nil; return end
  local pg = D.C.pagina
  local ac = pg and pg.nome == sel.nome and naPagina(al) or {}
  if #ac > 0 and (barra.pronto or not D.db.cfg.confirma) then
    local c = { l = {}, id = sel.id, antes = GetMoney(), total = 0, t = GetTime() }
    for _, z in ipairs(ac) do c.l[#c.l + 1] = z.a; c.total = c.total + z.a.b end
    barra.pronto, barra.aviso, barra.espera, barra.compra = nil, nil, GetTime(), c
    for k = #ac, 1, -1 do PlaceAuctionBid("list", ac[k].i, ac[k].a.b) end -- de trás para frente: a posição dos outros não muda
    return pintaBarra()
  end
  if #ac > 0 then return pede2() end
  -- a página não está carregada: pede e deixa o próximo clique confirmar
  local tent = { a.pag or 0, 0, (a.pag or 0) + 1, math.max(0, (a.pag or 0) - 1) }
  local id, k = sel.id, 0
  barra.espera = GetTime(); pintaBarra()
  local function tenta()
    k = k + 1
    if not tent[k] or not sel or sel.id ~= id or marcada ~= l then
      barra.espera, barra.pronto = nil, nil; barra.aviso = H.ruim .. TR"Esse anúncio já saiu. Atualizando os preços.|r"; pintaBarra(); return aoVivo()
    end
    D.C.pedir({ nome = sel.nome, pag = tent[k], dono = "comprar", chave = "c" .. GetTime(), erro = function(m) barra.espera = nil; barra.aviso = H.ruim .. m .. "|r"; pintaBarra() end,
      ok = function() if sel and sel.id == id and marcada == l and #naPagina(al) > 0 then pede2() else tenta() end end })
  end
  tenta()
end
-- a compra só conta quando o ouro sai
local function conferir()
  local c = barra.compra
  if not c then return end
  local gasto = c.antes - GetMoney()
  if gasto >= c.total then
    barra.compra, barra.espera = nil, nil
    local un = 0
    for _, a in ipairs(c.l) do un = un + a.q end
    barra.feitos = barra.feitos + #c.l; R.comprou(c.id, un)
    for _, a in ipairs(c.l) do D.levou(c.id, a) end
    D.msg(TR"Comprou " .. un .. "x " .. D.nome(c.id) .. TR" por " .. D.din(c.total) .. ".")
    if sel and sel.id == c.id then
      local p = marcada and marcada.p; marcada = nil; pintaTudo(true)
      for _, l in ipairs(linhas) do if p and math.abs(l.p - p) < .01 and l.meu < l.an then marcada = l end end
      if marcada and barra.feitos < barra.quer then
        barra.pronto = true; barra.aviso = H.bom .. TR"Comprou " .. barra.feitos .. TR" de " .. barra.quer .. TR". Clique em Continuar.|r"; tab:Mostra(); pintaBarra()
      elseif barra.plano then
        barra.pronto = nil
        if proximo() then barra.aviso = H.bom .. TR"Comprado. Já marquei o próximo preço.|r" end
        tab:Mostra(); pintaBarra(); barra.aviso = nil
        if not marcada then D.avisa("planoFim"); barra.t:SetText(H.bom .. TR"Plano completo.|r"); barra.s:SetText(TR"Pegue no correio e revenda" .. (plano and plano.venda and TR" a " .. D.din(plano.venda) or "") .. ".") end
      else
        barra.q:Texto("1"); barra.aviso = H.bom .. TR"Comprado. O item chega pelo correio.|r"; tab:Mostra(); pintaBarra(); barra.aviso = nil
      end
    end
  elseif GetTime() - c.t > 6 then
    barra.compra, barra.espera = nil, nil
    if gasto > 0 then D.msg(TR"Só parte da compra foi confirmada: saíram " .. D.din(gasto) .. TR" de " .. D.din(c.total) .. ".") end
    barra.aviso = H.ruim .. TR"O servidor não confirmou tudo. Atualizando os preços.|r"; aoVivo()
  end
end

function montarCorpo()
  local J = D.J
  local f = CreateFrame("Frame", nil, J); corpo = f; f:SetPoint("TOPLEFT", J, "TOPLEFT", 176, -124); f:SetPoint("BOTTOMRIGHT", J, "BOTTOMRIGHT", -14, 14); f:Hide()
  f.w, f.a = 710, 468
  local LW = 362
  local cl = T.quadro(f, LW, f.a, K.sup, K.linha, 12); cl:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  local tit = T.texto(cl, 11, K.mudo2); tit:SetPoint("TOPLEFT", cl, "TOPLEFT", 12, -9)
  -- duas linhas por item. Colunas pela borda direita: na AH, agora, revende (ou normal), lucro (ou diferença)
  local CX = { 178, 236, 290, LW - 21 }
  lista = T.lista(cl, LW - 12, f.a - 53, function() return 32 end, function(r)
    r.ic = T.icone(r, 20); r.ic:SetPoint("LEFT", r, "LEFT", 5, 0)
    r.n = T.texto(r, 11.5, K.txt, "LEFT", 106); r.n:SetHeight(13); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 30, -3)
    r.m = T.texto(r, 10.5, K.mudo2, "LEFT", 106); r.m:SetHeight(12); r.m:SetPoint("TOPLEFT", r, "TOPLEFT", 30, -17)
    r.a, r.c = {}, {}
    for i = 1, 4 do
      r.a[i] = T.texto(r, i == 2 and 13 or 12, K.txt, "RIGHT"); r.a[i]:SetPoint("TOPRIGHT", r, "TOPLEFT", CX[i], i == 2 and -2 or -3)
      r.c[i] = T.texto(r, 10.5, K.mudo2, "RIGHT"); r.c[i]:SetPoint("TOPRIGHT", r, "TOPLEFT", CX[i], -17)
    end
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome)
    for i = 1, 4 do r.a[i]:SetText(""); r.c[i]:SetText("") end
    r.m:SetText((d.v or 0) > 0 and (d.v >= 1 and D.num(d.v) or (string.format("%.1f", d.v):gsub("%.", ","))) .. TR" por dia" or "")
    local un = d.un or 0
    r.a[1]:SetText(un > 0 and D.num(un) or H.mudo .. TR"nada|r")
    if d.g then r.c[1]:SetText(H.bom .. TR"compre " .. D.num(d.g.un) .. "|r") end
    r.a[2]:SetText(d.p and D.din(d.p) or "-")
    if d.p and d.base then local v = d.p / d.base - 1; local _, g = R.nivel(d.p, d.base)
      local s = (g == 1 and H.bom or g == 3 and H.ruim or H.mudo) .. string.format("%+d%%", math.floor(v * 100 + .5)) .. "|r"
      if d.rev then r.c[2]:SetText(s) else r.a[4]:SetText(s) end end
    if d.g then r.a[3]:SetText(D.din(d.g.venda)); r.a[4]:SetText(H.bom .. D.din(d.g.lucro) .. "|r"); r.c[4]:SetText("+" .. D.pct(d.g.lucro / d.g.custo))
    elseif d.rev then r.a[4]:SetText(H.mudo .. (R.tenho(d.id) > 0 and TR"comprado|r" or TR"não vale|r")) elseif d.base then r.a[3]:SetText(D.din(d.base)) end
    if sel and sel.id == d.id then r:Fundo(K.acentof) end
    function r.entra(s) local a = d.lista and d.lista[1]; D.dicaItem(s, d.id, d.nome, a and a.link) end
  end, function(d) D.detalhe(d.id, d.nome) end)
  lista:SetPoint("TOPLEFT", cl, "TOPLEFT", 6, -47)
  -- confere na AH, um por vez, o preço de agora de cada item da lista
  local bc, conf; bc = T.botao(cl, 92, 19, TR"Conferir preços", function() if conf then f.auto = false; f.para() else f.auto = true; f.confere() end end)
  bc:SetPoint("TOPRIGHT", cl, "TOPRIGHT", -8, -5); bc.dica = TR"Procura na AH o preço de agora de cada item da lista e tira os que não compensam mais. Clique de novo para parar."; f.bc = bc
  function f.para() if conf then conf = nil; D.C.cancelar("conf"); bc:Texto(TR"Conferir preços") end end
  function f.confere()
    if not D.naAH then return D.msg(TR"Abra a Auction House para conferir os preços.") end
    if D.scan.est ~= "parado" then return D.msg(TR"Espere o scan terminar ou pause antes de conferir.") end
    local q, k, eu = {}, 0, {}; conf = eu
    for _, d in ipairs(lista.dados) do if d.g and not select(3, D.anuncios(d.id)) then q[#q + 1] = d end end
    local function vai()
      if conf ~= eu then return end
      k = k + 1; local d = q[k]
      if not d or not D.naAH or D.aberta ~= "giro" then conf = nil; bc:Texto(TR"Conferir preços"); if not d then D.msg(TR"Preços conferidos: " .. #q .. TR" itens.") end; return end
      bc:Texto(TR"Parar  " .. k .. "/" .. #q)
      D.C.buscar(d.nome, d.id, "conf", function(l) if conf ~= eu then return end; if l then D.viu(d.id, l) end; vai() end)
    end
    vai()
  end
  -- ao vivo: com a AH aberta e o scan com mais de 10 min, confere sozinha; o botão Parar desliga
  function f.sozinha()
    local u = D.scan.ultimo()
    if conf or f.auto == false or not D.naAH or D.scan.est ~= "parado" or not u or time() - u.t < 600 then return end
    for _, d in ipairs(lista.dados) do if d.g and not select(3, D.anuncios(d.id)) then return f.confere() end end
  end
  local function un(d) return d.un end
  local NAAH, DIA = TR"Quantas unidades estão à venda agora. Embaixo, em verde, quantas delas compensa comprar.", TR"Quantos vendem por dia. É o número embaixo do nome."
  local TN = { { TR"Item", function(d) return d.nome end, 1, 30, "LEFT" }, { TR"/dia", function(d) return d.v end, -1, 72, "LEFT", DIA }, { TR"Na AH", un, -1, CX[1], "RIGHT", TR"Quantas unidades estão à venda agora." }, { TR"Agora", function(d) return d.p end, 1, CX[2], "RIGHT", TR"Quanto custa agora a unidade mais barata." }, { TR"Normal", function(d) return d.base end, -1, CX[3], "RIGHT", TR"Preço normal dos últimos 30 dias." }, { "%", function(d) return d.p and d.base and d.p / d.base or nil end, 1, CX[4], "RIGHT", TR"Quanto está acima ou abaixo do normal." } }
  local TG = { TN[1], TN[2], { TR"Na AH", un, -1, CX[1], "RIGHT", NAAH }, { TR"Agora", TN[4][2], 1, CX[2], "RIGHT", TR"Quanto custa agora a unidade mais barata. Embaixo, quanto está abaixo do normal." }, { TR"Revende", function(d) return d.g and d.g.venda end, -1, CX[3], "RIGHT", TR"Por quanto revender cada unidade." }, { TR"Lucro", function(d) return d.g and d.g.lucro or 0 end, -1, CX[4], "RIGHT", TR"O que sobra se comprar as boas e revender tudo, já sem os 5% da AH. Embaixo, quanto rende sobre o que gastou." } }
  local function cols(m) if m then f.bc:Show() else f.bc:Hide() end; local q = m and "giro" or "comprar"; if f.qual ~= q then f.qual = q; lista:Titulos(q, m and TG or TN, nil, m and { 2, -1 } or nil) end end
  cols()
  -- só o que compensa comprar para revender
  function f.giro(t)
    local o, op, r = {}, D.oportunidades(), (t or ""):lower()
    local ouro = D.db.cfg.cabe and GetMoney() or nil
    for _, l in ipairs({ op.vende, op.armas }) do for _, d in ipairs(l) do
      if (r == "" or d.nome:lower():find(r, 1, true)) then
        local g = ouro and D.plano(d.id, nil, ouro) or d.g
        if g.un then o[#o + 1] = { id = d.id, nome = d.nome, p = d.ls[1].p, un = d.ls[#d.ls].ac, base = d.x.base, v = d.v, g = g, rev = true } end
      end
    end end
    local n, falta = #o, false
    for _, d in ipairs(lista.dados) do if sel and d.rev and d.id == sel.id then falta = true end end
    for _, l in ipairs({ op.vende, op.armas }) do for _, d in ipairs(l) do if sel and d.id == sel.id then falta = false end end end
    -- o item aberto deixou de compensar: fica à vista, avisado, até escolher outro
    if falta then o[#o + 1] = { id = sel.id, nome = sel.nome, p = (D.menorAgora(sel.id)), un = linhas and linhas[#linhas] and linhas[#linhas].ac or 0, base = sel.x.base, v = sel.x.v or 0, rev = true } end
    cols(true); lista:Dados(o, true); tit:SetText(n .. (n == 1 and TR" item compensa" or TR" itens compensam"))
    lista.vazio:SetText(not D.scan.ultimo() and TR"Escaneie a AH ou atualize pelo site para ver as oportunidades." or TR"Nada compensa com estes ajustes agora.")
  end
  local function filtra(t)
    cols(); local r = achar(t); lista:Dados(r)
    tit:SetText(t == "" and (#r > 0 and TR"Mais baratos do último scan" or "") or #r .. (#r == 80 and "+" or "") .. (#r == 1 and TR" item" or TR" itens"))
    lista.vazio:SetText(t == "" and TR"Digite o nome de um item ou escaneie a AH para ver a lista." or TR"Nada guardado com esse nome. Aperte Enter para procurar na AH.")
  end
  f.filtra = filtra
  -- itens que vieram de uma pesquisa: { id, nome, lista de anúncios }
  function f.itens(o, txt)
    for _, d in ipairs(o) do
      local ls = R.linhas(d.lista); local x = R.info(d.id); d.p, d.un, d.base, d.v = ls[1] and ls[1].p, 0, x.base, x.v or 0
      for _, a in ipairs(d.lista) do d.un = d.un + a.q end
    end
    cols(); table.sort(o, function(a, b) return a.nome < b.nome end)
    lista.vazio:SetText(TR"Ninguém está vendendo isso agora."); lista:Dados(o, true); tit:SetText(txt or #o .. (#o == 1 and TR" item na AH agora" or TR" itens na AH agora"))
  end
  function f.titulo(t) tit:SetText(t) end

  local DW = f.w - LW - 10
  local c = T.quadro(f, DW, f.a, K.sup, K.linha, 12); c:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  cab.v = T.texto(c, 13, K.mudo2, "CENTER", 260); cab.v:SetPoint("CENTER", c, "CENTER", 0, 20); cab.v:SetText(TR"Escolha um item ao lado para ver cada preço, o lucro e comprar.")
  local g = CreateFrame("Frame", nil, c); g:SetAllPoints(c); g:Hide(); cab.f = g
  cab.ic = T.icone(g, 34); cab.ic:SetPoint("TOPLEFT", g, "TOPLEFT", 14, -12)
  local TW = DW - 24
  cab.nome = T.texto(g, 14, K.txt, "LEFT", DW - 68); cab.nome:SetHeight(18); cab.nome:SetPoint("TOPLEFT", g, "TOPLEFT", 56, -11)
  cab.sub = T.texto(g, 11, K.mudo2, "LEFT", DW - 68); cab.sub:SetHeight(13); cab.sub:SetPoint("TOPLEFT", g, "TOPLEFT", 56, -31)
  D.zonaItem(g, 12, -10, DW - 24, 38, function() if sel then return sel.id, sel.nome end end)
  local bv = T.botao(g, 78, 21, TR"Ver na AH", function() if sel then D.pesquisar('"' .. sel.nome .. '"', "lista") end end); bv:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -52)
  local bl = T.botao(g, 60, 21, TR"+ Lista", function() if sel then D.menuListas(cab.f, sel.nome, -62, -76) end end); bl:SetPoint("LEFT", bv, "RIGHT", 6, 0)
  cab.b = T.botao(g, 68, 21, TR"Atualizar", aoVivo); cab.b:SetPoint("LEFT", bl, "RIGHT", 6, 0)
  bv.dica = TR"Procura este item na Auction House e mostra por quanto cada um está vendendo."
  bl.dica = TR"Guarda este item numa lista de compras."
  cab.at = T.texto(g, 10.5, K.mudo2, "RIGHT", TW - 222); cab.at:SetPoint("TOPRIGHT", g, "TOPRIGHT", -12, -57)
  -- os três números que decidem: quanto custa agora, até onde comprar e por quanto revender
  cab.k = {}; local KW = (TW - 12) / 3
  for i, z in ipairs({ { TR"Na AH agora", TR"O menor preço de agora e quantas unidades existem." }, { TR"Compre até", TR"Compre só até este preço. Embaixo, quantas unidades são e quanto gasta em todas. Clique para comprar todas elas." }, { TR"Revenda a", TR"Por quanto anunciar cada uma. O lucro já é sem os 5% da AH." } }) do
    local q = T.quadro(g, KW, 52, K.acentof, nil, 9); q:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + (i - 1) * (KW + 6), -80); q:EnableMouse(true); cab.k[i] = q
    local a, b, c2 = T.texto(q, 10.5, K.mudo), T.texto(q, 15), T.texto(q, 10.5, K.mudo, "LEFT", KW - 10)
    a:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -5); a:SetText(z[1]); b:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -18); c2:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -37); c2:SetHeight(12)
    function q:Poe(v, s) b:SetText(v); c2:SetText(s) end
    q:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(z[2], 1, 1, 1, 1, 1); GameTooltip:Show() end); q:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  cab.k[2]:SetScript("OnMouseUp", function() if temPlano() then D.planoLiga() end end)
  local cx = T.quadro(g, KW * 2 + 6, 52, K.acentof, nil, 9); cx:SetPoint("TOPRIGHT", g, "TOPRIGHT", -12, -80); cab.cx = cx
  cab.si = T.texto(cx, 10.5, K.mudo, "LEFT", KW * 2 - 8); cab.si:SetPoint("LEFT", cx, "LEFT", 8, 0); cab.si:SetJustifyV("MIDDLE")
  local tt = CreateFrame("Frame", nil, g); tt:SetAllPoints(g); cab.tt = tt
  -- as três faixas, com quantas há em cada uma; clicar mostra só os preços dela, e de novo mostra todos
  local fb = {}
  for k = 1, 3 do
    local q = CreateFrame("Button", nil, tt); q:SetWidth(KW); q:SetHeight(44); q:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + (k - 1) * (KW + 6), -138); fb[k] = q
    q.f = T.risco(q, K.s2, "BACKGROUND"); q.f:SetAllPoints(q); q.cor = T.risco(q, GC[k], "ARTWORK"); q.cor:SetWidth(3); q.cor:SetPoint("TOPLEFT", q, "TOPLEFT", 0, 0); q.cor:SetPoint("BOTTOMLEFT", q, "BOTTOMLEFT", 0, 0)
    q.a = T.texto(q, 11.5, K.txt, "LEFT", KW - 12); q.a:SetHeight(13); q.a:SetPoint("TOPLEFT", q, "TOPLEFT", 9, -3); q.u = T.texto(q, 11.5, K.txt, "LEFT", KW - 12); q.u:SetHeight(13); q.u:SetPoint("TOPLEFT", q, "TOPLEFT", 9, -16); q.c = T.texto(q, 10.5, K.mudo2, "LEFT", KW - 12); q.c:SetHeight(12); q.c:SetPoint("TOPLEFT", q, "TOPLEFT", 9, -30)
    q:SetScript("OnClick", function()
      if faixas[k].un == 0 then return end
      if soK == k then soK = nil else soK = k end; montarTab()
    end)
    q:SetScript("OnEnter", function(s) local z = faixas[k]; GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(({ TR"Barato: 20% ou mais abaixo do normal.", TR"Normal: até 20% acima ou abaixo do normal.", TR"Caro: 20% ou mais acima do normal." })[k], 1, 1, 1, 1, 1)
      if z.un > 0 then GameTooltip:AddLine(D.num(z.un) .. TR" un. em " .. D.num(z.an) .. TR" an." .. ", " .. D.din(z.de) .. TR" a " .. D.din(z.ate)); GameTooltip:AddLine(soK == k and TR"Clique para ver todos os preços." or TR"Clique para ver só estes preços.") end; GameTooltip:Show() end)
    q:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  function cab.faixas() for k = 1, 3 do local z, q = faixas[k], fb[k]; local tem = z.un > 0
    if soK == k and not tem then soK = nil end
    q.a:SetText((tem and H.txt or H.mudo) .. R.GRUPO[k] .. "|r"); q.u:SetText(tem and D.num(z.un) .. " un." or TR"nenhum")
    q.c:SetText(tem and (z.ate > z.de * 1.005 and D.din(z.de) .. TR" a " .. D.din(z.ate) or D.din(z.de)) or "")
    q:SetAlpha(tem and 1 or .55); local c = soK == k and K.compra or K.s2; q.f:SetTexture(c[1], c[2], c[3], c[4] or 1); q.cor:SetWidth(soK == k and 6 or 3) end end
  cab.bb = T.botao(g, 74, 22, "Buyout", function() porLance = false; cab.modo(1); marcada = nil; pintaTudo() end); cab.bb:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -188)
  cab.bl = T.botao(g, 60, 22, "Bid", function() porLance = true; cab.modo(2); marcada = nil; pintaTudo() end); cab.bl:SetPoint("LEFT", cab.bb, "RIGHT", 6, 0)
  cab.bh = T.botao(g, 78, 22, TR"Histórico", function() cab.modo(3) end); cab.bh:SetPoint("LEFT", cab.bl, "RIGHT", 6, 0)
  cab.h = D.telaHist(g, TW, f.a - 229); cab.h:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -217); cab.h:Hide()
  function cab.modo(m)
    cab.bb:Liga(m == 1); cab.bl:Liga(m == 2); cab.bh:Liga(m == 3)
    if m == 3 then tt:Hide(); cab.h:Show(); cab.h:Item(sel.id, sel.x.base) else tt:Show(); cab.h:Hide() end
  end
  local col = { 10, TW * .47, TW * .74, TW - 12 }
  local AJ = { TR"Preço de cada unidade. Embaixo, quanto está acima ou abaixo do normal.", TR"Quantas unidades existem neste preço. Embaixo, em quantos anúncios.",
    TR"Lucro se comprar tudo o que está nesta linha e revender no preço de \"Revenda a\", já sem os 5% da AH. Sem esse preço, a conta usa o normal. Embaixo, o lucro de cada unidade.", TR"Quanto custa comprar desta linha para cima, tudo. Embaixo, quantas unidades são." }
  tab = T.lista(tt, TW, f.a - 234 - 68, function(d) return d.titulo and 32 or 34 end, function(r)
    r.b = T.risco(r, K.acento); r.b:SetWidth(3); r.b:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0); r.b:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)
    r.a, r.c = {}, {}
    for i = 1, 4 do
      local j, p = i == 1 and "LEFT" or "RIGHT", i == 1 and "TOPLEFT" or "TOPRIGHT"
      r.a[i] = T.texto(r, 12.5, K.txt, j); r.a[i]:SetPoint(p, r, "TOPLEFT", col[i], -4)
      r.c[i] = T.texto(r, 10.5, K.mudo2, j); r.c[i]:SetPoint(p, r, "TOPLEFT", col[i], -19)
    end
    r.g = T.texto(r, 13); r.g:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -3); r.gs = T.texto(r, 10.5, K.txt, "LEFT", TW - 26); r.gs:SetHeight(12); r.gs:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -17)
  end, function(r, d)
    local c = GC[d.k]; r.b:SetTexture(c[1], c[2], c[3], 1)
    for i = 1, 4 do r.a[i]:SetText(""); r.c[i]:SetText("") end; r.g:SetText(""); r.gs:SetText("")
    if d.titulo then
      r:Fundo(K.pare); r.g:SetFont(T.FONTE, 12); r.g:SetText(H.txt .. TR"PARE AQUI|r"); r.gs:SetText(H.txt .. D.porquePara(plano) .. "|r")
      function r.entra(s) if s.dado ~= d then return end; GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(TR"Compre só as linhas verdes, de cima para baixo.", 1, 1, 1, 1, 1); GameTooltip:Show() end
      return
    end
    local on = marcada == d
    local v = K.compra; r.b:SetWidth(on and 7 or 3)
    r:Fundo(d.giro and (on and { v[1] * 1.5, v[2] * 1.5, v[3] * 1.5 } or v) or on and K.acentof or K.s2)
    r.a[1]:SetText(D.din(d.p) .. (d.meu > 0 and H.roxo .. TR"  teu|r" or ""))
    r.c[1]:SetText(normal > 0 and string.format("%+d%%", math.floor((d.p / normal - 1) * 100 + .5)) or "")
    r.a[2]:SetText(D.num(d.un) .. " un."); r.c[2]:SetText(D.num(d.an) .. (d.an > 1 and TR" anúncios" or TR" anúncio"))
    if sel.x.base then
      local u = R.lucro(d.p, venda()); local cor = u < 0 and H.ruim or temPlano() and H.bom or H.mudo
      r.a[3]:SetText(cor .. D.din(u * d.un, true) .. "|r"); r.c[3]:SetText(not temPlano() and TR"no normal" or d.un > 1 and D.din(u, true) .. TR" cada" or "")
    else r.a[3]:SetText("-") end
    r.a[4]:SetText(D.din(d.gasto)); r.c[4]:SetText(D.num(d.ac) .. " un.")
    function r.entra(s)
      if s.dado ~= d then return end
      GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(D.din(d.p) .. TR" por unidade" .. (d.outro and (porLance and TR"  ·  buyout desde " or TR"  ·  bid desde ") .. D.din(d.outro) or ""))
      if sel.x.base then local _, mg, ret = R.lucro(d.p, venda()); GameTooltip:AddDoubleLine(TR"Margem", D.pct(mg), .77, .79, .78, 1, 1, 1); GameTooltip:AddDoubleLine(TR"Retorno sobre o que pagou", D.pct(ret), .77, .79, .78, 1, 1, 1) end
      for i, a in ipairs(d.lista) do if i > 12 then GameTooltip:AddLine(TR"e mais " .. (#d.lista - 12)); break end
        GameTooltip:AddDoubleLine((a.n or 1) .. "x " .. (a.q > 1 and TR"pilha de " .. a.q or TR"avulso") .. (a.meu and TR" (teu)" or ""), D.din(porLance and a.l or a.b), .77, .79, .78, 1, 1, 1) end
      GameTooltip:Show()
    end
  end, function(d)
    if d.pare then return end
    if barra.espera then return end
    marcada = d; barra.plano = nil; barra.pronto, barra.aviso = nil, nil; barra.q:Texto("1"); tab:Mostra(); pintaBarra()
  end)
  tab:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -234)
  local function lucro(d) return sel.x.base and (R.lucro(d.p, venda())) or nil end
  tab:Titulos(nil, { { TR"Preço", function(d) return d.p end, 1, col[1], "LEFT", AJ[1] }, { TR"Na AH", function(d) return d.un end, -1, col[2], "RIGHT", AJ[2] }, { TR"Lucro", function(d) local u = lucro(d); return u and u * d.un end, -1, col[3], "RIGHT", AJ[3] }, { TR"Acumulado", function(d) return d.gasto end, 1, col[4], "RIGHT", AJ[4] } }, montarTab)
  local bb = T.quadro(tt, TW, 54, K.s3, nil, 10); bb:SetPoint("BOTTOM", g, "BOTTOM", 0, 10)
  barra.t = T.texto(bb, 12.5, nil, "LEFT", TW - 20); barra.t:SetHeight(14); barra.t:SetPoint("TOPLEFT", bb, "TOPLEFT", 10, -6)
  barra.s = T.texto(bb, 10.5, K.mudo2, "LEFT", TW - 188); barra.s:SetPoint("TOPLEFT", bb, "TOPLEFT", 10, -24); T.par(bb, barra.t, barra.s, 10, -6, -9)
  barra.b = T.botao(bb, 124, 26, "Buyout", comprar, "cheio"); barra.b:SetPoint("BOTTOMRIGHT", bb, "BOTTOMRIGHT", -6, 5)
  barra.q = T.campo(bb, 40, 26, "1"); barra.q:SetPoint("RIGHT", barra.b, "LEFT", -6, 0); barra.q:Texto("1")
  barra.q.e.muda = function(_, u) if not u then return end; barra.pronto, barra.aviso = nil, nil; if sel then pintaBarra() end end
  f:SetScript("OnUpdate", conferir)
end

-- junta os anúncios de uma pesquisa por item
function D.porItem(l)
  local m, o = {}, {}
  for _, a in ipairs(l) do if not m[a.id] then m[a.id] = {}; o[#o + 1] = { id = a.id, nome = a.nome, lista = m[a.id] } end; table.insert(m[a.id], a) end
  return o
end
function D.corpo() return pegaCorpo(), sel end
function D.corpoVe(ve) if ve then pegaCorpo():Show() elseif corpo then corpo:Hide() end end
local function repinta() if sel then sel.x = R.info(sel.id); marcada = nil; pintaTudo(true) end end
D.corpoPinta = repinta

D.tela("comprar", TR"Detalhes do item", TR"Detalhes do item", function(f)
  tela = f; pegaCorpo()
  local vt = T.botao(f, 72, 28, TR"< Voltar", function() D.abrir(D.volta or "ah") end); vt:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  busca = T.campo(f, 284, 28, TR"Nome do item"); busca:SetPoint("TOPLEFT", f, "TOPLEFT", 78, 0)
  local aj = T.texto(f, 11.5, K.mudo, "LEFT", f.w - 380); aj:SetPoint("TOPLEFT", f, "TOPLEFT", 374, -8); aj:SetText(TR"Cada preço, o lucro e o histórico. Enter procura na AH.")
  busca.e.muda = function(t) corpo.filtra(t) end
  -- Enter procura na AH de verdade: serve para item que ainda não está na lista
  busca.e:SetScript("OnEnterPressed", function(e)
    e:ClearFocus(); local t = e:GetText()
    if t == "" or not D.naAH then return end
    corpo.titulo(TR"Procurando na AH...")
    D.C.buscar(t, nil, "comprar", function(l, erro)
      if D.aberta ~= "comprar" then return end
      if not l then corpo.titulo(erro); return end
      local o = D.porItem(l)
      for _, d in ipairs(o) do D.viu(d.id, d.lista) end
      corpo.itens(o)
    end)
  end)
end, function() corpo.filtra(busca.e:GetText()); repinta() end)
