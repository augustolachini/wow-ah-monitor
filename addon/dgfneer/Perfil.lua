-- Meu perfil: junta personagem, bag e banco num código para colar no site.
-- O addon não envia nada: tudo vai dentro do próprio código, que é uma foto de agora.
local _, D = ...
local TR = D.L
local T, K, H = D.T, D.T.cor, D.T.hex
local floor = math.floor
local SITE = "https://augustolachini.github.io/wow-ah-monitor/#w="
local CLASSE = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "DRUID" } -- a ordem faz parte do código
local PROF = { "Mining", "Engineering", "Blacksmithing", "Jewelcrafting", "Alchemy", "Tailoring", "Leatherworking", "Enchanting", "Inscription", "Cooking", "Herbalism", "Skinning", "First Aid", "Fishing" }

-- banco: o jogo só mostra com a janela dele aberta; guarda o que viu
local function eu() D.r.chars = D.r.chars or {}; local c = D.r.chars[D.eu] or {}; D.r.chars[D.eu] = c; return c end
local function soma(m, b, ini, fim)
  for s = ini, fim do
    local id = D.id(GetContainerItemLink(b, s))
    if id and D.vendavel(b, s) then local _, q = GetContainerItemInfo(b, s); id = D.raiz(id); m[id] = (m[id] or 0) + (q or 1) end
  end
end
local noBanco
local function lerBanco()
  if not noBanco or not D.r then return end
  local m = {}; soma(m, -1, 1, GetContainerNumSlots(-1) or 0)
  for b = 5, 11 do soma(m, b, 1, GetContainerNumSlots(b) or 0) end
  local c = eu(); c.banco, c.bancoT = m, time()
end
D.em("BANKFRAME_OPENED", function() noBanco = true; lerBanco() end)
-- mexer no banco solta muitos avisos seguidos: lê uma vez, meio segundo depois do último
local espera = CreateFrame("Frame"); espera:Hide()
espera:SetScript("OnUpdate", function(s, dt) s.t = s.t - dt; if s.t <= 0 then s:Hide(); lerBanco() end end)
local function mexeu() if noBanco then espera.t = .5; espera:Show() end end
D.em("PLAYERBANKSLOTS_CHANGED", mexeu)
D.em("BAG_UPDATE", mexeu)
D.em("BANKFRAME_CLOSED", function() noBanco = false end)

local function posicao(l, v) for i, x in ipairs(l) do if x == v then return i end end return 0 end
function D.profissoes() -- { nome, skill } de cada uma
  local o = {}
  if ExpandSkillHeader then ExpandSkillHeader(0) end -- com o título fechado, o jogo esconde as profissões
  for i = 1, GetNumSkillLines() do local n, tit, _, r = GetSkillLineInfo(i); if not tit and posicao(PROF, n) > 0 then o[#o + 1] = { n, r or 0 } end end
  return o
end
-- ficha completa: vai no código em blocos separados. Cada bloco é lido à parte, para um erro num deles não derrubar o resto.
-- 1 peças (enchant e gems) · 2 talentos · 3 glyphs · 4 atributos · 5 raça, guild e título · 6 PvP · 7 reputação
-- 8 pontos e conquistas recentes · 9 chefes mortos · 10 mounts e pets · 11 todas as conquistas · 12 o que não coube · 13 data das dungeons e raids
local BLOCOS = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13 }
local RACA = { "Human", "Orc", "Dwarf", "NightElf", "Scourge", "Tauren", "Gnome", "Troll", "Goblin", "BloodElf", "Draenei" }
local NOMEFAC = "21:Booty Bay;47:Ironforge;54:Gnomeregan Exiles;59:Thorium Brotherhood;67:Horde;68:Undercity;69:Darnassus;70:Syndicate;72:Stormwind;76:Orgrimmar;81:Thunder Bluff;87:Bloodsail Buccaneers;92:Gelkis Clan Centaur;93:Magram Clan Centaur;169:Steamwheedle Cartel;270:Zandalar Tribe;349:Ravenholdt;369:Gadgetzan;469:Alliance;470:Ratchet;471:Wildhammer Clan;509:The League of Arathor;510:The Defilers;529:Argent Dawn;530:Darkspear Trolls;576:Timbermaw Hold;577:Everlook;589:Wintersaber Trainers;609:Cenarion Circle;729:Frostwolf Clan;730:Stormpike Guard;749:Hydraxian Waterlords;809:Shen'dralar;889:Warsong Outriders;890:Silverwing Sentinels;891:Alliance Forces;892:Horde Forces;909:Darkmoon Faire;910:Brood of Nozdormu;911:Silvermoon City;922:Tranquillien;930:Exodar;932:The Aldor;933:The Consortium;934:The Scryers;935:The Sha'tar;936:Shattrath City;941:The Mag'har;942:Cenarion Expedition;946:Honor Hold;947:Thrallmar;967:The Violet Eye;970:Sporeggar;978:Kurenai;980:The Burning Crusade;989:Keepers of Time;990:The Scale of the Sands;1011:Lower City;1012:Ashtongue Deathsworn;1015:Netherwing;1031:Sha'tari Skyguard;1037:Alliance Vanguard;1038:Ogri'la;1050:Valiance Expedition;1052:Horde Expedition;1064:The Taunka;1067:The Hand of Vengeance;1068:Explorers' League;1073:The Kalu'ak;1077:Shattered Sun Offensive;1085:Warsong Offensive;1090:Kirin Tor;1091:The Wyrmrest Accord;1094:The Silver Covenant;1097:Wrath of the Lich King;1098:Knights of the Ebon Blade;1104:Frenzyheart Tribe;1105:The Oracles;1106:Argent Crusade;1117:Sholazar Basin;1118:Classic;1119:The Sons of Hodir;1124:The Sunreavers;1126:The Frostborn;1156:The Ashen Verdict"
local STATRAID = { 14821, 14822, 14823, 14963, 15021, 15062 }
local function num(v) return floor(math.max(0, tonumber(v) or 0) + .5) end
local function cem(v) return num((v or 0) * 100) end
local function maiorEscola(f) local m = 0; for e = 2, 7 do m = math.max(m, f(e) or 0) end return m end
local function somado(l, n) -- lista de ids em ordem, gravando só a distância entre eles
  table.sort(l); n(#l); local ant = 0; for _, id in ipairs(l) do n(id - ant); ant = id end
end
local DUNG = { [14808] = true, [14805] = true, [14806] = true, [14921] = true } -- dungeons: Classic, Burning Crusade, Lich King e heroic
-- conquistas concluídas, com a data. Numa série o jogo só lista a etapa de agora: as anteriores vêm uma a uma
local function conquistas()
  local o, visto = {}, {}
  for _, c in ipairs(GetCategoryList()) do
    local dg = DUNG[c]
    for i = 1, GetCategoryNumAchievements(c) or 0 do
      local id, _, _, ok, mes, dia, ano = GetAchievementInfo(c, i)
      while id and not visto[id] do
        visto[id] = true
        if ok then o[#o + 1] = { id, (ano or 0) * 372 + (mes or 1) * 31 - 31 + (dia or 1) - 1, dg } end
        id = GetPreviousAchievement(id); if id then id, _, _, ok, mes, dia, ano = GetAchievementInfo(id) end
      end
    end
  end
  return o
end
local function reputacao()
  local ids, fechados, o = {}, {}, {}
  for id, nome in NOMEFAC:gmatch("(%d+):([^;]+)") do ids[nome] = tonumber(id) end
  local i = 1
  while i <= GetNumFactions() do -- título fechado esconde as facções: abre, lê e fecha de novo
    local nome, _, _, _, _, v, _, _, tit, fechado, temRep = GetFactionInfo(i)
    if tit and fechado then ExpandFactionHeader(i); fechados[nome] = true end
    if ids[nome] and (not tit or temRep) then o[#o + 1] = { ids[nome], num((v or 0) + 42000) } end
    i = i + 1
  end
  for k = GetNumFactions(), 1, -1 do local nome, _, _, _, _, _, _, _, tit, fechado = GetFactionInfo(k); if tit and not fechado and fechados[nome] then CollapseFactionHeader(k) end end
  return o
end
local feitas
local BLOCO = {
  [1] = function(n) for i = 1, 18 do
    local l = i ~= 4 and GetInventoryItemLink("player", i)
    if l then
      local e, a, b, c, d, suf = l:match("item:%d+:(%d*):(%d*):(%d*):(%d*):(%d*):(%-?%d*)")
      local g, q = { num(a), num(b), num(c), num(d) }, 4; while q > 0 and g[q] == 0 do q = q - 1 end
      suf = tonumber(suf) or 0
      n(i); n(num(e)); n(suf < 0 and -suf * 2 - 1 or suf * 2); n(q); for k = 1, q do n(g[k]) end
    end
  end end,
  [2] = function(n) local gs = GetNumTalentGroups() or 1; n(gs); for g = 1, gs do for a = 1, 3 do
    local l = {}
    for i = 1, GetNumTalents(a, false, false) or 0 do local _, _, y, x, r = GetTalentInfo(a, i, false, false, g); if y then l[#l + 1] = { y * 10 + x, r or 0 } end end
    table.sort(l, function(p, q) return p[1] < q[1] end); n(#l)
    for i = 1, #l, 2 do n(l[i][2] * 8 + (l[i + 1] and l[i + 1][2] or 0)) end
  end end end,
  [3] = function(n) local gs = GetNumTalentGroups() or 1; n(gs); for g = 1, gs do for i = 1, 6 do n(select(3, GetGlyphSocketInfo(i, g)) or 0) end end end,
  [4] = function(n)
    local v = { num(UnitHealthMax("player")), num((UnitPowerType("player"))), num(UnitPowerMax("player")) }
    local function p(x) v[#v + 1] = x end
    for i = 1, 5 do p(num(select(2, UnitStat("player", i)))) end
    p(num(select(2, UnitArmor("player"))))
    local a, b, c = UnitAttackPower("player"); p(num(a + b + c)); a, b, c = UnitRangedAttackPower("player"); p(num(a + b + c))
    p(num(maiorEscola(GetSpellBonusDamage))); p(num(GetSpellBonusHealing()))
    p(cem(GetCritChance())); p(cem(GetRangedCritChance())); p(cem(maiorEscola(GetSpellCritChance)))
    for _, r in ipairs({ 6, 8, 18, 20 }) do p(cem(GetCombatRatingBonus(r))) end -- hit corpo a corpo e magia, haste corpo a corpo e magia
    p(num((GetExpertise()))); p(cem(GetCombatRatingBonus(25)))
    a, b = UnitDefense("player"); p(num(a + b)); p(cem(GetDodgeChance())); p(cem(GetParryChance())); p(cem(GetBlockChance())); p(num(GetCombatRating(15)))
    a, b = GetManaRegen(); p(num((a or 0) * 5)); p(num((b or 0) * 5))
    a, b = UnitDamage("player"); p(num(a)); p(num(b)); p(cem((UnitAttackSpeed("player"))))
    n(#v); for _, x in ipairs(v) do n(x) end
  end,
  [5] = function(n, s) local nome, tok = UnitRace("player"); n(posicao(RACA, tok)); n(UnitSex("player") or 0); s(posicao(RACA, tok) == 0 and nome or "")
    local g, r = GetGuildInfo("player"); s(g or ""); s(r or ""); n(math.max(0, GetCurrentTitle and GetCurrentTitle() or 0)) end,
  [6] = function(n, s) n(num((GetPVPLifetimeStats()))); n(num((GetHonorCurrency()))); n(num((GetArenaCurrency())))
    local l = {}; for i = 1, 3 do local x = { GetArenaTeam(i) }; if x[1] and x[2] and x[2] > 0 then l[#l + 1] = x end end
    n(#l); for _, x in ipairs(l) do s(x[1]); for _, k in ipairs({ 2, 3, 4, 5, 6, 7, 11 }) do n(num(x[k])) end end end, -- tamanho, rating, jogos e vitórias da semana, da temporada, rating pessoal
  [7] = function(n) local l = reputacao(); n(#l); for _, x in ipairs(l) do n(x[1]); n(x[2]) end end,
  [8] = function(n) feitas = conquistas(); n(num(GetTotalAchievementPoints())); n(#feitas)
    local l = {}; for i, x in ipairs(feitas) do l[i] = x end; table.sort(l, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] > b[1] end)
    local q = math.min(8, #l); n(q); for i = 1, q do n(l[i][1]); n(l[i][2]) end end,
  [9] = function(n) local l = {}
    for _, c in ipairs(STATRAID) do for i = 1, GetCategoryNumAchievements(c) or 0 do local id = GetAchievementInfo(c, i); local v = id and tonumber((GetStatistic(id))); if id and v and v > 0 then l[#l + 1] = { id, v } end end end
    table.sort(l, function(a, b) return a[1] < b[1] end); n(#l); local ant = 0; for _, x in ipairs(l) do n(x[1] - ant); n(x[2]); ant = x[1] end end,
  [10] = function(n) for _, tipo in ipairs({ "MOUNT", "CRITTER" }) do local l, v = {}, {}; for i = 1, GetNumCompanions(tipo) or 0 do local _, _, id = GetCompanionInfo(tipo, i); if id and not v[id] then v[id] = true; l[#l + 1] = id end end; somado(l, n) end end,
  [11] = function(n) local l = {}; for i, x in ipairs(feitas) do l[i] = x[1] end; somado(l, n) end,
  [13] = function(n) local l = {}; for _, x in ipairs(feitas) do if x[3] then l[#l + 1] = x end end
    table.sort(l, function(a, b) return a[1] < b[1] end); n(#l); local ant = 0; for _, x in ipairs(l) do n(x[1] - ant); n(x[2]); ant = x[1] end end,
}
-- escreve números de tamanho variável (7 bits por byte) e textos numa lista de bytes
local function escritor(o)
  local function n(v) v = floor(v); while v > 127 do o[#o + 1] = 128 + v % 128; v = floor(v / 128) end; o[#o + 1] = v end
  return n, function(t) n(#t); for i = 1, #t do o[#o + 1] = t:byte(i) end end
end
function D.ficha(p)
  p.x, p.falhou = {}, nil; feitas = {}
  for _, k in ipairs(BLOCOS) do local o = {}; local ok, e = pcall(BLOCO[k], escritor(o)); if ok then p.x[k] = o else p.falhou = (p.falhou and p.falhou .. " " or "") .. k; D.erroFicha = e end end
end
function D.perfil()
  local p = { t = time(), nome = UnitName("player"), reino = GetRealmName(), faccao = UnitFactionGroup("player") == "Horde" and 1 or 0, nivel = UnitLevel("player"), ouro = GetMoney(), bag = {}, prof = {}, tal = {}, eq = {} }
  local cl, ct = UnitClass("player"); p.classeNome, p.classe = cl, posicao(CLASSE, ct)
  for b = 0, 4 do soma(p.bag, b, 1, GetContainerNumSlots(b) or 0) end
  local c = eu(); p.banco, p.bancoT = c.banco or {}, c.bancoT
  for _, x in ipairs(D.profissoes()) do p.prof[#p.prof + 1] = { posicao(PROF, x[1]), x[2] } end
  p.ativo = GetActiveTalentGroup() or 1
  for g = 1, GetNumTalentGroups() or 1 do p.tal[g] = {}; for a = 1, 3 do p.tal[g][a] = select(3, GetTalentTabInfo(a, false, false, g)) or 0 end end
  local s, n = 0, 0
  for i = 1, 18 do
    local l = i ~= 4 and GetInventoryItemLink("player", i); p.eq[i] = l and D.raiz(D.id(l)) or 0
    if l then local il = select(4, GetItemInfo(l)); if il then s, n = s + il, n + 1 end end
  end
  p.ilvl = n > 0 and floor(s / n + .5) or 0
  D.ficha(p)
  return p
end

-- código: números de tamanho variável (7 bits por byte) + soma de conferência, em base64 de endereço
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
function D.codigo(p, sem) -- sem: blocos que ficam de fora
  local o = {}; local n, s = escritor(o)
  n(2); n(p.t / 60); n(p.bancoT and p.bancoT / 60 or 0); s(p.nome); s(p.reino); n(p.faccao); n(p.classe); n(p.nivel); n(p.ouro / 100); n(p.ilvl)
  n(#p.prof); for _, x in ipairs(p.prof) do n(x[1]); n(x[2]) end
  n(p.ativo); n(#p.tal); for _, g in ipairs(p.tal) do for a = 1, 3 do n(g[a]) end end
  for i = 1, 18 do n(p.eq[i]) end
  local l, visto = {}, {}
  for _, m in ipairs({ p.bag, p.banco }) do for id in pairs(m) do if not visto[id] then visto[id] = true; l[#l + 1] = id end end end
  table.sort(l); n(0); n(#l) -- o zero era a conta de itens que ficavam de fora
  local ant = 0
  for _, id in ipairs(l) do
    local a, b = p.bag[id], p.banco[id]; n((id - ant) * 4 + (a and 1 or 0) + (b and 2 or 0)); ant = id
    if a then n(a) end; if b then n(b) end
  end
  local fora = {}
  for _, k in ipairs(BLOCOS) do local x = p.x and p.x[k]
    if x and sem and sem[k] then fora[#fora + 1] = k elseif x then n(k); n(#x); for i = 1, #x do o[#o + 1] = x[i] end end
  end
  if #fora > 0 then n(12); n(#fora); for _, k in ipairs(fora) do n(k) end end
  local a, b = 0, 0; for i = 1, #o do a = (a + o[i]) % 255; b = (b + a) % 255 end; o[#o + 1] = a; o[#o + 1] = b
  local r = {}
  for i = 1, #o, 3 do
    local v = o[i] * 65536 + (o[i + 1] or 0) * 256 + (o[i + 2] or 0)
    for k = 0, o[i + 2] and 3 or o[i + 1] and 2 or 1 do local c = floor(v / 64 ^ (3 - k)) % 64 + 1; r[#r + 1] = B64:sub(c, c) end
  end
  return table.concat(r)
end

local q, info, campo, bt, st, cod
local codQR, cortado -- o QR leva menos: o que não couber fica só no código
local ORDEM = { 11, 13, 10, 7, 9, 6, 8, 3, 4, 1, 2, 5 } -- sai primeiro o que pesa mais e faz menos falta
-- QR do mesmo link, para quem quer o perfil no celular: pequeno no canto, um clique aumenta
local MAXQR, PEQ, GRANDE = 27, 186, 460 -- versão 27 leva uns 230 itens diferentes
local papel, rotulo, usadas, desenhado = nil, nil, {}, nil
-- tamanho de um pixel da tela nas medidas da janela: quadrinhos de tamanho inteiro ficam nítidos para a câmera
local function pixel(f)
  local r = GetScreenResolutions and GetCurrentResolution and ({ GetScreenResolutions() })[GetCurrentResolution()]
  local alt = r and tonumber(r:match("x(%d+)")); local e = f:GetEffectiveScale()
  return alt and alt > 0 and e and e > 0 and 768 / alt / e or 1
end
local function paraQR(p)
  local sem, i = {}, 0; codQR, cortado = cod, false
  while #codQR > D.qrCabe(MAXQR) and i < #ORDEM do i = i + 1; sem[ORDEM[i]] = true; codQR, cortado = SITE .. D.codigo(p, sem), true end
end
local function desenha()
  local w = papel.grande and GRANDE or PEQ
  if desenhado == codQR .. w then return end
  local m, n = D.qr(codQR, MAXQR)
  desenhado = codQR .. w
  if not m then papel:SetHeight(1); papel:Hide(); rotulo:SetText(TR"São itens demais para o QR. Use o código."); return end
  papel:Show(); rotulo:SetText(cortado and TR"Clique no QR para aumentar.\nNem tudo coube nele: o código leva tudo." or TR"No celular: clique no QR para aumentar")
  local px = pixel(papel)
  local lado = n + 6 -- 3 quadrinhos de borda branca
  local md = math.max(1, floor(w / lado / px)) * px; if md * lado > w then md = w / lado end
  local x0 = 3 * md; papel:SetWidth(md * lado); papel:SetHeight(md * lado)
  local k, abertos = 0, {}
  -- faixas pretas iguais em linhas seguidas viram uma textura só
  for y = 0, n do
    local agora = {}
    if y < n then
      local x = 0
      while x < n do
        if m[y][x] then local i = x; while x < n and m[y][x] do x = x + 1 end; agora[i * 1000 + x - i] = true else x = x + 1 end
      end
    end
    for c, a in pairs(abertos) do if not agora[c] then a.t:SetHeight((y - a.y) * md); abertos[c] = nil end end
    for c in pairs(agora) do if not abertos[c] then
      k = k + 1; local t = usadas[k]
      if not t then t = papel:CreateTexture(nil, "ARTWORK"); t:SetTexture(0, 0, 0, 1); usadas[k] = t end
      t:ClearAllPoints(); t:SetPoint("TOPLEFT", papel, "TOPLEFT", x0 + floor(c / 1000) * md, -(x0 + y * md)); t:SetWidth(c % 1000 * md); t:Show()
      abertos[c] = { t = t, y = y }
    end end
  end
  for i = k + 1, #usadas do usadas[i]:Hide() end
end
local function tamanho(grande)
  papel.grande = grande; papel:ClearAllPoints(); if grande then rotulo:Hide() else rotulo:Show() end
  if grande then papel:SetPoint("CENTER", papel.tela, "CENTER", 0, 0) else papel:SetPoint("TOPRIGHT", papel:GetParent(), "TOPRIGHT", -20, -82) end
  papel:SetFrameLevel(papel.nivel + (grande and 40 or 0)); desenha()
end
local function ajudando() return D.ajuda and time() - D.ajuda < 9000 end
local function marca() campo:Texto(cod); campo.e:SetFocus(); campo.e:HighlightText() end
function D.gerarPerfil()
  local p = D.perfil(); cod = SITE .. D.codigo(p); paraQR(p)
  local function conta(m) local i = 0; for _ in pairs(m) do i = i + 1 end return i end
  local t = {}; for i, g in ipairs(p.tal) do t[i] = (i == p.ativo and H.txt or H.mudo) .. table.concat(g, "/") .. "|r" end
  local pr = {}; for i, x in ipairs(p.prof) do pr[i] = PROF[x[1]] .. " " .. x[2] end
  q.nome:SetText(p.nome); q.sub:SetText(TR"level " .. p.nivel .. " " .. (p.classeNome or "") .. "  ·  item level " .. p.ilvl)
  local v = { table.concat(t, "  "), #pr > 0 and table.concat(pr, ", ") or "-", D.din(p.ouro), conta(p.bag) .. TR" itens diferentes",
    p.bancoT and conta(p.banco) .. TR" itens, visto: " .. D.quando(p.bancoT) or H.ruim .. TR"abra o banco uma vez para entrar|r",
    p.falhou and H.ruim .. TR"parte da ficha não pôde ser lida, código " .. p.falhou .. "|r" or TR"peças, talentos, glyphs, conquistas, raids, PvP, reputação, mounts e pets" }
  for i, x in ipairs(info) do x:SetText(v[i]) end
  tamanho(false)
end
-- addon não alcança o copiar do computador. Com o "Jogar com dgfneer" aberto, o código vai pelo arquivo que o jogo grava
-- ao recarregar a tela, e ele põe na área de transferência. Sem ele, o texto já fica selecionado para Ctrl+C
local function copiar()
  D.gerarPerfil(); marca()
  if not ajudando() then st:SetText(H.kpi .. TR"Selecionado. Agora aperte Ctrl+C.|r"); return end
  if InCombatLockdown() then return D.msg(TR"Espere sair do combate para copiar.") end
  if D.scan.est ~= "parado" then return D.msg(TR"Espere o scan terminar ou pause antes de copiar.") end
  D.db.copiar, D.db.copiarEm, D.db.voltaPerfil = cod, time(), true
  ReloadUI()
end
D.quer("pronto", function()
  local v = D.db.voltaPerfil; D.db.voltaPerfil, D.db.copiar = nil, nil
  if v then D.abrir("perfil"); campo.e:ClearFocus(); st:SetText(H.bom .. TR"Pronto. Espere 2 segundos e cole no navegador.|r") end
end)
D.tela("perfil", TR"Meu perfil", TR"Meu perfil", function(f)
  local w = f.w - 40
  q = T.quadro(f, f.w, 212, K.sup, K.linha, 12); q:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  q.nome = T.texto(q, 18); q.nome:SetPoint("TOPLEFT", q, "TOPLEFT", 20, -14)
  q.sub = T.texto(q, 12, K.mudo); q.sub:SetPoint("TOPLEFT", q, "TOPLEFT", 20, -38)
  local mb = T.botao(q, 150, 28, TR"Onde melhorar", function() D.P.melhorias() end); mb:SetPoint("TOPRIGHT", q, "TOPRIGHT", -16, -14); mb.dica = TR"Dungeons com peças melhores do que as tuas, para os teus talentos."
  info = {}
  for i, n in ipairs({ TR"Talentos", TR"Profissões", TR"Ouro", TR"Bag", TR"Banco", TR"Vai junto" }) do
    local y = -42 - i * 23
    local a = T.texto(q, 12.5, K.mudo); a:SetPoint("TOPLEFT", q, "TOPLEFT", 20, y); a:SetText(n)
    info[i] = T.texto(q, 12.5, K.txt); info[i]:SetPoint("TOPLEFT", q, "TOPLEFT", 120, y)
  end
  local c = T.quadro(f, f.w, f.a - 224, K.sup, K.linha, 12); c:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  local t = T.texto(c, 15); t:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -16); t:SetText(TR"Código para o site")
  campo = T.campo(c, w - 172, 30, ""); campo:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -46)
  bt = T.botao(c, 160, 30, TR"Copiar código", copiar, "cheio"); bt:SetPoint("LEFT", campo, "RIGHT", 12, 0)
  -- clicar no campo ou escrever nele por engano: volta o código inteiro, selecionado
  campo.e:SetScript("OnMouseUp", function() marca() end)
  campo.e.muda = function(x, pessoa) if pessoa and x ~= cod then marca() end end
  st = T.texto(c, 12.5, K.mudo, "LEFT", w - PEQ - 16); st:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -86)
  local x = T.texto(c, 13, K.txt, "LEFT", w - PEQ - 16); x:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -128); x:SetSpacing(6)
  x:SetText(TR"1. Clique em Copiar código.\n2. Cole na barra de endereço do navegador e aperte Enter.\n3. O site mostra o personagem: clique em Criar perfil.")
  local av = T.texto(c, 12, K.mudo, "LEFT", w - PEQ - 16); av:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 20, 16)
  av:SetText(H.kpi .. TR"Não se atualiza sozinho.|r " .. TR"Mudou a bag? Copie um código novo.\nQuem tiver o código vê teu ouro e teus itens. Itens presos à alma não entram na bag.")
  papel = CreateFrame("Button", nil, c); papel.tela, papel.nivel = f, c:GetFrameLevel() + 3
  local br = papel:CreateTexture(nil, "BACKGROUND"); br:SetAllPoints(papel); br:SetTexture(1, 1, 1, 1)
  papel:SetScript("OnClick", function() tamanho(not papel.grande); GameTooltip:Hide() end)
  papel:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(s.grande and TR"Aponte a câmera do celular. Clique para diminuir." or TR"Abre o perfil no celular. Clique para aumentar e aponte a câmera.", 1, 1, 1, 1, 1); GameTooltip:Show() end)
  papel:SetScript("OnLeave", function() GameTooltip:Hide() end)
  rotulo = T.texto(c, 10.5, K.mudo2, "RIGHT", 230); rotulo:SetPoint("TOPRIGHT", papel, "BOTTOMRIGHT", 0, -4)
end, function() end)
local abrir = D.abrir
function D.abrir(id)
  local antes, ja = D.aberta, D.J:IsShown(); abrir(id)
  if id ~= "perfil" or antes == id and ja then return end
  D.gerarPerfil(); marca()
  st:SetText(ajudando() and TR"O botão já copia: a tela do jogo recarrega em um instante." or D.extra() and TR"O código já está selecionado: aperte Ctrl+C. Com o \"Jogar com dgfneer\" aberto, o botão copia sozinho." or TR"O código já está selecionado: aperte Ctrl+C.")
end
D.telas.perfil.frase = function() return TR"O teu personagem e o código para o site." end
