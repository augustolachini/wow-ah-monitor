-- Melhorias: quais dungeons até 10 níveis para cima ou para baixo têm peça melhor do que a equipada, para a build em uso.
-- Raids ficam separadas: são mais difíceis de fazer no dia a dia. A mesma conta existe no site (codigo/melhorias_ui.py).
local _, D = ...
local TR, P = D.L, D.P
local T, K, H = D.T, D.T.cor, D.T.hex
local fl = math.floor
local M = {}; D.M = M
local FAIXA = 10
local NS = {}; for i, k in ipairs(D.mhStat) do NS[k] = i end
-- posição do item no jogo -> lugar no corpo
local LUGAR = { [1] = 1, [2] = 2, [3] = 3, [5] = 5, [20] = 5, [6] = 6, [7] = 7, [8] = 8, [9] = 9, [10] = 10, [11] = 11, [12] = 13, [16] = 15, [13] = 16, [21] = 16, [17] = 16, [14] = 17, [22] = 17, [23] = 17, [15] = 18, [25] = 18, [26] = 18 }
local TOK = { WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5, DEATHKNIGHT = 6, SHAMAN = 7, MAGE = 8, WARLOCK = 9, DRUID = 10 }
local INV = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5, INVTYPE_ROBE = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7, INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_FINGER = 11, INVTYPE_TRINKET = 12,
  INVTYPE_WEAPON = 13, INVTYPE_SHIELD = 14, INVTYPE_RANGED = 15, INVTYPE_CLOAK = 16, INVTYPE_2HWEAPON = 17, INVTYPE_WEAPONMAINHAND = 21, INVTYPE_WEAPONOFFHAND = 22, INVTYPE_HOLDABLE = 23, INVTYPE_THROWN = 25, INVTYPE_RANGEDRIGHT = 26, INVTYPE_RELIC = 28 }

local PECA = {}
-- { il, req, cl, sub, soc, masc, fac, s = { stat = valor }, slot, q, nome }
function M.peca(id)
  local x = PECA[id]; if x ~= nil then return x or nil end
  local t = D.mhItem[id]; if not t then PECA[id] = false; return nil end
  local a, b = t:match("^(.-);(.*)$"); local n = {}; for v in a:gmatch("%-?%d+") do n[#n + 1] = tonumber(v) end
  x = { id = id, il = n[1], req = n[2], cl = n[3], sub = n[4], soc = n[5], masc = n[6], fac = n[7], s = {} }
  for k, v in b:gmatch("(%d+) (%-?[%d%.]+)") do x.s[tonumber(k)] = tonumber(v) end
  local q, s, nome = (D.dgItem[id] or "1,0,?"):match("^(%d+),(%d+),(.*)$"); x.q, x.slot, x.nome = tonumber(q), tonumber(s), nome
  PECA[id] = x; return x
end

-- o que está vestido: pela nossa tabela; o que ela não tem, pelo que o jogo diz da peça
local MOD = { ITEM_MOD_STAMINA_SHORT = "sta", ITEM_MOD_STRENGTH_SHORT = "str", ITEM_MOD_AGILITY_SHORT = "agi", ITEM_MOD_INTELLECT_SHORT = "int", ITEM_MOD_SPIRIT_SHORT = "spi", ITEM_MOD_ATTACK_POWER_SHORT = "atkpwr", ITEM_MOD_SPELL_POWER_SHORT = "splpwr",
  ITEM_MOD_CRIT_RATING_SHORT = "critstrkrtng", ITEM_MOD_HIT_RATING_SHORT = "hitrtng", ITEM_MOD_HASTE_RATING_SHORT = "hastertng", ITEM_MOD_EXPERTISE_RATING_SHORT = "exprtng", ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT = "armorpenrtng", ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "defrtng",
  ITEM_MOD_DODGE_RATING_SHORT = "dodgertng", ITEM_MOD_PARRY_RATING_SHORT = "parryrtng", ITEM_MOD_BLOCK_RATING_SHORT = "blockrtng", ITEM_MOD_BLOCK_VALUE_SHORT = "block", ITEM_MOD_MANA_REGENERATION_SHORT = "manargn", ITEM_MOD_POWER_REGEN0_SHORT = "manargn",
  ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "dps", ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "rgdatkpwr", RESISTANCE0_NAME = "armor" }
local function vestida(link)
  local id = tonumber(link:match("item:(%d+)")); local suf = link:match("item:%d+:%-?%d*:%-?%d*:%-?%d*:%-?%d*:%-?%d*:(%-?%d+)")
  local nome, _, q, il, _, _, _, _, inv = GetItemInfo(link); local x = M.peca(id)
  if x and (not suf or suf == "0") then return x end
  local o = { id = id, nome = nome or x and x.nome or "?", q = q or x and x.q or 1, il = il or x and x.il or 0, req = 0, soc = 0, s = {}, slot = INV[inv or ""] or x and x.slot or 0, cl = x and x.cl or inv and inv:find("WEAPON") and 2 or 4 }
  if x then for k, v in pairs(x.s) do o.s[k] = v end end
  local puro = link:match("|H(item:[%-%d:]+)") or link; puro = puro:gsub("(item:%d+):%-?%d*:%-?%d*:%-?%d*:%-?%d*:%-?%d*", "%1:0:0:0:0:0")
  for k, v in pairs(GetItemStats and GetItemStats(puro) or {}) do if MOD[k] then o.s[NS[MOD[k]]] = math.max(o.s[NS[MOD[k]]] or 0, v) elseif k:find("^EMPTY_SOCKET") then o.soc = o.soc + v end end
  -- "of the Bear" e afins: os atributos do sufixo só aparecem na dica da peça
  if suf and suf ~= "0" and dgfneerLupa then
    local por = {}; for g, k in pairs(MOD) do if _G[g] then por[_G[g]:lower()] = NS[k] end end
    dgfneerLupa:SetOwner(UIParent, "ANCHOR_NONE"); dgfneerLupa:ClearLines(); dgfneerLupa:SetHyperlink(puro)
    for i = 2, dgfneerLupa:NumLines() or 0 do
      local l = _G["dgfneerLupaTextLeft" .. i]; local t = l and l:GetText(); local v, n = (t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%+(%d+) (.-)%s*$")
      local k = n and por[n:lower()]; if k then o.s[k] = math.max(o.s[k] or 0, tonumber(v)) end
    end
    dgfneerLupa:Hide()
  end
  o.nsei = not next(o.s) and o.q >= 2 and o.slot ~= 12 or nil -- o jogo não disse os atributos: melhor não comparar
  return o
end

-- a build: a árvore com mais pontos nos talentos em uso; "arv" troca por outra só para olhar
function M.build(arv)
  local _, tok = UnitClass("player"); local nc = TOK[tok or ""]; local c = D.mhClasse[nc or 0]; if not c then return nil end
  local g, melhor, pts = GetActiveTalentGroup and GetActiveTalentGroup() or 1, nil, 0
  local nomes = {}
  for a = 1, 3 do local n, _, p = GetTalentTabInfo(a, false, false, g); nomes[a] = n or "?"; if (p or 0) > pts then melhor, pts = a, p end end
  local uso = melhor or c.base; local k = arv or uso
  return { c = c, nc = nc, k = k, uso = uso, sem = not melhor, nomes = nomes, perfil = c[k][1], arma = c[k][2] }
end

-- nota de uma peça: soma dos atributos com o peso da build. dps: quanto vale o dano da arma (0 não conta, .5 segunda mão)
local MAGO = { magia = true, cura = true, curap = true }
function M.nota(x, b, nv, dps)
  local w, v = D.mhPeso[b.perfil], 0
  for k, n in pairs(x.s) do
    local p = w[k] or 0
    if k == NS.dps then p = p * (dps or 0)
    elseif nv < 60 and MAGO[b.perfil] then if k == NS.int then p = math.max(p, .7) elseif k == NS.spi then p = math.max(p, .5) end end
    v = v + p * n
  end
  -- encaixe vazio vale a gem comum da época
  if (x.soc or 0) > 0 then local g = D.mhGem[b.perfil]; v = v + x.soc * (x.il >= 165 and 16 or 8) * w[g] * (g == NS.splpwr and 1.2 or g == NS.sta and 1.5 or 1) end
  return v
end

-- a build usa esta peça?
function M.usa(x, b, nv, fac)
  local c, s, mago = b.c, x.s, MAGO[b.perfil]
  if x.req > nv + FAIXA or x.fac > 0 and x.fac ~= fac then return false end
  if x.masc > 0 and fl(x.masc / c.masc) % 2 == 0 then return false end
  if x.cl == 2 then
    if not c.arma[x.sub] then return false end
    if b.nc == 4 and b.k == 1 and nv >= 50 and x.slot ~= 15 and x.slot ~= 25 and x.slot ~= 26 and x.sub ~= 15 then return false end -- Mutilate pede duas daggers
  elseif x.sub == 6 then if b.arma ~= "e" and not (b.arma == "c" and (b.nc == 2 or b.nc == 7)) then return false end
  elseif x.sub >= 1 and x.sub <= 4 and x.slot ~= 16 then
    local m = c.veste; if m > 2 and b.nc ~= 6 and math.max(x.req, nv) < 40 then m = m - 1 end
    if x.sub > m or x.sub < m - 1 then return false end
  elseif x.sub > 6 then return false end
  local fisico = s[NS.str] or s[NS.agi] or s[NS.atkpwr] or s[NS.rgdatkpwr]
  if mago then if fisico or s[NS.exprtng] or s[NS.armorpenrtng] or s[NS.defrtng] or s[NS.dodgertng] or s[NS.parryrtng] then return false end
  elseif s[NS.splpwr] and not (b.perfil == "enh" and fisico) or s[NS.int] and not fisico then return false end
  -- só stamina e armor não é melhoria, a não ser para tank
  if b.perfil ~= "tank" then local ok; for k in pairs(s) do if k ~= NS.sta and k ~= NS.armor and (D.mhPeso[b.perfil][k] or 0) > 0 and (k ~= NS.dps or x.slot ~= 25 and not mago) then ok = true end end; if not ok then return false end end
  return true
end

-- peças de agora, com a nota de cada uma
function M.corpo(b, nv)
  local o, tot = { tem = {} }, 0
  for i = 1, 18 do
    local l = i ~= 4 and GetInventoryItemLink("player", i); local x = l and vestida(l)
    if x then o[i] = { x = x }; o.tem[x.id] = true end
  end
  local function duas(i) return o[i] and o[i].x.slot == 17 end
  -- como usa as armas: o que não é fixo da build segue o que já está na mão
  o.estilo = b.arma
  if b.arma == "x" then o.estilo = duas(16) and duas(17) and "t" or o[17] and o[17].x.cl == 2 and "d" or (duas(16) or not o[16] or b.nc == 6) and "2" or "m" end
  for i, z in pairs(o) do if type(i) == "number" then z.v = M.nota(z.x, b, nv, M.dps(b, i, nv)); tot = tot + z.v end end
  o.tot = tot; return o
end
function M.dps(b, i, nv)
  if i == 18 then return b.nc == 3 and 1 or 0 end
  if MAGO[b.perfil] or b.nc == 3 then return 0 end
  return i == 17 and .5 or i == 16 and 1 or 0
end

-- quanto a peça melhora: ganho, lugar e a que sai. nil se não melhora
function M.ganho(x, b, nv, c)
  local i = LUGAR[x.slot]; if not i or c.tem[x.id] then return nil end
  local function v(k) return c[k] and c[k].v or 0 end
  local function duas(k) return c[k] and c[k].x.slot == 17 end
  local nova, velha, sai
  local function tenta(k, antes, quem) local n = M.nota(x, b, nv, M.dps(b, k, nv)); if not nova or n - antes > nova - velha then nova, velha, i, sai = n, antes, k, quem or c[k] end end
  if i == 11 or i == 13 then
    local function w(k) return c[k] and c[k].x.nsei and 1e9 or v(k) end
    local k = w(i) <= w(i + 1) and i or i + 1; tenta(k, v(k))
    -- trinket sem atributo escrito vale pelo efeito, que a conta não vê: só troca se for bem mais nova
    if x.slot == 12 and c[i] and c[i].v < 1 and x.il < c[i].x.il + 10 then return nil end
  elseif i == 16 or i == 17 then
    local e, s = c.estilo, x.slot
    if s == 17 then
      if e == "t" then tenta(16, v(16)); tenta(17, v(17)) elseif e == "2" or e == "c" or e == "h" then tenta(16, v(16) + v(17)) else return nil end
    elseif e == "2" or e == "t" then return nil
    else
      if s == 13 or s == 21 then tenta(16, v(16)) end
      if (s == 13 or s == 22) and (e == "d" or e == "h" and nv >= 20) and not duas(16) then tenta(17, v(17)) end
      if (s == 14 or s == 23) and not duas(16) and (s == 14 or e == "c") and (e == "c" or e == "e") then tenta(17, v(17)) end
    end
  else tenta(i, v(i)) end
  if not nova then return nil end
  if sai and (sai.x.q == 7 or sai.x.nsei) then return nil end -- heirloom cresce junto com o nível
  local g = nova - velha; if g <= math.max(2, velha * .05) then return nil end
  return g, i, sai and sai.x or nil
end

-- lista de dungeons (ou raids), cada dificuldade numa linha: { d, dif, nomeDif, lo, hi, l = peças, n, g = ganho somando a melhor de cada lugar, agora }
-- ficam dentro da capital inimiga (1 Alliance, 2 Horde podem entrar)
local CIDADE, MAX = { ["ragefire-chasm"] = 2, stockade = 1 }, 10
-- devolve a conta de uma peça (nil se não melhora), a build e o que está vestido
function M.olha(arv)
  local b = M.build(arv); if not b then return function() end end
  local nv, fac = UnitLevel("player") or 1, UnitFactionGroup("player") == "Horde" and 2 or 1
  local c, conta = M.corpo(b, nv), {}
  return function(id)
    local r = conta[id]; if r == nil then
      r = false; local x = M.peca(id); if x and M.usa(x, b, nv, fac) then local g, i, sai = M.ganho(x, b, nv, c); if g then r = { id = id, x = x, nome = x.nome, g = g, i = i, sai = sai, req = x.req } end end
      conta[id] = r
    end
    return r or nil
  end, b, c
end
function M.lista(arv, raid)
  local ve, b, c = M.olha(arv); if not b then return {}, nil end
  local nv, fac, o = UnitLevel("player") or 1, UnitFactionGroup("player") == "Horde" and 2 or 1, {}
  for _, d in ipairs(D.dg) do if (d.rd and true or false) == (raid and true or false) and (CIDADE[d.id] or fac) == fac then
    for _, f in ipairs(P.difs(d)) do
      local lo, hi = d.lo, d.hi; if not d.rd and f[1] == 2 then lo = d.e == 2 and 70 or 80; hi = lo end
      if lo <= nv + FAIXA and hi >= nv - FAIXA then
        local l, vi = {}, {}
        local function poe(id, boss, quest) local r = not vi[id] and ve(id); if r then vi[id] = true; l[#l + 1] = { id = id, x = r.x, nome = r.nome, g = r.g, i = r.i, sai = r.sai, req = r.req, b = boss, quest = quest } end end
        for _, z in ipairs(d.b) do if z.f ~= "e" then for _, x in ipairs(P.loot(z)) do if fl(x.m / 2 ^ (f[1] - 1)) % 2 == 1 then poe(x.id, z) end end end end -- boss de evento só existe uns dias por ano
        if f[1] == 1 then for _, q in ipairs(P.quests(d)) do if P.estado(q) ~= 1 and q.min <= nv + FAIXA then for _, id in ipairs(q.premio) do poe(id, nil, q) end end end end
        if #l > 0 then
          local agora; for _, x in ipairs(l) do if x.req <= nv then agora = true end end; agora = agora and nv >= lo
          table.sort(l, function(p, q) if p.g ~= q.g then return p.g > q.g end; return p.id < q.id end)
          local melhor, g, n = {}, 0, 0 -- só a melhor peça de cada lugar entra na conta; as outras são opção
          for _, x in ipairs(l) do if not agora or x.req <= nv then n = n + 1; if melhor[x.i] then x.op = true else melhor[x.i] = true; g = g + x.g end end end
          if c.tot <= 0 or g / c.tot >= .01 then o[#o + 1] = { d = d, dif = f[1], nomeDif = f[2], lo = lo, hi = hi, l = l, n = n, g = g, pc = c.tot > 0 and g / c.tot or nil, agora = agora and true or false } end
        end
      end
    end
  end end
  table.sort(o, function(p, q) if p.agora ~= q.agora then return p.agora end; if p.g ~= q.g then return p.g > q.g end; if p.d.i ~= q.d.i then return p.d.i < q.d.i end; return p.dif < q.dif end)
  return o, b, c
end

-- ===== tela: dungeons à esquerda, peças da escolhida à direita =====
local v = { todas = {} }; M.v = v
local LADO = { TR"Cabeça", TR"Pescoço", TR"Ombros", "", TR"Peito", TR"Cintura", TR"Pernas", TR"Pés", TR"Pulsos", TR"Mãos", TR"Anel", TR"Anel", "Trinket", "Trinket", TR"Capa", TR"Arma", TR"Mão esquerda", TR"À distância" }
local function pc(x, g) return not x and string.format("+%.0f pts", g) or x > 3 and ">300%" or (x >= .0995 and string.format("+%.0f%%", x * 100) or (string.format("+%.1f%%", math.max(.1, x * 100)):gsub("%.", D.db.cfg.en and "." or ","))) end
function M.pct(r, c) return pc(c.tot > 0 and r.g / c.tot, r.g) end
local function titulo(x) return x.d.n .. ((x.d.rd or x.dif > 1) and " " .. x.nomeDif or "") end
local function pintaDir()
  local x = v.sel; v.dir:Dados(x and x.l or {}, true)
  v.dt:SetText(x and titulo(x) or ""); if x then v.cam:Show() else v.cam:Hide() end
end
function M.pinta(mantem)
  local l, b = M.lista(v.arv, v.raid); if not b then return end
  local o, ant, sel, nt, k = {}, nil, nil, {}, 0
  for _, x in ipairs(l) do nt[x.agora] = (nt[x.agora] or 0) + 1 end
  local ord = v.esq.ord; local corta = ord and ord[1] == 4 and ord[2] < 0 -- em outra ordem mostra todas
  for _, x in ipairs(l) do
    if x.agora ~= ant then ant, k = x.agora, 0; o[#o + 1] = { titulo = x.agora and TR"Dá para fazer agora" or TR"Mais à frente, até 10 níveis" } end
    k = k + 1; local tudo = not corta or v.todas[x.agora] or nt[x.agora] <= MAX + 2
    if tudo or k <= MAX then o[#o + 1] = x elseif k == MAX + 1 then o[#o + 1] = { titulo = TR"Ver todas" .. " (" .. nt[x.agora] .. ")", mais = x.agora and 1 or 2 } end
    if mantem and v.sel and v.sel.d == x.d and v.sel.dif == x.dif then sel = x end
  end
  v.sel = sel or l[1]
  for i = 1, 3 do local z = v.ab[i]; z:Texto(b.nomes[i]); z:SetWidth(math.max(70, z.t:GetStringWidth() + 24)); z:ClearAllPoints(); if i == 1 then z:SetPoint("TOPLEFT", v.f, "TOPLEFT", 90, 0) else z:SetPoint("LEFT", v.ab[i - 1], "RIGHT", 5, 0) end; z:Liga(i == b.k) end
  v.bd:Liga(not v.raid); v.br:Liga(v.raid and true or false)
  v.res:SetText((b.k ~= b.uso and TR"Olhando outra build. A em uso é " .. b.nomes[b.uso] .. "." or b.sem and TR"Ainda sem talentos: a conta usa a build mais comum da classe." or TR"Build em uso: " .. b.nomes[b.k] .. ".")
    .. "  " .. (v.raid and TR"Raid pede grupo grande: veja como plano, não para o dia a dia." or TR"Só aparece dungeon com peça melhor do que a tua."))
  v.esq.vazio:SetText(v.raid and TR"Nenhuma raid até 10 níveis tem peça melhor para esta build." or TR"Nenhuma dungeon até 10 níveis tem peça melhor para esta build.")
  v.esq:Dados(o, mantem); pintaDir()
end
function M.monta(pai, w, a, volta)
  local f = CreateFrame("Frame", nil, pai); f:SetWidth(w); f:SetHeight(a); v.f, v.ab = f, {}
  local bv = T.botao(f, 70, 28, TR"Voltar", volta); bv:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); bv.dica = TR"Volta para a lista."
  for i = 1, 3 do local z = T.botao(f, 90, 28, "", function() v.arv = i; v.sel = nil; M.pinta() end); z.dica = TR"Mostra o que seria melhor para esta build."; v.ab[i] = z end
  v.br = T.botao(f, 66, 28, "Raids", function() v.raid = true; v.sel = nil; M.pinta() end); v.br:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0); v.br.dica = TR"Peças de raid, separadas: são mais difíceis de conseguir."
  v.bd = T.botao(f, 92, 28, "Dungeons", function() v.raid = nil; v.sel = nil; M.pinta() end); v.bd:SetPoint("RIGHT", v.br, "LEFT", -5, 0)
  v.res = T.texto(f, 12, K.mudo); v.res:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -37)
  local we = 410; local wd = w - we - 8; local ha = a - 56
  local e = T.quadro(f, we, ha, K.sup, K.linha, 12); e:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -56)
  v.esq = T.lista(e, we - 16, ha - 36, function(x) return x.titulo and 24 or 34 end, function(r)
    r.ti = T.texto(r, 12, K.acento); r.ti:SetPoint("LEFT", r, "LEFT", 8, 0); r.ic = T.icone(r, 24); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 12, K.txt, "LEFT", 200); r.n:SetHeight(13); r.n:SetPoint("LEFT", r, "LEFT", 38, 0)
    r.a = {}; for i, p in ipairs({ 276, 322, 384 }) do r.a[i] = T.texto(r, 12, K.txt, "RIGHT"); r.a[i]:SetPoint("RIGHT", r, "LEFT", p, 0) end
    r.entra = function(s) local x = s.dado; if x.titulo then return end; GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(titulo(x), 1, .82, 0); GameTooltip:AddLine(x.d.ent[1][1], .77, .79, .78)
      GameTooltip:AddLine(TR"Ganho: quanto o teu equipamento melhora se pegar a melhor peça de cada lugar.", 1, 1, 1, 1); GameTooltip:Show() end
  end, function(r, x)
    r.ti:SetText(x.mais and H.mudo .. x.titulo .. "|r" or x.titulo or ""); if x.titulo then r.ic:Hide(); r.n:SetText(""); for i = 1, 3 do r.a[i]:SetText("") end; r:Fundo(K.nada); return end
    r.ic:Show(); r.ic:SetTexture(x.d.ic ~= "" and x.d.ic or "Interface\\AddOns\\dgfneer\\img\\cor_dungeons.tga"); r.n:SetText(titulo(x))
    r.a[1]:SetText(x.lo == x.hi and x.lo or x.lo .. "-" .. x.hi); r.a[2]:SetText(x.n); r.a[3]:SetText(H.bom .. pc(x.pc, x.g) .. "|r"); r:Fundo(v.sel == x and K.acentof or K.nada)
  end, function(x) if x.mais then v.todas[x.mais == 1] = true; M.pinta(true) elseif not x.titulo then v.sel = x; v.dir.ini = 1; pintaDir(); v.esq:Mostra() end end)
  v.esq:SetPoint("TOPLEFT", e, "TOPLEFT", 8, -27)
  v.esq:Titulos("melhorias", { { TR"Nome", titulo, 1, 38, "LEFT" }, { TR"Nível", function(x) return x.lo * 100 + x.hi end, 1, 276, "RIGHT" }, { TR"Peças", function(x) return x.n end, -1, 322, "RIGHT" }, { TR"Ganho", function(x) return x.g end, -1, 384, "RIGHT", TR"Quanto o teu equipamento melhora com a melhor peça de cada lugar." } }, function() M.pinta(true) end, { 4, -1 })
  local q = T.quadro(f, wd, ha, K.sup, K.linha, 12); q:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -56)
  v.dt = T.texto(q, 14, K.acento, "LEFT", wd - 130); v.dt:SetHeight(16); v.dt:SetPoint("TOPLEFT", q, "TOPLEFT", 14, -12)
  v.cam = T.botao(q, 100, 24, TR"Ver caminho", function() D.dungeon(v.sel.d, nil, true) end); v.cam:SetPoint("TOPRIGHT", q, "TOPRIGHT", -12, -8); v.cam.dica = TR"Abre o mapa desta dungeon."
  v.dir = T.lista(q, wd - 16, ha - 98, function() return 52 end, function(r)
    r.ic = T.icone(r, 28); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0); r.n = T.texto(r, 12, K.txt, "LEFT", 220); r.n:SetHeight(13); r.n:SetPoint("LEFT", r, "LEFT", 42, 15)
    r.s = T.texto(r, 11, K.mudo, "LEFT", 220); r.s:SetHeight(12); r.s:SetPoint("LEFT", r, "LEFT", 42, 0); r.d = T.texto(r, 11, K.mudo2, "LEFT", 220); r.d:SetHeight(12); r.d:SetPoint("LEFT", r, "LEFT", 42, -15); r.l = T.texto(r, 12, K.mudo, "LEFT", 90); r.l:SetHeight(13); r.l:SetPoint("LEFT", r, "LEFT", 270, 7)
    r.k = T.texto(r, 11, K.acento, "LEFT", 90); r.k:SetHeight(12); r.k:SetPoint("LEFT", r, "LEFT", 270, -8); r.g = T.texto(r, 12, K.txt, "RIGHT"); r.g:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r.entra = function(s) local x = s.dado; D.dicaItem(s, x.id, x.nome, nil, function(tt)
      tt:AddLine(x.sai and TR"No lugar de: " .. x.sai.nome or TR"Hoje este lugar está vazio", .37, .82, .81); tt:AddLine(x.quest and TR"Recompensa da quest: " .. x.quest.nome or TR"Cai de: " .. x.b.n, 1, 1, 1) end) end
  end, function(r, x)
    local c = ITEM_QUALITY_COLORS[x.x.q]; r.ic:SetTexture(D.icone(x.id)); r.n:SetText(T.raro(c and c.hex or "|cffffffff") .. x.nome .. "|r"); r.s:SetText(x.quest and "Quest: " .. x.quest.nome or x.b.n); r.d:SetText(x.sai and TR"sai: " .. x.sai.nome or TR"lugar vazio")
    r.l:ClearAllPoints(); r.l:SetPoint("LEFT", r, "LEFT", 270, (x.op or x.req > (UnitLevel("player") or 1)) and 7 or 0)
    r.l:SetText(LADO[x.i]); r.k:SetText(x.req > (UnitLevel("player") or 1) and TR"no nível " .. x.req or x.op and TR"outra opção" or ""); r.g:SetText((x.op and H.mudo or H.bom) .. pc(v.tot and v.tot > 0 and x.g / v.tot, x.g) .. "|r")
  end, function(x) if x.quest then D.dungeon(v.sel.d); P.verAba("quests") else D.dungeon(v.sel.d, x.b); P.verAba("loot", v.sel.dif) end end)
  v.dir:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -62)
  v.dir:Titulos("melhoriaspecas", { { TR"Peça", function(x) return x.nome end, 1, 42, "LEFT" }, { TR"Lugar", function(x) return LADO[x.i] end, 1, 270, "LEFT" }, { TR"Ganho", function(x) return x.g end, -1, wd - 30, "RIGHT" } }, nil, { 3, -1 })
  local n = T.texto(q, 11, K.mudo2, "LEFT", wd - 28); n:SetPoint("BOTTOMLEFT", q, "BOTTOMLEFT", 14, 9); n:SetHeight(26); n:SetText(TR"Estimativa pelos atributos da build. Não conta bônus de set, efeitos especiais, enchants e tokens de tier. Clique na peça para ver o boss.")
  f:Hide(); return f
end
local lista0 = M.lista
function M.lista(a, r) local o, b, c = lista0(a, r); v.tot = c and c.tot; return o, b, c end
-- trocou peça, talento ou nível com a tela aberta: refaz a conta
local function refaz() if v.f and v.f:IsVisible() then M.pinta(true) end end
for _, e in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_LEVEL_UP" }) do D.em(e, function(...) if e == "ACTIVE_TALENT_GROUP_CHANGED" then v.arv = nil end; refaz() end) end
