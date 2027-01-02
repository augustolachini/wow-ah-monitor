-- Onde o jogador está nas dungeons em que o jogo não informa (todas as de vanilla e TBC).
-- Soma os passos (velocidade, direção, teclas) em muitos palpites ao mesmo tempo; os que atravessariam parede, ou que
-- não batem com o nome da área e com os NPCs vistos de perto, perdem força. Os que sobram dizem onde ele está.
local _, D = ...
local P = D.P
local fl, sqrt, rnd, cos, sin = math.floor, math.sqrt, math.random, math.cos, math.sin
local NB, NG = 300, 2500 -- palpites: o normal, e quando não faz ideia de onde está
local N, ALF = NB, {}
do local k = 0; for c = 35, 126 do if c ~= 92 then ALF[c] = k; k = k + 1 end end end
local PRESO, FURO = .012, .62
local X = { pp = {}, sem = 1e9 }; P.X = X
-- o lugar já era certo e o passo vem sendo medido (na troca de área a medida para por umas jardas)
function X.fia() return X.perto and X.sem < 25 end
local G, atual, r -- chão da dungeon; palpites; resumo do que se sabe

-- ===== chão =====
local function abre(m)
  local d = D.pos[m]; if not d then return end
  local g = { m = m, x = d.x, y = d.y, c = d.c, w = d.w, h = d.h, ar = {}, nomes = {}, pri = {}, pro = {}, z = {}, a = {}, cel = {}, e = d.e, n = d.n, l = d.l, porArea = {} }
  -- cada pedaço do chão tem o nome da área e se é aberto ("o") ou coberto ("i"); 0 = não se sabe
  for i, n in ipairs(d.ar) do local s = n:sub(2):lower(); g.ar[i] = { s, n:sub(1, 1) == "o" }; g.nomes[s] = true; if g.ar[i][2] then g.abre = true else g.fecha = true end end
  local s, i, n, c, b = d.s, 1, #d.s, 0, string.byte
  local pri, pro, z, a, cel, q = g.pri, g.pro, g.z, g.a, g.cel, 0
  while i <= n do
    local v = ALF[b(s, i)]
    if v == 90 then c = c + ALF[b(s, i + 1)] * 90; i = i + 2
    else
      c = c + v; local ar, h, t = ALF[b(s, i + 1)], ALF[b(s, i + 2)] * 91 + ALF[b(s, i + 3)], ALF[b(s, i + 4)]; i = i + 5
      local k = c
      q = q + 1; z[q], a[q], cel[q], pro[q], pri[k] = h + d.z, ar, k, pri[k], q
      while t > 0 do
        local u = ALF[b(s, i)]; i = i + 1; local dz = fl(u / 10) - 4
        for _ = 1, u % 10 + 1 do h = h + dz; k = k + 1; q = q + 1; z[q], a[q], cel[q], pro[q], pri[k] = h + d.z, ar, k, pri[k], q; t = t - 1 end
      end
    end
  end
  g.q = q; return g
end
local VX, VY = { 0, 1, -1, 0, 0 }, { 0, 0, 0, 1, -1 }
-- o chão mais perto da altura z naquele ponto; perto de parede aceita a casa ao lado
local function piso(x, y, z, sobe, desce, so)
  local cx, cy = fl((x - G.x) / G.c), fl((y - G.y) / G.c)
  for v = 1, so and 1 or 5 do
    local a, b = cx + VX[v], cy + VY[v]
    if a >= 0 and b >= 0 and a < G.w and b < G.h then
      local i, m, mi = G.pri[b * G.w + a], 1e9, nil
      while i do local d = G.z[i] - z; if d <= sobe and -d <= desce then if d < 0 then d = -d end; if d < m then m, mi = d, i end end; i = G.pro[i] end
      if mi then return mi end
    end
  end
end
-- um andar qualquer naquele ponto, até 45 jardas acima ou abaixo
local function andar(x, y, z)
  local a, b = fl((x - G.x) / G.c), fl((y - G.y) / G.c); if a < 0 or b < 0 or a >= G.w or b >= G.h then return end
  local i, n, e = G.pri[b * G.w + a], 0, nil; while i do if math.abs(G.z[i] - z) < 45 then n = n + 1; if rnd() < 1 / n then e = i end end; i = G.pro[i] end
  return e
end
local function lugar(i) local c = G.cel[i]; return G.x + (c % G.w + rnd()) * G.c, G.y + (fl(c / G.w) + rnd()) * G.c end

-- ===== palpites =====
local function novo(p, i, x, y) if not x then x, y = lugar(i) end; p.o = nil; p.x, p.y, p.i, p.k, p.v = x, y, i, 1 + (rnd() + rnd() - 1) * .07, (rnd() + rnd() - 1) * .05 end
local function gauss() return (rnd() + rnd() + rnd() - 1.5) * 2 end
-- espalha de..ate em volta de um ponto
local function maisPerto(x, y, z)
  local m, q = 1e18, 1; for i = 1, G.q do local c = G.cel[i]; local d = (G.x + (c % G.w + .5) * G.c - x) ^ 2 + (G.y + (fl(c / G.w) + .5) * G.c - y) ^ 2 + (G.z[i] - z) ^ 2; if d < m then m, q = d, i end end
  return q
end
local function volta(de, ate, x, y, z, raio, dz)
  local bom
  for k = de, ate do
    local p, i, a, b = X.pp[k] or {}, nil, nil, nil; X.pp[k] = p
    for _ = 1, 25 do local t, q = rnd() * 6.2832, raio * sqrt(rnd()); a, b = x + cos(t) * q, y + sin(t) * q; i = piso(a, b, z, dz or 6, dz or 6); if i then break end end
    i = i or piso(x, y, z, 40, 40)
    -- sem chão no nosso mapa ali: fica junto dos outros, nunca num lugar qualquer
    if i then bom = k; novo(p, i, a, b) elseif bom then local o = X.pp[bom]; novo(p, o.i, o.x, o.y) else novo(p, X.fia() and maisPerto(x, y, z) or rnd(G.q)) end; p.p = 1 / N
  end
end
local function daArea(de, ate, a)
  local l = G.porArea[a.id]; if not l then l = {}; for i = 1, G.q do if a[G.a[i]] == 1 then l[#l + 1] = i end end; G.porArea[a.id] = l end
  for k = de, ate do local p = X.pp[k] or {}; X.pp[k] = p; novo(p, #l > 0 and l[rnd(#l)] or rnd(G.q)); p.p = 1 / N end
end
local function todo(de, ate) for k = de, ate do local p = X.pp[k] or {}; X.pp[k] = p; novo(p, rnd(G.q)); p.p = 1 / N end end
-- o que o jogo diz do lugar: nome da área (ou que ela não tem nome) e se é coberto. Devolve quanto cada tipo de chão combina
local sabe = {}
local function area()
  local sub, mini = GetSubZoneText and GetSubZoneText() or "", GetMinimapZoneText and GetMinimapZoneText() or ""
  local s = (sub ~= "" and sub or mini):lower():match("^%s*(.-)%s*$")
  if not G.nomes[s] then
    -- sem área, o minimapa mostra só o nome da dungeon; outro nome é de um lugar que não conhecemos
    local inst, zona = GetInstanceInfo and GetInstanceInfo() or "", GetRealZoneText and GetRealZoneText() or ""
    X.lugar = nil
    if sub == "" and (s == "" or s == inst:lower() or s == zona:lower()) then s = "" else s = nil end
  else X.lugar = s ~= "" and (sub ~= "" and sub or mini) or nil end
  local f; if IsIndoors and IsOutdoors and G.abre and G.fecha then if IsOutdoors() then f = true elseif IsIndoors() then f = false end end
  if not s and f == nil then return end
  local id = G.m .. (s or "?") .. tostring(f); local a = sabe[id]; if a then return a end
  a = { id = id, [0] = s and s ~= "" and .88 or 1 }; local algum
  for k, x in ipairs(G.ar) do a[k] = (s and x[1] ~= s and .6 or 1) * (f ~= nil and x[2] ~= f and .72 or 1); if a[k] == 1 then algum = true end end
  a.algum = algum; sabe[id] = a; return a
end
-- entrou pela porta: está numa das entradas
-- (qual: lista das portas possíveis; sem ela, todas)
function X.entrada(qual) N, X.porta = NB, true; local l = qual and #qual > 0 and qual or G.e; local n = #l; for k = 1, N do local e = l[(k - 1) % n + 1]; volta(k, k, e[1], e[2], e[3], 5, 12) end; X.perto, X.ruim = true, 0 end
-- não faz ideia: a área que o jogo diz, ou a dungeon toda
function X.perdido() N, r, X.porta = NG, nil, nil; X.perto, X.ruim, X.firme = nil, 0, 0; local a = area(); if a then daArea(1, N, a) else todo(1, N) end end
-- chegou teleportado (Dungeon Finder, summon): com o grupo já dentro, o jogo põe ao lado dele, e não na porta
function X.talvez(ala)
  local d, e = ala and P.porId[ala], {}; for _, x in ipairs(G.e) do if not ala or x[4] == ala then e[#e + 1] = x end end
  X.entrada(e); N = NG; local a = area(); local function poe(x, y) if a then daArea(x, y, a) else todo(x, y) end end; poe(NB + 1, N)
  for k = 1, N do local p = X.pp[k]; p.p = k <= NB and .15 / NB or .85 / (N - NB)
    if k > NB and d then for _ = 1, 30 do if X.folha(d, p.x, p.y, G.z[p.i]) then break end; poe(k, k); p.p = .85 / (N - NB) end end end
  X.perto, X.firme, X.porta = nil, 0, nil
end
-- perdeu o rumo (elevador, teleporte): metade perto de onde estava, metade na área ou em todo lugar
local function refaz()
  X.refez = (X.refez or 0) + 1; local certo = X.fia() and X.refez < 5; local R = 40; X.ruim, X.firme = 0, 0; if not certo then X.perto = nil end; local a = area(); local e, m = r, 0
  if certo and e and e.x then m = fl(N * .7); volta(1, m, e.x, e.y, e.z, 6, 45); return volta(m + 1, N, e.x, e.y, e.z, R, 45) end
  if e and e.x then m = fl(N / 2); volta(1, m, e.x, e.y, e.z, 40, 60) end
  if not certo then N = NG end
  if a then daArea(m + 1, N, a) else todo(m + 1, N) end
end

local function soma(f) -- pesos que somam 1; devolve quantos palpites ainda valem
  local t = 0; for k = 1, N do t = t + X.pp[k].p end
  if t < 1e-12 then return 0 end
  local q = 0; for k = 1, N do local p = X.pp[k]; p.p = p.p / t; q = q + p.p * p.p end
  return 1 / q
end
local function sorteia(f) -- os fortes se repetem, os fracos somem
  -- muitos palpites só enquanto houver muitos lugares possíveis
  local M, V = N, N > NB and 1.2 or .35; if N > NB then M = math.max(NB, math.min(N, math.ceil((f or N / 2) * 1.5))) end
  local o, u, c, j = {}, rnd() / M, X.pp[1].p, 1
  for k = 1, M do
    local a = u + (k - 1) / M; while a > c and j < N do j = j + 1; c = c + X.pp[j].p end
    local p = X.pp[j]; o[k] = { x = p.x + gauss() * V, y = p.y + gauss() * V, i = p.i, k = p.k + gauss() * .006, v = p.v + gauss() * .006, s = p.s, o = p.o, p = 1 / M }
  end
  X.pp, N = o, M
end
-- pulo de uma vez só (charge, blink, portal dentro da dungeon), medido pelo ping
local function salta(dx, dy)
  for k = 1, N do local p = X.pp[k]; local a, b = p.x + dx, p.y + dy; local i = piso(a, b, G.z[p.i], 9, 16); if not i then i = piso(a, b, G.z[p.i], 200, 200); p.p = p.p * .3 end; if i then p.x, p.y, p.i = a, b, i else p.p = p.p * .05 end end
  local v = soma(); if v == 0 then refaz() elseif v < N * .55 then sorteia(v) end
end
-- anda s jardas na direção t (ex: medido pelo ping do minimapa, e não calculado)
local function anda(s, t, ex)
  local bate = 0
  for k = 1, N do
    local p = X.pp[k]; local a, q = t + p.v + gauss() * .035, s * p.k * (1 + gauss() * .03)
    -- o jogo diz que corre mesmo empurrando uma parede: alguns palpites supõem que ficou preso por um momento
    if ex then a, q, p.s = t + gauss() * .01, s * (1 + gauss() * .01), nil
    elseif p.s then if rnd() < .3 then p.s = nil end elseif rnd() < PRESO then p.s = true end
    if p.s then q = q * .1 end
    local n = math.ceil(q / 1.6); local dx, dy = cos(a) * q / n, sin(a) * q / n
    for _ = 1, n do
      local z = G.z[p.i]; local i = piso(p.x + dx, p.y + dy, z, 4.2, 5)
      if not i then i = piso(p.x + dx, p.y + dy, z, 0, 16); if i then p.p = p.p * .3 end end -- cair de um andar para outro é raro
      if i then p.x, p.y, p.i, p.o = p.x + dx, p.y + dy, i, nil
      elseif ex then
        -- o passo é medido: o lugar vale mesmo se falta um pedaço de chão no nosso mapa; muito tempo fora do chão é que é erro
        local o = (p.o or 0) + q / n; p.x, p.y, p.o = p.x + dx, p.y + dy, o; bate = bate + p.p * q / n
        local w = o < 30 and piso(p.x, p.y, z, 4.2 + o * .8, 5 + o * .8)
        if not w and rnd() < .2 then w = andar(p.x, p.y, z); if w then p.p = p.p * .6 end end -- pode estar no corredor de cima ou no de baixo
        if w then p.i, p.o = w, nil end
        p.p = p.p * FURO ^ (q / n)
      else
        bate = bate + p.p * q / n
        -- encosta na parede e desliza
        i = piso(p.x + dx, p.y, z, 4.2, 5); if i then p.x, p.i = p.x + dx, i else i = piso(p.x, p.y + dy, z, 4.2, 5); if i then p.y, p.i = p.y + dy, i end end
        p.p = p.p * .62 ^ (q / n)
      end
    end
  end
  -- quase todos na parede por muito tempo: a conta não serve mais
  if ex and r and r.x then r.x, r.y = r.x + cos(t) * s, r.y + sin(t) * s end
  X.ruim = math.max(0, (X.ruim or 0) + bate - s * .55)
  local v = soma(); if v == 0 or X.ruim > (ex and 35 or 14) then refaz() elseif v < N * .55 then sorteia(v) end
end
-- o que o jogo mostra agora: nome da área e NPC parado que está selecionado
-- distâncias que dá para medir até um NPC: interação e alcance das magias do personagem
local mag
local function magias()
  mag = {}; local visto = {}
  for i = 1, 400 do local n = GetSpellName and GetSpellName(i, "spell"); if not n then break end
    local _, _, _, _, _, _, _, mi, ma = GetSpellInfo(n); if ma and ma >= 5 and ma <= 60 and not visto[ma] and (mi or 0) == 0 then visto[ma] = true; mag[#mag + 1] = { n, ma } end end
end
D.em("SPELLS_CHANGED", function() mag = nil end)
local function npc(u)
  if not UnitExists(u) or UnitIsPlayer(u) or UnitIsDead(u) or UnitAffectingCombat(u) or not CheckInteractDistance then return end
  local id = tonumber((UnitGUID(u) or ""):sub(-12, -7), 16); local s = id and G.n[id]; if not s then return end
  local de, ate = 0, 1e9
  local function mede(r, d) if r == 1 or r == true then ate = math.min(ate, d) elseif r == 0 or r == false then de = math.max(de, d) end end
  if CheckInteractDistance(u, 2) then ate = 11 elseif CheckInteractDistance(u, 4) then de, ate = 11, 28 else de = 28 end
  if not mag then magias() end
  if IsSpellInRange then for _, m in ipairs(mag) do mede(IsSpellInRange(m[1], u), m[2]) end end
  if ate > 60 then ate = 60 end -- mais longe que isso quase não dá para selecionar
  if de < ate then return s, de, ate, id end
end
local pts = {} -- lugares de cada NPC
local function ve(u)
  local s, de, ate = npc(u); if not s then return end
  local l, t = pts[s], 0; if not l then l = {}; for x, y, z in s:gmatch("(%-?%d+),(%-?%d+),(%-?%d+)") do l[#l + 1] = { tonumber(x), tonumber(y), tonumber(z) } end; pts[s] = l end
  -- folga: o tamanho do corpo do NPC e os passos que ele dá
  local a, b = math.max(0, de - 5) ^ 2, (ate + 6) ^ 2; local dz = math.max(14, ate * .6)
  for k = 1, N do local p, ok = X.pp[k], nil; for _, q in ipairs(l) do local d = (p.x - q[1]) ^ 2 + (p.y - q[2]) ^ 2; if d >= a and d < b and math.abs(G.z[p.i] - q[3]) < dz then ok = true; break end end; if ok then t = t + p.p else p.p = p.p * .35 end end
  -- ninguém combina: recomeça em volta dele, se são poucos lugares e ele está perto
  if t < .03 then
    if #l <= 3 and ate <= 31 and not (X.fia()) then for k = 1, N do local q = l[(k - 1) % #l + 1]; volta(k, k, q[1], q[2], q[3], ate, 8) end; X.perto = #l == 1 or X.perto else for k = 1, N do X.pp[k].p = X.pp[k].p / .35 end end
  elseif #l == 1 then X.perto = true end
  local w = soma(); if w < N * .55 then sorteia(w) end
end
-- a área não é a que se pensava: o chão certo mais perto de onde estava; só depois a área inteira
local function outra(a)
  if X.fia() and r and r.x then return refaz() end
  if r and r.x and G.porArea then
    daArea(1, N, a); local l = G.porArea[a.id]; local o = {}
    for raio = 30, 90, 30 do
      for _, i in ipairs(l) do local c = G.cel[i]; local x, y = G.x + (c % G.w + .5) * G.c, G.y + (fl(c / G.w) + .5) * G.c; if (x - r.x) ^ 2 + (y - r.y) ^ 2 < raio * raio and math.abs(G.z[i] - r.z) < 30 then o[#o + 1] = i end end
      if #o > 12 then for k = 1, fl(N * .8) do novo(X.pp[k], o[rnd(#o)]) end; return end
    end
    X.perto, X.firme = nil, 0
  else daArea(1, N, a) end
end
local function confere()
  local a = area()
  if a then
    local t = 0
    for k = 1, N do local p = X.pp[k]; local c = a[G.a[p.i]] or 1; if c == 1 and (G.a[p.i] ~= 0 or not a.algum) then t = t + p.p end; p.p = p.p * c end
    -- na porta entre duas áreas o jogo demora um pouco a trocar o nome: só desiste depois de um tempo
    X.fora = a.algum and t < .03 and (X.fora or 0) + 1 or 0
    -- com o passo medido e o lugar já certo, um nome que não bate pesa pouco: pode ser falha do nosso mapa
    if X.fora > (X.fia() and 40 or 6) then X.fora = 0; outra(a) else local w = soma(); if w < N * .55 then sorteia(w) end end
  end
  ve("target"); ve("focus"); ve("pettarget"); for i = 1, 4 do ve("party" .. i .. "target") end
  -- elevador: quem está ao pé dele pode ter subido ou descido
  for _, l in ipairs(G.l) do for k = 1, N do local p = X.pp[k]; if (p.x - l[1]) ^ 2 + (p.y - l[2]) ^ 2 < 100 and rnd() < .06 then
    local z = G.z[p.i]; local w = math.abs(z - l[3]) < 9 and l[4] or math.abs(z - l[4]) < 9 and l[3]; local i = w and piso(p.x, p.y, w, 9, 9) or w and piso(l[1], l[2], w, 9, 9)
    if i then p.i = i; if not piso(p.x, p.y, w, 9, 9) then p.x, p.y = l[1], l[2] end end end end end
end
-- o grupo mais forte de palpites
local function resume()
  local g, mp, mk = {}, 0, nil
  for k = 1, N do local p = X.pp[k]; local z = G.z[p.i]; local c = fl(p.x / 12) * 1e8 + fl(p.y / 12) * 1e3 + fl(z / 9); local v = g[c]; if not v then v = { 0, 0, 0, 0 }; g[c] = v end
    v[1], v[2], v[3], v[4] = v[1] + p.p, v[2] + p.p * p.x, v[3] + p.p * p.y, v[4] + p.p * z; if v[1] > mp then mp, mk = v[1], v end end
  if not mk then return end
  local x, y, z = mk[2] / mk[1], mk[3] / mk[1], mk[4] / mk[1]; local s, sx, sy, sz, sq = 0, 0, 0, 0, 0
  for _ = 1, 2 do
    s, sx, sy, sz, sq = 0, 0, 0, 0, 0
    for k = 1, N do local p = X.pp[k]; local h = G.z[p.i]; local q = (p.x - x) ^ 2 + (p.y - y) ^ 2; if q < 625 and math.abs(h - z) < 10 then s, sx, sy, sz, sq = s + p.p, sx + p.p * p.x, sy + p.p * p.y, sz + p.p * h, sq + p.p * q end end
    if s <= 0 then return end; x, y, z = sx / s, sy / s, sz / s
  end
  r = r or {}; r.x, r.y, r.z, r.c, r.raio = x, y, z, s, sqrt(sq / s)
  -- começou sem saber: só confia depois de alguns segundos andando com quase todos os palpites juntos
  if not X.perto then X.firme = s > .85 and (X.firme or 0) + (GetUnitSpeed("player") > 0 and (N > NB * 2 and 3 or 1) or 0) or 0; if X.firme > 20 then X.perto = true end end
  if X.perto then X.teve = true end
  if s > .5 and X.perto then local t = D.db.dgPos or {}; D.db.dgPos = t; t.m, t.x, t.y, t.z = G.m, fl(x), fl(y), fl(z) end
end

-- ===== para que lado anda =====
local tec = {}
local function liga(n, k) if _G[n .. "Start"] and _G[n .. "Stop"] then hooksecurefunc(n .. "Start", function() tec[k] = true; if k == "f" or k == "t" then tec.auto = nil end end); hooksecurefunc(n .. "Stop", function() tec[k] = nil end) end end
for n, k in pairs({ MoveForward = "f", MoveBackward = "t", StrafeLeft = "e", StrafeRight = "d", TurnLeft = "ge", TurnRight = "gd", CameraOrSelectOrMove = "m1", TurnOrAction = "m2", MoveAndSteer = "f2" }) do liga(n, k) end
if ToggleAutoRun then hooksecurefunc("ToggleAutoRun", function() tec.auto = not tec.auto end) end
local function rumo()
  local olha = IsMouselooking and IsMouselooking()
  local f = ((tec.f or tec.f2 or tec.auto or tec.m1 and tec.m2) and 1 or 0) - (tec.t and 1 or 0)
  local e = ((tec.e or olha and tec.ge) and 1 or 0) - ((tec.d or olha and tec.gd) and 1 or 0)
  if f == 0 and e == 0 then f = 1 end -- seguindo alguém
  return math.atan2(e, f)
end
-- magias que mudam de lugar num instante
local PULA = { [1953] = { 20, 0 }, [100] = { 17, 0 }, [20252] = { 17, 0 }, [16979] = { 17, 0 }, [49376] = { 17, 0 }, [36554] = { 15, 0 }, [781] = { 14, math.pi } }
local pula = {}; for id, v in pairs(PULA) do local n = GetSpellInfo(id); if n then pula[n] = v end end
D.em("UNIT_SPELLCAST_SUCCEEDED", function(u, n)
  local v = G and u == "player" and not X.medido and pula[n]; if not v then return end
  local t = (GetPlayerFacing() or 0) + v[2]
  for k = 1, N do local p = X.pp[k]; local q = v[1] * (.55 + .6 * rnd()); for _ = 1, fl(q / 1.5) do local a, b = p.x + cos(t) * 1.5, p.y + sin(t) * 1.5; local i = piso(a, b, G.z[p.i], 4.2, 14); if not i then break end; p.x, p.y, p.i = a, b, i end end
end)

-- ===== relógio =====
-- o jogo diz a que distância está o último ping do minimapa: um ping ao entrar e a diferença entre duas leituras é
-- quanto o jogador andou de verdade. Ideia vista no addon Advanced Maps, de Zugbonk (zugbonk.com).
local DENTRO, FORA = { [0] = 300, 240, 180, 120, 80, 50 }, { [0] = 1400 / 3, 400, 1000 / 3, 800 / 3, 200, 400 / 3 } -- jardas que o minimapa mostra em cada zoom
local L = { espera = 0 }; X.L = L
local function cv(n) return tonumber(GetCVar and GetCVar(n) or "") end
function X.pinga() if Minimap and Minimap.PingLocation and Minimap.GetPingPosition then L.viu, L.x, L.d, L.pede = nil, nil, nil, 3; pcall(Minimap.PingLocation, Minimap, 0, 0) end end
D.em("MINIMAP_PING", function(u) L.x, L.espera = nil, .3; if not G then return end; L.viu = true end) -- ping novo, de qualquer um: a conta recomeça dele
local function escala() L.d, L.x, L.af, L.as, L.voto = nil, nil, 0, 0, 0 end
for _, e in ipairs({ "MINIMAP_UPDATE_ZOOM", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do D.em(e, escala) end
-- quanto andou desde a última leitura; nada = não dá para saber por aqui
local function mede(dt, v)
  if L.pede and not L.viu then L.pede = L.pede - dt; if L.pede < 0 then L.pede = nil; if not L.dois then X.pinga(); L.dois = true end end end
  if L.espera > 0 then L.espera = L.espera - dt; return end
  if not L.viu or cv("rotateMinimap") == 1 then L.x = nil; return end
  local z, x, y = Minimap:GetZoom(), Minimap:GetPingPosition(); if not x or not y or not DENTRO[z] then L.x = nil; return end
  if z ~= L.z then L.z = z; escala() end
  if not L.d then local i, o = cv("minimapInsideZoom"), cv("minimapZoom"); if i ~= o then L.d = z == i and DENTRO[z] or z == o and FORA[z] or nil end end
  local a, b = L.x, L.y; L.x, L.y = x, y; if not a then return end
  local dx, dy = b - y, x - a; local f = sqrt(dx * dx + dy * dy)
  -- a escala muda entre lugar coberto e aberto: a velocidade do personagem diz qual das duas vale
  if v > 0 and f > 0 then
    L.af, L.as = (L.af or 0) + f, (L.as or 0) + v * dt
    if L.as > 2.5 then local e = L.as / L.af; L.af, L.as = 0, 0; local w = math.abs(e / DENTRO[z] - 1) < .12 and DENTRO[z] or math.abs(e / FORA[z] - 1) < .12 and FORA[z] or nil
      -- raspando na parede a conta engana: para trocar uma escala já sabida, quatro medidas seguidas iguais
      if not L.d then L.d = w elseif w and w ~= L.d then L.voto = (L.voto or 0) + 1; if L.voto >= 4 then L.d, L.voto = w, 0 end else L.voto = 0 end
    end
  end
  -- corre e a leitura não muda: parede, por um instante; depois disso o ping não está valendo
  if v > 0 and f == 0 then L.para = (L.para or 0) + dt; if L.para > 4 then return end else L.para = 0 end
  if L.d then return dx * L.d, dy * L.d, f * L.d end
end

local q = CreateFrame("Frame"); q:Hide()
local ex
local s, sx, sy, t1, t2 = 0, 0, 0, 0, 0
local function passo(dt)
  local v = GetUnitSpeed and GetUnitSpeed("player") or 0
  local mx, my, md = mede(dt, v); if mx and ex == false and s > 0 or not mx and ex and s > 0 then anda(sqrt(sx * sx + sy * sy), math.atan2(sy, sx), ex); s, sx, sy = 0, 0, 0 end
  ex = mx and true or false; X.medido = ex; if mx then X.sem = 0 else X.sem = X.sem + v * dt end
  if mx then if md > 6 and md > v * dt * 3 then salta(mx, my) elseif md > 0 then sx, sy, s = sx + mx, sy + my, s + md end
  elseif v > 0 and GetPlayerFacing and not (UnitOnTaxi and UnitOnTaxi("player")) then local a = (GetPlayerFacing() or 0) + rumo(); sx, sy, s = sx + cos(a) * v * dt, sy + sin(a) * v * dt, s + v * dt end
  t1, t2 = t1 + dt, t2 + dt
  if s > (N > NB * 2 and 2.5 or 1) or s > 0 and v == 0 then local d = sqrt(sx * sx + sy * sy); if d > .05 then anda(d, math.atan2(sy, sx), ex) end; s, sx, sy = 0, 0, 0 end
  if t2 > .5 then t2 = 0; confere(); P.alaCerta() end
  if X.refez and X.refez > 0 then X.refez = math.max(0, X.refez - dt / 40) end
  if t1 > (N > NB * 2 and .6 or .2) then t1 = 0; resume() end
end
q:SetScript("OnUpdate", function(_, dt) passo(dt > .5 and .5 or dt) end); X.passo = passo
D.em("UPDATE_MOUSEOVER_UNIT", function() if G then ve("mouseover") end end)
D.em("PLAYER_TARGET_CHANGED", function() if G then ve("target") end end)

-- por qual porta entrou: o último lugar do lado de fora, ou a ala que o Dungeon Finder anunciou
local LFG = { [34] = "dm-east", [36] = "dm-west", [38] = "dm-north", [18] = "sm-graveyard", [163] = "sm-armory", [164] = "sm-cathedral", [165] = "sm-library", [40] = "strat-live", [274] = "strat-undead", [32] = "lbrs", [44] = "ubrs" }
local rua, convite = {}, nil
D.em("LFG_PROPOSAL_SHOW", function() local ok, _, id = GetLFGProposal(); convite = ok and LFG[id] or nil end)
local ronda = CreateFrame("Frame"); local tr, td = 0, 0
local function olhaRua(dt)
  tr, td = tr + dt, td + dt; if tr < .4 then return end; tr = 0
  if P.dentro or not GetMapInfo or WorldMapFrame and WorldMapFrame:IsShown() then return end
  local x, y = GetPlayerMapPosition("player"); local z = D.posZ[GetMapInfo() or ""]
  if (not z or (x or 0) + (y or 0) == 0) and td > 3 then td = 0; SetMapToCurrentZone(); x, y = GetPlayerMapPosition("player"); z = D.posZ[GetMapInfo() or ""] end
  if z and (x or 0) + (y or 0) > 0 then rua.m, rua.x, rua.y, rua.t = z[1], z[4] - y * (z[4] - z[5]), z[2] - x * (z[2] - z[3]), GetTime() end
end
ronda:SetScript("OnUpdate", function(_, dt) olhaRua(dt) end); X.olhaRua = olhaRua
-- portas possíveis; segundo valor: veio teleportado (pode estar em qualquer lugar)
local function portas()
  local lfg = IsPartyLFG and IsPartyLFG()
  if rua.t and GetTime() - rua.t <= 90 then
    local m, perto, tem = 1e9, nil, nil
    for _, e in ipairs(G.e) do if e[6] then tem = true; if e[5] == rua.m then local q = sqrt((e[6] - rua.x) ^ 2 + (e[7] - rua.y) ^ 2); if q < m then m, perto = q, e end end end end
    if m < 70 then return { perto } end
    return nil, lfg or tem and m > 300 or false
  end
  return nil, lfg and true or false
end
local function aAla(id) local d = id and P.porId[id]; if d and #P.porMapa[d.m] > 1 then P.dentro = d; P.ala[d.m] = d.id end end

local fora -- já esteve fora da dungeon desde que abriu o jogo: a próxima entrada é pela porta
D.em("PLAYER_ENTERING_WORLD", function()
  if not D.db then return end
  local d = P.dentro; s, sx, sy = 0, 0, 0
  if not d then fora = true; G, r = nil, nil; X.pp = {}; q:Hide(); return end
  if not D.pos[d.m] then G, r = nil, nil; q:Hide(); return end
  if not G or G.m ~= d.m then G = abre(d.m) end
  r = nil; X.G = G; local t = D.db.dgPos
  X.ala, X.teve, X.sem = nil, nil, 1e9; local l, tele; if fora then l, tele = portas() end
  if tele and convite then l = {}; for _, e in ipairs(G.e) do if e[4] == convite then l[#l + 1] = e end end; if #l == 0 then l = nil end end
  if l then local antes = P.dentro; aAla(l[1][4]); if P.dentro ~= antes then P.chega(P.dentro, P.dif) end end -- todas as portas da lista são da mesma ala
  if tele then X.talvez(l and l[1][4]) elseif fora then X.entrada(l) elseif t and t.m == d.m then volta(1, N, t.x, t.y, t.z, 6); X.perto = true else X.perdido() end
  rua.t, convite = nil, nil; fora = nil; resume(); L.dois = nil; X.pinga(); q:Show(); X.anota(tele and "teleporte" or fora == false and "porta" or "entrou")
end)

-- registro curto, para descobrir depois o que houve quando a posição falha (fica no dgfneer.lua do próprio jogador)
local tl = 0
local function anota(t)
  local l = D.db and D.db.dgLog; if not l then if not D.db then return end; l = {}; D.db.dgLog = l end
  local z = Minimap and Minimap.GetZoom and Minimap:GetZoom(); local a, b; if Minimap and Minimap.GetPingPosition then a, b = Minimap:GetPingPosition() end
  l[#l + 1] = string.format("%s %s %s med=%s viu=%s d=%s z=%s i=%s o=%s rot=%s p=%.4f,%.4f v=%.1f N=%s c=%.2f perto=%s em=%s,%s ruim=%.1f [%s|%s]", date and date("%d %H:%M:%S") or "", t, tostring(G and G.m), tostring(X.medido), tostring(L.viu), tostring(L.d), tostring(z), tostring(cv("minimapInsideZoom")), tostring(cv("minimapZoom")), tostring(cv("rotateMinimap")), a or 0, b or 0, GetUnitSpeed("player") or 0, tostring(N), r and r.c or 0, tostring(X.perto), r and r.x and fl(r.x) or "?", r and r.y and fl(r.y) or "?", X.ruim or 0, GetSubZoneText and GetSubZoneText() or "", GetMinimapZoneText and GetMinimapZoneText() or "")
  while #l > 150 do table.remove(l, 1) end
end
X.anota = anota
local reg = CreateFrame("Frame"); reg:SetScript("OnUpdate", function(_, dt) if not G then return end; tl = tl + dt; if tl > 6 then tl = 0; anota("-") end end)

-- ===== para o mapa =====
function D.posAgora() return r end
local function folha(d, x, y, z)
  for k, a in ipairs(d.a) do local t = a.i and D.posT[a.i]; if t and z >= t[5] and z < t[6] and y >= t[7] and y < t[8] then local u, v = t[1] + t[2] * y, t[3] + t[4] * x; if u > 0 and u < 1 and v > 0 and v < 1 then return k, u, v, math.abs(t[2]) end end end
end
X.folha = folha
-- a dungeon tem posição calculada?
function P.calcula(d) return d and not d.a[1].g and D.pos[d.m] and true or false end
-- jardas até o caminho mais perto daquela dungeon
local function longe(d, x, y, z)
  local k, u, v = folha(d, x, y, z); if not k then return 1e9 end
  local t, m = D.posT[d.a[k].i], 1e9
  for _, b in ipairs(d.ordem) do for _, s in ipairs(b.rt or {}) do if s.a == k then
    for i = 1, #s do local a, c = s[i], s[i + 1] or s[i]; for n = 0, 3 do local q = ((a[1] + (c[1] - a[1]) * n / 4 - u) / t[2]) ^ 2 + ((a[2] + (c[2] - a[2]) * n / 4 - v) / t[4]) ^ 2; if q < m then m = q end end end end end end
  return sqrt(m)
end
-- em que ala o jogador está: a do caminho mais perto (os mapas das alas se cobrem, então estar dentro do desenho não basta)
local function qualAla()
  if not r or not r.x or r.c < .8 or not X.perto then return end
  local m, qual, tem = 1e9, nil, nil
  for _, d in ipairs(P.porMapa[G.m]) do local q = longe(d, r.x, r.y, r.z); if d.id == X.ala then tem = q; q = q - 20 end; if q < m then m, qual = q, d end end
  return m < 90 and qual or nil
end
-- andar, x, y, raio (em parte da largura do mapa), certeza de 0 a 1
function P.pos(d)
  if not G or not r or not r.x or not P.dentro or d.m ~= G.m or X.ala and X.ala ~= d.id then return end
  local k, u, v, e = folha(d, r.x, r.y, r.z); if k then return k, u, v, math.max(3, r.raio) * e, X.perto and r.c or 0, (X.teve and r.c > .25 or r.c > .5 or X.lugar and r.c > .02) and not (X.perto and r.c >= .4) end
end
-- dungeon com alas: descobre em qual está; devolve a ala quando ela muda
function P.alaCerta()
  if not G or not P.dentro or #P.porMapa[G.m] < 2 then return end
  local d = qualAla(); if not d or d.id == X.ala then return end
  -- duas olhadas seguidas na mesma ala antes de trocar
  if X.quaseAla ~= d.id then X.quaseAla = d.id; return end
  X.ala = d.id; local novo = P.dentro ~= d; P.dentro = d; P.ala[d.m] = d.id; return novo and d or nil
end
-- onde está, quando o mapa aberto é de outra ala
function P.outraAla(d) return G and X.ala and d.m == G.m and X.ala ~= d.id and P.porId[X.ala] or nil end
-- a pessoa disse em que ala está: procura só nela (metade nas entradas, metade no resto)
function P.naAla(d)
  if not G or d.m ~= G.m or X.ala then return end
  local e, a = {}, area(); for _, x in ipairs(G.e) do if x[4] == d.id then e[#e + 1] = x end end
  local velho = {}; for k = 1, fl(N / 4) do local p = X.pp[k * 4]; velho[k] = { x = p.x, y = p.y, i = p.i, k = p.k, v = p.v } end
  X.entrada(e)
  for k = #e > 0 and fl(N / 2) + 1 or 1, N do
    for _ = 1, 80 do local i = rnd(G.q); local x, y = lugar(i); if folha(d, x, y, G.z[i]) and (not a or (a[G.a[i]] or 1) > .8 or rnd() < .01) then novo(X.pp[k], i, x, y); break end end
    X.pp[k].p = 1 / N
  end
  -- a pessoa pode ter clicado na ala errada: um quarto continua onde estava
  for k, p in ipairs(velho) do p.p = 1 / N; X.pp[k * 4] = p end
  X.perto, X.porta, X.firme, X.ruim, X.fora = nil, nil, 0, 0, 0; r = nil; resume()
end
-- "Estou aqui": a pessoa aponta no mapa
function P.aqui(d, k, u, v)
  X.anota("aqui antes")
  local t = G and d.m == G.m and D.posT[d.a[k].i or ""]; if not t then return end
  local y, x = (u - t[1]) / t[2], (v - t[3]) / t[4]; local l = {}
  for i = 1, G.q do local z = G.z[i]; if z >= t[5] and z < t[6] then local c = G.cel[i]; local a, b = G.x + (c % G.w + .5) * G.c, G.y + (fl(c / G.w) + .5) * G.c; if (a - x) ^ 2 + (b - y) ^ 2 < 144 then l[#l + 1] = i end end end
  if #l == 0 then return end
  for n = 1, N do novo(X.pp[n], l[rnd(#l)]); X.pp[n].p = 1 / N end; X.ruim, X.fora, X.perto, X.porta = 0, 0, true, true; r = nil; resume(); if #P.porMapa[d.m] > 1 then X.ala, P.dentro, P.ala[d.m] = d.id, d, d.id end; return true
end
