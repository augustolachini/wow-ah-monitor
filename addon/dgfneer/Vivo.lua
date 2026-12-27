-- Preços sozinhos: com a AH e o dgfneer abertos, confere um item por vez enquanto a fila está livre.
-- Nunca roda durante scan, busca, compra ou venda, nem nas telas que usam a página da AH (lista, detalhes e Revender).
local _, D = ...
local V = { telas = {}, tentei = {} }; D.V = V
local MEUS = 180 -- os teus anúncios: a cada 3 min
-- itens() devolve { { id, nome } } na ordem da tela; idade: de quantos em quantos segundos
function V.tela(id, idade, itens) V.telas[id] = { idade = idade, itens = itens } end

local function velho(d, idade)
  if not d or not d.id or not d.nome or d.nome == "?" then return false end
  local v = D.vivo[d.id]
  local t = math.max(v and v.t or 0, V.tentei[d.id] or 0)
  return time() - t >= idade
end
local function proximo()
  local t = V.telas[D.aberta]
  if t then
    local l = t.itens(); if not l then return end -- a tela está ocupada
    for i = 1, math.min(#l, 40) do if velho(l[i], t.idade) then return l[i] end end
  end
  for _, d in ipairs(V.telas.meus.itens() or {}) do if velho(d, MEUS) then return d end end
end
local PAGINA = { ah = true, comprar = true, giro = true } -- usam a página carregada da AH
local dono, bid, passo = 0, 0, 0
CreateFrame("Frame"):SetScript("OnUpdate", function(_, dt)
  passo = passo + dt; if passo < .5 then return end; passo = 0
  if not (D.naAH and D.r and D.J:IsShown()) then return end
  local t = GetTime()
  if t - dono >= (D.aberta == "meus" and 20 or 60) then dono = t; GetOwnerAuctionItems() end
  if t - bid >= (D.aberta == "bids" and 20 or 60) then bid = t; GetBidderAuctionItems() end
  if D.scan.est ~= "parado" or PAGINA[D.aberta] or D.C.ocupado() then return end
  local d = proximo()
  if not d then V.agora = nil; return end
  V.agora, V.tentei[d.id] = d.id, time()
  D.C.buscar(d.nome, d.id, "vivo", function(l) V.agora = nil; if l then D.viu(d.id, l) end end)
end)
D.quer("ah", function(a) V.agora = nil; if a then dono, bid, V.tentei = 0, 0, {} end end)
