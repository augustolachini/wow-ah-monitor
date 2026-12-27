-- Quanto rende desencantar, em média, com os preços de agora. Tabela do jogo: item level máximo da faixa e o que sai.
local _, D = ...
local TR = D.L
-- incomum: { até ilvl, pó, mín, máx, essência, mín, máx, fragmento }
local INC = {
  { 15, 10940, 1, 2, 10938, 1, 2 }, { 20, 10940, 2, 3, 10939, 1, 2, 10978 }, { 25, 10940, 4, 6, 10998, 1, 2, 10978 },
  { 30, 11083, 1, 2, 11082, 1, 2, 11084 }, { 35, 11083, 2, 5, 11134, 1, 2, 11138 }, { 40, 11137, 1, 2, 11135, 1, 2, 11139 },
  { 45, 11137, 2, 5, 11174, 1, 2, 11177 }, { 50, 11176, 1, 2, 11175, 1, 2, 11178 }, { 55, 11176, 2, 5, 16202, 1, 2, 14343 },
  { 60, 16204, 1, 2, 16203, 1, 2, 14344 }, { 65, 16204, 2, 5, 16203, 2, 3, 14344 }, { 80, 22445, 1, 3, 22447, 1, 3, 22448 },
  { 99, 22445, 2, 3, 22447, 2, 3, 22448 }, { 120, 22445, 2, 5, 22446, 1, 2, 22449 }, { 151, 34054, 1, 3, 34056, 1, 2, 34053 }, { 200, 34054, 4, 7, 34055, 1, 2, 34052 },
}
-- raro: { até ilvl, fragmento, cristal em 0,5% das vezes }
local RARO = { { 25, 10978 }, { 30, 11084 }, { 35, 11138 }, { 40, 11139 }, { 45, 11177 }, { 50, 11178 }, { 55, 14343 }, { 65, 14344, 20725 }, { 99, 22448, 20725 }, { 120, 22449, 22450 }, { 164, 34053, 34057 }, { 280, 34052, 34057 } }
-- épico: { até ilvl, o que sai, quantos em média }
local EPICO = { { 45, 11177, 3 }, { 50, 11178, 3 }, { 55, 14343, 3 }, { 60, 20725, 1 }, { 80, 20725, 1.5 }, { 100, 22450, 1.5 }, { 164, 22450, 1.67 }, { 284, 34057, 1 } }
local ARMA = { INVTYPE_WEAPON = 1, INVTYPE_2HWEAPON = 1, INVTYPE_WEAPONMAINHAND = 1, INVTYPE_WEAPONOFFHAND = 1, INVTYPE_RANGED = 1, INVTYPE_RANGEDRIGHT = 1 }
local NAO = { [""] = 1, INVTYPE_BAG = 1, INVTYPE_QUIVER = 1, INVTYPE_AMMO = 1, INVTYPE_BODY = 1, INVTYPE_TABARD = 1, INVTYPE_THROWN = 1, INVTYPE_RELIC = 1 }

-- skill de Enchanting que o item pede
function D.podeDesencantar(q, il, sk)
  if not sk or q < 2 or q > 4 or il < 5 then return false end
  local k = il <= 20 and 1 or il <= 60 and math.ceil((il - 20) / 5) * 25 or il <= 99 and 225 or il <= 129 and 275 or il <= 151 and 325 or q == 2 and 350 or q == 3 and 325 or 375
  return sk >= k
end
-- devolve o valor médio, o material principal, quantos dele saem e a lista { material, média } de tudo que sai. id e preco são opcionais
function D.desencantar(link, id, preco)
  local _, _, quali, il, _, _, _, _, lugar = GetItemInfo(link)
  if id and not lugar then quali, il, lugar = D.equip(id) end
  if not lugar or NAO[lugar] or not il or not quali or quali < 2 or quali > 4 or il < 5 then return nil end
  local function acha(t) for _, x in ipairs(t) do if il <= x[1] then return x end end end
  local x = acha(quali == 2 and INC or quali == 3 and RARO or EPICO)
  if not x then return nil end
  local soma, tudo = 0, {}
  local function sai(id, vezes) -- sem o preço de um material importante, melhor não dizer nada
    tudo[#tudo + 1] = { id, vezes }
    local p = (preco or D.preco)(id); if p then soma = soma + p * vezes elseif vezes > .1 then soma = nil end
    return soma
  end
  if quali == 2 then
    local arma, alto = ARMA[lugar], il > 65
    local menor = x[8] and (alto and .03 or .05) or .0
    local po = arma and (alto and .22 or .20) or (alto and .75 or .75)
    if not sai(x[2], po * (x[3] + x[4]) / 2) or not sai(x[5], (1 - menor - po) * (x[6] + x[7]) / 2) then return nil end
    if x[8] then sai(x[8], menor) end
  elseif quali == 3 then
    if not sai(x[2], x[3] and .995 or 1) then return nil end
    if x[3] then sai(x[3], .005) end
  elseif not sai(x[2], x[3]) then return nil end
  if quali == 2 and ARMA[lugar] then return soma, x[5], (x[6] + x[7]) / 2 * .75, tudo end
  return soma, x[2], quali == 2 and (x[3] + x[4]) / 2 * .75 or quali == 4 and x[3] or 1, tudo
end
