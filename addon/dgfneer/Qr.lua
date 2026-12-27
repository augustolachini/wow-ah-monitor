-- QR code em Lua puro (modo byte, correção L), seguindo a norma ISO/IEC 18004. Código próprio.
-- D.qr(texto) devolve a matriz m[linha][coluna] = true (preto) e o lado dela.
local _, D = ...
local xor, floor = bit.bxor, math.floor
local ECC = { 7, 10, 15, 20, 26, 18, 20, 24, 30, 18, 20, 24, 26, 30, 22, 24, 28, 30, 28, 28, 28, 28, 30, 30, 26, 28, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30 }
local BLO = { 1, 1, 1, 1, 1, 2, 2, 2, 2, 4, 4, 4, 4, 4, 6, 6, 6, 6, 7, 8, 8, 9, 9, 10, 12, 12, 12, 13, 14, 15, 16, 17, 18, 19, 19, 20, 21, 22, 24, 25 }

local EXP, LOG = {}, {}
do local x = 1; for i = 0, 254 do EXP[i], EXP[i + 255], LOG[x] = x, x, i; x = x * 2; if x > 255 then x = xor(x, 285) end end end
local function vezes(a, b) if a == 0 or b == 0 then return 0 end return EXP[LOG[a] + LOG[b]] end

local function totalBytes(v)
  local r = (16 * v + 128) * v + 64
  if v >= 2 then local n = floor(v / 7) + 2; r = r - ((25 * n - 10) * n - 55); if v >= 7 then r = r - 36 end end
  return floor(r / 8)
end
local function cabe(v) return totalBytes(v) - ECC[v] * BLO[v] - (v < 10 and 2 or 3) end -- bytes de texto

-- dados com os bytes de correção, já intercalados
local function palavras(s, v)
  local dados, cap = {}, totalBytes(v) - ECC[v] * BLO[v]
  local ac, nb = 0, 0
  local function poe(val, n) for i = n - 1, 0, -1 do ac = ac * 2 + floor(val / 2 ^ i) % 2; nb = nb + 1; if nb == 8 then dados[#dados + 1] = ac; ac, nb = 0, 0 end end end
  poe(4, 4); poe(#s, v < 10 and 8 or 16)
  for i = 1, #s do poe(s:byte(i), 8) end
  poe(0, 4)
  local k = 0; while #dados < cap do dados[#dados + 1] = k % 2 == 0 and 236 or 17; k = k + 1 end
  -- polinômio gerador
  local ne, g = ECC[v], { 1 }
  for i = 0, ne - 1 do
    local n = {}
    for j = 1, #g + 1 do n[j] = xor(g[j] or 0, j > 1 and vezes(g[j - 1], EXP[i]) or 0) end
    g = n
  end
  local nb2 = BLO[v]; local curto = floor(cap / nb2); local longos = cap % nb2
  local bl, ec, p = {}, {}, 1
  for b = 1, nb2 do
    local n = curto + (b > nb2 - longos and 1 or 0); local d, r = {}, {}
    for i = 1, n do d[i] = dados[p]; p = p + 1 end
    for i = 1, ne do r[i] = 0 end
    for i = 1, n do
      local f = xor(d[i], r[1])
      for j = 1, ne do r[j] = xor(r[j + 1] or 0, vezes(g[j + 1], f)) end
    end
    bl[b], ec[b] = d, r
  end
  local o = {}
  for i = 1, curto + 1 do for b = 1, nb2 do if bl[b][i] then o[#o + 1] = bl[b][i] end end end
  for i = 1, ne do for b = 1, nb2 do o[#o + 1] = ec[b][i] end end
  return o
end

local MASC = {
  function(x, y) return (x + y) % 2 == 0 end, function(x, y) return y % 2 == 0 end, function(x) return x % 3 == 0 end, function(x, y) return (x + y) % 3 == 0 end,
  function(x, y) return (floor(x / 3) + floor(y / 2)) % 2 == 0 end, function(x, y) return x * y % 2 + x * y % 3 == 0 end,
  function(x, y) return (x * y % 2 + x * y % 3) % 2 == 0 end, function(x, y) return ((x + y) % 2 + x * y % 3) % 2 == 0 end,
}
function D.qrCabe(max) return cabe(max) end
function D.qr(s, max)
  local v = 1; while cabe(v) < #s do v = v + 1; if v > (max or 40) then return nil end end
  local n = v * 4 + 17
  local m, fixo = {}, {}
  for y = 0, n - 1 do m[y], fixo[y] = {}, {} end
  local function p(x, y, c) if x >= 0 and y >= 0 and x < n and y < n then m[y][x] = c; fixo[y][x] = true end end
  for i = 0, n - 1 do p(6, i, i % 2 == 0); p(i, 6, i % 2 == 0) end
  for _, c in ipairs({ { 3, 3 }, { n - 4, 3 }, { 3, n - 4 } }) do
    for dy = -4, 4 do for dx = -4, 4 do local d = math.max(math.abs(dx), math.abs(dy)); p(c[1] + dx, c[2] + dy, d ~= 2 and d ~= 4) end end
  end
  if v >= 2 then
    local q = floor(v / 7) + 2
    local passo = v == 32 and 26 or math.ceil((v * 4 + 4) / (q * 2 - 2)) * 2
    local pos = { 6 }; for i = q, 2, -1 do pos[i] = n - 7 - (q - i) * passo end
    for i = 1, q do for j = 1, q do
      if not (i == 1 and j == 1 or i == 1 and j == q or i == q and j == 1) then
        for dy = -2, 2 do for dx = -2, 2 do p(pos[i] + dx, pos[j] + dy, math.max(math.abs(dx), math.abs(dy)) ~= 1) end end
      end
    end end
  end
  if v >= 7 then
    local r = v; for _ = 1, 12 do r = r * 2; if r >= 4096 then r = xor(r, 7973) end end
    local b = v * 4096 + r
    for i = 0, 17 do local c = floor(b / 2 ^ i) % 2 == 1; local x, y = n - 11 + i % 3, floor(i / 3); p(x, y, c); p(y, x, c) end
  end
  local function formato(k)
    local d = 8 + k; local r = d; for _ = 1, 10 do r = r * 2; if r >= 1024 then r = xor(r, 1335) end end
    local b = xor(d * 1024 + r, 21522); local function t(i) return floor(b / 2 ^ i) % 2 == 1 end
    for i = 0, 5 do p(8, i, t(i)) end
    p(8, 7, t(6)); p(8, 8, t(7)); p(7, 8, t(8))
    for i = 9, 14 do p(14 - i, 8, t(i)) end
    for i = 0, 7 do p(n - 1 - i, 8, t(i)) end
    for i = 8, 14 do p(8, n - 15 + i, t(i)) end
    p(8, n - 8, true)
  end
  formato(0)
  -- os dados sobem e descem em pares de colunas
  local w, bt, tot = palavras(s, v), 0, nil; tot = #w * 8
  local dir = n - 1
  while dir >= 1 do
    if dir == 6 then dir = 5 end
    for k = 0, n - 1 do for j = 0, 1 do
      local x = dir - j; local y = floor((dir + 1) / 2) % 2 == 0 and n - 1 - k or k
      if not fixo[y][x] then
        m[y][x] = bt < tot and floor(w[floor(bt / 8) + 1] / 2 ^ (7 - bt % 8)) % 2 == 1; bt = bt + 1
      end
    end end
    dir = dir - 2
  end
  -- máscara com menos blocos 2x2 iguais e mais perto de metade preto
  local melhor, nota
  for k = 1, 8 do
    local f, q, pre, ant = MASC[k], 0, 0, nil
    for y = 0, n - 1 do
      local l = {}
      for x = 0, n - 1 do
        local c = m[y][x]; if not fixo[y][x] and f(x, y) then c = not c end
        l[x] = c; if c then pre = pre + 1 end
        if ant and x > 0 and c == l[x - 1] and c == ant[x] and c == ant[x - 1] then q = q + 3 end
      end
      ant = l
    end
    q = q + math.abs(pre / (n * n) - .5) * 200
    if not nota or q < nota then melhor, nota = k, q end
  end
  local f = MASC[melhor]
  for y = 0, n - 1 do for x = 0, n - 1 do if not fixo[y][x] and f(x, y) then m[y][x] = not m[y][x] end end end
  formato(melhor - 1)
  return m, n, v
end
