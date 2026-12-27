-- Revender: a lista do que compensa comprar e revender em um dia, com os ajustes da regra. Os detalhes e a compra são a mesma peça da tela Detalhes.
local _, D = ...
local TR = D.L
local T, K = D.T, D.T.cor
local bs, busca = {}, nil

local function gira(k, vs)
  local c = D.db.cfg.giro
  for i, v in ipairs(vs) do if v == c[k] then c[k] = vs[i % #vs + 1]; return end end
  c[k] = vs[1]
end
local function rotulos()
  local c = D.db.cfg.giro
  bs[1]:Texto(TR"Rende no mínimo " .. c.roi .. "%"); bs[2]:Texto(c.dia .. TR"% das vendas do dia")
  bs[3]:Liga(c.teto and true or false); bs[4]:Liga(D.db.cfg.cabe and true or false)
end
local function mudou() D.semCache(); rotulos(); D.corpo().giro(busca.e:GetText()); D.corpoPinta(); D.planoLiga() end

D.tela("giro", TR"Revender", TR"Comprar e revender", function(f)
  busca = T.campo(f, 138, 28, TR"Nome do item"); busca:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  busca.e.muda = function(t, u) if u then D.corpo().giro(t) end end
  local x = 144
  for i, z in ipairs({
    { 154, function() gira("roi", { 10, 20, 30, 50 }) end, TR"Cada preço só entra na compra se o ouro a mais render pelo menos isso. Clique para trocar: 10, 20, 30 ou 50%." },
    { 152, function() gira("dia", { 25, 50, 100 }) end, TR"Quanto comprar, contra o que costuma vender em um dia. Clique para trocar: 25, 50 ou 100%." },
    { 124, function() D.db.cfg.giro.teto = not D.db.cfg.giro.teto end, TR"Ligado: nunca conta em revender acima do normal de 30 dias, mesmo que o próximo anúncio esteja mais caro." },
    { 118, function() D.db.cfg.cabe = not D.db.cfg.cabe or nil end, TR"Mostra só o que dá para pagar com o ouro que tu tem agora." } }) do
    local b = T.botao(f, z[1], 28, i == 3 and TR"Trava no normal" or i == 4 and TR"Cabe no meu ouro" or "", function() z[2](); mudou() end)
    b.dica = z[3]; b:SetPoint("TOPLEFT", f, "TOPLEFT", x, 0); x = x + z[1] + 6; bs[i] = b
  end
end, function()
  rotulos(); D.corpo().giro(busca.e:GetText()); D.corpoPinta(); D.corpo().sozinha()
end)
-- comprou tudo: o item sai da lista
D.quer("viu", function() if D.aberta == "giro" then D.corpo().giro(busca.e:GetText()) end end)
D.quer("planoFim", function() if D.aberta == "giro" then D.corpo().giro(busca.e:GetText()) end end)
-- abre a tela já no item
function D.revender(id, nome) D.abrir("giro"); D.detalhe(id, nome) end
