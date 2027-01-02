-- Dungeons: lista por nível, mapa com o caminho que anda de boss em boss, como matar, loot, quests e como chegar.
-- Dentro da dungeon, a tecla do mapa (M) abre o nosso; um botão mostra o do jogo.
local _, D = ...
local TR = D.L
local T, K, H = D.T, D.T.cor, D.T.hex
local fl, fmt = math.floor, string.format
local AGUA, OURO = { .16, .86, .95 }, { 1, .82, 0 }
local FUNDO = { .05, .28, .72 }
local IMG = "Interface\\AddOns\\dgfneer\\img\\"
local EXP = { "Vanilla", "TBC", "Wrath" }
local P = { porMapa = {}, porId = {}, porNpc = {} }; D.P = P

-- ===== dados =====
-- "1:x,y x,y;2:x,y" vira { {a=1, {x,y}, ...}, ... }; x e y de 0 a 1000
local function rota(s)
  local o = {}
  for a, p in s:gmatch("(%d+):([^;]+)") do local t = { a = tonumber(a) }; for x, y in p:gmatch("(%-?%d+),(%-?%d+)") do t[#t + 1] = { x / 1000, y / 1000 } end; o[#o + 1] = t end
  return #o > 0 and o
end
for i, d in ipairs(D.dg) do
  d.i = i; P.porId[d.id] = d; P.porMapa[d.m] = P.porMapa[d.m] or {}; table.insert(P.porMapa[d.m], d)
  d.en1 = rota(d.en)[1]
  local n, ult = 0, nil
  -- primeiro os obrigatórios, na ordem do caminho e com número; raros, opcionais e de evento ficam depois e saem do obrigatório de antes
  d.ordem = {}; local resto = {}
  for k, b in ipairs(d.b) do
    b.k2 = b.k; b.k, b.dg = k, d
    if b.r == "=" then b.rt = d.b[k - 1].rt; b.junto = d.b[k - 1].junto or d.b[k - 1] elseif b.r then b.rt = rota(b.r) end
    if b.rt and not b.f then n = n + 1; b.num = n; d.ordem[n] = b; ult = b else b.base = ult; resto[#resto + 1] = b end
    for _, c in ipairs(b.c) do P.porNpc[d.m .. ":" .. c] = b end
  end
  d.nrota = n; for _, b in ipairs(resto) do d.ordem[#d.ordem + 1] = b end
  for k, b in ipairs(d.ordem) do b.o = k end
end
local TIPO = D.tab({ r = TR"raro", h = TR"só heroic", e = TR"evento", o = TR"opcional", s = TR"sorteado" })
function P.tipo(b) return b.f and TIPO[b.f] or not b.rt and TIPO.o or nil end
-- dica: códigos curtos que servem para os dois idiomas; "T" traz o texto pronto
local DICA = D.tab({ I = TR"Interrompa %s.", F = TR"Saia de cima de %s.", B = TR"Tank vira o boss de costas para o grupo (%s).", R = TR"Afaste-se no %s.", L = TR"Esconda-se atrás de uma parede no %s.", V = TR"Esconda-se atrás do bloco de gelo no %s.", W = TR"Entre num Black Hole no %s.",
  A = TR"Mate primeiro os ajudantes (%s).", K = TR"Mate primeiro: %s.", D = TR"Tire %s com dispel.", E = TR"Fiquem espalhados por causa de %s.", J = TR"Fiquem juntos no %s.", C = TR"Cuidado com o medo de %s.",
  H = TR"Cure o tank com força no %s.", P = TR"Pare de bater durante %s.", G = TR"Tank de costas para a parede: %s empurra.", N = TR"Luta simples: tank segura e o grupo bate." })
function P.dicas(b)
  local o = {}
  for x in (b.d .. ";"):gmatch("([^;]+);") do
    local c, t = x:match("^(%u):?(.*)$")
    if c == "T" then local pt, en = t:match("^(.-)|(.*)$"); table.insert(o, 1, D.db.cfg.en and en or pt or t)
    elseif c then local pt, en = t:match("^(.-)|(.*)$"); t = D.db.cfg.en and en or pt or t; o[#o + 1] = (DICA[c]:gsub("%%s", function() return t end)) end
  end
  return o
end
local function faixa(d) return d.lo == d.hi and tostring(d.lo) or d.lo .. "-" .. d.hi end
local function bil(s) local pt, en = (s or ""):match("^(.-)|(.*)$"); return D.db.cfg.en and en or pt or s end
local LT = setmetatable({}, { __mode = "k" })
function P.loot(b)
  if LT[b] then return LT[b] end
  local o = {}
  for id, m in b.l:gmatch("(%d+),(%d+)") do
    local q, s, n = (D.dgItem[tonumber(id)] or "1,0,?"):match("^(%d+),(%d+),(.*)$")
    o[#o + 1] = { id = tonumber(id), m = tonumber(m), q = tonumber(q), s = tonumber(s), nome = n, k = #o }
  end
  LT[b] = o; return o
end
local QC = {}
function P.quest(id)
  if QC[id] == nil then
    local s = D.dgQuest[id]; local t = {}
    if s then for x in (s .. "|"):gmatch("([^|]*)|") do t[#t + 1] = x end end
    local function nums(x) local o = {}; for n in (x or ""):gmatch("%d+") do o[#o + 1] = tonumber(n) end; return o end
    QC[id] = s and { id = id, nome = t[1], nv = tonumber(t[2]) or 0, fac = t[3], quem = t[4], zona = t[5], x = tonumber(t[6]), y = tonumber(t[7]), antes = nums(t[8]), premio = nums(t[9]), area = tonumber(t[10]), min = tonumber(t[11]) or 0, classe = tonumber(t[12]) or 0, um = t[13] == "1" } or false
  end
  return QC[id] or nil
end
-- feitas: o servidor responde uma vez; o que está no log o jogo já sabe
local feitas, pediu, nolog, respondeu = {}, 0, {}, nil
-- quem já fez ou está fazendo a seguinte fez a anterior
local function deduz(id, n)
  local q = P.quest(id); if not q or #q.antes ~= 1 or n > 30 then return end
  local a = q.antes[1]; if not feitas[a] and not nolog[a] then feitas[a] = true end; deduz(a, n + 1)
end
local function verLog()
  for k in pairs(nolog) do nolog[k] = nil end
  for i = 1, (GetNumQuestLogEntries and GetNumQuestLogEntries() or 0) do local t, _, _, _, cab, _, pronta, _, id = GetQuestLogTitle(i); if not cab and id then nolog[id] = pronta == 1 and 2 or 1; if D.dgQuest[id] then deduz(id, 0) end end end
end
local function pedirQuests(ja) verLog(); if QueryQuestsCompleted and (ja or GetTime() - pediu > 30 or pediu == 0) then pediu = GetTime(); QueryQuestsCompleted() end end
-- entregou agora: conta como feita na hora, sem esperar o servidor
if GetQuestReward then hooksecurefunc("GetQuestReward", function()
  local t = GetTitleText and GetTitleText()
  for i = 1, GetNumQuestLogEntries() do local n, _, _, _, cab, _, _, _, id = GetQuestLogTitle(i); if not cab and id and n == t then feitas[id] = true end end
end) end
local CLASSE = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
-- 1 feita, 2 no log, 3 pode pegar, 4 falta outra antes, 5 nível baixo, 6 esperando o servidor
function P.estado(q)
  if feitas[q.id] then return 1 elseif nolog[q.id] then return 2 elseif not respondeu and GetTime() - pediu < 8 then return 6 end
  local falta, tem; for _, a in ipairs(q.antes) do local z = P.quest(a); if z and P.minha(z) then if feitas[a] then tem = true else falta = true end end end
  if falta and not (q.um and tem) then return 4 end
  return q.min > (UnitLevel("player") or 80) and 5 or 3
end
function P.minha(q)
  local f, _, c = UnitFactionGroup("player"), UnitClass("player"); local m = CLASSE[c or ""]
  if q.classe > 0 and m and math.floor(q.classe / m) % 2 == 0 then return false end
  return q.fac == "" or not f or q.fac == f:sub(1, 1)
end
function P.quests(d) local o = {}; for _, id in ipairs(d.q) do local q = P.quest(id); if q and P.minha(q) then o[#o + 1] = q end end; return o end
-- 1 é do teu nível, 2 só vale na heroic
function P.serve(d, nv)
  if d.e == 3 and nv >= 80 then return 1 elseif nv >= d.lo - 2 and nv <= d.hi + 3 and not (nv >= 73 and d.e == 2) then return 1 end
  return d.e == 2 and nv >= 70 and nv < 73 and 2 or nil
end

-- bosses mortos nesta visita
-- dungeon: vale 6 horas. Raid: vale até o reset, por personagem e por tamanho (10 ou 25)
local function chave(d) return d.rd and d.id .. "|" .. (UnitName("player") or "?") .. "|" .. (D.db.dgT and D.db.dgT[d.id] or 1) or d.id end
local function vale(d, w) if d.rd then return time() < (w.ate or w.t + 7 * 86400) end; return time() - w.t <= 6 * 3600 end
local function visita(d, nova) local t = D.db.dg or {}; D.db.dg = t; local c = chave(d); local v = t[c]; if nova or not v or not v.n or not vale(d, v) then v = { t = time(), m = {}, n = {} }; t[c] = v end; return v end
function P.morto(b) local v = D.db.dg and D.db.dg[chave(b.dg)]; return v and vale(b.dg, v) and v.m[b.k] end
-- o primeiro obrigatório depois do último morto: quem pulou um não é mandado de volta
-- nestas a ordem é livre: segue na mesma ala e, quando ela acaba, vai para o primeiro que ainda está vivo
local LIVRE = { naxxramas = true, ulduar = true, ["icecrown-citadel"] = true }
function P.proximo(d)
  if LIVRE[d.id] then
    local w = D.db.dg and D.db.dg[chave(d)]; local u = w and vale(d, w) and d.b[w.u or 0]
    local z = u and d.ordem[u.o + 1]; if z and z.o <= d.nrota and u.rt and not P.morto(z) and z.rt[#z.rt].a == u.rt[#u.rt].a then return z end
    for k = 1, d.nrota do if not P.morto(d.ordem[k]) then return d.ordem[k] end end
    return nil
  end
  local u = 0; for k = 1, d.nrota do if P.morto(d.ordem[k]) then u = k end end
  for k, b in ipairs(d.ordem) do if k > d.nrota and b.base and P.morto(b) then u = math.max(u, b.base.o) end end
  return d.ordem[u + 1] and u < d.nrota and d.ordem[u + 1] or nil
end
function P.zera(d) local w = D.db.dg and D.db.dg[chave(d)]; if w then D.db.dg[chave(d)] = { t = time(), m = {}, n = {}, dif = w.dif, ate = w.ate, sid = w.sid } end end
-- dificuldades de cada uma: nome e número no jogo (1 normal ou 10, 2 heroic ou 25, 3 e 4 heroic de raid)
local DIFS, NUMDIF = {}, { n10 = 1, n25 = 2, h10 = 3, h25 = 4 }
function P.difs(d)
  if DIFS[d] then return DIFS[d] end
  local o = {}
  if d.rd then for x in d.rd:gmatch("%S+") do local n, k = tonumber(x:sub(2)), NUMDIF[x] or 1; o[#o + 1] = { k, x:sub(1, 1) == "h" and n .. " Heroic" or tostring(n), n } end
  else o[1] = { 1, "Normal" }; if d.e > 1 then o[2] = { 2, "Heroic" } end end
  DIFS[d] = o; return o
end
function P.resumoDif(d)
  if not d.rd then return d.e == 1 and "Normal" or TR"Normal e Heroic" end
  local l = P.difs(d); return #l == 1 and l[1][2] or #l == 2 and TR"10 e 25" or TR"10 e 25, e Heroic"
end
local function tem(m, k) return fl(m / 2 ^ (k - 1)) % 2 == 1 end
-- em quais dificuldades o item cai
function P.ondeCai(d, m)
  local o, l = {}, P.difs(d); if #l == 1 then return l[1][2] end; for _, x in ipairs(l) do if tem(m, x[1]) then o[#o + 1] = x[2] end end
  if #l > 1 and #o == #l then return TR"Todas" end; return table.concat(o, ", ")
end

-- ===== mapa =====
function P.andar(d, k) return d.a[k].t and TR(d.a[k].t) or TR"Andar " .. k end
-- desenha o fundo, os bosses e o caminho; :Ir(b) anda do ponto anterior até o boss
function P.mapa(pai, w, h)
  local m = T.quadro(pai, w, h, K.sup, K.linha, 10); m.w, m.h = w, h
  local corpo = CreateFrame("Frame", nil, m); corpo:SetAllPoints(m); corpo:SetFrameLevel(m:GetFrameLevel() + 1)
  local um, pedra = corpo:CreateTexture(nil, "BACKGROUND"), {}
  um:SetPoint("TOPLEFT", corpo, "TOPLEFT", 3, -3); um:SetPoint("BOTTOMRIGHT", corpo, "BOTTOMRIGHT", -3, 3)
  local iw, ih = w - 6, h - 6
  for i = 1, 12 do -- mapas do jogo: 4 x 3 pedaços, 1002 x 668 úteis
    local c, l = (i - 1) % 4, fl((i - 1) / 4); local pw, ph = c == 3 and 234 or 256, l == 2 and 156 or 256
    local x = corpo:CreateTexture(nil, "BACKGROUND"); x:SetPoint("TOPLEFT", corpo, "TOPLEFT", 3 + c * 256 / 1002 * iw, -3 - l * 256 / 668 * ih); x:SetWidth(pw / 1002 * iw + (c < 3 and .6 or 0)); x:SetHeight(ph / 668 * ih + (l < 2 and .6 or 0)); x:SetTexCoord(0, pw / 256, 0, ph / 256); pedra[i] = x
  end
  -- vista: canto e tamanho do pedaço que aparece (mapa de região aproximado); sem ela, o mapa inteiro
  local function pos(p) local v = m.vista; if v then return 3 + (p[1] - v[1]) / v[3] * iw, -3 - (p[2] - v[2]) / v[3] * ih end; return 3 + p[1] * iw, -3 - p[2] * ih end
  -- põe um pedaço de textura (x, y, largura, altura na folha de 1002 x 668) só na parte que aparece
  local function encaixa(q, x, y, w, h, fw, fh)
    local v = m.vista or { 0, 0, 1 }; local vx, vy, vw, vh = v[1] * 1002, v[2] * 668, v[3] * 1002, v[3] * 668
    local x0, y0, x1, y1 = math.max(x, vx), math.max(y, vy), math.min(x + w, vx + vw), math.min(y + h, vy + vh)
    if x1 <= x0 or y1 <= y0 then return q:Hide() end
    q:SetTexCoord((x0 - x) / fw, (x1 - x) / fw, (y0 - y) / fh, (y1 - y) / fh); q:ClearAllPoints(); q:SetPoint("TOPLEFT", corpo, "TOPLEFT", 3 + (x0 - vx) / vw * iw, -3 - (y0 - vy) / vh * ih)
    q:SetWidth((x1 - x0) / vw * iw + (x1 < vx + vw and .6 or 0)); q:SetHeight((y1 - y0) / vh * ih + (y1 < vy + vh and .6 or 0)); q:Show()
  end
  function m:Fundo(pasta, andar, arquivo)
    for i = 1, 12 do if arquivo then pedra[i]:Hide() else pedra[i]:SetTexture("Interface\\WorldMap\\" .. pasta .. "\\" .. pasta .. ((andar or 0) > 0 and andar .. "_" or "") .. i); pedra[i]:Show() end end
    if arquivo then um:SetTexture(IMG .. "dg\\" .. arquivo .. ".blp"); um:Show() else um:Hide() end
  end
  -- mapa de região: por cima da folha vazia, as áreas já exploradas (estradas, cidades e nomes), todas de uma vez
  local cam = {}
  function m:Zona(pasta, folha)
    self:Fundo(pasta, folha); local n = 0
    for i = 1, 12 do local c, l = (i - 1) % 4, fl((i - 1) / 4); encaixa(pedra[i], c * 256, l * 256, c == 3 and 234 or 256, l == 2 and 156 or 256, 256, 256) end
    for nome, lw, lh, x, y in (D.dgCamada[pasta] or ""):gmatch("([^,;]+),(%d+),(%d+),(%d+),(%d+)") do
      lw, lh, x, y = tonumber(lw), tonumber(lh), tonumber(x), tonumber(y); local cols = math.ceil(lw / 256)
      for l = 0, math.ceil(lh / 256) - 1 do for c = 0, cols - 1 do
        local w, h, fw, fh = math.min(256, lw - c * 256), math.min(256, lh - l * 256), 16, 16
        while fw < w do fw = fw * 2 end; while fh < h do fh = fh * 2 end
        -- o que passa da borda do mapa é cortado
        local w2, h2 = math.min(w, 1002 - x - c * 256), math.min(h, 668 - y - l * 256)
        if w2 > 0 and h2 > 0 then
          n = n + 1; local q = cam[n]; if not q then q = corpo:CreateTexture(nil, "BORDER"); cam[n] = q end
          q:SetTexture("Interface\\WorldMap\\" .. pasta .. "\\" .. nome .. (l * cols + c + 1)); encaixa(q, x + c * 256, y + l * 256, w2, h2, fw, fh)
        end
      end end
    end
    for i = n + 1, #cam do cam[i]:Hide() end
  end
  -- linha de pontos que se encostam: sombra embaixo, água em cima
  local risco, sobe = CreateFrame("Frame", nil, corpo), CreateFrame("Frame", nil, corpo); risco:SetAllPoints(corpo); sobe:SetAllPoints(corpo); risco:SetFrameLevel(corpo:GetFrameLevel() + 1); sobe:SetFrameLevel(corpo:GetFrameLevel() + 3)
  local pts, np = {}, 0
  local function ponto(x, y, tam, c, al, sombra)
    np = np + 1; local p = pts[np]
    if not p then p = {}; p.s = risco:CreateTexture(nil, "BACKGROUND"); p.s:SetTexture(IMG .. "ponto.tga"); p.p = risco:CreateTexture(nil, "ARTWORK"); p.p:SetTexture(IMG .. "ponto.tga"); pts[np] = p end
    p.p:SetWidth(tam); p.p:SetHeight(tam); p.p:SetPoint("CENTER", corpo, "TOPLEFT", x, y); p.p:SetVertexColor(c[1], c[2], c[3], al); p.p:Show(); p.x, p.y = x, y
    if sombra then p.s:SetWidth(tam + 3.5); p.s:SetHeight(tam + 3.5); p.s:SetPoint("CENTER", corpo, "TOPLEFT", x, y - .5); p.s:SetVertexColor(0, .08, .12, .8); p.s:Show() else p.s:Hide() end
    return p
  end
  -- caminha por um trecho largando um ponto a cada "passo" de tela
  local function larga(seg, passo, fn)
    local sobra, tot = 0, 0
    for i = 2, #seg do
      local x0, y0 = pos(seg[i - 1]); local x1, y1 = pos(seg[i]); local L = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2); local t = sobra
      while t < L do fn(x0 + (x1 - x0) * t / L, y0 + (y1 - y0) * t / L, tot + t); t = t + passo end
      sobra, tot = t - L, tot + L
    end
    return tot
  end
  local anda = sobe:CreateTexture(nil, "OVERLAY"); anda:SetTexture(IMG .. "luz.tga"); anda:SetBlendMode("ADD"); anda:SetWidth(44); anda:SetHeight(44); anda:SetVertexColor(AGUA[1], AGUA[2], AGUA[3], 1)
  local miolo = sobe:CreateTexture(nil, "OVERLAY"); miolo:SetTexture(IMG .. "ponto.tga"); miolo:SetWidth(13); miolo:SetHeight(13); miolo:SetVertexColor(1, 1, 1, 1)
  local onda = sobe:CreateTexture(nil, "ARTWORK"); onda:SetTexture(IMG .. "luz.tga"); onda:SetBlendMode("ADD"); onda:SetVertexColor(OURO[1], OURO[2], OURO[3], 1)
  local alto = CreateFrame("Frame", nil, corpo); alto:SetAllPoints(corpo); alto:SetFrameLevel(corpo:GetFrameLevel() + 7) -- a seta do jogador fica acima dos bosses
  local eu = alto:CreateTexture(nil, "OVERLAY"); eu:SetTexture(IMG .. "eu.tga"); eu:SetWidth(36); eu:SetHeight(36); eu:Hide(); local halo = T.img(corpo, "bola", 40, { .2, .85, 1 }); halo:SetAlpha(.25); halo:Hide()
  local pinos, porta = {}, nil; m.pinos = pinos
  local function pino(i)
    local b = pinos[i]; if b then return b end
    b = CreateFrame("Button", nil, sobe); b:SetWidth(24); b:SetHeight(24); b:SetFrameLevel(sobe:GetFrameLevel() + 1); pinos[i] = b
    b.a = T.img(b, "ponto", 24); b.a:SetPoint("CENTER", b, "CENTER", 0, 0); b.a:SetDrawLayer("BACKGROUND")
    b.c = T.img(b, "ponto", 20); b.c:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.t = T.texto(b, 11, K.txt, "CENTER"); b.t:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.s = T.img(b, "seta", 13, K.txt); b.s:SetDrawLayer("OVERLAY"); b.s:SetPoint("CENTER", b, "CENTER", 0, 0); b.s:Hide(); b.q = T.quadro(b, 60, 19, K.fundo, K.linha2, 7); b.l = T.texto(b.q, 11, K.txt); b.l:SetPoint("CENTER", b.q, "CENTER", 0, 0); b.q:Hide()
    b:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(s.nome, 1, .82, 0)
      if s.b then local tp = P.tipo(s.b); if tp then GameTooltip:AddLine(tp, .8, .7, 1) end; for _, x in ipairs(P.dicas(s.b)) do GameTooltip:AddLine(x, 1, 1, 1, 1) end; P.dicaLoot(GameTooltip, s.b); GameTooltip:AddLine(TR"Clique para ver o caminho até aqui.", .37, .82, .81) end; GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(s) if s.vai then m:Andar(s.vai) elseif s.b and m.clicou then m.clicou(s.b) end end)
    return b
  end
  local function poe(self, i, p, nome, num, c, b, sel)
    local q = pino(i); local x, y = pos(p)
    x, y = math.max(15, math.min(self.w - 15, x)), math.max(15 - self.h, math.min(self.d and #self.d.a > 1 and -40 or -15, y))
    -- pinos vizinhos não se cobrem: procura o lugar livre mais perto
    local function livre(a, c) if a < 15 or a > self.w - 15 or c > -15 or c < 15 - self.h then return end; for j = 1, i - 1 do local z = pinos[j]; if z:IsShown() and (z.x - a) ^ 2 + (z.y - c) ^ 2 < ((z.peq or b and b.f) and 20 or 25) ^ 2 then return end end; return true end
    if not livre(x, y) then local ok; for raio = 4, 60, 4 do for g = 0, 15 do local a, c = x + raio * math.cos(g * math.pi / 8), y + raio * math.sin(g * math.pi / 8); if livre(a, c) then x, y, ok = a, c, true; break end end; if ok then break end end end
    q.x, q.y, q.b, q.nome, q.vai, q.peq = x, y, b, nome, nil, b and b.f; q.s:Hide(); q.q:Hide(); q:ClearAllPoints(); q:SetPoint("CENTER", corpo, "TOPLEFT", x, y)
    local tam = sel and 27 or b and b.f and 15 or 22; q.a:SetWidth(tam); q.a:SetHeight(tam); q.c:SetWidth(tam - 4); q.c:SetHeight(tam - 4)
    if sel then q.a:SetVertexColor(1, 1, 1, 1) else q.a:SetVertexColor(.06, .04, .02, 1) end
    q.c:SetVertexColor(c[1], c[2], c[3], 1); q.t:SetText(num); q:Show(); return q
  end
  function m:Pinta()
    for _, q in ipairs(pinos) do q:Hide() end
    for i = 1, np do pts[i].p:Hide(); pts[i].s:Hide() end; np = 0; self.vivos = {}
    local d = self.d; if not d then return end
    local a = d.a[self.andar]; self:Fundo(a.g, a.n, a.i)
    local n = 0
    if d.en1.a == self.andar then n = 1; poe(self, 1, d.en1[1], TR"Entrada", "", K.bom or { .2, .8, .45 }) end
    -- o caminho completo fica ao fundo, em outra cor e transparente; o trecho escolhido vai por cima
    if not D.db.cfg.soTrecho then for k = 1, d.nrota do local b = d.ordem[k]; if b ~= self.b then for _, s in ipairs(b.rt) do if s.a == self.andar then larga(s, 5, function(x, y) ponto(x, y, 5, FUNDO, .42) end) end end end end end
    if self.b and self.b.rt then
      local base = 0
      for i, s in ipairs(self.b.rt) do
        local ini = base
        if s.a == self.andar then base = ini + larga(s, 4, function(x, y, q) local p = ponto(x, y, 6, AGUA, 1, true); p.q = ini + q; self.vivos[#self.vivos + 1] = p end) else base = ini + larga(s, 1e9, function() end) end
      end
      self.total = base
      for i, s in ipairs(self.b.rt) do
        local z = self.b.rt[i + 1]; if s.a == self.andar and z and z.a ~= s.a then n = n + 1; local nm = P.andar(d, z.a); local q = poe(self, n, s[#s], TR"Segue em: " .. nm, "", { .05, .42, .5 }); q.vai = z.a; q.s:Show(); q.l:SetText(nm); q.q:SetWidth(q.l:GetStringWidth() + 14); q.q:ClearAllPoints(); if q.x > self.w * .75 then q.q:SetPoint("RIGHT", q, "LEFT", -1, 0) else q.q:SetPoint("LEFT", q, "RIGHT", 1, 0) end; q.q:Show() end
      end
    end
    for _, b in ipairs(d.ordem) do
      local u = b.rt and b.rt[#b.rt]
      if u and u.a == self.andar and (not b.junto or b == self.b) then
        local foi = P.morto(b); n = n + 1
        poe(self, n, u[#u], b.n .. (foi and TR" (morto)" or ""), b.num or "", b == self.b and { .78, .13, .10 } or foi and { .32, .32, .32 } or b.f and { .42, .28, .62 } or { .55, .36, .08 }, b, b == self.b)
      end
    end
    self:Luz()
    if self.andou then self:andou() end
  end
  -- acende o que já foi andado; o que falta fica mais claro atrás
  function m:Luz()
    local q = self.q
    for _, p in ipairs(self.vivos or {}) do local foi = not q or p.q <= q; p.p:SetVertexColor(AGUA[1], AGUA[2], AGUA[3], foi and 1 or .32) end
    if not q then anda:Hide(); miolo:Hide() end
  end
  -- onde está a bolinha: andar, x, y e direção
  local function em(b, q)
    for _, s in ipairs(b.rt) do
      for i = 2, #s do local x0, y0 = pos(s[i - 1]); local x1, y1 = pos(s[i]); local L = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
        if q <= L then return s.a, x0 + (x1 - x0) * q / (L > 0 and L or 1), y0 + (y1 - y0) * q / (L > 0 and L or 1) end; q = q - L end
    end
    local s = b.rt[#b.rt]; return s.a, pos(s[#s])
  end
  function m:Mostra(d, b, andar)
    self.d, self.b, self.q, self.fila = d, b, nil, nil; onda:Hide()
    local r = b and b.rt; self.andar = andar or r and r[#r].a or d.en1.a; self:Pinta()
  end
  function m:Andar(k) self.q = nil; self.andar = k; self:Pinta() end
  function m:Ir(d, b)
    self:Mostra(d, b); if not b.rt then return end
    self.q, self.andar = 0, b.rt[1].a; self:Pinta(); self.q = self.total < 3 and self.total or 0; self.vel = math.max(70, self.total / 7); self.parado = nil; self:Luz()
  end
  function m:Para() self.fila = nil; if self.q then self.q = nil; local r = self.b.rt; self.andar = r[#r].a; self:Pinta() end end
  function m:Tudo(d, b) self:Ir(d, b or d.ordem[1]); self.fila = true end
  local t0, tj = 0, 0
  corpo:SetScript("OnUpdate", function(_, dt)
    t0 = t0 + dt; tj = tj + dt
    if m.q and m.b and m.b.rt then
      if m.parado then m.parado = m.parado - dt; if m.parado <= 0 then m.parado = nil
          local z = m.fila and m.d.ordem[m.b.o + 1]; if z and z.o <= m.d.nrota then m:Ir(m.d, z); m.fila = true; if m.trocou then m.trocou(z) end else m.fila, m.q = nil, nil; m:Luz(); if m.andou then m:andou() end end end
      else
        m.q = m.q + m.vel * dt
        local a = em(m.b, m.q); if a ~= m.andar then m.andar = a; m:Pinta() end
        if m.q >= m.total then m.q = m.total; m.parado = m.fila and 1.1 or .9 end
        m:Luz()
      end
      if m.q then local _, x, y = em(m.b, m.q); anda:SetPoint("CENTER", corpo, "TOPLEFT", x, y); miolo:SetPoint("CENTER", corpo, "TOPLEFT", x, y); local k = 40 + 8 * math.sin(t0 * 7); anda:SetWidth(k); anda:SetHeight(k); anda:Show(); miolo:Show() end
    end
    -- o boss escolhido pulsa quando a bolinha chega
    local r = m.b and m.b.rt; local u = r and r[#r]
    if u and u.a == m.andar and (not m.q or m.parado) then local x, y = pos(u[#u]); local k = (t0 * .8) % 1; onda:SetPoint("CENTER", corpo, "TOPLEFT", x, y); onda:SetWidth(30 + 46 * k); onda:SetHeight(30 + 46 * k); onda:SetAlpha(1 - k); onda:Show() else onda:Hide() end
    if tj > .15 then tj = 0; m:Eu() end
  end)
  -- "tu está aqui": só nas dungeons em que o jogo tem mapa próprio (as de Wrath)
  local function seta(x, y)
    local g = (GetPlayerFacing and GetPlayerFacing() or 0) + math.pi * .75; local s, c = math.sin(g) * .7071, math.cos(g) * .7071
    eu:SetTexCoord(.5 - s, .5 + c, .5 + c, .5 + s, .5 - c, .5 - s, .5 + s, .5 - c)
    eu:SetPoint("CENTER", corpo, "TOPLEFT", pos({ x, y })); eu:Show()
  end
  function m:Lugar(x, y) return pos({ x, y }) end
  function m:Eu()
    halo:Hide(); if self.aoEu then self:aoEu() end
    if self.regiao then -- mapa de região: só se o jogador está nela
      if not GetMapInfo or WorldMapFrame and WorldMapFrame:IsShown() then return eu:Hide() end
      SetMapToCurrentZone(); local x, y = GetPlayerMapPosition("player")
      local v = self.vista or { 0, 0, 1 }
      if GetMapInfo() == self.regiao and (x or 0) + (y or 0) > 0 and x > v[1] and x < v[1] + v[3] and y > v[2] and y < v[2] + v[3] then seta(x, y) else eu:Hide() end
      return
    end
    local d, a = self.d, self.d and self.d.a[self.andar]
    if P.calcula(d) then -- o jogo não diz: posição calculada (Posicao.lua)
      local k, x, y, raio, c, quase = P.pos(d); if not k or c < .4 and not quase then return eu:Hide() end
      eu:SetAlpha(quase and .5 or 1)
      if k ~= self.andar then if not self.q and self.segue and self.noAndar ~= k then self.noAndar = k; self:Andar(k) end; if k ~= self.andar then return eu:Hide() end end
      self.noAndar = k; seta(x, y)
      -- o círculo é o tamanho da dúvida
      local w = raio * 2.4 * iw; if w > 30 then halo:SetWidth(w); halo:SetHeight(w); halo:ClearAllPoints(); halo:SetPoint("CENTER", corpo, "TOPLEFT", pos({ x, y })); halo:Show() end
      return
    end
    if not a or not a.g or P.dentro ~= d or not GetPlayerMapPosition or WorldMapFrame and WorldMapFrame:IsShown() then return eu:Hide() end
    SetMapToCurrentZone(); local x, y = GetPlayerMapPosition("player"); local n = GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
    if (x or 0) == 0 and (y or 0) == 0 then return eu:Hide() end
    if #d.a > 1 and n ~= a.n then
      if not self.q and self.segue and self.noAndar ~= n then for k, z in ipairs(d.a) do if z.n == n then self.noAndar = n; self:Andar(k) end end end
      return eu:Hide()
    end
    self.noAndar = n
    seta(x, y)
  end
  m.corpo = corpo; return m
end

-- mapa com os controles embaixo: serve para a tela e para a janela do M
-- tx: caixa de outro lugar para o texto do boss; sem ela, o texto fica embaixo
function P.painel(pai, w, mw, tx)
  local q = CreateFrame("Frame", nil, pai); q:SetWidth(w)
  local mh = fl(mw / 1.5); local m = P.mapa(q, mw, mh); m:SetPoint("TOP", q, "TOP", 0, 0); q.m = m; m.segue = true
  q.and_ = {}
  local y = -mh - 5
  local function b(lw, x, t, fn, dica, est) local z = T.botao(q, lw, 24, t, fn, est); z:SetPoint("TOPLEFT", q, "TOPLEFT", x, y); z.dica = dica; return z end
  -- lugar no caminho obrigatório; num opcional, "Anterior" volta ao obrigatório de onde ele sai
  function q.onde(volta) local z = m.b; if not z then return 0 end; if z.o <= m.d.nrota then return z.o end; return (z.base and z.base.o or 0) + (volta and 1 or 0) end
  local function passo(k) local z = m.d.ordem[q.onde(k < 0) + k]; if z and z.o <= m.d.nrota then q.escolhe(z) end end
  q.ant = b(74, 0, TR"Anterior", function() passo(-1) end, TR"Volta um boss no caminho.")
  q.ver = b(104, 78, TR"Ver caminho", function() if m.q then m:Para() else q.escolhe(m.b and m.b.rt and m.b or m.d.ordem[1]) end end, TR"A luz anda do ponto anterior até o boss escolhido.", "cheio")
  q.pro = b(74, 186, TR"Próximo", function() passo(1) end, TR"Vai para o próximo boss e mostra o caminho.")
  q.tud = b(132, 264, TR"Passear por todos", function() q.sel(m.d.ordem[1]); m:Tudo(m.d) end, TR"Mostra tudo, boss por boss, da entrada até o fim.")
  q.int = b(132, 400, TR"Mostrar rota inteira", function() D.db.cfg.soTrecho = not D.db.cfg.soTrecho or nil; q.int:Liga(not D.db.cfg.soTrecho); m:Pinta() end, TR"Deixa o caminho completo ao fundo, mais transparente.")
  q.rec = b(tx and w - 536 or 112, 536, TR"Limpar mortos", function(z)
    if not z.certo then z.certo = true; z:Texto(TR"Confirmar") else z.certo = nil; z:Texto(TR"Limpar mortos"); P.zera(m.d); q.escolhe(m.d.ordem[1]) end end, TR"Apaga os bosses mortos desta visita.")
  q.rec:SetScript("OnHide", function(z) z.certo = nil; z:Texto(TR"Limpar mortos") end); q.int:Liga(not D.db.cfg.soTrecho)
  -- legenda
  local lg = T.quadro(m, 10, 20, K.fundo, K.linha2, 7); lg:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", 8, 8); lg:SetFrameLevel(m:GetFrameLevel() + 8); local lx = 8
  for _, c in ipairs({ { K.bom or { .2, .8, .45 }, TR"entrada" }, { { .55, .36, .08 }, "boss" }, { { .42, .28, .62 }, TR"opcional" }, { { .32, .32, .32 }, TR"morto" } }) do
    local p = T.img(lg, "ponto", 11, c[1]); p:SetPoint("LEFT", lg, "LEFT", lx, 0); local t = T.texto(lg, 11, K.txt); t:SetPoint("LEFT", lg, "LEFT", lx + 14, 0); t:SetText(c[2]); lx = lx + 14 + t:GetStringWidth() + 12
  end
  lg:SetWidth(lx - 2)
  -- posição calculada: diz como está e deixa apontar no mapa
  local ps = T.quadro(m, 10, 24, K.fundo, K.linha2, 7); ps:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -8, 8); ps:SetFrameLevel(m:GetFrameLevel() + 8); ps:Hide()
  ps.t = T.texto(ps, 11, K.txt); ps.t:SetPoint("LEFT", ps, "LEFT", 8, 0)
  local pega = CreateFrame("Button", nil, m); pega:SetAllPoints(m); pega:SetFrameLevel(m:GetFrameLevel() + 7); pega:Hide()
  ps.b = T.botao(ps, 84, 20, TR"Estou aqui", function() if pega:IsShown() then pega:Hide() else m:Para(); pega:Show() end; m:Eu() end); ps.b:SetPoint("RIGHT", ps, "RIGHT", -2, 0); ps.b.dica = TR"Se a seta estiver no lugar errado: clique aqui e depois no ponto do mapa em que tu está."
  pega:SetScript("OnClick", function(z) local x, y = GetCursorPosition(); local e = z:GetEffectiveScale(); x, y = (x / e - m:GetLeft() - 3) / (m.w - 6), (m:GetTop() - y / e - 3) / (m.h - 6); if P.aqui(m.d, m.andar, x, y) then z:Hide() else D.msg(TR"Clique em cima do chão da dungeon.") end; m:Eu() end)
  pega:SetScript("OnHide", function(z) z:Hide() end)
  local CANTO = { { "BOTTOMRIGHT", -8, 8 }, { "TOPRIGHT", -8, -36 }, { "TOPLEFT", 8, -36 } }
  function m:aoEu()
    if not P.calcula(self.d) or not P.dentro or P.dentro.m ~= self.d.m then pega:Hide(); return ps:Hide() end
    local k, _, _, _, c, quase = P.pos(self.d); local o = P.outraAla(self.d)
    local t = pega:IsShown() and TR"Clique no mapa, onde tu está" or o and TR"Tu está em " .. o.n or k and c >= .4 and TR"Tua posição (calculada)" or k and quase and (P.X.lugar and TR"Aproximado: " .. P.X.lugar or TR"Posição aproximada: ande um pouco") or TR"Procurando onde tu está: ande um pouco"
    if ps.e ~= t then ps.e = t; ps.t:SetText(t); ps:SetWidth(ps.t:GetStringWidth() + 102) end; ps.b:Liga(pega:IsShown() and true or false)
    -- vai para o canto que não cobre a entrada nem os bosses
    local lw, melhor, mq = ps:GetWidth(), nil, 1e9
    for i, c2 in ipairs(CANTO) do
      local x0 = c2[2] > 0 and 8 or self.w - 8 - lw; local y0 = c2[1]:find("TOP") and -c2[3] or self.h - 32; if c2[1]:find("TOP") then y0 = -c2[3] end
      local n = i * .1; for _, z in ipairs(self.pinos) do if z:IsShown() and z.x > x0 - 14 and z.x < x0 + lw + 14 and -z.y > y0 - 14 and -z.y < y0 + 38 then n = n + 1 end end
      if n < mq then melhor, mq = c2, n end
    end
    if ps.c ~= melhor then ps.c = melhor; ps:ClearAllPoints(); ps:SetPoint(melhor[1], m, melhor[1], melhor[2], melhor[3]) end
    ps:Show()
  end
  local cx = tx or q
  q.tit = T.texto(cx, 15, K.acento, "LEFT", tx and tx:GetWidth() - 20 or w - 250); q.tit:SetPoint("TOPLEFT", cx, "TOPLEFT", tx and 11 or 0, tx and -10 or y - 33)
  q.txt = T.texto(cx, 12, K.txt, "LEFT", tx and tx:GetWidth() - 20 or w); q.txt:SetPoint("TOPLEFT", cx, "TOPLEFT", tx and 11 or 0, tx and -30 or y - 53)
  q.ms = {}
  for i = 1, 8 do local z = CreateFrame("Button", nil, cx); z:SetWidth(20); z:SetHeight(20); z.ic = T.icone(z, 20); z.ic:SetPoint("CENTER", z, "CENTER", 0, 0); if tx then z:SetPoint("BOTTOMLEFT", tx, "BOTTOMLEFT", 13 + (i - 1) * 31, 12) else z:SetPoint("TOPRIGHT", q, "TOPRIGHT", -4 - (i - 1) * 30, y - 31) end; q.ms[i] = z
    z:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetHyperlink("spell:" .. s.sp); GameTooltip:Show() end); z:SetScript("OnLeave", function() GameTooltip:Hide() end) end
  function q.sel(z)
    q.b = z; q.tit:SetText((z.num and z.num .. ". " or "") .. z.n .. (P.tipo(z) and "  " .. H.mudo .. P.tipo(z) .. "|r" or "") .. (P.morto(z) and H.mudo .. TR"  morto|r" or ""))
    if tx then q.txt:SetPoint("TOPLEFT", cx, "TOPLEFT", 11, -14 - math.max(14, math.ceil(q.tit:GetStringWidth() / (tx:GetWidth() - 20)) * 16)) end
    local o = P.dicas(z); if not z.rt then o[#o + 1] = H.mudo .. TR"Sem lugar fixo no mapa.|r" end
    q.txt:SetText("•  " .. table.concat(o, "\n•  "))
    local n = 0; for _, s in ipairs(z.s) do local _, _, ic = GetSpellInfo(s); if ic and n < (tx and 6 or 8) then n = n + 1; q.ms[n].sp = s; q.ms[n].ic:SetTexture(ic); q.ms[n]:Show() end end
    for i = n + 1, 8 do q.ms[i]:Hide() end
    if q.mudou then q.mudou(z) end
  end
  function q.escolhe(z) q.sel(z); if z.rt then m:Ir(m.d, z) else m:Para(); m.b = nil; m:Pinta() end end
  m.clicou = q.escolhe; m.trocou = q.sel
  function m:andou()
    q.ver:Texto(self.q and TR"Parar" or TR"Ver caminho"); q.ant:Pode(q.onde(true) > 1); q.pro:Pode(q.onde() < self.d.nrota); local ax = 8
    for i = 1, math.max(#q.and_, #self.d.a) do
      local z, a = q.and_[i], self.d.a[i]
      if not z then z = T.botao(m, 60, 20, "", function() m:Andar(i) end); z:SetFrameLevel(m:GetFrameLevel() + 8); q.and_[i] = z end
      if a and #self.d.a > 1 then z:ClearAllPoints(); z:Texto(P.andar(self.d, i)); z:SetWidth(z.t:GetStringWidth() + 20); z:SetPoint("TOPLEFT", m, "TOPLEFT", ax, -8); ax = ax + z:GetWidth() + 4; z:Liga(i == self.andar); z:Show() else z:Hide() end
    end
  end
  function q.Abre(d, b, anda)
    b = b or P.proximo(d) or d.ordem[1]; q.int:Liga(not D.db.cfg.soTrecho); q.sel(b)
    if anda and b.rt then m:Ir(d, b) else m:Mostra(d, b.rt and b or nil) end
  end
  return q
end

-- ===== tela =====
local v = { aba = "mapa", raid = false }
local LARG, CAIXA = 207, 190
local ABAS = { { "mapa", TR"Mapa" }, { "loot", TR"Loot" }, { "quests", TR"Quests" }, { "ir", TR"Como chegar" } }
local ECOR, ETXT = { H.bom, "|cffffd100", H.txt, H.ruim, H.mudo, H.mudo }, { TR"Feita|r", TR"No log|r", TR"Pode pegar|r", TR"Falta outra antes|r", TR"Nível baixo|r", TR"conferindo...|r" }
local EST = setmetatable({}, { __index = function(_, k) return ECOR[k] .. D.L(ETXT[k]) end })
local function lado(d) local o = {}; if v.aba == "loot" then o[1] = { tudo = true } end
  for k, b in ipairs(d.ordem) do if k == d.nrota + 1 then o[#o + 1] = { titulo = TR"Raros e opcionais" } end; o[#o + 1] = { b = b } end
  return o
end
local function resumo(d)
  local a, n, g = 0, 0, {}
  for _, q in ipairs(P.quests(d)) do
    -- raid: caminhos de escolha (um anel entre vários) e versões de 10 e 25 da mesma quest contam uma vez só
    local k = d.rd and (q.nome:match("^Path of") or q.nome:match(" No More$") or q.nome:match("^%a+'s (%a+)$")) or d.rd and q.nome or q.id
    if g[k] == nil then n = n + 1; g[k] = false end; if P.estado(q) == 1 then g[k] = true end
  end
  for _, x in pairs(g) do if not x then a = a + 1 end end
  return a, n
end
local function linhas()
  local o, her, nv, t = {}, {}, UnitLevel("player") or 1, (v.busca.e:GetText() or ""):lower()
  local function bate(d) if d.n:lower():find(t, 1, true) then return true end; for _, b in ipairs(d.b) do if b.n:lower():find(t, 1, true) then return true, b.n end end end
  local rs = {}
  for _, d in ipairs(D.dg) do
    local raid = d.rd and true or false; local s = v.filtro == 0 and P.serve(d, nv); local ok, qual; if t ~= "" then ok, qual = bate(d); s = 1 else ok = raid == v.raid and (s or v.filtro == d.e or v.filtro == 4) end
    if ok then local a, n = resumo(d); table.insert(t ~= "" and raid and rs or s == 2 and her or o, { d = d, qual = qual, falta = a, nq = n, nome = d.n, perto = math.abs((d.lo + d.hi) / 2 - nv) }) end
  end
  if t == "" and v.filtro == 0 then for k, x in ipairs(o) do x.k = k end; table.sort(o, function(a, b) if a.perto ~= b.perto then return a.perto < b.perto end; return a.k < b.k end) end
  -- quem bate pelo nome vem antes de quem bate por um boss
  if t ~= "" then for _, l in ipairs({ o, rs }) do local a, c = {}, {}; for _, x in ipairs(l) do table.insert(x.qual and c or a, x) end; for i, x in ipairs(a) do l[i] = x end; for i, x in ipairs(c) do l[#a + i] = x end end end
  if #her > 0 then o[#o + 1] = { titulo = TR"Heroic no nível 70" }; for _, x in ipairs(her) do o[#o + 1] = x end end
  -- a busca procura nas duas
  if #rs > 0 then o[#o + 1] = { titulo = "Raids" }; for _, x in ipairs(rs) do o[#o + 1] = x end end
  return o
end
local function pintaLista()
  local livre = v.busca.e:GetText() == ""; for i, b in pairs(v.fb) do b:Liga(i == v.filtro and livre) end
  v.bd:Liga(not v.raid and livre); v.br:Liga(v.raid and livre)
  local l, q = linhas(), 0; for _, x in ipairs(l) do if x.d then q = q + 1 end end; v.lista:Dados(l, true); v.res:SetText(q .. (not livre and (q == 1 and TR" resultado" or TR" resultados") or v.raid and (q == 1 and " raid" or " raids") or q == 1 and " dungeon" or " dungeons") .. (v.filtro == 0 and v.busca.e:GetText() == "" and TR" para o teu nível" or ""))
end
-- na dica da peça: de quem cai, o ganho e a que ela substitui
function v.linhaUp(tt, u, b, dif)
  tt:AddLine(b.quest and TR"Recompensa da quest: " .. b.quest.nome or TR"Cai de: " .. b.n .. (dif and not b.quest and #P.difs(v.d) > 1 and " (" .. dif .. ")" or ""), 1, 1, 1); if not u then return end
  tt:AddLine(TR"Melhora a tua build: " .. D.M.pct(u, v.co) .. (u.req > (UnitLevel("player") or 1) and ", " .. TR"no nível " .. u.req or ""), .37, .82, .51)
  tt:AddLine(u.sai and TR"No lugar de: " .. u.sai.nome or TR"Hoje este lugar está vazio", .37, .82, .81)
end
local W_LOOT, pintaLoot = 640, nil
-- tipo da peça: lugar e material, ou lugar e arma
local PANO, ARMA = { "Cloth", "Leather", "Mail", "Plate" }, { [0] = "Axe", "Axe", "Bow", "Gun", "Mace", "Mace", "Polearm", "Sword", "Sword", [10] = "Staff", [13] = "Fist Weapon", [15] = "Dagger", [16] = "Thrown", [18] = "Crossbow", [19] = "Wand", [20] = "Fishing Pole" }
function P.tipoItem(x)
  local p, l = D.M.peca(x.id), P.lugar(x.s); local t = p and (p.cl == 2 and ARMA[p.sub] or p.cl == 4 and x.s ~= 16 and PANO[p.sub]) or nil
  if l == "" then local _, _, _, _, _, tipo, sub = GetItemInfo(x.id); return sub and sub ~= "" and sub or tipo or "" end
  return t and t ~= l and l .. "  " .. H.mudo .. t .. "|r" or l
end
-- mouse no boss: primeiro o que melhora a build em uso, com o ganho; depois o resto do que ele dropa nesta dificuldade
local CABE = 12 -- linhas de item: mais que isso não cabe na tela
function P.dicaLoot(tt, b)
  local d = b.dg; local k = D.J:IsShown() and v.d == d and v.dif or P.dentro == d and P.dif or nil
  local ve, bu, c = D.M.olha(); local bom, resto = {}, {}
  for _, x in ipairs(P.loot(b)) do if not k or #P.difs(d) < 2 or tem(x.m, k) then
    local u = bu and b.f ~= "e" and ve(x.id) or nil
    if u then bom[#bom + 1] = { x = x, u = u } else resto[#resto + 1] = { x = x } end
  end end
  if #bom + #resto == 0 then return end
  -- todas as dificuldades juntas: nome repetido fica só na versão melhor, e a linha diz onde cai
  local difs = P.difs(d); local varias = not k and #difs > 1; local onde = ""
  for _, x in ipairs(difs) do if #difs > 1 and x[1] == k then onde = " (" .. x[2] .. ")" end end; if varias then onde = TR" (todas as dificuldades)" end
  table.sort(bom, function(p, q) if p.u.g ~= q.u.g then return p.u.g > q.u.g end; return p.x.k < q.x.k end)
  table.sort(resto, function(p, q) local a, e = P.lugar(p.x.s) ~= "", P.lugar(q.x.s) ~= ""; if a ~= e then return a end; if p.x.q ~= q.x.q then return p.x.q > q.x.q end; return p.x.k < q.x.k end)
  if varias then
    local vi = {}; local function unico(l) local o = {}; for _, z in ipairs(l) do if not vi[z.x.nome] then vi[z.x.nome] = true; o[#o + 1] = z end end; return o end
    bom = unico(bom); resto = unico(resto)
  end
  local n, nv = 0, UnitLevel("player") or 1
  local function linhas(l)
    for _, z in ipairs(l) do if n >= CABE then return end; n = n + 1
      local x, cor = z.x, ITEM_QUALITY_COLORS[z.x.q]
      tt:AddDoubleLine("|T" .. D.icone(x.id) .. ":16|t " .. T.raro(cor and cor.hex or "|cffffffff") .. x.nome .. "|r", (z.u and H.bom .. D.M.pct(z.u, c) .. "|r" .. (z.u.req > nv and H.mudo .. "  " .. TR"no nível " .. z.u.req .. "|r" or "") or P.tipoItem(x)) .. (varias and H.mudo .. "  " .. P.ondeCai(d, x.m) .. "|r" or ""), 1, 1, 1, .77, .79, .78)
    end
  end
  tt:AddLine(" ")
  if bu and bu.sem then tt:AddLine(TR"Sem talentos: conta pela build mais comum da classe.", .77, .79, .78) end
  if #bom > 0 then tt:AddLine(TR"Melhora a tua build" .. onde .. ":", .37, .82, .51); linhas(bom) elseif bu then tt:AddLine(TR"Nada aqui melhora a tua build.", .77, .79, .78) end
  if #resto > 0 and n < CABE then tt:AddLine((#bom > 0 and TR"Também dropa" or TR"Dropa") .. onde .. ":", 1, .82, 0); linhas(resto) end
  local falta = #bom + #resto - n; if falta > 0 then tt:AddLine(TR"e mais " .. falta .. TR" em Loot e quests.", .77, .79, .78) end
  tt:AddLine(" ")
end
-- o que cada boss tem de melhor para a build em uso, na dificuldade escolhida
local function melhoras()
  local ve, b, c = D.M.olha(); v.ve, v.bu, v.co, v.up = ve, b, c, {}; if not b then return end
  for _, z in ipairs(v.d.b) do if z.f ~= "e" then for _, x in ipairs(P.loot(z)) do if not v.dif or tem(x.m, v.dif) then local r = ve(x.id); if r and (not v.up[z] or r.g > v.up[z].g) then v.up[z] = r end end end end end
end
function pintaLoot()
  local d, b, o = v.d, v.pn.b, {}
  local l = P.difs(d); local certo; for _, x in ipairs(l) do if x[1] == v.dif then certo = true end end; if not certo then v.dif = nil end
  melhoras(); local nl = 0
  for _, z in ipairs(v.tudo and d.ordem or { b }) do for _, x in ipairs(P.loot(z)) do nl = nl + 1; if not v.dif or tem(x.m, v.dif) then x.p = nil; if D.r then x.p = D.preco(x.id) end; x.b, x.up = z, z.f ~= "e" and v.ve(x.id) or nil; o[#o + 1] = x end end end
  if v.tudo then for _, q in ipairs(P.quests(d)) do if P.estado(q) ~= 1 then local z; for _, id in ipairs(q.premio) do
    local c, s, n = (D.dgItem[id] or "1,0,?"):match("^(%d+),(%d+),(.*)$"); z = z or { n = "Quest: " .. q.nome, quest = q }
    nl = nl + 1; o[#o + 1] = { id = id, q = tonumber(c), s = tonumber(s), nome = n, m = 1, b = z, up = v.ve(id), p = D.r and D.preco(id) or nil }
  end end end end
  -- botões de dificuldade, da direita para a esquerda
  local xx, n = 12, #l > 1 and nl > 0 and #l + 1 or 0
  for i = math.max(n, #v.db), 1, -1 do
    local z = v.db[i]; if not z then z = T.botao(v.qloot, 60, 24, "", function(s) v.dif = s.k; v.loot.ini = 1; pintaLoot(); v.esq:Mostra() end); v.db[i] = z end
    if i > n then z:Hide() else local x = l[i - 1]; z.k = x and x[1] or nil; z:Texto(x and x[2] or TR"Todas"); z:SetWidth(math.max(44, z.t:GetStringWidth() + 22)); z:ClearAllPoints(); z:SetPoint("TOPRIGHT", v.qloot, "TOPRIGHT", -xx, -10); xx = xx + z:GetWidth() + 5; z:Liga(v.dif == z.k); z:Show() end
  end
  v.loot.vazio:SetText(nl == 0 and TR"Sem loot anotado para este boss." or TR"Sem itens anotados para este boss nesta dificuldade.")
  v.lt:SetWidth(W_LOOT - xx - 20); v.lt:SetText(v.tudo and TR"Todos os itens" or b.n); v.loot:Dados(o, true); v.ls:SetText((v.bu and TR"Melhora: ganho para a tua build, " .. v.bu.nomes[v.bu.k] .. ".  " or "") .. TR"Botão direito: ver na AH.")
end
local function pintaQuests()
  local o = {}
  local function junta(q, n, vi)
    if vi[q.id] then return end; vi[q.id] = true
    local z = { q = q, n = n, e = P.estado(q), ups = {} }; o[#o + 1] = z
    for i, id in ipairs(q.premio) do local r = z.e ~= 1 and v.ve(id) or nil; z.ups[i] = r or false; if r and (not z.up or r.g > z.up.g) then z.up = r end end
    if v.qa == q.id or n > 0 then for _, a in ipairs(q.antes) do local z = P.quest(a); if z and P.minha(z) and n < 12 then junta(z, n + 1, vi) end end end
  end
  for _, q in ipairs(P.quests(v.d)) do junta(q, 0, {}) end
  v.quests:Dados(o, true)
  local a, n = resumo(v.d); v.qt:SetText(n == 0 and TR"Nenhuma quest para a tua facção." or TR"Faltam " .. a .. TR" de " .. n)
end
local function zona(nome, area, x, y, txt)
  local z = D.dgZona[area]; v.zt:SetText(nome); v.zs:SetText(txt); v.zs:ClearAllPoints(); v.zs:SetPoint("TOPLEFT", v.cx.ir, "TOPLEFT", v.zx, -8 - math.ceil(v.zt:GetStringWidth() / v.zw) * 17)
  v.alvo = { z = z and z[2], x = x, y = y, n = nome }
  if v.tom then if TomTom and TomTom.AddZWaypoint and z then v.tom:Show() else v.tom:Hide() end end
  for i = 1, 3 do v.zp[i]:Hide() end
  if z then local k = v.longe and 1 or .5; v.zm.vista = { math.max(0, math.min(1 - k, x - k / 2)), math.max(0, math.min(1 - k, y - k / 2)), k }
    v.zm:Zona(z[1], z[1] == "Dalaran" and 1 or 0); v.zm.regiao = z[1]; v.zm.corpo:Show() else v.zm.corpo:Hide() end
  return z
end
local function marca(i, x, y, dica) local p = v.zp[i]; p:ClearAllPoints(); local k = v.zm.vista or { 0, 0, 1 }; if x < k[1] or x > k[1] + k[3] or y < k[2] or y > k[2] + k[3] then return p:Hide() end; x, y = (x - k[1]) / k[3], (y - k[2]) / k[3]; p:SetPoint("CENTER", v.zm, "TOPLEFT", 3 + x * (v.zm.w - 6), -3 - y * (v.zm.h - 6)); p.dica = dica; p.n:SetText(dica); p.cx:SetWidth(p.n:GetStringWidth() + 16); p.cx:ClearAllPoints()
  if x > .75 then p.cx:SetPoint("RIGHT", p, "LEFT", 4, 0) else p.cx:SetPoint("LEFT", p, "RIGHT", -4, 0) end; p:Show() end
local function pintaIr()
  local d = v.d; local e = d.ent[1]
  if v.qz then local q = v.qz; zona(q.nome, q.area, q.x, q.y, (q.quem ~= "" and TR"Quem dá: " .. q.quem .. "  ·  " or "") .. q.zona .. fmt(" %.0f, %.0f", q.x * 100, q.y * 100)); marca(1, q.x, q.y, q.quem ~= "" and q.quem or q.nome); v.zp[1].cx:Show()
  else
    zona(TR"Entrada de " .. d.n, e[4], e[2], e[3], e[1] .. fmt(" %.0f, %.0f", e[2] * 100, e[3] * 100) .. (#d.ent > 1 and not d.rd and TR"  ·  tem " .. #d.ent .. TR" entradas" or "") .. (d.ch and "\n" .. bil(d.ch) or ""))
    for i, x in ipairs(d.ent) do if i <= (d.rd and 1 or 3) and x[4] == e[4] then marca(i, x[2], x[3], d.n); local a, c = v.zp[i], v.zp[1]; if i > 1 and math.abs(x[3] - e[3]) / v.zm.vista[3] * v.zm.h < 26 then a.cx:Hide() else a.cx:Show() end end end
  end
end
local function aba(k)
  v.aba = k or v.aba
  for n, x in pairs(v.cx) do if n == v.aba then x:Show() else x:Hide() end; v.ab[n]:Liga(n == v.aba) end
  if v.aba == "loot" then pintaLoot() else melhoras() end
  if v.aba == "loot" then elseif v.aba == "quests" then pedirQuests(); pintaQuests() elseif v.aba == "ir" then pintaIr() end
  if v.aba ~= "mapa" then v.pn.m:Para() end
  if v.aba == "mapa" or v.aba == "loot" then v.ce:Show(); v.cb:Show() else v.ce:Hide(); v.cb:Hide() end
  v.esq:Dados(lado(v.d), true)
end
local function abre(d, b, anda)
  local novo = v.d ~= d; v.d, v.qz = d, nil; if novo then v.qa = nil; v.dif = P.dentro == d and P.dif or nil; v.quests.ini, v.loot.ini, v.esq.ini = 1, 1, 1 end; if b then v.tudo = nil elseif novo then v.tudo = true end
  v.li:Hide(); v.mf:Hide(); v.det:Show(); v.nome:SetText(d.n); v.nv:SetText(TR"Nível " .. faixa(d) .. "  ·  " .. EXP[d.e] .. (d.rd and "  ·  Raid " .. P.resumoDif(d) or d.e > 1 and "  ·  Heroic " .. (d.e == 2 and 70 or 80) or ""))
  v.pn.Abre(d, b, anda); aba()
end
-- a lista tem três visões: dungeons, raids e as melhorias da build
local function visao() if v.mel then v.li:Hide(); v.mf:Show(); D.M.pinta(true) else v.mf:Hide(); v.li:Show(); pintaLista() end; D.cabeca() end
local function volta() v.pn.m:Para(); v.det:Hide(); v.d = nil; visao() end
function P.verAba(k, dif) v.dif = dif or v.dif; aba(k) end
function P.melhorias() D.abrir("dungeons"); v.pn.m:Para(); v.det:Hide(); v.d, v.mel, D.M.v.arv = nil, true, nil; visao() end
function D.dungeon(d, b, anda) D.abrir("dungeons"); v.aba = "mapa"; abre(d, b, anda) end

D.tela("dungeons", "Dungeons", "Dungeons", function(f)
  v.f, v.filtro = f, 0
  -- 1. lista
  local li = CreateFrame("Frame", nil, f); li:SetAllPoints(f); v.li, v.fb = li, {}
  local function tipo(r) v.raid = r; v.busca:Texto(""); v.lista.ini = 1; pintaLista() end
  v.bd = T.botao(li, 92, 28, "Dungeons", function() tipo(false) end); v.bd:SetPoint("TOPLEFT", li, "TOPLEFT", 0, 0); v.br = T.botao(li, 66, 28, "Raids", function() tipo(true) end); v.br:SetPoint("TOPLEFT", li, "TOPLEFT", 97, 0)
  v.mf = D.M.monta(f, f.w, f.a, function() v.mel = nil; visao() end); v.mf:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  v.bm = T.botao(li, 132, 28, TR"Onde melhorar", function() v.mel = true; D.M.v.arv = nil; visao() end, "cheio"); v.bm:SetPoint("TOPLEFT", li, "TOPLEFT", 550, 0); v.bm.dica = TR"Dungeons com peças melhores do que as tuas, para os teus talentos."
  local x = 183
  for i, a in ipairs({ { 0, TR"Meu nível", 84 }, { 1, "Vanilla", 70 }, { 2, "TBC", 54 }, { 3, "Wrath", 64 }, { 4, TR"Todas", 64 } }) do
    local b = T.botao(li, a[3], 28, a[2], function() v.filtro = a[1]; v.busca:Texto(""); v.lista.ini = 1; pintaLista() end); b:SetPoint("TOPLEFT", li, "TOPLEFT", x, 0); v.fb[a[1]] = b; x = x + a[3] + 5
  end
  v.busca = T.campo(li, 180, 28, TR"Nome ou boss"); v.busca:SetPoint("TOPRIGHT", li, "TOPRIGHT", 0, 0); v.busca.e.muda = function() if v.lista then v.lista.ini = 1; pintaLista() end end
  v.res = T.texto(li, 12, K.mudo); v.res:SetPoint("TOPLEFT", li, "TOPLEFT", 2, -37)
  local c = T.quadro(li, f.w, f.a - 56, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", li, "TOPLEFT", 0, -56)
  v.lista = T.lista(c, f.w - 16, f.a - 56 - 36, function(x) return x.titulo and 24 or 38 end, function(r)
    r.ti = T.texto(r, 12, K.acento); r.ti:SetPoint("LEFT", r, "LEFT", 8, 0); r.ic = T.icone(r, 28); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 13, K.txt, "LEFT", 250); r.n:SetHeight(14); r.q = T.texto(r, 11, K.mudo, "LEFT", 250); r.q:SetHeight(12); r.q:SetPoint("LEFT", r, "LEFT", 44, -8); r.df = T.texto(r, 12, K.mudo, "LEFT", 120); r.df:SetHeight(13); r.df:SetPoint("LEFT", r, "LEFT", 300, 0)
    r.a = {}; for i, p in ipairs({ 468, 532, 632 }) do r.a[i] = T.texto(r, 13, K.txt, "RIGHT"); r.a[i]:SetPoint("RIGHT", r, "LEFT", p, 0) end
    r.z = T.texto(r, 12, K.mudo, "LEFT", 180); r.z:SetHeight(13); r.z:SetPoint("LEFT", r, "LEFT", 658, 0)
    r.entra = function() end
  end, function(r, x)
    local d = x.d; r.ti:SetText(x.titulo or ""); r.q:SetText(x.qual and "Boss: " .. x.qual or ""); r.n:SetPoint("LEFT", r, "LEFT", 44, x.qual and 7 or 0); if not d then r.ic:Hide(); r.n:SetText(""); r.df:SetText(""); r.z:SetText(""); for i = 1, 3 do r.a[i]:SetText("") end; return end
    r.ic:Show(); r.ic:SetTexture(d.ic ~= "" and d.ic or IMG .. "cor_dungeons.tga"); r.n:SetText(d.n); r.df:SetText(P.resumoDif(d)); r.a[1]:SetText(faixa(d)); r.a[2]:SetText(#d.b)
    r.a[3]:SetText(x.nq == 0 and H.mudo .. "-|r" or x.falta == 0 and H.bom .. TR"feitas|r" or x.falta .. H.mudo .. TR" de " .. x.nq .. "|r"); r.z:SetText(d.ent[1][1])
  end, function(x) if x.d then v.aba = "mapa"; abre(x.d, nil, true) end end)
  v.lista:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -27); v.lista.vazio:SetText(TR"Nada com esse nome.")
  v.lista:Titulos("dungeons", { { TR"Nome", function(x) return x.d.n end, 1, 44, "LEFT" }, { TR"Dificuldade", function(x) return P.resumoDif(x.d) end, 1, 300, "LEFT" }, { TR"Nível", function(x) return x.d.lo * 100 + x.d.hi end, 1, 468, "RIGHT" }, { "Bosses", function(x) return #x.d.b end, -1, 532, "RIGHT" },
    { TR"Quests a fazer", function(x) return x.falta end, -1, 632, "RIGHT" }, { TR"Onde fica", function(x) return x.d.ent[1][1] end, 1, 658, "LEFT" } })
  -- 2. uma dungeon
  local det = CreateFrame("Frame", nil, f); det:SetAllPoints(f); det:Hide(); v.det, v.cx, v.ab = det, {}, {}
  local bv = T.botao(det, 70, 28, TR"Voltar", volta); bv:SetPoint("TOPLEFT", det, "TOPLEFT", 0, 0); bv.dica = TR"Volta para a lista."
  v.nome = T.texto(det, 15, K.acento); v.nome:SetPoint("TOPLEFT", det, "TOPLEFT", 80, 0); v.nv = T.texto(det, 11, K.mudo); v.nv:SetPoint("TOPLEFT", det, "TOPLEFT", 80, -17)
  local xx = 0
  for i = #ABAS, 1, -1 do local a = ABAS[i]; local lw = i == 4 and 96 or 62; local b = T.botao(det, lw, 28, TR(a[2]), function() v.qz = nil; aba(a[1]) end); b:SetPoint("TOPRIGHT", det, "TOPRIGHT", -xx, 0); xx = xx + lw + 5; v.ab[a[1]] = b end
  local ce = T.quadro(det, LARG, f.a - 36 - CAIXA - 6, K.sup, K.linha, 12); ce:SetPoint("TOPLEFT", det, "TOPLEFT", 0, -36)
  v.ce = ce; local cb = T.quadro(det, LARG, CAIXA, K.sup, K.linha, 12); cb:SetPoint("BOTTOMLEFT", det, "BOTTOMLEFT", 0, 0); v.cb = cb
  local med = T.texto(ce, 12, K.txt); med:Hide()
  local function nomeB(b) return b.n .. (P.tipo(b) and "  " .. H.mudo .. P.tipo(b) .. "|r" or "") end
  local function duas(b) med:SetText(nomeB(b)); return med:GetStringWidth() > LARG - 49 - (v.up and v.up[b] and 26 or 0) end
  v.esq = T.lista(ce, LARG - 12, f.a - 36 - CAIXA - 6 - 16, function(x) return x.titulo and 22 or x.b and duas(x.b) and 38 or 27 end, function(r)
    local i = CreateFrame("Button", nil, r); i:SetWidth(20); i:SetHeight(20); i:SetPoint("RIGHT", r, "RIGHT", -6, 0); i.ic = T.icone(i, 20); i.ic:SetPoint("CENTER", i, "CENTER", 0, 0); i:Hide(); r.up = i
    i:SetScript("OnEnter", function(s) local u = s.u; D.dicaItem(s, u.id, u.nome, nil, function(tt) v.linhaUp(tt, u, s.b) end) end); i:SetScript("OnLeave", function() GameTooltip:Hide() end); i:SetScript("OnClick", function() v.tudo = nil; v.pn.sel(i.b); v.pn.m:Mostra(v.d, i.b.rt and i.b or nil); v.loot.ini = 1; aba("loot") end)
    r.nu = T.texto(r, 12, K.acento, "RIGHT"); r.nu:SetPoint("RIGHT", r, "LEFT", 22, 0); r.n = T.texto(r, 12, K.txt, "LEFT", LARG - 48); r.n:SetHeight(13); r.n:SetPoint("LEFT", r, "LEFT", 28, 0)
    r.ti = T.texto(r, 11, K.mudo2); r.ti:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.entra = function(s) local b = s.dado.b; if b then GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(b.n, 1, .82, 0); for _, z in ipairs(P.dicas(b)) do GameTooltip:AddLine(z, 1, 1, 1, 1) end; P.dicaLoot(GameTooltip, b); GameTooltip:Show() end end
  end, function(r, x)
    local b = x.b; local u = b and v.up and v.up[b]; if u then r.up.u, r.up.b = u, b; r.up.ic:SetTexture(D.icone(u.id)); r.up:Show() else r.up:Hide() end
    r.n:SetWidth(LARG - 48 - (u and 26 or 0)); r.ti:SetText(x.titulo or ""); r.nu:SetText(b and b.num or ""); r.n:SetText(b and (P.morto(b) and H.mudo or "") .. b.n .. (P.tipo(b) and "  " .. H.mudo .. P.tipo(b) .. "|r" or "") .. (P.morto(b) and "|r" or "") or x.tudo and TR"Todos os itens" or "")
    r.n:SetHeight(b and duas(b) and 26 or 13); r:Fundo((x.tudo and v.tudo or b and v.pn.b == b and not (v.tudo and v.aba == "loot")) and K.acentof or K.nada)
  end, function(x) if x.tudo then v.tudo = true; v.loot.ini = 1; pintaLoot(); v.esq:Mostra() elseif x.b then if v.aba == "loot" then v.tudo = nil; v.loot.ini = 1; v.pn.sel(x.b); v.pn.m:Mostra(v.d, x.b.rt and x.b or nil); pintaLoot() else v.pn.escolhe(x.b); if v.aba ~= "mapa" then aba("mapa") end end; v.esq:Mostra() end end)
  v.esq:SetPoint("TOPLEFT", ce, "TOPLEFT", 6, -8)
  local W, A = f.w - LARG - 8, f.a - 36
  for _, a in ipairs(ABAS) do local q = CreateFrame("Frame", nil, det); q:SetWidth((a[1] == "quests" or a[1] == "ir") and f.w or W); q:SetHeight(A); q:SetPoint("TOPRIGHT", det, "TOPRIGHT", 0, -36); q:Hide(); v.cx[a[1]] = q end
  v.pn = P.painel(v.cx.mapa, W, W, cb); v.pn:SetHeight(A); v.pn:SetPoint("TOPLEFT", v.cx.mapa, "TOPLEFT", 0, 0); v.pn.mudou = function() if v.d then v.esq:Mostra() end end
  -- loot
  local q = T.quadro(v.cx.loot, W, A, K.sup, K.linha, 12); q:SetPoint("TOPLEFT", v.cx.loot, "TOPLEFT", 0, 0)
  v.qloot, v.db, W_LOOT = q, {}, W; v.lt = T.texto(q, 15, K.acento, "LEFT", W - 30); v.lt:SetHeight(17); v.lt:SetPoint("TOPLEFT", q, "TOPLEFT", 14, -10); v.ls = T.texto(q, 11, K.mudo); v.ls:SetPoint("TOPLEFT", q, "TOPLEFT", 14, -29)
  v.loot = T.lista(q, W - 16, A - 76, function() return 34 end, function(r)
    r.ic = T.icone(r, 24); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0); r.ve = T.brilho(r, r.ic, 24); r.n = T.texto(r, 12, K.txt, "LEFT", 196); r.n:SetHeight(13); r.m = T.texto(r, 10, K.mudo2, "LEFT", 196); r.m:SetHeight(11); r.m:SetPoint("LEFT", r, "LEFT", 40, -8)
    r.t = T.texto(r, 12, K.txt, "LEFT", 138); r.t:SetHeight(13); r.t:SetPoint("LEFT", r, "LEFT", 242, 0); r.b = T.texto(r, 12, K.txt, "LEFT", 122); r.b:SetHeight(28); r.b:SetPoint("LEFT", r, "LEFT", 384, 0)
    r.g = T.texto(r, 12, K.txt, "RIGHT"); r.g:SetPoint("RIGHT", r, "LEFT", 556, 0)
    r.entra = function(s) local x = s.dado; D.dicaItem(s, x.id, x.nome, nil, function(tt) v.linhaUp(tt, x.up, x.b, P.ondeCai(v.d, x.m)) end) end
    r.p = T.texto(r, 12, K.txt, "RIGHT"); r.p:SetPoint("RIGHT", r, "RIGHT", -8, 0)
  end, function(r, x)
    r.ic:SetTexture(D.icone(x.id)); local c = ITEM_QUALITY_COLORS[x.q]; r.n:SetText(T.raro(c and c.hex or "|cffffffff") .. x.nome .. "|r"); r.t:SetText(P.tipoItem(x)); local sub = not x.b.quest and #P.difs(v.d) > 1 and P.ondeCai(v.d, x.m) or ""; r.m:SetText(sub); r.n:ClearAllPoints(); r.n:SetPoint("LEFT", r, "LEFT", 40, sub ~= "" and 6 or 0); local nb = x.b.num and x.b.num ~= "" and x.b.num; nb = x.b.quest and H.mudo .. "Quest: |r" .. x.b.quest.nome or (nb and H.kpi .. nb .. ".|r " or "") .. x.b.n; med:SetText(nb); r.b:SetHeight(med:GetStringWidth() > 120 and 28 or 13); r.b:SetText(nb); if x.up then r.ve:Show() else r.ve:Hide() end
    r.g:SetText(x.up and H.bom .. D.M.pct(x.up, v.co) .. "|r" or H.mudo .. "-|r"); r.p:SetText(x.p and D.din(x.p) or H.mudo .. "-|r")
  end)
  v.loot:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -66); v.loot.vazio:SetText(TR"Sem itens anotados para este boss nesta dificuldade.")
  v.loot:Titulos("dgloot", { { "Item", function(x) return x.nome end, 1, 40, "LEFT" }, { TR"Tipo", function(x) return P.tipoItem(x) end, 1, 242, "LEFT" }, { TR"Boss ou quest", function(x) return x.b.n end, 1, 384, "LEFT" }, { TR"Melhora", function(x) return x.up and x.up.g end, -1, 556, "RIGHT", TR"Quanto a peça melhora o teu equipamento, para a build em uso. Traço: não melhora ou a tua classe não usa." }, { TR"Preço na AH", function(x) return x.p end, -1, W - 30, "RIGHT", TR"Só aparece para itens que alguém vende na AH." } }, nil, { 4, -1 })
  -- quests
  local W0 = W; W = f.w; q = T.quadro(v.cx.quests, W, A, K.sup, K.linha, 12); q:SetPoint("TOPLEFT", v.cx.quests, "TOPLEFT", 0, 0)
  v.qt = T.texto(q, 15, K.acento); v.qt:SetPoint("TOPLEFT", q, "TOPLEFT", 14, -10); local qs = T.texto(q, 11, K.mudo); qs:SetPoint("TOPLEFT", q, "TOPLEFT", 14, -29); qs:SetText(TR"Clique numa quest para ver quais precisam ser feitas antes.")
  v.quests = T.lista(q, W - 16, A - 76, function() return 38 end, function(r)
    r.n = T.texto(r, 13, K.txt, "LEFT", 280); r.n:SetHeight(14); r.s = T.texto(r, 11, K.mudo, "LEFT", 280); r.s:SetHeight(12)
    r.pr = {}; for i = 1, 7 do
      local p = CreateFrame("Button", nil, r); p:SetWidth(22); p:SetHeight(22); p:SetPoint("LEFT", r, "LEFT", 300 + (i - 1) * 27, 0);
      p.ic = T.icone(p, 22); p.ic:SetPoint("CENTER", p, "CENTER", 0, 0); p.li = T.brilho(p, p.ic, 22); p:RegisterForClicks("LeftButtonUp", "RightButtonUp"); r.pr[i] = p
      p:SetScript("OnEnter", function(s) D.dicaItem(s, s.id, s.nome, nil, function(tt) v.linhaUp(tt, s.up, { n = "", quest = r.dado.q }) end) end); p:SetScript("OnLeave", function() GameTooltip:Hide() end)
      p:SetScript("OnClick", function(s, bt) if bt == "RightButton" then return D.naLista(s.id, s.nome) end; if IsModifiedClick() then local l = select(2, GetItemInfo(D.item(s.id))); if l then HandleModifiedItemClick(l) end end end)
    end
    r.g = T.texto(r, 12, K.txt)
    r.v = T.texto(r, 12, K.mudo, "RIGHT"); r.v:SetPoint("RIGHT", r, "LEFT", 540, 0); r.e = T.texto(r, 12, K.txt); r.e:SetPoint("LEFT", r, "LEFT", 570, 0)
    r.b = T.botao(r, 62, 24, TR"Onde é", function() v.qz = r.dado.q; aba("ir") end); r.b:SetPoint("RIGHT", r, "RIGHT", -6, 0); r.b.dica = TR"Mostra no mapa quem dá a quest."
    r.entra = function(s) local q = s.dado.q; GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(q.nome, 1, .82, 0); GameTooltip:AddLine(EST[s.dado.e]); if q.min > 0 then GameTooltip:AddLine(TR"Pega a partir do nível " .. q.min, .77, .79, .78) end
      if #q.antes > 0 then GameTooltip:AddLine(TR"Antes dela:", .37, .82, .81); for _, a in ipairs(q.antes) do local z = P.quest(a); if z then GameTooltip:AddLine("  " .. z.nome .. "  " .. EST[P.estado(z)], 1, 1, 1) end end end
      if #q.premio > 0 then GameTooltip:AddLine(TR"Recompensas:", .37, .82, .81); for _, a in ipairs(q.premio) do local qu, _, n = (D.dgItem[a] or "1,0,?"):match("^(%d+),(%d+),(.*)$"); local c = ITEM_QUALITY_COLORS[tonumber(qu)]; GameTooltip:AddLine("  " .. (c and c.hex or "") .. n .. "|r", 1, 1, 1) end end
      GameTooltip:Show() end
  end, function(r, x)
    local q, k = x.q, 10 + math.min(x.n, 5) * 14; r.n:ClearAllPoints(); r.n:SetPoint("TOPLEFT", r, "TOPLEFT", k, -5); r.n:SetWidth(290 - k); r.s:ClearAllPoints(); r.s:SetPoint("TOPLEFT", r, "TOPLEFT", k, -21); r.s:SetWidth(290 - k)
    for i, p in ipairs(r.pr) do local id = q.premio[i]; if id then p.id, p.nome, p.up = id, (D.dgItem[id] or "1,0,?"):match("^%d+,%d+,(.*)$"), x.ups[i] or nil; p.ic:SetTexture(D.icone(id)); if p.up then p.li:Show() else p.li:Hide() end; p:Show() else p:Hide() end end
    r.g:ClearAllPoints(); r.g:SetPoint("LEFT", r, "LEFT", 302 + math.min(7, #q.premio) * 27, 0); r.g:SetText(x.up and H.bom .. D.M.pct(x.up, v.co) .. "|r" or "")
    r.n:SetText((x.n > 0 and H.mudo .. TR"antes: |r" or "") .. q.nome); r.s:SetText((q.quem ~= "" and q.quem or "?") .. (q.zona ~= "" and "  ·  " .. q.zona or "")); r.v:SetText(q.nv > 0 and q.nv or ""); r.e:SetText(EST[x.e]); r.b:Pode(q.x and D.dgZona[q.area] and true or false)
  end, function(x) if x.n == 0 then v.qa = v.qa ~= x.q.id and x.q.id or nil; pintaQuests() end end)
  v.quests:SetPoint("TOPLEFT", q, "TOPLEFT", 8, -66); v.quests.vazio:SetText(TR"Nenhuma quest para a tua facção.")
  v.quests:Titulos("dgquest", { { "Quest", function(x) return x.n == 0 and x.q.nome or nil end, 1, 10, "LEFT" }, { TR"Recompensas", function(x) return x.up and x.up.g end, -1, 300, "LEFT", TR"Verde: melhora o teu equipamento, para a build em uso. Passe o mouse para ver a peça." }, { TR"Nível", function(x) return x.q.nv end, 1, 540, "RIGHT" }, { TR"Situação", function(x) return x.e end, -1, 570, "LEFT" } }, function() v.qa = nil; pintaQuests() end)
  -- como chegar
  q = v.cx.ir; local zw = math.min(W - 220, fl(A * 1.5)); local cw = W - zw - 16; v.zt = T.texto(q, 15, K.acento, "LEFT", cw); v.zt:SetPoint("TOPLEFT", q, "TOPLEFT", zw + 16, -2); v.zs = T.texto(q, 12, K.txt, "LEFT", cw); v.zx, v.zw = zw + 16, cw
  v.zm = P.mapa(q, zw, fl(zw / 1.5)); v.zm:SetPoint("TOPLEFT", q, "TOPLEFT", 0, 0); v.zp = {}
  for i = 1, 3 do local p = CreateFrame("Button", nil, v.zm); p:SetWidth(40); p:SetHeight(40); p:SetFrameLevel(v.zm:GetFrameLevel() + 9); p.l = T.img(p, "luz", 52, OURO); p.l:SetBlendMode("ADD"); p.l:SetPoint("CENTER", p, "CENTER", 0, 0); p.a = T.img(p, "ponto", 18, { .06, .04, .02 }); p.a:SetPoint("CENTER", p, "CENTER", 0, 0); p.c = T.img(p, "ponto", 14, { .9, .16, .1 }); p.c:SetPoint("CENTER", p, "CENTER", 0, 0); p.c:SetDrawLayer("OVERLAY"); p.cx = T.quadro(p, 60, 22, K.fundo, K.linha2, 8); p.n = T.texto(p.cx, 12, K.acento); p.n:SetPoint("CENTER", p.cx, "CENTER", 0, 0)
    p:SetScript("OnEnter", function(s) GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(s.dica, 1, .82, 0); GameTooltip:Show() end); p:SetScript("OnLeave", function() GameTooltip:Hide() end); v.zp[i] = p end
  v.lo = T.botao(q, 116, 26, TR"Região toda", function() v.longe = not v.longe; v.lo:Texto(v.longe and TR"Ver de perto" or TR"Região toda"); pintaIr() end); v.lo:SetPoint("BOTTOMLEFT", v.zm, "BOTTOMRIGHT", 16, 0)
  v.tom = T.botao(q, 116, 26, TR"Pôr no TomTom", function() local a = v.alvo; for c = 1, 4 do for z, n in ipairs({ GetMapZones(c) }) do if n == a.z then TomTom:AddZWaypoint(c, z, a.x * 100, a.y * 100, a.n); return D.msg(TR"Seta do TomTom ligada.") end end end end); v.tom:SetPoint("BOTTOMLEFT", v.lo, "TOPLEFT", 0, 6)
end, function()
  pedirQuests()
  if P.dentro and not v.visto then v.visto = true; if v.d ~= P.dentro then v.aba = "mapa"; return abre(P.dentro, nil, true) end end
  if v.d then return end
  visao()
end)
D.telas.dungeons.frase = function() return P.dentro and TR"Tu está em " .. P.dentro.n .. TR". O mapa também abre com a tecla " .. P.nomeTecla() .. "." or v.mel and not v.d and TR"Escolha uma dungeon para ver as peças melhores para a tua build." or TR"Escolha uma dungeon ou raid e clique num boss: a luz mostra o caminho até ele." end
local SLOT = { "INVTYPE_HEAD", "INVTYPE_NECK", "INVTYPE_SHOULDER", "INVTYPE_BODY", "INVTYPE_CHEST", "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET", "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_FINGER", "INVTYPE_TRINKET", "INVTYPE_WEAPON", "INVTYPE_SHIELD", "INVTYPE_RANGED", "INVTYPE_CLOAK", "INVTYPE_2HWEAPON", "INVTYPE_BAG", "INVTYPE_TABARD", "INVTYPE_CHEST", "INVTYPE_WEAPONMAINHAND", "INVTYPE_WEAPONOFFHAND", "INVTYPE_HOLDABLE", nil, "INVTYPE_THROWN", "INVTYPE_RANGED", nil, "INVTYPE_RELIC" }
function P.telaLoot() return v.loot end; function P.telaQuests() return v.quests end
function P.lugar(s) return SLOT[s] and _G[SLOT[s]] or "" end

-- ===== dentro da dungeon =====
local J, bt
-- o mapa do jogo vale para esta visita (botão) ou sempre (Opções)
local function escolhaJogo() return P.soJogo or D.db.cfg.mapaJogo end
function P.nomeTecla() local k = GetBindingKey("TOGGLEWORLDMAP"); return k and (GetBindingText and GetBindingText(k, "KEY_") or k) or "M" end
local function montaJ()
  J = CreateFrame("Frame", "dgfneerMapa", UIParent); J:SetWidth(748); J:SetHeight(672); J:SetPoint("CENTER", UIParent, "CENTER", 0, 10); J:SetFrameStrata("HIGH"); J:SetToplevel(true); J:EnableMouse(true); J:SetMovable(true); J:SetClampedToScreen(true); J:Hide()
  T.caixa(J, K.fundo, K.linha2, 14); T.muda(function() T.pedra(J, .24, .19, .14, 5) end)
  J:RegisterForDrag("LeftButton"); J:SetScript("OnDragStart", function() J:StartMoving() end); J:SetScript("OnDragStop", function() J:StopMovingOrSizing() end)
  local ic = J:CreateTexture(nil, "ARTWORK"); ic:SetTexture(IMG .. "cor_dungeons.tga"); ic:SetWidth(36); ic:SetHeight(36); ic:SetPoint("TOPLEFT", J, "TOPLEFT", 14, -12)
  J.t = T.texto(J, 15, K.acento); J.t:SetPoint("TOPLEFT", J, "TOPLEFT", 58, -14); J.s = T.texto(J, 11, K.mudo); J.s:SetPoint("TOPLEFT", J, "TOPLEFT", 58, -32)
  local x = T.botao(J, 70, 26, TR"Fechar", function() J:Hide() end); x:SetPoint("TOPRIGHT", J, "TOPRIGHT", -14, -16)
  local mj = T.botao(J, 104, 26, TR"Mapa do jogo", function() P.doJogo() end); mj:SetPoint("RIGHT", x, "LEFT", -6, 0); mj.dica = TR"Devolve a tecla do mapa ao jogo até tu sair daqui. Lá tem um botão dgfneer para voltar a este."
  local tu = T.botao(J, 120, 26, TR"Loot e quests", function() local d = J.d; J:Hide(); D.dungeon(d, J.pn.b) end); tu:SetPoint("RIGHT", mj, "LEFT", -6, 0); tu.dica = TR"Abre a janela do dgfneer com o loot e as quests daqui."
  J.alas = {}
  J:SetScript("OnUpdate", function(z, dt) z.ct = (z.ct or 0) + dt; if z.ct > 1 then z.ct = 0; local a, d = P.X.ala, P.dentro; if a ~= z.av then z.av = a; if a and d and J.d ~= d and J.d.m == d.m then P.abreMapa(d) end end end end)
  J.pn = P.painel(J, 720, 720); J.pn:SetHeight(600); J.pn:SetPoint("TOPLEFT", J, "TOPLEFT", 14, -56)
  table.insert(UISpecialFrames, "dgfneerMapa")
end
-- dungeons com alas dividem o mesmo mapa no jogo: botões para trocar de ala
local function alas(d)
  local l = P.porMapa[d.m]
  for i = 1, math.max(#J.alas, #l) do
    local b = J.alas[i]; if not b then b = T.botao(J.pn.m, 92, 20, "", function(s)
      -- já se sabe onde a pessoa está: só olha a outra ala. Senão, é ela dizendo onde está
      if not (P.calcula(s.d) and P.X.ala) then P.dentro = s.d; P.ala[s.d.m] = s.d.id; if P.calcula(s.d) then P.naAla(s.d) end end; P.abreMapa(s.d) end); b:SetFrameLevel(J.pn.m:GetFrameLevel() + 8); J.alas[i] = b end; b:ClearAllPoints(); b:SetPoint("TOPRIGHT", J.pn.m, "TOPRIGHT", -8 - math.max(0, #l - i) * 96, -8)
    b.d = l[i]; if l[i] and #l > 1 then b:Texto(l[i].n:match(": (.+)$") or l[i].n); b:Liga(l[i] == d); b:Show() else b:Hide() end
  end
end
P.ala = {}
function P.abreMapa(d, b, anda)
  if not J then montaJ() end
  J.av = P.X.ala; J.d = d; J.t:SetText(d.n); local qual = #P.porMapa[d.m] > 1 and not P.ala[d.m]
  J.s:SetText(qual and "|cffffd100" .. TR"Em qual parte tu está? Escolha nos botões em cima do mapa.|r" or TR"Nível " .. faixa(d) .. "  ·  " .. d.nrota .. TR" bosses no caminho"); if qual then anda = false end; J:Show(); alas(d); J.pn.m.noAndar = nil; J.pn.Abre(d, b, anda ~= false)
end
-- só devolve a tecla: abrir o mapa do jogo por aqui faria o jogo bloquear ações dele no combate
function P.doJogo()
  if InCombatLockdown() then return D.msg(TR"Espere sair do combate para trocar de mapa.") end
  J:Hide(); P.soJogo = true; P.tecla(); D.msg(TR"Aperte " .. P.nomeTecla() .. TR" de novo para abrir o mapa do jogo.")
end
-- a tecla do mapa aperta este botão enquanto se está na dungeon; fora dela volta sozinha ao normal
local tecla = CreateFrame("Button", "dgfneerTeclaMapa", UIParent)
tecla:SetScript("OnClick", function()
  if WorldMapFrame:IsShown() then return D.msg(TR"Em combate, feche o mapa do jogo pelo X.") end
  if J and J:IsShown() then J:Hide() elseif P.dentro then P.abreMapa(P.dentro) end
end)
local pend
function P.tecla()
  if InCombatLockdown() then pend = true; return end
  pend = nil; ClearOverrideBindings(tecla)
  -- com o mapa do jogo aberto, a tecla é dele: fecha do jeito normal
  if P.dentro and not escolhaJogo() and not WorldMapFrame:IsShown() then for _, k in ipairs({ GetBindingKey("TOGGLEWORLDMAP") }) do SetOverrideBindingClick(tecla, true, k, "dgfneerTeclaMapa") end end
  if not bt then
    bt = T.botao(WorldMapFrame, 120, 26, TR"Mapa dgfneer", function()
      if InCombatLockdown() then return D.msg(TR"Espere sair do combate para trocar de mapa.") end
      P.soJogo = nil; HideUIPanel(WorldMapFrame); P.tecla(); if P.dentro then P.abreMapa(P.dentro) end end, "cheio")
    bt:SetPoint("TOPLEFT", WorldMapDetailFrame or WorldMapFrame, "TOPLEFT", 10, -10); bt:SetFrameLevel(WorldMapFrame:GetFrameLevel() + 30); bt.dica = TR"Mostra o mapa do dgfneer, com o caminho até cada boss."
    WorldMapFrame:HookScript("OnShow", function() P.tecla() end); WorldMapFrame:HookScript("OnHide", function() P.tecla() end)
  end
  if P.dentro then bt:Show() else bt:Hide() end
end
-- visita nova: a anterior foi até o fim, ou era em outra dificuldade
function P.chega(d, dif) local w = visita(d); local u = d.ordem[d.nrota]; if not d.rd and (P.morto(u) or w.dif and w.dif ~= dif) then w = visita(d, true) end; w.dif = dif end
function P.onde()
  local nome, tipo, dif, _, _, her, muda = GetInstanceInfo(); if tipo == "raid" and muda and her == 1 and (dif or 1) < 3 then dif = (dif or 1) + 2 end -- raid em que se troca Normal e Heroic lá dentro
  local antes = P.dentro; P.dentro = nil
  local id = (tipo == "party" or tipo == "raid") and D.dgMapa[nome]
  local l = id and P.porMapa[id]
  if l then
    P.dentro = P.porId[P.ala[id] or ""] or l[1]
    if #l > 1 and not P.ala[id] then local z = ((GetSubZoneText and GetSubZoneText() or "") .. " " .. (GetMinimapZoneText and GetMinimapZoneText() or "")):lower(); for _, d in ipairs(l) do local a = d.n:match(": (.+)$"); if a and z:find(a:lower(), 1, true) then P.dentro = d; P.ala[id] = d.id end end end
  end
  if not P.dentro then P.ala, P.soJogo = {}, nil end
  P.dif = P.dentro and (P.dentro.rd and #P.difs(P.dentro) == 1 and 1 or dif) or nil
  if P.dentro and P.dentro.rd then D.db.dgT = D.db.dgT or {}; D.db.dgT[P.dentro.id] = ((P.dif or 1) - 1) % 2 + 1; if RequestRaidInfo then RequestRaidInfo() end end
  if P.dentro ~= antes then v.visto = nil; P.tecla()
    if P.dentro and not antes then
      P.chega(P.dentro, dif); if not escolhaJogo() then D.msg(TR"Aperte " .. P.nomeTecla() .. TR" para ver o caminho de " .. (#l > 1 and not P.ala[id] and P.dentro.n:match("^(.-):") or P.dentro.n) .. ".") end end
    if not P.dentro and J then J:Hide() end
  end
end
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_DIFFICULTY_CHANGED" }) do D.em(e, function() if D.db then P.onde() end end) end
D.em("PLAYER_REGEN_ENABLED", function() if pend then P.tecla() end end)
D.em("UPDATE_BINDINGS", function() if P.dentro and not InCombatLockdown() and not P.lendo then P.lendo = true; P.tecla(); P.lendo = nil end end)
-- raid: o jogo diz quando o progresso salvo termina; outro número é outra semana ou outro grupo
D.em("UPDATE_INSTANCE_INFO", function()
  local d = P.dentro; if not d or not d.rd or not GetNumSavedInstances then return end
  for i = 1, GetNumSavedInstances() do
    local n, id, falta, dif, preso = GetSavedInstanceInfo(i)
    if preso and D.dgMapa[n] == d.m and ((#P.difs(d) == 1 and 1 or dif or 1) - 1) % 2 + 1 == D.db.dgT[d.id] then
      local w = visita(d); if w.sid and w.sid ~= id then w = visita(d, true) end; w.sid, w.ate = id, time() + (falta or 0)
    end
  end
end)
-- boss morto: marca e mostra o caminho até o próximo
local function caiu(b, w)
  w.m[b.k], w.u = true, b.k; if b.junto then w.m[b.junto.k] = true end
  local z = P.proximo(b.dg)
  if z then D.msg(b.n .. TR" morto. Próximo: " .. z.n .. ".") end
  if J and J:IsShown() then P.abreMapa(b.dg, z or b, z and true or false) end
  if D.J:IsShown() and D.aberta == "dungeons" and v.d == b.dg then abre(b.dg, z or b, z and true or false) end
end
-- alguns não morrem: a luta acaba com uma fala (Hodir, Thorim, Freya, Majordomo, Gunship...)
D.em("CHAT_MSG_MONSTER_YELL", function(m)
  local d = P.dentro; if not d or type(m) ~= "string" then return end
  for _, b in ipairs(d.b) do if b.y and m:find(b.y, 1, true) then local w = visita(d); if not w.m[b.k] then caiu(b, w) end; return end end
end)
D.em("COMBAT_LOG_EVENT_UNFILTERED", function(_, ev, _, _, _, guid)
  if ev ~= "UNIT_DIED" or not P.dentro or type(guid) ~= "string" then return end
  local c = tonumber(guid:sub(-12, -7), 16) or 0; local b = P.porNpc[P.dentro.m .. ":" .. c]; if not b then return end
  P.dentro = b.dg; P.ala[b.dg.m] = b.dg.id; local w = visita(b.dg); if w.m[b.k] then return end
  -- boss duplo ou de duas fases só conta quando quem precisa morrer morreu
  w.n[c] = true; for _, x in ipairs(b.k2 or {}) do if not w.n[x] then return end end
  caiu(b, w)
end)
D.em("QUEST_QUERY_COMPLETE", function() feitas = GetQuestsCompleted() or {}; respondeu = true; verLog(); if D.J:IsShown() and D.aberta == "dungeons" then if v.d then if v.aba == "quests" then pintaQuests() end else pintaLista() end end end)
D.em("QUEST_LOG_UPDATE", function() if D.J:IsShown() and D.aberta == "dungeons" and v.d and v.aba == "quests" then verLog(); pintaQuests() end end)
-- dungeon resetada: esquece os mortos de onde o grupo não está
D.em("CHAT_MSG_SYSTEM", function(m)
  local p = INSTANCE_RESET_SUCCESS and INSTANCE_RESET_SUCCESS:gsub("[%(%)%.%-%+%[%]%?%*%^%$]", "%%%0"):gsub("%%%%?s", "(.+)"); local n = p and type(m) == "string" and m:match(p); local id = n and D.dgMapa[n]
  for _, d in ipairs(id and P.porMapa[id] or {}) do P.zera(d) end
end)
P.v = v
