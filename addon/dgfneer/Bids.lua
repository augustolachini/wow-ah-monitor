-- Meus bids: onde tu deu bid, se ainda está ganhando, e cobrir ou comprar dali mesmo.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local TEMPO = D.tab({ TR"menos de 30 min", TR"até 2 h", TR"até 12 h", TR"até 48 h" })
local lista, res, barra, sel = nil, nil, {}, nil

local function igual(a, z) return a and z and z.id == a.id and z.nome == a.nome and z.q == a.q and z.b == a.b and z.dono == a.dono end
local function ler()
  local o, n = {}, 0
  for i = 1, (GetNumAuctionItems("bidder")) or 0 do
    local a = D.C.ler(i, "bidder")
    if a then if not a.lider then n = n + 1 end; o[#o + 1] = a end
  end
  table.sort(o, function(a, b) if not a.lider ~= not b.lider then return not a.lider end; if a.tempo ~= b.tempo then return (a.tempo or 9) < (b.tempo or 9) end; return a.i < b.i end)
  return o, n
end
local function pintaBarra()
  local a = sel
  if a and barra.pronto == "bid" then barra.campo:Show() else barra.campo:Hide() end
  if not a then
    barra.t:SetText(H.mudo .. TR"Clique num item.|r"); barra.s:SetText(barra.aviso or ""); barra.l:Pode(false); barra.c:Pode(false)
  else
    barra.t:SetText((a.q > 1 and a.q .. "x " or "") .. a.nome)
    barra.s:SetText(barra.aviso or (a.lider and H.bom .. TR"Tu está ganhando com " .. D.din(a.bid) .. "|r" or TR"Para voltar a ganhar: " .. D.din(a.l) .. TR" ou mais"))
    local ok = D.naAH and not barra.espera
    barra.l:Pode(ok and not a.lider and (a.b == 0 or a.l < a.b) and GetMoney() >= a.l); barra.c:Pode(ok and a.b > 0 and GetMoney() >= a.b)
  end
  barra.l:Texto(barra.pronto == "bid" and TR"Confirmar" or TR"Cobrir bid"); barra.c:Texto(barra.pronto == "compra" and TR"Confirmar" or "Buyout")
end
local function conta(o, n) D.conta("bids", n > 0 and H.ruim .. n .. "|r" or #o > 0 and #o or "") end
local function pinta()
  local o, n = ler()
  local achou; for _, a in ipairs(o) do if not achou and igual(sel, a) and (a.i == sel.i or a.bid == sel.bid) then achou = a end end
  if sel and not achou then for _, a in ipairs(o) do if not achou and igual(sel, a) then achou = a end end end
  sel = achou
  conta(o, n)
  local _, tot = GetNumAuctionItems("bidder")
  res:SetText(#o .. (#o == 1 and " bid" or " bids") .. ((tot or 0) > #o and TR" de " .. tot or "") .. (n > 0 and " · " .. H.ruim .. n .. (n > 1 and TR" cobertos por outra pessoa|r" or TR" coberto por outra pessoa|r") or ""))
  lista.vazio:SetText(D.naAH and TR"Tu não deu bid em nada que ainda esteja à venda." or TR"Abra a Auction House para ver os teus bids.")
  lista:Dados(o, true); pintaBarra()
end
local function pedir() if D.naAH then GetBidderAuctionItems() end end

local function pagar(tipo)
  local a = sel
  if not a or barra.espera then return end
  local v = tipo == "compra" and a.b or a.l
  if barra.pronto ~= tipo then
    barra.pronto = tipo
    if tipo == "bid" then barra.campo:Texto(D.exato(a.l)); barra.aviso = TR"Bid mínimo " .. D.din(a.l) .. TR". Ajuste e confirme."
    else barra.aviso = TR"Buyout de " .. D.din(v) .. TR". Clique em Confirmar." end
    return pintaBarra()
  end
  if tipo == "bid" then v = D.lerDin(barra.campo.e:GetText()) or 0 end
  local ruim = v < a.l and tipo == "bid" and TR"O menor bid aceito é " .. D.din(a.l) or tipo == "bid" and a.b > 0 and v >= a.b and TR"Bid igual ou maior que o buyout. Use Buyout." or GetMoney() < v and TR"Falta ouro para isso."
  -- a lista pode ter mudado: confere antes de pagar
  local z = D.C.ler(a.i, "bidder")
  if not ruim and not (igual(a, z) and z.l == a.l) then ruim = TR"Esse anúncio mudou. Veja de novo."; barra.pronto = nil; pedir() end
  if ruim then barra.aviso = H.ruim .. ruim .. "|r"; return pintaBarra() end
  barra.compra = { a = a, v = v, antes = GetMoney(), t = GetTime(), tipo = tipo }
  barra.espera, barra.pronto, barra.aviso = tipo, nil, nil
  PlaceAuctionBid("bidder", a.i, v); pintaBarra()
end
local function conferir()
  local c = barra.compra
  if not c then return end
  -- cobrir o próprio bid só cobra a diferença; aqui basta o ouro sair
  if GetMoney() < c.antes then
    barra.compra, barra.espera = nil, nil
    D.msg((c.tipo == "compra" and TR"Comprou " or TR"Deu bid em ") .. c.a.q .. "x " .. c.a.nome .. TR" por " .. D.din(c.v) .. ".")
    barra.aviso = H.bom .. (c.tipo == "compra" and TR"Comprado. O item chega pelo correio.|r" or TR"Bid feito. Se alguém cobrir, o ouro volta pelo correio.|r"); pedir(); pinta(); barra.aviso = nil
  elseif GetTime() - c.t > 6 then
    barra.compra, barra.espera = nil, nil; barra.aviso = H.ruim .. TR"O servidor não confirmou. Confira a lista antes de tentar.|r"; pedir(); pintaBarra()
  end
end

D.tela("bids", TR"Meus bids", TR"Meus bids", function(f)
  local b1 = T.botao(f, 90, 28, TR"Atualizar", pedir, "cheio"); b1:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  res = T.texto(f, 12, K.mudo); res:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -8)
  local c = T.quadro(f, f.w, f.a - 38, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -38)
  lista = T.lista(c, f.w - 16, f.a - 73 - 58, function() return 38 end, function(r)
    r.ic = T.icone(r, 28); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", 194); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 42, -5)
    r.s = T.texto(r, 11, K.mudo2); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 42, -21)
    r.v = T.botao(r, 80, 24, TR"Ver na AH", function() if r.dado and not barra.espera then D.naLista(r.dado.id, r.dado.nome) end end); r.v:SetPoint("LEFT", r, "LEFT", 240, 0)
    r.v.dica = TR"Procura este item na Auction House e mostra por quanto cada um está vendendo."
    r.a, r.c = {}, {}
    for i, p in ipairs({ 410, 520, f.w - 30 }) do
      r.a[i] = T.texto(r, 13, K.txt, "RIGHT"); r.a[i]:SetPoint("TOPRIGHT", r, "TOPLEFT", p, -5)
      r.c[i] = T.texto(r, 11, K.mudo2, "RIGHT"); r.c[i]:SetPoint("TOPRIGHT", r, "TOPLEFT", p, -21)
    end
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText((d.q > 1 and "[" .. d.q .. "] " or "") .. d.nome); r.s:SetText(TR"acaba em " .. (TEMPO[d.tempo or 0] or "?"):gsub(TR"^até ", ""))
    r.a[1]:SetText(D.din(d.bid)); r.c[1]:SetText(d.q > 1 and D.din(d.bid / d.q) .. TR" cada" or ""); r.a[2]:SetText(d.b > 0 and D.din(d.b) or "-"); r.c[2]:SetText(d.q > 1 and d.b > 0 and D.din(d.b / d.q) .. TR" cada" or "")
    r.a[3]:SetText(d.lider and H.bom .. TR"Ganhando|r" or H.ruim .. TR"Cobriram|r")
    local x = R.info(d.id); r.c[3]:SetText(x.base and (d.q > 1 and TR"normal da pilha " or "normal ") .. D.din(x.base * d.q) or "")
    if igual(sel, d) and sel.i == d.i then r:Fundo(K.acentof) end
  end, function(d) if barra.espera then return end; sel = d; barra.pronto, barra.aviso = nil, nil; lista:Mostra(); pintaBarra() end)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -27)
  lista:Titulos("bids", { { TR"Item", function(d) return d.nome end, 1, 42, "LEFT" }, { TR"Tempo", function(d) return d.tempo end, 1, 226, "RIGHT" }, { TR"Bid da pilha", function(d) return d.bid end, -1, 410, "RIGHT", TR"Preço da pilha inteira. Embaixo, o de cada unidade." },
    { TR"Buyout da pilha", function(d) return d.b > 0 and d.b or nil end, -1, 520, "RIGHT", TR"Preço da pilha inteira. Embaixo, o de cada unidade." }, { TR"Situação", function(d) return d.lider and 2 or 1 end, 1, f.w - 30, "RIGHT", TR"Primeiro os que alguém cobriu." } })
  local b = T.quadro(c, f.w - 20, 46, K.s3, nil, 10); b:SetPoint("BOTTOM", c, "BOTTOM", 0, 10)
  barra.t = T.texto(b, 13, K.txt, "LEFT", 330); barra.t:SetHeight(14); barra.t:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -8)
  barra.s = T.texto(b, 11, K.mudo); barra.s:SetPoint("TOPLEFT", b, "TOPLEFT", 12, -26); T.par(b, barra.t, barra.s, 12, -8)
  barra.c = T.botao(b, 96, 30, "Buyout", function() pagar("compra") end, "cheio"); barra.c:SetPoint("RIGHT", b, "RIGHT", -8, 0)
  barra.l = T.botao(b, 96, 30, TR"Cobrir bid", function() pagar("bid") end); barra.l:SetPoint("RIGHT", barra.c, "LEFT", -6, 0)
  barra.campo = T.campo(b, 110, 30, TR"Teu bid", function() pagar("bid") end); barra.campo:SetPoint("RIGHT", barra.l, "LEFT", -6, 0); barra.campo:Hide()
  f:SetScript("OnUpdate", conferir)
end, function() pedir(); pinta() end)
local function vis() local t = D.telas.bids; return t.f and t.f:IsVisible() end
D.em("AUCTION_BIDDER_LIST_UPDATE", function() if vis() then pinta() elseif D.naAH then conta(ler()) end end)
D.quer("ah", function(a) if not a then barra.espera, barra.compra, barra.pronto = nil, nil, nil end end)
