-- Meus anúncios: o que já vendeu, o que alguém cobriu por menos e cancelar com um clique.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local lista, res, bt, bc, conf, certo, depois, aviso, quantos, saindo
local TEMPO = D.tab({ TR"menos de 30 min", TR"até 2 h", TR"até 12 h", TR"até 48 h" })

local function ler()
  local o, tot, vend = {}, 0, 0
  for i = 1, (GetNumAuctionItems("owner")) or 0 do
    local a = D.C.ler(i, "owner")
    if a then
      if a.vendido then vend = vend + a.b; a.est, a.o = "vendido", 1
      else
        tot = tot + a.b
        local menor, un = nil, 0
        local ls, t, vivo = D.anuncios(a.id); a.vivo, a.visto = vivo, t
        for _, z in ipairs(ls) do if not z.meu and z.b > 0 and a.b > 0 and z.b / z.q < a.b / a.q - .5 then un = un + z.q * (z.n or 1); if not menor or z.b / z.q < menor then menor = z.b / z.q end end end
        a.menor, a.frente = menor, un; a.est, a.o = menor and "coberto" or "primeiro", menor and 2 or 3
      end
      o[#o + 1] = a
    end
  end
  table.sort(o, function(a, b) if a.o ~= b.o then return a.o < b.o end; if a.nome ~= b.nome then return a.nome < b.nome end; return a.i < b.i end)
  return o, tot, vend
end
-- o número no menu se atualiza mesmo com outra tela aberta
local function conta(o)
  local c = 0; for _, a in ipairs(o) do if a.est == "coberto" then c = c + 1 end end
  D.conta("meus", c > 0 and H.ruim .. c .. "|r" or #o > 0 and #o or ""); return c
end
local function marca(d) return d.i .. ":" .. d.id .. ":" .. d.q .. ":" .. d.b end
local function pinta()
  local o, tot, vend = ler(); local c = conta(o)
  -- a confirmação vale para um anúncio que ainda está no mesmo lugar
  if certo and certo ~= "todos" then local ok; for _, a in ipairs(o) do if marca(a) == certo then ok = true end end; if not ok then certo, aviso = nil, nil end end
  res:SetText(#o .. TR" anúncios · " .. D.din(tot) .. TR" à venda" .. (vend > 0 and " · " .. H.bom .. D.din(vend) .. H.bom .. TR" vendido|r" or "") .. (c > 0 and " · " .. H.ruim .. c .. TR" com mais barato|r" or ""))
  lista.vazio:SetText(D.naAH and TR"Tu não tem nada anunciado." or TR"Abra a Auction House para ver os teus anúncios.")
  local _, todos = GetNumAuctionItems("owner")
  if (todos or 0) > #o then res:SetText(res:GetText() .. H.mudo .. TR" · mostrando " .. #o .. TR" de " .. todos .. "|r") end
  if #o > 0 and D.naAH and not (certo or aviso) then
    local falta = {}; local f = 0; for _, a in ipairs(o) do if not a.vendido and not a.vivo and not falta[a.id] then falta[a.id] = true; f = f + 1 end end
    res:SetText(res:GetText() .. (f > 0 and H.mudo .. TR" · conferindo, faltam " .. f .. "|r" or H.bom .. TR" · preços de agora|r"))
  end
  lista:Dados(o, true); bt:Pode(D.naAH and #o > 0 and not conf)
  bc:Pode(D.naAH and c > 0 and not conf); bc:Texto(certo == "todos" and TR"Confirmar: tirar " .. quantos or TR"Tirar os mais caros")
  if certo and aviso or aviso and not conf then res:SetText(H.ruim .. aviso .. "|r") end
end
-- confere o preço de agora de cada item anunciado, um por vez
local function conferir()
  certo, aviso = nil, nil
  local ids, q = {}, {}
  for _, a in ipairs((ler())) do if not a.vendido and not ids[a.id] then ids[a.id] = true; q[#q + 1] = a end end
  local k = 0
  local function vai()
    k = k + 1
    local a = q[k]
    if not a or not D.naAH then conf = nil; bt:Texto(TR"Conferir preços"); local f = depois; depois = nil; pinta(); if f and D.naAH then f() end; return end
    conf = true; bt:Texto(k .. TR" de " .. #q); pinta()
    D.C.buscar(a.nome, a.id, "meus", function(l) if l then D.viu(a.id, l) end; vai() end)
  end
  vai()
end
-- todo cancelamento pede um segundo clique; vale para o anúncio, não para a posição na lista
local function iguais(d) -- quantos anúncios assim ainda estão no ar
  local n = 0
  for i = 1, (GetNumAuctionItems("owner")) or 0 do local z = D.C.ler(i, "owner"); if z and not z.vendido and z.id == d.id and z.q == d.q and z.b == d.b then n = n + 1 end end
  return n
end
-- pede para tirar e só diz que saiu quando a lista do servidor mostra um a menos
local function tirar(d)
  saindo = { d = d, n = iguais(d), t = GetTime(), pede = GetTime() + 1 }
  CancelAuction(d.i)
end
local function cancelar(d)
  if saindo then return end
  if certo ~= marca(d) then
    certo = marca(d); aviso = TR"Cancelar este anúncio perde o depósito" .. (d.bid > 0 and TR" e mais 5% do bid que já tem" or "") .. "."; return pinta()
  end
  certo, aviso = nil, nil
  local z = D.C.ler(d.i, "owner") -- a lista pode ter mudado: confere antes de cancelar
  if not z or z.id ~= d.id or z.q ~= d.q or z.b ~= d.b or z.vendido then GetOwnerAuctionItems(); return end
  tirar(d); pinta()
end
-- mesmo anúncio visto na lista da Auction House: acha ele entre os meus e tira
function D.tirarMeu(a)
  if saindo then return false, TR"Espere o outro sair primeiro." end
  for i = (GetNumAuctionItems("owner")) or 0, 1, -1 do
    local z = D.C.ler(i, "owner")
    if z and not z.vendido and z.id == a.id and z.q == a.q and z.b == a.b and z.bid == a.bid then tirar(z); return true end
  end
  GetOwnerAuctionItems(); return false, TR"Não achei esse anúncio entre os teus. Tente de novo em alguns segundos."
end

-- cancela de uma vez o que alguém cobriu, só com preço conferido agora. Quem já recebeu bid fica: cancelar custaria 5%
local function cobertos()
  local o, falta, bids = {}, false, 0
  for _, a in ipairs((ler())) do
    if a.est == "coberto" then
      if not a.vivo then falta = true end
      if a.bid > 0 then bids = bids + 1 else o[#o + 1] = a end
    end
  end
  return o, falta, bids
end
local function cancelarCobertos()
  local o, falta, bids = cobertos()
  if falta then certo, aviso = nil, nil; depois = cancelarCobertos; D.msg(TR"Conferindo os preços de agora antes de cancelar."); return conferir() end
  local fica = bids > 0 and " " .. bids .. TR" com bid não entram." or ""
  if #o == 0 then certo = nil; aviso = TR"Nenhum anúncio para cancelar." .. fica; pinta(); aviso = nil; return end
  if certo ~= "todos" then certo = "todos"; quantos = #o; aviso = TR"Cancelar " .. #o .. (#o > 1 and TR" anúncios" or TR" anúncio") .. TR" perde o depósito." .. fica; return pinta() end
  certo, aviso = nil, nil
  table.sort(o, function(a, b) return a.i > b.i end) -- do último para o primeiro: a posição dos outros não muda
  local n = 0
  for _, d in ipairs(o) do
    local z = D.C.ler(d.i, "owner")
    if z and z.id == d.id and z.q == d.q and z.b == d.b and z.bid == 0 and not z.vendido then CancelAuction(d.i); n = n + 1 end
  end
  GetOwnerAuctionItems()
  D.msg(TR"Pediu para cancelar " .. n .. (n == 1 and TR" anúncio" or TR" anúncios") .. TR". Os itens voltam pelo correio. Depois é só anunciar de novo."); pinta()
end

D.tela("meus", TR"Meus anúncios", TR"Meus anúncios", function(f)
  bt = T.botao(f, 130, 28, TR"Conferir preços", conferir, "cheio"); bt:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  bt.dica = TR"Procura cada item que tu anunciou e mostra quem está vendendo mais barato agora."
  bc = T.botao(f, 150, 28, TR"Tirar os mais caros", cancelarCobertos); bc:SetPoint("RIGHT", bt, "LEFT", -6, 0)
  bc.dica = TR"Cancela os teus anúncios que têm alguém vendendo mais barato. Confere os preços antes e pede confirmação."
  res = T.texto(f, 12, K.mudo); res:SetWidth(f.w - 296); res:SetPoint("LEFT", f, "TOPLEFT", 2, -14)
  local c = T.quadro(f, f.w, f.a - 38, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -38)
  local W = f.w - 16
  lista = T.lista(c, W, f.a - 73, function() return 42 end, function(r)
    r.ic = T.icone(r, 30); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", 210); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -7)
    r.s = T.texto(r, 11, K.mudo2); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -24)
    r.p = T.texto(r, 13, K.txt, "RIGHT"); r.p:SetPoint("TOPRIGHT", r, "TOPLEFT", 366, -7)
    r.u = T.texto(r, 11, K.mudo2, "RIGHT"); r.u:SetPoint("TOPRIGHT", r, "TOPLEFT", 366, -24)
    r.e = T.texto(r, 13, K.txt, "LEFT"); r.e:SetPoint("TOPLEFT", r, "TOPLEFT", 384, -7)
    r.d = T.texto(r, 11, K.mudo2, "LEFT"); r.d:SetPoint("TOPLEFT", r, "TOPLEFT", 384, -24)
    r.b = T.botao(r, 88, 24, TR"Tirar da AH", function(s) if s.d then cancelar(s.d) end end); r.b:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.b.dica = TR"Cancela este anúncio. O item volta pelo correio e o depósito não. Pede confirmação."
    r.v = T.botao(r, 80, 24, TR"Ver na AH", function() if r.dado then D.naLista(r.dado.id, r.dado.nome) end end); r.v:SetPoint("RIGHT", r.b, "LEFT", -5, 0)
    r.v.dica = TR"Procura este item na Auction House e mostra por quanto cada um está vendendo."
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome); r.s:SetText((d.q > 1 and TR"pilha de " .. d.q or TR"1 unidade") .. (d.vendido and "" or TR" · acaba em " .. (TEMPO[d.tempo or 0] or "?"):gsub(TR"^até ", ""))
      .. (d.bid > 0 and not d.vendido and " · " .. H.bom .. "bid " .. D.din(d.bid) .. (type(d.lider) == "string" and H.bom .. TR" de: " .. d.lider or "") .. "|r" or ""))
    r.p:SetText(d.b > 0 and D.din(d.b) or TR"só bid"); r.u:SetText(d.q > 1 and d.b > 0 and D.din(d.b / d.q) .. TR" cada" or "")
    r.b.d = d; local sai = saindo and marca(saindo.d) == marca(d); r.b:Texto(sai and TR"Tirando..." or certo == marca(d) and TR"Confirmar" or TR"Tirar da AH"); r.b:Pode(D.naAH and not saindo)
    if d.est == "vendido" then r.e:SetText(H.bom .. TR"Vendido|r"); r.d:SetText(TR"o ouro chega pelo correio"); r.b:Hide()
    else r.b:Show()
      if d.est == "coberto" then r.e:SetText(H.ruim .. TR"Tem mais barato|r"); r.d:SetText(D.num(d.frente) .. TR" un. a partir de " .. D.din(d.menor))
      elseif d.vivo then r.e:SetText(H.bom .. TR"Primeiro da fila|r"); r.d:SetText(TR"ninguém mais barato")
      else r.e:SetText(H.mudo .. (D.naAH and TR"Conferindo...|r" or TR"Sem conferir|r")); r.d:SetText(d.visto > 0 and TR"último preço: há " .. D.quando(d.visto) or "") end
    end
  end)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -27)
  lista:Titulos("meus", { { TR"Item", function(d) return d.nome end, 1, 44, "LEFT" }, { TR"Quantidade", function(d) return d.q end, -1, 196, "RIGHT" }, { TR"Buyout da pilha", function(d) return d.b > 0 and d.b or nil end, -1, 366, "RIGHT", TR"Preço da pilha inteira. Embaixo, o de cada unidade." },
    { TR"Situação", function(d) return d.o end, 1, 384, "LEFT", TR"Vendido primeiro, depois os que têm mais barato." }, { TR"Tempo", function(d) return not d.vendido and d.tempo or nil end, 1, 256, "RIGHT" } })
end, function() if D.naAH then GetOwnerAuctionItems() end; certo, aviso = nil, nil; pinta() end)
local function visivel() local t = D.telas.meus; return t.f and t.f:IsVisible() end
local function mudou() if visivel() then pinta() elseif D.naAH and D.r then conta((ler())) end end
D.em("AUCTION_OWNED_LIST_UPDATE", function()
  if saindo and iguais(saindo.d) < saindo.n then
    local d = saindo.d; saindo = nil
    D.msg(TR"Saiu da AH: " .. d.q .. "x " .. d.nome .. TR". O item volta pelo correio e o depósito não."); D.avisa("saiu", d)
  end
  mudou()
end)
D.quer("viu", mudou)
-- o servidor nem sempre manda a lista nova depois de um cancelamento: pede, e avisa se não saiu
CreateFrame("Frame"):SetScript("OnUpdate", function()
  if not saindo then return end
  local t = GetTime()
  if t - saindo.t > 8 then
    local d = saindo.d; saindo = nil
    D.msg(H.ruim .. TR"Não consegui tirar da AH: |r" .. d.q .. "x " .. d.nome .. TR". Pode já ter vendido ou faltar ouro para os 5% do bid."); D.avisa("saiu"); mudou()
  elseif t >= saindo.pede then saindo.pede = t + 2; GetOwnerAuctionItems() end
end)
D.V.tela("meus", 180, function() if conf or saindo then return nil end; local o, ja = {}, {}; for _, a in ipairs((ler())) do if not a.vendido and not ja[a.id] then ja[a.id] = true; o[#o + 1] = a end end; return o end)
D.quer("ah", function(a) if not a then conf, certo, depois, aviso, saindo = nil, nil, nil, nil, nil; if bt then bt:Texto(TR"Conferir preços") end end end)
