-- Item sem histórico: o que custa a mesma peça com outros stats, o que tem de parecido à venda e se os stats combinam.
local _, D = ...
local TR = D.L
local R, H = D.R, D.T.hex

-- o histórico junta todos os sufixos ("of the Bear", "of the Eagle") numa peça só: serve de estimativa para quem não tem o seu
function D.estima(id)
  local r = D.raiz(id)
  if not r or r == id or R.info(id).base then return nil end
  return R.info(r).base
end

-- parecidos à venda: mesmo lugar, mesmo tipo, mesma raridade e item level até 6 de diferença. A mesma peça vem primeiro
local LONGE = 6
local indice, doScan
local function grupos()
  local u = D.scan.ultimo()
  if indice and doScan == u then return indice end
  indice, doScan = {}, u
  for id in pairs(u and u.itens or {}) do
    local q, il, lugar, tipo = D.equipe(D.raiz(id))
    if q then local k = lugar .. tipo .. q; indice[k] = indice[k] or {}; table.insert(indice[k], { id = id, il = il }) end
  end
  return indice
end
-- o nome inteiro, com o sufixo, está no scan
local function nomeScan(id) local u = D.scan.ultimo(); local s = u and u.itens[id]; return s and s:match("^(.*)|") or D.nome(id) end
function D.parecidos(id)
  local r = D.raiz(id); local q, il, lugar, tipo = D.equipe(r); local o = {}
  if not q then return o end
  for _, z in ipairs(grupos()[lugar .. tipo .. q] or {}) do
    local mesma = D.raiz(z.id) == r
    if z.id ~= id and (mesma or math.abs(z.il - il) <= LONGE) then
      local p; for _, a in ipairs((D.anuncios(z.id))) do if a.b > 0 and a.q > 0 and not a.meu and (not p or a.b / a.q < p) then p = a.b / a.q end end
      if p then o[#o + 1] = { id = z.id, nome = nomeScan(z.id), il = z.il, p = p, mesma = mesma, longe = mesma and -1 or math.abs(z.il - il) } end
    end
  end
  table.sort(o, function(a, b) if a.longe ~= b.longe then return a.longe < b.longe end; if a.p ~= b.p then return a.p < b.p end; return tostring(a.id) < tostring(b.id) end)
  for i = #o, 41, -1 do o[i] = nil end
  return o
end

-- stats lidos da dica do jogo (é ela que mostra os do sufixo), pelos nomes que o próprio jogo usa
local lupa = CreateFrame("GameTooltip", "dgfneerLupa", nil, "GameTooltipTemplate")
local NOMES = { int = "INTELLECT", spi = "SPIRIT", sp = "SPELL_POWER", mp5 = "MANA_REGENERATION", str = "STRENGTH", agi = "AGILITY", ap = "ATTACK_POWER", arp = "ARMOR_PENETRATION_RATING",
  exp = "EXPERTISE_RATING", def = "DEFENSE_SKILL_RATING", dod = "DODGE_RATING", par = "PARRY_RATING", blo = "BLOCK_RATING", blv = "BLOCK_VALUE", sta = "STAMINA" }
function D.stats(link)
  local s, por = {}, {}
  for k, n in pairs(NOMES) do local t = _G["ITEM_MOD_" .. n .. "_SHORT"]; if t then por[t:lower()] = k end end
  for n, v in pairs(GetItemStats and GetItemStats(link) or {}) do local t = _G[n]; local k = t and por[t:lower()]; if k and v > 0 then s[k] = true end end
  lupa:SetOwner(UIParent, "ANCHOR_NONE"); lupa:ClearLines(); lupa:SetHyperlink(link)
  for i = 2, lupa:NumLines() or 0 do
    local l = _G["dgfneerLupaTextLeft" .. i]; local t = l and l:GetText()
    local n = t and t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%+%d+ (.-)%s*$")
    local k = n and (por[n:lower()] or n:lower():find("^mana .*5 sec") and "mp5"); if k then s[k] = true end
  end
  lupa:Hide()
  return s
end
local function nomes(s, l)
  local o = {}; for _, k in ipairs(l) do if s[k] then o[#o + 1] = (_G["ITEM_MOD_" .. NOMES[k] .. "_SHORT"] or k):lower() end end
  return table.concat(o, ", ")
end
local MAGIA, CORPO = { "int", "spi", "sp", "mp5" }, { "str", "agi", "ap", "arp", "exp", "def", "dod", "par", "blo", "blv" }
-- true/false e a explicação; nil quando não dá para dizer (sem stats, ou só stamina)
-- tipo: c = cloth, l = leather, m = mail, p = plate (só nas peças de vestir); nivel: o que a peça pede
function D.combina(s, tipo, nivel)
  if s.blv and (s.int or s.spi or s.sp or s.mp5) then local o = {}; for k in pairs(s) do o[k] = k ~= "blv" or nil end; s = o end -- todo escudo bloqueia, também os de magia
  local m, c = nomes(s, MAGIA), nomes(s, CORPO)
  if m == "" and c == "" then return nil end
  local defende = s.def or s.dod or s.par or s.blo or s.blv
  if m ~= "" and c ~= "" then
    -- hunter e shaman usam agility com intellect: em mail, em leather até o nível 40 e no que não tem tipo (arco, arma, anel, capa)
    if (tipo == "m" or not tipo or tipo == "l" and nivel < 40) and not (s.spi or s.sp or s.str or defende) and (s.agi or s.ap) then return true, TR"Serve para hunter e shaman: " .. m .. ", " .. c .. "." end
    if tipo == "p" and not (s.spi or s.agi) then return true, TR"Serve para paladin: " .. m .. ", " .. c .. "." end
    return false, TR"Mistura stats de magia (" .. m .. TR") com stats de ataque ou defesa (" .. c .. TR"). Poucos personagens usam os dois."
  end
  if m ~= "" then
    if (tipo == "p" or tipo == "m") and s.spi then return false, tipo == "p" and TR"Plate com spirit: quem usa plate e faz magia é paladin, que não aproveita spirit." or TR"Mail com spirit: quem usa mail e faz magia é shaman ou paladin, que não aproveitam spirit." end
    return true, TR"Stats de magia: " .. m .. "."
  end
  if tipo == "c" then return false, TR"Cloth com " .. c .. TR": quem usa cloth procura intellect, spirit e spell power." end
  if tipo == "l" and (s.str or defende) and not s.agi then return true, TR"Leather com " .. c .. TR": serve para druid feral." end
  if tipo == "m" and (s.str or defende) and not s.agi and nivel >= 40 then return false, TR"Mail com " .. c .. TR": a partir do nível 40, quem usa esses stats já veste plate." end
  if tipo == "p" and s.agi and not (s.str or defende) then return false, TR"Plate com agility: quem usa plate procura strength ou defesa." end
  return true, TR"Stats de ataque ou defesa: " .. c .. "."
end
local VESTE = { c = true, l = true, m = true, p = true }
local guarda = {}
-- para um item com link: combina ou não, e por quê. nil: não é arma nem armadura verde ou melhor
function D.combinaItem(link)
  if not link then return nil end
  link = link:gsub("(item:%d+):%-?%d*:%-?%d*:%-?%d*:%-?%d*:%-?%d*", "%1:0:0:0:0:0") -- sem o enchant e as gems que a pessoa pôs
  local g = guarda[link]
  if not g then
    local q, _, lugar, tipo = D.equipe(D.raiz(D.id(link))); local nome, _, _, _, nivel = GetItemInfo(link)
    if not q or q < 2 then g = {}
    elseif not nome then return nil -- o jogo ainda não conhece o item: tenta de novo depois
    else g = { D.combina(D.stats(link), lugar ~= "INVTYPE_CLOAK" and VESTE[tipo] and tipo or nil, nivel or 0) } end
    if g[1] == false and q >= 4 then g = {} end -- epic é feito para uma classe certa, mesmo com mistura
    guarda[link] = g
  end
  return g[1], g[2]
end
function D.corCombina(ok) return (ok and H.bom .. TR"Stats combinam" or H.ruim .. TR"Stats não combinam") .. "|r" end
