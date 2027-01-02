-- Minha bag: vender, segurar ou testar cada item, com preço sugerido e anúncio pronto.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local lista, v, sel, linhas, dur, buscando, posta = nil, {}, nil, {}, 2, nil, nil
local porPilha = false -- os campos de preço valem por unidade ou pela pilha inteira
local COR = { VENDER = K.acento, SEGURAR = K.roxo, TESTAR = K.ouro, NORMAL = K.mudo, ["SEM DADOS"] = K.mudo2, LIVRE = K.kpi }
local NOME = D.tab({ VENDER = TR"Vender agora", SEGURAR = TR"Segurar", TESTAR = TR"Testar preço", NORMAL = TR"Preço normal", ["SEM DADOS"] = TR"Sem dados", LIVRE = TR"Ninguém vendendo" })
-- sem histórico: diz se o preço é estimado pela mesma peça com outros stats
local function nomeS(d) return d.s == "SEM DADOS" and (d.est and TR"Estimado" or d.p and TR"Sem histórico" or TR"Sem preço") or NOME[d.s] end
local function sinal(x, ls) -- o sinal olha o preço de verdade: pula o pouco que está barato demais
  local _, _, p = R.solto(ls, x); p = p or ls[1] and ls[1].p
  return not p and x.base and "LIVRE" or R.bag(x, p, ls[1] and ls[#ls].ac)
end
local ORD = { VENDER = 1, LIVRE = 2, TESTAR = 2, NORMAL = 3, SEGURAR = 4, ["SEM DADOS"] = 5 }

-- a dica do item diz se ele está preso à alma
local olho = CreateFrame("GameTooltip", "dgfneerOlho", nil, "GameTooltipTemplate")
local function vendavel(b, s)
  olho:SetOwner(UIParent, "ANCHOR_NONE"); olho:ClearLines()
  if b == -1 then olho:SetInventoryItem("player", BankButtonIDToInvSlotID(s)) else olho:SetBagItem(b, s) end
  for i = 2, math.min(6, olho:NumLines() or 0) do
    local l = _G["dgfneerOlhoTextLeft" .. i]; local t = l and l:GetText()
    if t and (t == ITEM_SOULBOUND or t == ITEM_BIND_QUEST or t == ITEM_CONJURED or t == ITEM_BIND_ON_PICKUP or t == ITEM_ACCOUNTBOUND) then return false end
  end
  return true
end
D.vendavel = vendavel
local function lerBag()
  local m, o = {}, {}
  for b = 0, 4 do for s = 1, GetContainerNumSlots(b) or 0 do
    local link = GetContainerItemLink(b, s); local id = D.id(link)
    if id and vendavel(b, s) then
      local _, q = GetContainerItemInfo(b, s)
      if not m[id] then m[id] = { id = id, nome = link:match("%[(.-)%]"), link = link, q = 0, pilha = select(8, GetItemInfo(link)) or 1, slots = {} }; o[#o + 1] = m[id] end
      m[id].q = m[id].q + (q or 1); table.insert(m[id].slots, { b, s, q or 1 })
    end
  end end
  for _, d in ipairs(o) do
    d.x = R.info(d.id); local ls = R.linhas((D.anuncios(d.id)))
    d.p = ls[1] and ls[1].p; d.s = sinal(d.x, ls); d.npc = select(11, GetItemInfo(d.link)); d.est = D.estima(d.id); d.vale = (d.p or d.x.base or d.est or 0) * d.q
  end
  table.sort(o, function(a, b) if ORD[a.s] ~= ORD[b.s] then return ORD[a.s] < ORD[b.s] end; return a.vale > b.vale end)
  return o
end

local function noSlot() local nome = GetAuctionSellItemInfo(); return nome and sel and nome == sel.nome end
local function tira() if GetAuctionSellItemInfo() then ClickAuctionSellItemButton(); ClearCursor() end end
local function poe()
  if not D.naAH or not sel or noSlot() then return end
  if CursorHasItem() or CursorHasSpell() then return end
  tira()
  local s = sel.slots[1]; if not s then return end
  PickupContainerItem(s[1], s[2]); ClickAuctionSellItemButton(); if CursorHasItem() then ClearCursor() end
end

-- pilha, quantas pilhas, buyout e bid inicial por unidade. Buyout vazio = só bid
local function valores()
  local q, n = tonumber(v.q.e:GetText()) or 0, tonumber(v.n.e:GetText()) or 0
  q, n = math.floor(q), math.floor(n)
  local d = porPilha and q > 0 and q or 1
  local tp, tl = v.p.e:GetText(), v.l.e:GetText()
  local p, l = D.lerDin(tp), D.lerDin(tl)
  if tp:gsub("%s", "") == "" then p = 0 end
  return q, n, p and p / d, l and l / d
end
local function escreve(c, u) -- u por unidade -> campo, no modo escolhido
  local q = math.max(1, math.floor(tonumber(v.q.e:GetText()) or 1))
  c:Texto(u and u > 0 and D.exato(math.max(1, u * (porPilha and q or 1))) or "")
end
local function segueBid() -- o bid inicial acompanha o buyout até alguém mexer nele
  if v.mexeuBid then return end
  local _, _, p = valores()
  if p and p > 0 then escreve(v.l, p * (1 - D.db.cfg.desc / 100))
  elseif p == 0 and v.ref then escreve(v.l, v.ref) end -- buyout apagado: o bid volta ao preço de antes, não ao último número lido
end
local fichas_
local function calcula()
  if not sel then return end
  fichas_()
  local q, n, p, l = valores()
  v.conc:Item(sel, linhas, p, q * n, buscando)
  if q >= 1 and p and l then v.pu, v.lu = p, l end
  local un = q * n
  if v.p.e:GetText() == "" and v.l.e:GetText() == "" then
    v.r1:SetText(TR"Escreva o buyout para anunciar."); v.r2:SetText(H.mudo .. TR"Não há preço de referência para este item.|r"); v.r3:SetText(""); v.b:Pode(false); v.b:Texto(TR"Anunciar"); return
  end
  local erro = (q < 1 or n < 1) and TR"Escolha quantas unidades vender." or q > sel.pilha and TR"A pilha deste item vai até " .. sel.pilha .. "."
    or un > sel.q and TR"Tu tem só " .. sel.q .. TR" un." or not p and TR"Buyout não entendido."
    or (not l or l * math.max(1, q) < 1) and TR"Escreva o bid inicial." or p > 0 and l > p + .5 and TR"O bid inicial não pode passar do buyout."
  if erro then v.r1:SetText(H.ruim .. erro .. "|r"); v.r2:SetText(""); v.r3:SetText(""); v.b:Pode(false); return end
  local so = p == 0; if so then p = l end
  local bruto = p * un
  local dep = bruto * R.DEPOSITO; local certo = false
  if noSlot() then local _, _, qs = GetAuctionSellItemInfo(); if (qs or 0) > 0 then dep = CalculateAuctionDeposit(dur) / qs * un; certo = true end end
  local rec = bruto * (1 - R.CORTE)
  v.r1:SetText(TR"Recebe " .. H.bom .. D.din(rec) .. TR"|r se vender tudo " .. H.mudo .. (so and TR"pelo bid inicial|r" or TR"(menos 5%)|r"))
  v.r2:SetText(H.mudo .. TR"Depósito " .. (certo and "" or TR"de uns ") .. "|r" .. D.din(dep) .. H.mudo .. TR", volta para ti quando vende.|r")
  local fr = 0; for _, l in ipairs(linhas) do if l.p < p and l.meu < l.an then fr = l.ac end end
  local d = sel.x.v and sel.x.v > 0 and fr / sel.x.v
  v.r3:SetText(fr == 0 and H.bom .. TR"Fica em primeiro na fila.|r" or H.mudo .. D.num(fr) .. (fr == 1 and TR" un. mais barata na frente" or TR" un. mais baratas na frente") .. (d and d < 1 and TR", menos de 1 dia de fila" or d and TR", uns " .. string.format("%.1f", d):gsub("%.", ",") .. TR" dias de fila" or "") .. "|r")
  -- preço muito abaixo do mercado: avisa e pede um segundo clique
  local ef = so and l or p
  local ref, nomeRef = sel.p, TR" do menor preço da AH"
  if not ref or sel.x.base and ef < sel.x.base * .5 and sel.x.base > ref then ref, nomeRef = sel.x.base, TR" do preço normal" end
  v.barato = nil
  local chave, lim = q .. ":" .. n .. ":" .. p .. ":" .. l, not v.mexeu and (v.modo == "normal" or v.modo == "alvo") and .9 or .8
  if (sel.npc or 0) > 0 and ef * (1 - R.CORTE) < sel.npc then
    v.barato = chave
    v.r3:SetText(H.ruim .. TR"Atenção: o vendedor comum paga mais: " .. D.din(sel.npc) .. H.ruim .. TR" cada.|r")
  elseif ref and ef < ref * lim then
    v.barato = chave
    v.r3:SetText(H.ruim .. TR"Atenção: " .. D.pct(1 - ef / ref) .. TR" abaixo" .. nomeRef .. ".|r")
  elseif not so and l < p * .8 then v.r3:SetText(H.ruim .. TR"Alguém pode levar pelo bid de " .. D.din(l) .. H.ruim .. TR" cada.|r")
  elseif so then v.r3:SetText(H.ruim .. TR"Sem buyout: leva quem der o maior bid.|r") end
  v.b:Pode(D.naAH and not posta and noSlot() and GetTime() >= (v.trava or 0) and true or false)
  v.b:Texto(not D.naAH and TR"Fale com o leiloeiro para anunciar" or posta and TR"Anunciando..." or v.barato and v.certo == v.barato and TR"Confirmar mesmo assim" or TR"Anunciar " .. n .. (n > 1 and TR" pilhas" or TR" pilha") .. (so and TR" só com bid" or buscando and TR" com preço do último scan" or ""))
end

-- menor preço por unidade dos anúncios de outros: em todos, ou só nos de pilha igual a q
local function menor(q)
  local m, meu, an
  for _, a in ipairs((D.anuncios(sel.id))) do
    if (a.b or 0) > 0 and a.q > 0 and (not q or a.q == q) then
      local p = a.b / a.q
      if a.meu then meu = math.min(meu or 1e15, p) else an = (an or 0) + (a.n or 1); m = math.min(m or 1e15, p) end
    end
  end
  return m, meu, an or 0
end
-- abaixo do mais barato; se o mais barato já é teu, não briga contigo mesmo
local function abaixo(q)
  local m, meu = menor(q)
  if meu and (not m or meu <= m) then return meu end
  return m and R.baixar(m)
end
local function preco(k)
  local q = math.max(1, math.floor(tonumber(v.q.e:GetText()) or 1))
  local p
  if k == "todos" then p = abaixo() elseif k == "igual" then p = abaixo(q)
  elseif k == "normal" then p = sel.x.base elseif k == "alvo" then p = sel.x.alvo
  else
    p = R.anunciar(sel.x, linhas)
    if linhas[1] and linhas[1].meu == linhas[1].an then p = linhas[1].p end
    p = p or sel.est
  end
  return p and p >= 1 and math.floor(p) or nil
end
local function sugere() -- escreve o preço do jeito escolhido
  sel.sug = preco(v.modo)
  if not sel.sug then v.modo = "sug"; sel.sug = preco("sug") end
  v.ref = sel.sug
  escreve(v.p, sel.sug); if not v.mexeuBid then v.l:Texto("") end; segueBid()
end
-- tamanhos de pilha e quantidades que cabem neste item
local function opcoes()
  local mx, o = math.max(1, math.min(sel.pilha, sel.q)), {}
  for _, k in ipairs(mx > 20 and { 1, 5, 20, 100 } or { 1, 2, 5, 10 }) do if k < mx then o[#o + 1] = k end end
  o[#o + 1] = mx; return o, mx
end
local function cabem() local q = math.floor(tonumber(v.q.e:GetText()) or 0); return q > 0 and math.floor(sel.q / q) or 0 end
-- troca o tamanho da pilha sem mudar o preço de cada unidade
local function refaz(p, l)
  if not v.mexeu then sugere(); if v.mexeuBid then escreve(v.l, l) end
  else escreve(v.p, p); escreve(v.l, l) end
end
local EXP = D.tab({ sug = TR"Equilíbrio entre preço alto e vender rápido.", todos = TR"Um pouco abaixo do mais barato de toda a AH.", igual = TR"Um pouco abaixo das pilhas do mesmo tamanho que a tua.",
  normal = TR"O preço comum dos últimos 30 dias.", alvo = TR"Preço alto que o item já alcançou. Pode demorar para vender." })
local function fichas()
  local q, n = valores()
  local o, mx = opcoes(); local fit = cabem()
  local c = {}; for _, k in ipairs({ 1, 2, 5, 10 }) do if k < fit then c[#c + 1] = k end end
  if fit > 0 then c[#c + 1] = fit end
  for i = 1, 5 do
    local a, b = v.fq[i], v.fn[i]
    a.val, b.val = o[i], c[i]
    if o[i] then local m, meu, an = menor(o[i]); m = m or meu
      a.no:SetText((o[i] == mx and mx > 1 and TR"Máx " or "") .. o[i]); a.pr:SetText(m and D.din(m) or "-"); a:Liga(o[i] == q); a:Show()
      a.dica = an > 0 and TR"Menor preço de cada unidade nas pilhas de " .. o[i] .. ". " .. TR"Anúncios: " .. an .. "." or TR"Ninguém mais vende em pilha deste tamanho agora." else a:Hide() end
    if c[i] then b:Texto((c[i] == fit and fit > 1 and TR"Máx " or "") .. c[i]); b:Liga(c[i] == n); b:Show() else b:Hide() end
  end
  local un = q * n; local sobra = sel.q - un
  if v.resto ~= sel.q then v.resto = nil end
  v.so:SetText(v.resto and H.bom .. (sel.q > 1 and TR"Sobraram " or TR"Sobrou ") .. sel.q .. TR": anunciar também?|r" or un < 1 and "" or sobra < 0 and "" or TR"Vende " .. un .. TR" de " .. sel.q .. (sobra > 0 and TR", sobra " .. sobra or ""))
  -- o que já existe na AH com pilha deste tamanho
  local tem; for _, k in ipairs(o) do if k == q then tem = true end end
  local m = not tem and q > 0 and menor(q)
  v.iq:SetText((tem or q < 1) and TR"menor preço na AH" .. (v.hora and "  ·  " .. v.hora or "") or TR"Pilha de " .. q .. TR" na AH: " .. (m and D.din(m) .. H.mudo .. TR" cada|r" or TR"ninguém vende"))
  local fila, vez = preco("todos"), porPilha and math.max(1, q) or 1
  v.ex:SetText(v.mexeu and TR"Preço escrito por ti." or v.modo == "sug" and not linhas[1] and sel.est and TR"Estimado pela mesma peça com outros stats. Veja os parecidos." or v.modo == "sug" and not linhas[1] and (sel.x.alvo or 0) > 0 and TR"Ninguém na frente: é o preço alto que o item costuma alcançar." or EXP[v.modo] or "")
  if not v.mexeu and v.modo == "todos" and R.solto(linhas, sel.x) then v.ex:SetText(H.ruim .. TR"Pouca coisa está barata assim. O Sugerido rende mais.|r") end
  for _, b in ipairs(v.fp) do
    local p = preco(b.k)
    local baixo = p and fila and (b.k == "normal" or b.k == "alvo") and p < fila * .99
    if baixo and v.modo == b.k and not v.mexeu then v.ex:SetText(H.ruim .. TR"Está abaixo do menor preço da AH. O Sugerido rende mais.|r") end
    b.pr:SetText(p and (baixo and H.ruim .. D.din(p * vez):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "|r" or D.din(p * vez)) or "-"); b:Pode(p and true or false); b:Liga(not v.mexeu and v.modo == b.k and p and true or false)
    if b.k == "igual" then b.no:SetText(TR"1º nas de " .. math.max(q, 1)) end
  end
end
fichas_ = fichas
local TXT = D.tab({ VENDER = TR"Está entre os preços mais altos dos últimos 90 dias. Boa hora de vender.", SEGURAR = TR"Está abaixo do que costuma valer. Se não precisa do ouro, espere subir.",
  TESTAR = TR"Muito acima do normal, com pouca procura ou oferta. Anuncie pouco e veja se vende.", NORMAL = TR"Preço dentro do normal. Venda se precisar do ouro ou do espaço.", ["SEM DADOS"] = TR"Ainda sem histórico deste item. Faça scans por alguns dias.",
  LIVRE = TR"Tu escolhe o preço. O normal e o alvo servem de guia." })
-- o que se sabe de um item sem histórico
function v.explica()
  local _, un, prox, fim = R.solto(linhas, sel.x)
  if un then return TR"Só " .. D.num(un) .. TR" un. está a " .. D.din(sel.p) .. (fim and TR". Não tem mais ninguém, e o normal é " or TR". Depois disso o preço já é ") .. D.din(prox) .. TR". Não precisa baixar o teu." end
  if sel.s ~= "SEM DADOS" then return TXT[sel.s] end
  if sel.est then return TR"Com estes stats não há histórico. A mesma peça, com qualquer stat, costuma valer " .. D.din(sel.est) .. "." end
  if (sel.npc or 0) > 0 then return TR"Sem histórico e sem parecidos para comparar. O vendedor comum paga " .. D.din(sel.npc) .. TR" cada." end
  return TR"Ainda sem histórico deste item. Faça scans por alguns dias."
end
local function painel()
  if not sel then v.f:Hide(); v.vz:Show(); v.conc:Item(nil); return end
  v.f:Show(); v.vz:Hide()
  linhas = R.linhas((D.anuncios(sel.id)))
  sel.p = linhas[1] and linhas[1].p; sel.s = sinal(sel.x, linhas); sel.vale = (sel.p or sel.x.base or sel.est or 0) * sel.q
  v.ic:SetTexture(D.icone(sel.id)); v.nome:SetText(sel.nome); v.sub:SetText(TR"Tu tem " .. D.num(sel.q) .. TR" un." .. "  ·  " .. (sel.p and TR"menor na AH " .. D.din(sel.p) or TR"ninguém vendendo"))
  local c = COR[sel.s]; v.selo:SetTextColor(c[1], c[2], c[3], 1); v.selo:SetText(nomeS(sel)); v.exp:SetText((v.explica():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) -- no pergaminho, a cor das moedas some
  local ok, porque = D.combinaItem(sel.link); v.comb.porque = porque; local cc = ok and K.acento or K.ruim; v.comb.t:SetTextColor(cc[1], cc[2], cc[3], 1); v.comb.t:SetText(ok == nil and "" or ok and TR"Stats combinam" or TR"Stats não combinam")
  local eq = D.equipe(D.raiz(sel.id)); v.exp:SetWidth(v.larg - (eq and 122 or 20)); if eq then v.bpar:Show() else v.bpar:Hide() end
  for _, z in ipairs({ v.par, v.his }) do if z:IsShown() then z.enche() end; z.bt:Liga(z:IsShown() and true or false) end
  if v.par:IsShown() or v.his:IsShown() then v.form:Hide() else v.form:Show() end
  local _, _, vivo = D.anuncios(sel.id)
  v.hora = buscando and TR"buscando preços..." or vivo and H.bom .. TR"preços ao vivo|r" or TR"preços do último scan"
  calcula()
end
local function escolhe(d)
  local g = D.db.cfg.pilha[d.id] or {} -- como tu anunciou este item da última vez
  if sel ~= d then v.par:Hide() end -- o histórico fica aberto e troca de item
  sel = d; local q = math.max(1, math.min(g.q or d.pilha, d.pilha, d.q)); local cabe = math.max(1, math.floor(d.q / q))
  v.mexeu, v.mexeuBid, v.modo, v.ref, v.resto, v.trava = nil, nil, "sug", nil, nil, nil
  v.q:Texto(tostring(q)); v.n:Texto(tostring(math.min(g.n or cabe, cabe)))
  poe(); linhas = R.linhas((D.anuncios(d.id))); sugere(); painel(); lista:Mostra()
  if D.naAH then
    buscando = true; painel()
    D.C.buscar(d.nome, d.id, "vender", function(l) buscando = nil; local era = v.p.e:GetText(); if l then D.viu(d.id, l) end
      if sel == d then linhas = R.linhas((D.anuncios(d.id))); if not v.mexeu then sugere() end; if v.p.e:GetText() ~= era then v.trava = GetTime() + .8 end; painel(); lista:Mostra() end end, nil, true)
  end
end
-- vender um item vindo da bag: arrastado para a tela ou com Alt+clique
local function daBag(link)
  local id = D.id(link)
  for _, d in ipairs(lista.dados) do if d.id == id then lista:Mostra(); return escolhe(d) end end
  D.msg(TR"Este item não pode ser vendido na AH.")
end
local function solta()
  local tipo, _, link = GetCursorInfo()
  if tipo == "item" and link and not posta then ClearCursor(); daBag(link) end
end
local function recarrega(fica)
  local id = sel and sel.id; local o = lerBag(); sel = nil
  for _, d in ipairs(o) do if d.id == id then sel = d end end
  local n = 0; for _, d in ipairs(o) do if d.s == "VENDER" then n = n + 1 end end
  D.conta("vender", n > 0 and n or ""); lista:Dados(o, fica)
  if sel then
    poe(); linhas = R.linhas((D.anuncios(sel.id)))
    -- vendeu parte: ajusta pilha e quantidade ao que sobrou
    local q, n, p, l = valores()
    if q * n > sel.q or q < 1 then
      q = math.max(1, math.min(q, sel.q)); v.q:Texto(tostring(q)); v.n:Texto(tostring(math.floor(sel.q / q))); refaz(p, l)
    end
  end
  painel()
end

local function anunciar()
  local q, n, p, l = valores()
  if not noSlot() or not p or not l then return end
  calcula()
  if v.barato and v.certo ~= v.barato then v.certo = v.barato; return calcula() end
  v.certo = nil
  local pilha = math.floor(p * q + .5)
  local bid = math.max(1, math.floor(l * q + .5)); if pilha > 0 then bid = math.min(bid, pilha) end
  posta = { id = sel.id, nome = sel.nome, q = q, n = n, p = pilha, l = bid, t = GetTime(), tinha = GetItemCount(D.raiz(sel.id)) or 0 }
  D.db.cfg.pilha[sel.id] = { q = q, n = n < math.floor(sel.q / q) and n or nil }; D.db.cfg.dur = dur
  StartAuction(bid, pilha, dur, q, n)
  calcula()
end
local function acabou()
  if not posta then return end
  local z = posta; posta = nil
  local tem = GetItemCount(D.raiz(z.id)) or 0
  local foi = math.floor((z.tinha - tem) / z.q + .001)
  if foi > 0 then
    D.msg(TR"Anunciou " .. foi .. "x " .. z.nome .. (z.q > 1 and TR" (pilha de " .. z.q .. ")" or "") .. (z.p > 0 and TR" por " .. D.din(z.p) or TR" só com bid, a partir de " .. D.din(z.l)) .. (z.q > 1 and TR" a pilha." or "."))
    D.anotar(z.id, z.q, foi, z.p, z.l)
    local l = D.vivo[z.id]; if l then table.insert(l.lista, { q = z.q, b = z.p, l = z.l, n = foi, meu = true, pag = 0 }) end
  end
  if foi > 0 then v.resto = z.tinha - foi * z.q end
  recarrega(true)
end

D.tela("vender", TR"Vender", TR"Vender o que está na bag", function(f)
  local LW, CA = 320, 221
  local c = T.quadro(f, LW, f.a - CA - 10, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  local t = T.texto(c, 11, K.mudo2); t:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -10); t:SetText(TR"Clique, arraste para cá ou use Alt+clique na bag.")
  lista = T.lista(c, LW - 14, f.a - CA - 67, function() return 42 end, function(r)
    r.ic = T.icone(r, 30); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", 165); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -7)
    r.s = T.texto(r, 11, K.mudo2); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 44, -24)
    r.p = T.texto(r, 13, K.txt, "RIGHT"); r.p:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -7)
    r.e = T.texto(r, 11, K.mudo2, "RIGHT"); r.e:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -24)
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome); r.s:SetText(D.num(d.q) .. TR" un." .. (d.p and " · " .. D.din(d.p) .. TR" cada" or ""))
    r.p:SetText(d.vale > 0 and (d.est and not d.p and "~" or "") .. D.din(d.vale) or "-"); r.e:SetText(nomeS(d)); local k = COR[d.s]; r.e:SetTextColor(k[1], k[2], k[3], 1)
    if sel and sel.id == d.id then r:Fundo(K.acentof) end
    function r.entra(s) D.dicaItem(s, d.id, d.nome, d.link, function(tt) if d.s ~= "SEM DADOS" then tt:AddLine(NOME[d.s] .. ": " .. TXT[d.s], .77, .79, .78, 1) end end) end
  end, escolhe)
  lista:SetPoint("TOPLEFT", c, "TOPLEFT", 7, -49)
  lista:Titulos("vender", { { TR"Item", function(d) return d.nome end, 1, 44, "LEFT" }, { TR"Un.", function(d) return d.q end, -1, 120, "RIGHT" }, { TR"Cada", function(d) return d.p end, -1, 172, "RIGHT" }, { TR"Sinal", function(d) return ORD[d.s] end, 1, 228, "RIGHT", TR"Os que é hora de vender primeiro." }, { TR"Total", function(d) return d.vale > 0 and d.vale or nil end, -1, LW - 28, "RIGHT", TR"Tudo o que tu tem deste item, somado." } })
  lista.vazio:SetText(TR"Nada para vender na bag.")
  lista.solta = solta; lista:EnableMouse(true); lista:SetScript("OnReceiveDrag", solta); lista:SetScript("OnMouseUp", function() if CursorHasItem() then solta() end end)

  -- embaixo da bag: os concorrentes do item escolhido; clicar num preço põe o teu logo abaixo dele
  v.conc = D.telaConcorrentes(f, LW, CA, function(p) if sel then v.mexeu = true; escreve(v.p, math.max(1, math.floor(p))); segueBid(); calcula() end end)
  v.conc:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  local DW = f.w - LW - 12
  local p = T.quadro(f, DW, f.a, K.sup, K.linha, 12); p:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  p:EnableMouse(true); p:SetScript("OnReceiveDrag", solta); p:SetScript("OnMouseUp", function() if CursorHasItem() then solta() end end)
  dur = D.db.cfg.dur
  v.vz = T.texto(p, 13, K.mudo2, "CENTER", 240); v.vz:SetPoint("CENTER", p, "CENTER", 0, 20); v.vz:SetText(TR"Arraste um item da bag para cá ou escolha na lista para ver o sinal e anunciar.")
  local g = CreateFrame("Frame", nil, p); g:SetAllPoints(p); g:Hide(); v.f = g
  v.ic = T.icone(g, 34); v.ic:SetPoint("TOPLEFT", g, "TOPLEFT", 14, -12)
  v.nome = T.texto(g, 15, K.txt, "LEFT", DW - 160); v.nome:SetHeight(17); v.nome:SetPoint("TOPLEFT", g, "TOPLEFT", 56, -12)
  D.zonaItem(g, 12, -10, DW - 116, 38, function() if sel then return sel.id, sel.nome end end):SetScript("OnReceiveDrag", solta)
  local va = T.botao(g, 84, 21, TR"Ver na AH", function() if sel then D.naLista(sel.id, sel.nome) end end); va:SetPoint("TOPRIGHT", g, "TOPRIGHT", -12, -8)
  va.dica = TR"Procura este item na Auction House e mostra por quanto cada um está vendendo."
  v.sub = T.texto(g, 11.5, K.mudo2); v.sub:SetPoint("TOPLEFT", g, "TOPLEFT", 56, -31)
  v.bhis = T.botao(g, 84, 21, TR"Histórico", function() v.abre(v.his) end); v.bhis:SetPoint("TOPRIGHT", g, "TOPRIGHT", -12, -31)
  v.bhis.dica = TR"Gráfico do preço deste item e a lista dia a dia."
  local L = DW - 24
  local cx = T.quadro(g, L, 52, K.acentof, nil, 9); T.papel(cx); cx:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -54)
  v.selo = T.texto(cx, 14); v.selo:SetPoint("TOPLEFT", cx, "TOPLEFT", 10, -6)
  v.exp = T.texto(cx, 11.5, K.mudo, "LEFT", L - 122); v.exp:SetPoint("TOPLEFT", cx, "TOPLEFT", 10, -22); v.larg = L
  v.bpar = T.botao(cx, 88, 22, TR"Parecidos", function() v.abre(v.par) end); v.bpar:SetPoint("BOTTOMRIGHT", cx, "BOTTOMRIGHT", -8, 7)
  v.bpar.dica = TR"Peças do mesmo tipo, raridade e item level que estão à venda, e por quanto."
  v.comb = CreateFrame("Frame", nil, cx); v.comb:SetWidth(150); v.comb:SetHeight(18); v.comb:SetPoint("TOPRIGHT", cx, "TOPRIGHT", -8, -6); v.comb:EnableMouse(true)
  v.comb.t = T.texto(cx, 11.5, K.txt, "RIGHT"); v.comb.t:SetPoint("TOPRIGHT", cx, "TOPRIGHT", -10, -9)
  v.comb:SetScript("OnEnter", function(s) if s.porque then GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(s.porque, 1, 1, 1, 1, 1); GameTooltip:Show() end end)
  v.comb:SetScript("OnLeave", function() GameTooltip:Hide() end)
  -- o formulário fica numa camada só dele: some inteiro quando abre Parecidos ou Histórico
  local fora = g; g = CreateFrame("Frame", nil, fora); g:SetAllPoints(fora); v.form = g
  local function rot(txt, x, y) local t = T.texto(g, 11.5, K.mudo); t:SetPoint("TOPLEFT", g, "TOPLEFT", x, y); t:SetText(txt); return t end
  -- pilhas: campo e atalhos ao lado
  local fw = (L - 104 - 30) / 5
  local function duas(b) -- nome em cima, preço embaixo
    b.no = T.texto(b, 11, K.mudo, "CENTER"); b.no:SetPoint("TOP", b, "TOP", 0, -5); b.pr = T.texto(b, 12, K.txt, "CENTER"); b.pr:SetPoint("TOP", b, "TOP", 0, -20)
  end
  local function fila(y, campo, fn, alto)
    local o = {}
    for i = 1, 5 do local b; b = T.botao(g, fw, alto or 26, "", function() fn(b.val) end); b:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + 110 + (i - 1) * (fw + 6), y); o[i] = b; if alto then duas(b) end end
    local cy = y - (alto and 6 or 0); campo:SetPoint("TOPLEFT", g, "TOPLEFT", 40, cy)
    -- qualquer número: escrever no campo ou usar - e +
    local function passo(d)
      local k = math.floor(tonumber(campo.e:GetText()) or 0) + d
      local mx = alto and math.min(sel.pilha, sel.q) or cabem()
      fn(math.max(1, math.min(k, math.max(1, mx))))
    end
    local me = T.botao(g, 26, 26, "-", function() passo(-1) end); me:SetPoint("TOPLEFT", g, "TOPLEFT", 12, cy)
    local ma = T.botao(g, 26, 26, "+", function() passo(1) end); ma:SetPoint("TOPLEFT", g, "TOPLEFT", 90, cy)
    me.t:SetFont(T.FONTE, 16); ma.t:SetFont(T.FONTE, 16); return o
  end
  rot(TR"Unidades por pilha", 14, -114); v.q = T.campo(g, 48, 26, "")
  v.fq = fila(-129, v.q, function(q) local _, _, p, l = valores(); v.q:Texto(tostring(q)); v.n:Texto(tostring(math.floor(sel.q / q))); refaz(p, l); calcula() end, 38)
  v.iq = T.texto(g, 11, K.mudo2, "RIGHT"); v.iq:SetPoint("TOPRIGHT", g, "TOPRIGHT", -14, -114)
  rot(TR"Quantas pilhas", 14, -175); v.n = T.campo(g, 48, 26, "")
  v.fn = fila(-190, v.n, function(n) v.n:Texto(tostring(n)); calcula() end)
  v.so = T.texto(g, 11, K.mudo2, "RIGHT"); v.so:SetPoint("TOPRIGHT", g, "TOPRIGHT", -14, -175)
  -- jeitos de pôr o preço
  rot(TR"Preço: escolha um ou escreva", 14, -226)
  v.fp = {}; local pw = (L - 24) / 5
  for i, z in ipairs({ { "sug", TR"Sugerido", TR"O melhor equilíbrio: se tem pouca coisa muito barata na frente, espera ela vender e cobra mais." }, { "todos", TR"1º da fila", TR"Um pouco abaixo do anúncio mais barato da AH, de qualquer tamanho de pilha." },
    { "igual", "", TR"Um pouco abaixo do mais barato entre as pilhas do mesmo tamanho da tua." }, { "normal", TR"Normal", TR"O preço normal dos últimos 30 dias." }, { "alvo", TR"Alvo", TR"Preço alto que este item costuma alcançar. Pode demorar para vender." } }) do
    local b; b = T.botao(g, pw, 38, "", function() v.modo, v.mexeu, v.mexeuBid = b.k, nil, nil; sugere(); calcula() end); b.k, b.dica = z[1], z[3]
    b:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + (i - 1) * (pw + 6), -247); duas(b); b.no:SetText(z[2]); v.fp[i] = b
  end
  v.ex = T.texto(g, 11, K.mudo2); v.ex:SetPoint("TOPLEFT", g, "TOPLEFT", 14, -289)
  local mw = (L - 8) / 2
  local r2 = rot("", 14, -307); v.l = T.dinheiro(g, mw, 28, "bid"); v.l:SetPoint("TOPLEFT", g, "TOPLEFT", 12, -322)
  local r1 = rot("", 14 + mw + 8, -307); v.p = T.dinheiro(g, mw, 28, "buyout"); v.p:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + mw + 8, -322)
  local dw = (L - 12) / 3; local pu, pp_
  local function modo(pp)
    local _, _, p, l = valores(); porPilha = pp
    if sel then escreve(v.p, p); escreve(v.l, l) end
    r1:SetText((pp and TR"Buyout da pilha" or TR"Buyout por unidade") .. H.mudo .. TR" (vazio: só bid)|r"); r2:SetText(pp and TR"Bid inicial da pilha" or TR"Bid inicial por unidade")
    pu:Liga(not pp); pp_:Liga(pp)
  end
  pp_ = T.botao(g, 74, 20, TR"Por pilha", function() modo(true); calcula() end); pp_:SetPoint("TOPRIGHT", g, "TOPRIGHT", -12, -222)
  pu = T.botao(g, 84, 20, TR"Por unidade", function() modo(false); calcula() end); pu:SetPoint("RIGHT", pp_, "LEFT", -5, 0)
  pu.dica = TR"Mostra e escreve o preço de cada unidade."; pp_.dica = TR"Mostra e escreve o preço da pilha inteira."; modo(porPilha)
  for _, k in ipairs({ "q", "n", "p", "l" }) do v[k].e.muda = function(_, u)
    if u and k == "p" then v.mexeu = true; segueBid() elseif u and k == "l" then v.mexeuBid = true
    elseif u and k == "q" and sel then refaz(v.pu, v.lu) end
    calcula()
  end end
  v.d = {}
  for i, n in ipairs({ TR"12 horas", TR"24 horas", TR"48 horas" }) do
    v.d[i] = T.botao(g, dw, 26, n, function() dur = i; for j = 1, 3 do v.d[j]:Liga(j == i) end; calcula() end); v.d[i]:SetPoint("TOPLEFT", g, "TOPLEFT", 12 + (i - 1) * (dw + 6), -357); v.d[i]:Liga(i == dur)
  end
  for i = 1, 3 do v["r" .. i] = T.texto(g, i == 1 and 14 or 12, K.txt, "LEFT", DW - 28); v["r" .. i]:SetPoint("TOPLEFT", g, "TOPLEFT", 14, -372 - i * 19) end
  v.b = T.botao(g, DW - 24, 34, TR"Anunciar", anunciar, "cheio"); v.b:SetPoint("BOTTOM", g, "BOTTOM", 0, 12)
  v.p.e.saiu = function() local _, _, p, l = valores(); if p and p > 0 then v.ref = l end end
  -- parecidos à venda, por cima do formulário
  local function folha(tit, bt)
    local z = T.quadro(fora, L, f.a - 112 - 12, K.sup, K.linha2, 10); z:SetPoint("TOPLEFT", fora, "TOPLEFT", 12, -112); z:EnableMouse(true); z:Hide(); z.bt = bt
    local zt = T.texto(z, 13, K.txt); zt:SetPoint("TOPLEFT", z, "TOPLEFT", 12, -12); zt:SetText(tit); z.tit = zt
    local zb = T.botao(z, 70, 22, TR"Voltar", function() v.abre() end); zb:SetPoint("TOPRIGHT", z, "TOPRIGHT", -10, -7)
    return z
  end
  local z = folha(TR"Parecidos à venda", v.bpar); v.par = z
  -- histórico: o mesmo gráfico e a mesma lista da tela Detalhes do item
  v.his = folha(TR"Histórico de preço", v.bhis)
  v.his.grafico = D.telaHist(v.his, L - 24, f.a - 124 - 52); v.his.grafico:SetPoint("TOPLEFT", v.his, "TOPLEFT", 12, -40)
  function v.his.enche()
    -- com estes stats não há pontos: mostra os da mesma peça
    local id = sel.est and #D.pontos(sel.id) < 2 and D.raiz(sel.id) or sel.id
    v.his.tit:SetText(id ~= sel.id and TR"Histórico da peça, com qualquer stat" or TR"Histórico de preço")
    v.his.grafico:Item(id, sel.x.base or sel.est)
  end
  function v.abre(qual) -- abre uma folha e fecha a outra; clicar de novo no botão volta ao formulário
    local era = qual and qual:IsShown(); v.par:Hide(); v.his:Hide()
    if qual and not era then qual:Show() end
    painel()
  end
  local zs = T.texto(z, 11, K.mudo, "LEFT", L - 24); zs:SetPoint("TOPLEFT", z, "TOPLEFT", 12, -36)
  local zl = T.lista(z, L - 14, f.a - 124 - 92, function() return 34 end, function(r)
    r.ic = T.icone(r, 24); r.ic:SetPoint("LEFT", r, "LEFT", 5, 0)
    r.n = T.texto(r, 12.5, K.txt, "LEFT", L - 190); r.n:SetHeight(14); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", 36, -4)
    r.s = T.texto(r, 11, K.mudo2); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", 36, -19)
    r.p = T.texto(r, 13, K.txt, "RIGHT"); r.p:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r.nv = T.texto(r, 12, K.mudo, "RIGHT"); r.nv:SetPoint("RIGHT", r, "RIGHT", -104, 0)
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome); r.nv:SetText(d.il); r.s:SetText(d.mesma and H.bom .. TR"mesma peça|r" or TR"mesmo tipo"); r.p:SetText(D.din(d.p))
  end, function(d) D.naLista(d.id, d.nome) end)
  zl:SetPoint("TOPLEFT", z, "TOPLEFT", 7, -84); zl.vazio:SetText(TR"Nada parecido à venda no último scan.")
  zl:Titulos("parecidos", { { TR"Item", function(d) return d.nome end, 1, 36, "LEFT" }, { TR"Item level", function(d) return d.il end, -1, L - 124, "RIGHT" }, { TR"Cada", function(d) return d.p end, 1, L - 28, "RIGHT", TR"Menor buyout de cada unidade na última vez que o addon viu este item à venda." } })
  function z.enche()
    local o, ps = D.parecidos(sel.id), {}; for i, d in ipairs(o) do ps[i] = d.p end
    table.sort(ps)
    local u = D.scan.ultimo(); local ha = u and u.t and D.quando(u.t) or TR"agora"
    -- a metade do meio: um anúncio absurdo não assusta ninguém
    local a, b = ps[math.max(1, math.ceil(#ps * .25))], ps[math.max(1, math.ceil(#ps * .75))]
    zs:SetText(#o == 0 and "" or (#o < 4 and TR"De " .. D.din(ps[1]) .. TR" a " .. D.din(ps[#ps]) or TR"A maioria pede de " .. D.din(a) .. TR" a " .. D.din(b)) .. ", " .. (ha == TR"agora" and TR"agora" or TR"no scan de há " .. ha) .. TR". É o preço pedido, não o vendido. Clique num item para ver na AH.")
    zl:Dados(o, true)
  end
  f:SetScript("OnUpdate", function() if v.trava and GetTime() >= v.trava then v.trava = nil; calcula() end; if posta and GetTime() - posta.t > (posta.n > 1 and 4 + posta.n * 2 or 4) then acabou() end end)
  f:SetScript("OnHide", tira)
end, function() recarrega(true) end)
-- Alt+clique num item da bag (a do jogo ou outra que use os mesmos botões)
if ContainerFrameItemButton_OnModifiedClick then
  hooksecurefunc("ContainerFrameItemButton_OnModifiedClick", function(b)
    if not (IsAltKeyDown() and D.naAH) or posta then return end
    local link = GetContainerItemLink(b:GetParent():GetID(), b:GetID())
    if link then D.abrir("vender"); daBag(link) end
  end)
end
-- preço conferido sozinho: só a lista da bag muda; o que está escrito no formulário fica
local function tela() local t = D.telas.vender; return t.f and t.f:IsVisible() end
D.V.tela("vender", 600, function() if posta or buscando then return nil end; return lista.dados end)
D.quer("viu", function(id)
  if posta or not tela() or sel and sel.id == id then return end
  local o = lerBag(); for k, d in ipairs(o) do if sel and d.id == sel.id then o[k] = sel end end; lista:Dados(o, true)
end)
D.em("AUCTION_MULTISELL_FAILURE", function() acabou() end)
D.em("AUCTION_MULTISELL_UPDATE", function(feitas, total) if posta and feitas == total then posta.n = 1; posta.t = GetTime() - 3 end end)
D.em("NEW_AUCTION_UPDATE", function() if v.f and v.f:IsVisible() then calcula() end end)
D.em("BAG_UPDATE", function() if posta and posta.n == 1 and (GetItemCount(D.raiz(posta.id)) or 0) < posta.tinha then posta.t = math.min(posta.t, GetTime() - 3.5) end end)
