-- Uma fila só para falar com a Auction House: respeita o intervalo do Warmane, espera nomes atrasados e repete se falhar.
local _, D = ...
local TR = D.L
local C = { ultimo = 0 }; D.C = C
local INTERVALO, ESPERA, TENTA, DONOS = 1.3, 12, 3, 2
local fila, at, assAnt = {}, nil, nil

-- {q, b, l, nome, id, meu, i} do anúncio i da página carregada; nil se o cliente ainda não sabe o nome
function C.ler(i, tipo)
  local nome, _, q, quali, _, nivel, lance, inc, b, bid, lider, dono, vendido = GetAuctionItemInfo(tipo or "list", i)
  if not nome or nome == "" then return nil end
  local link = GetAuctionItemLink(tipo or "list", i)
  local id = D.id(link)
  if not id then return nil end
  return { i = i, nome = nome, id = id, link = link, nivel = nivel, dono = dono, quali = quali, bid = bid or 0, lider = lider, tempo = GetAuctionItemTimeLeft(tipo or "list", i), q = q > 0 and q or 1, b = b or 0,
    l = (bid or 0) > 0 and bid + (inc or 0) or lance or 0, meu = dono ~= nil and dono == D.eu, vendido = vendido == 1 }
end

local function assinatura(n)
  local t = {}
  for i = 1, math.min(n, 50) do
    local nome, _, q, _, _, _, l, _, b, bid = GetAuctionItemInfo("list", i)
    t[i] = tostring(nome) .. q .. ":" .. tostring(l) .. ":" .. tostring(b) .. ":" .. tostring(bid)
  end
  return table.concat(t, ";")
end

-- anúncios da página que o jogo ainda não sabe de quem são (o nome do vendedor vem depois, numa resposta separada)
local function semDono(n)
  for i = 1, n do if not select(12, GetAuctionItemInfo("list", i)) then return true end end
end

-- p = { nome, pag, ok = function(n, total), erro = function(msg), dono = "quem pediu", donos = true espera o nome dos vendedores }
function C.pedir(p) table.insert(fila, p); p.tentou = 0 end
function C.cancelar(dono)
  for i = #fila, 1, -1 do if fila[i].dono == dono then table.remove(fila, i) end end
  if at and at.dono == dono then at = nil end
end
function C.ocupado() return at ~= nil or #fila > 0 end

local nosso = false
local function falha(p, m) at = nil; if p.erro then p.erro(m) end end
local function enviar(p)
  p.enviado, p.chegou, p.boa, p.tentou = GetTime(), nil, nil, p.tentou + 1
  C.ultimo, C.pagina = GetTime(), nil
  nosso = true
  local z = p.filtro or {}
  QueryAuctionItems((p.nome or ""):sub(1, 60), z.min, z.max, z.inv or 0, z.classe or 0, z.sub or 0, p.pag or 0, z.uso and 1 or false, z.qual or -1)
  nosso = false
end

local f = CreateFrame("Frame")
f:SetScript("OnUpdate", function()
  if not at then
    at = table.remove(fila, 1)
    if not at then return end
  end
  local p, t = at, GetTime()
  if not D.naAH then return falha(p, TR"A Auction House foi fechada.") end
  if not p.enviado then
    if CanSendAuctionQuery() and t - C.ultimo >= INTERVALO then enviar(p) end
    return
  end
  if not p.chegou then
    if t - p.enviado > ESPERA then
      if p.tentou >= TENTA then return falha(p, TR"O servidor não respondeu.") end
      p.enviado = nil
    end
    return
  end
  local n, total = GetNumAuctionItems("list")
  if not p.boa and t - p.enviado < 4 then
    -- página repetida (evento atrasado da anterior) ou nomes que o cliente ainda não recebeu: espera mais um pouco
    for i = 1, n do if not C.ler(i) then return end end
    local a = assinatura(n)
    if n > 0 and a == assAnt and p.chave ~= C.chaveAnt then return end
    assAnt = a
  end
  p.boa = p.boa or t
  if p.donos and t - p.boa < DONOS then -- trocar de página agora perderia os nomes que faltam
    if t < (p.olha or 0) then return end
    p.olha = t + .1
    if semDono(n) then return end
  end
  at, C.chaveAnt, C.pagina = nil, p.chave, { nome = p.nome or "", pag = p.pag or 0, filtro = p.filtro }
  p.ok(n, total or n)
end)
D.em("AUCTION_ITEM_LIST_UPDATE", function() if at and at.enviado then at.chegou = true end; D.avisa("lista") end)
-- outra janela ou addon pesquisou: a página que a gente conhecia não vale mais
hooksecurefunc("QueryAuctionItems", function() if not nosso then C.pagina = nil; C.ultimo = GetTime() end end)
D.quer("ah", function(aberta) if not aberta then fila, C.pagina, assAnt = {}, nil, nil; if at then falha(at, TR"A Auction House foi fechada.") end end end)

-- procura um item pelo nome e devolve todos os anúncios do id; prog(pág, total) opcional; donos = true espera o nome dos vendedores
function C.buscar(nome, id, dono, fim, prog, donos)
  C.cancelar(dono)
  local out, pag = {}, 0
  local function pede()
    C.pedir({ nome = nome, pag = pag, dono = dono, donos = donos, chave = nome .. pag .. "#" .. GetTime(), erro = function(m) fim(nil, m) end, ok = function(n, total)
      for i = 1, n do
        local a = C.ler(i)
        if a and (not id or a.id == id) then a.pag = pag; out[#out + 1] = a end
      end
      pag = pag + 1
      if prog then prog(pag, math.ceil(total / 50)) end
      if n > 0 and pag * 50 < total and pag < 60 then pede() else fim(out) end
    end })
  end
  pede()
end
