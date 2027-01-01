-- Avisos de boss nas dungeons e raids: o que fazer na hora em que o boss conjura, e a barra da próxima vez.
-- Os tempos são aprendidos no próprio jogo: o menor intervalo já visto entre duas vezes. Desligado de fábrica.
local _, D = ...
local TR, T = D.L, D.T
local K = T.cor
local P = D.P
local A = { barras = {} }; D.A = A
local FAZ = D.tab({ I = TR"INTERROMPA: %s", F = TR"SAIA DE CIMA: %s", B = TR"DE COSTAS PARA O GRUPO: %s", R = TR"AFASTE-SE: %s", L = TR"ESCONDA-SE: %s", V = TR"ESCONDA-SE: %s", W = TR"ENTRE NO BLACK HOLE: %s", E = TR"ESPALHEM: %s", J = TR"FIQUEM JUNTOS: %s",
  C = TR"CUIDADO COM O MEDO: %s", H = TR"CURE O TANK: %s", P = TR"PARE DE BATER: %s", G = TR"COSTAS NA PAREDE: %s", D = TR"DISPEL EM %s: %s", A = TR"MATE PRIMEIRO: %s", K = TR"MATE PRIMEIRO: %s" })
local VERM, LAR, AZUL = { 1, .30, .22 }, { 1, .82, 0 }, { .35, .80, 1 }
local DBM = { "DBM-Party-Vanilla", "DBM-Party-BC", "DBM-Party-WotLK" }
-- raids: o módulo do DBM de cada mapa
local RAIDS = { [309] = "ZG", [409] = "MC", [469] = "BWL", [509] = "AQ20", [531] = "AQ40", [532] = "Karazhan", [565] = "Outlands", [544] = "Outlands", [548] = "Serpentshrine", [550] = "TheEye", [534] = "Hyjal", [564] = "BlackTemple", [568] = "ZulAman", [580] = "Sunwell",
  [249] = "Onyxia", [533] = "Naxx", [603] = "Ulduar", [615] = "ChamberOfAspects", [616] = "EyeOfEternity", [624] = "VoA", [631] = "Icecrown", [649] = "Coliseum", [724] = "ChamberOfAspects" }
function A.temDBM(d) return IsAddOnLoaded("DBM-Core") and IsAddOnLoaded(d.rd and "DBM-" .. (RAIDS[d.m] or "") or DBM[d.e]) and true or false end
function A.vale(d) local m = D.db.cfg.avisos; return d and m and (m == "todas" or not A.temDBM(d)) or false end

-- ===== tela =====
local q
local function pinta(_, dt)
  local t = GetTime()
  if q.fim then local r = q.fim - t; if r <= 0 then q.fim = nil; q.tx:Hide() else q.tx:SetAlpha(math.min(1, r * 2)) end end
  local y = 0
  for _, b in ipairs(A.barras) do
    if b.ate then
      local r = b.ate - t
      if r <= 0 then b.ate = nil; b:Hide() else
        y = y + 1; b:ClearAllPoints(); b:SetPoint("TOP", q, "BOTTOM", 0, -4 - (y - 1) * 24)
        b.f:SetWidth(math.max(1, 232 * math.min(1, r / b.dur))); b.s:SetText(string.format("%.1f", r))
      end
    end
  end
  if y == 0 and not q.fim then q:Hide(); q:EnableMouse(false) end
end
local function monta()
  if q then return q end
  q = CreateFrame("Frame", "dgfneerAvisos", UIParent); q:SetWidth(460); q:SetHeight(34); q:SetFrameStrata("FULLSCREEN_DIALOG"); q:SetMovable(true); q:SetClampedToScreen(true); q:RegisterForDrag("LeftButton")
  local p = D.db.cfg.avPos; q:SetPoint("CENTER", UIParent, "CENTER", p and p[1] or 0, p and p[2] or 190)
  q:SetScript("OnDragStart", function() q:StartMoving() end)
  q:SetScript("OnDragStop", function() q:StopMovingOrSizing(); local x, y = q:GetCenter(); local a, b = UIParent:GetCenter(); if x and a then D.db.cfg.avPos = { x - a, y - b } end end)
  q.tx = T.texto(q, 24, LAR, "CENTER"); q.tx:SetPoint("CENTER", q, "CENTER", 0, 0); q:SetScript("OnUpdate", pinta); q:Hide()
  return q
end
function A.grita(t, cor, som)
  monta(); q.tx:SetText(t); q.tx:SetTextColor(cor[1], cor[2], cor[3], 1); q.tx:SetAlpha(1); q.tx:Show(); q.fim = GetTime() + 3; q:Show(); if som then PlaySound("RaidWarning") end
end
function A.barra(chave, t, seg, cor, ic)
  monta(); local b
  for _, x in ipairs(A.barras) do if x.ate and x.chave == chave then b = x end end
  if not b then for _, x in ipairs(A.barras) do if not x.ate then b = x; break end end end
  if not b then
    if #A.barras >= 6 then return end
    b = T.quadro(q, 240, 21, K.fundo, K.linha2, 7); b.f = b:CreateTexture(nil, "ARTWORK"); b.f:SetPoint("LEFT", b, "LEFT", 4, 0); b.f:SetHeight(13)
    b.ic = T.icone(b, 21); b.ic:SetPoint("RIGHT", b, "LEFT", -4, 0)
    b.t = T.texto(b, 12, K.txt, "LEFT", 176); b.t:SetHeight(13); b.t:SetPoint("LEFT", b, "LEFT", 9, 0); b.s = T.texto(b, 12, K.txt, "RIGHT"); b.s:SetPoint("RIGHT", b, "RIGHT", -8, 0)
    A.barras[#A.barras + 1] = b
  end
  b.chave, b.ate, b.dur = chave, GetTime() + seg, seg; b.t:SetText(t); b.f:SetTexture(cor[1] * .6, cor[2] * .6, cor[3] * .6, .9)
  if ic then b.ic:SetTexture(ic); b.ic:Show() else b.ic:Hide() end
  b:Show(); q:Show()
end
function A.tira(chave) for _, b in ipairs(A.barras) do if b.ate and (not chave or b.chave == chave) then b.ate = nil; b:Hide() end end end

-- ===== luta =====
local L
local CD = setmetatable({}, { __mode = "k" })
-- o que fazer em cada magia, das dicas do boss
local function codigos(b)
  if CD[b] then return CD[b] end
  local o = { ini = {} }
  for x in (b.d .. ";"):gmatch("([^;]+);") do
    local c, t = x:match("^(%u):(.+)$")
    if c == "K" or c == "A" then o.ini[#o.ini + 1] = { c, t }
    elseif c and c ~= "T" and c ~= "N" then local pt, en = t:match("^(.-)|(.*)$"); t = D.db.cfg.en and en or pt or t; for n in (t:gsub(" / ", ", ") .. ", "):gmatch("(.-), ") do o[n] = c end end
  end
  CD[b] = o; return o
end
local function tempos() D.db.tempos = D.db.tempos or {}; return D.db.tempos end
local function npc(g) return type(g) == "string" and (g:sub(3, 5) == "F13" or g:sub(3, 5) == "F15") and tonumber(g:sub(-12, -7), 16) or nil end
local function bossDe(c) return c and P.dentro and P.porNpc[P.dentro.m .. ":" .. c] or nil end
local function bloco(n) local c = A.cod[n]; return c == "I" and VERM or c and LAR or AZUL end
local function fecha() if L then L = nil; A.tira() end end
A.fecha = fecha
local function comeca(b)
  L = { b = b, t0 = GetTime(), ult = {}, grito = {} }; A.cod = codigos(b); A.L = L
  local i = A.cod.ini[1]; if i then A.grita(FAZ[i[1]]:format(i[2]), LAR, true) end
  for k, s in pairs(tempos()) do local c, n = k:match("^(%d+):0:(.+)$"); if c and tonumber(c) == b.c[1] then A.barra("p" .. n, n, s, bloco(n)) end end
end
-- guarda o menor intervalo visto e mostra a barra até a próxima
local function conta(n, id)
  local t, u = GetTime(), L.ult[n]; if u and t - u < 2.5 then return end
  local T0, k0, k = tempos(), L.b.c[1] .. ":0:" .. n, L.b.c[1] .. ":" .. n; L.ult[n] = t
  local dt = t - (u or L.t0); local kk = u and k or k0
  if dt >= 4 and dt <= 120 and (not T0[kk] or dt < T0[kk]) then T0[kk] = math.floor(dt * 10) / 10 end
  if T0[k] then A.barra("p" .. n, n, T0[k], bloco(n), select(3, GetSpellInfo(id))) else A.tira("p" .. n) end
end
local function avisa(c, n, quem)
  local t = GetTime(); if L.grito[c .. n] and t - L.grito[c .. n] < 2.5 then return end; L.grito[c .. n] = t
  A.grita(c == "D" and FAZ.D:format(quem or "?", n) or FAZ[c]:format(n), (c == "I" or c == "F") and VERM or LAR, c == "I" or c == "F" or c == "L" or c == "V" or c == "W" or c == "R" or c == "P")
end
D.em("COMBAT_LOG_EVENT_UNFILTERED", function(_, ev, de, _, _, para, nomePara, _, id, n)
  if not D.db or not D.db.cfg.avisos or not P.dentro then return end
  local cd = npc(de); local cp = npc(para); local b = bossDe(cd) or bossDe(cp)
  if ev == "UNIT_DIED" then
    if L and bossDe(cp) == L.b and P.morto(L.b) then fecha() end
    return
  end
  if b and ev:find("^SPELL") and id == nil then return end
  if b and not P.morto(b) and (ev:find("_DAMAGE$") or ev:find("_MISSED$") or ev == "SPELL_CAST_START") then
    if not L or L.b ~= b and GetTime() - L.v > 8 then if not A.vale(b.dg) then return end; comeca(b) end
  end
  if not L then return end
  if b == L.b then L.v = GetTime() end; L.v = L.v or GetTime()
  if type(n) ~= "string" then return end
  local c, eu = A.cod[n], UnitGUID("player")
  if cd then
    local doBoss = bossDe(cd) == L.b
    if ev == "SPELL_CAST_START" then
      if c and c ~= "F" and c ~= "D" then avisa(c, n) end
      local seg = (select(7, GetSpellInfo(id)) or 0) / 1000
      if c and seg >= 1 then A.barra("c" .. n, n, seg, VERM, select(3, GetSpellInfo(id))) end
      if doBoss and c then conta(n, id) end
    elseif ev == "SPELL_CAST_SUCCESS" then
      A.tira("c" .. n)
      if c and c ~= "F" and c ~= "D" and c ~= "I" and not (L.ult[n] and GetTime() - L.ult[n] < 6) then avisa(c, n) end
      if doBoss and c and not (L.ult[n] and GetTime() - L.ult[n] < 4) then conta(n, id) end
    elseif c == "D" and ev == "SPELL_AURA_APPLIED" and not cp then avisa("D", n, nomePara)
    elseif c == "F" and para == eu and (ev == "SPELL_AURA_APPLIED" or ev == "SPELL_DAMAGE" or ev == "SPELL_PERIODIC_DAMAGE") then avisa("F", n) end
  end
end)
-- interrompido: o cast sumiu
D.em("COMBAT_LOG_EVENT_UNFILTERED", function(_, ev, _, _, _, _, _, _, _, _, _, _, n2) if L and ev == "SPELL_INTERRUPT" and n2 then A.tira("c" .. n2) end end)
D.em("PLAYER_REGEN_ENABLED", function() if L and not UnitIsDeadOrGhost("player") then fecha() end end)
D.em("PLAYER_ENTERING_WORLD", fecha)
function A.exemplo()
  A.tira(); if not D.db.cfg.avisos then if q then q.fim = nil; q:Hide() end; return end
  A.grita(FAZ.I:format("Healing Touch"), VERM, true); q.fim = GetTime() + 12; q:EnableMouse(true)
  A.barra("c1", "Healing Touch", 12, VERM); A.barra("p1", "Sleep", 12, AZUL); D.msg(TR"Exemplo dos avisos. Arraste o texto grande para mudar de lugar.")
end
