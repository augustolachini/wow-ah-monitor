-- dgfneer: base do addon (dinheiro, banco, eventos). Código próprio, escrito do zero.
local _, D = ...
D.versao = "0.17.0"
D.base = DGFNEER_HIST or { t = 0, itens = {} }
D.semDados = not DGFNEER_HIST -- a pasta dgfneer_historico não veio junto ou está desligada
local floor, fmt = math.floor, string.format

function D.msg(t) DEFAULT_CHAT_FRAME:AddMessage("|cff2fb8b6dgfneer|r: " .. t) end

local function milhar(n)
  local s = fmt("%d", n)
  while true do local r, k = s:gsub("^(%d+)(%d%d%d)", "%1.%2"); s = r; if k == 0 then return s end end
end
D.num = function(n) return milhar(floor(n + .5)) end

D.moeda = { "|cffc9b49fg|r", "|cff8f9796s|r", "|cff8f9796c|r" }
-- cobre -> "2g 38s". Acima de 100g só o ouro; abaixo de 1g, prata e cobre.
function D.din(c, sinal)
  local pre = ""
  if c < 0 then pre = "-" elseif sinal then pre = "+" end
  c = floor(math.abs(c) + .5)
  local g, s, k = floor(c / 10000), floor(c / 100) % 100, c % 100
  local G, S, K = unpack(D.moeda)
  if g >= 100 then return pre .. milhar(floor(c / 10000 + .5)) .. G end
  if g > 0 then return pre .. g .. G .. " " .. fmt("%02d", s) .. S end
  if s > 0 then return pre .. s .. S .. (k > 0 and " " .. fmt("%02d", k) .. K or "") end
  return pre .. k .. K
end

-- valor exato para pôr num campo: "1234g 50s 20c"
function D.exato(c)
  c = floor(c + .5); local g, s, k = floor(c / 10000), floor(c / 100) % 100, c % 100
  local t = (g > 0 and g .. "g " or "") .. (s > 0 and s .. "s " or "") .. (k > 0 and k .. "c" or "")
  return t == "" and "0c" or (t:gsub(" $", ""))
end
-- "6g 50s", "6,5" ou "6.5" (ouro) -> cobre; nil se não der para entender
function D.lerDin(t)
  t = (t or ""):lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%s", "")
  if t == "" then return nil end
  t = t:gsub("(%d)%.(%d%d%d)g", "%1%2g") -- "1.234g"
  local n = t:gsub(",", "."):gsub("^([%d%.]+)g$", "%1")
  if n:match("^%d+%.?%d*$") then return floor(tonumber(n) * 10000 + .5) end
  if t:gsub("%d+[gsc]", "") ~= "" then return nil end
  local v = { g = 0, s = 0, c = 0 }
  for q, u in t:gmatch("(%d+)([gsc])") do v[u] = v[u] + tonumber(q) end
  return v.g * 10000 + v.s * 100 + v.c
end

function D.pct(v) return fmt("%d%%", floor(v * 100 + .5)) end
function D.quando(t)
  local d = time() - t
  if d < 90 then return D.L("agora") elseif d < 5400 then return floor(d / 60 + .5) .. " min" elseif d < 129600 then return floor(d / 3600 + .5) .. " h" end
  return floor(d / 86400 + .5) .. D.L(" dias")
end
-- chave do item: o número. Com sufixo ("of the Bear") vira "número:sufixo", porque cada sufixo tem o seu preço
function D.id(link)
  if not link then return nil end
  local id, suf = link:match("item:(%d+):?%-?%d*:?%-?%d*:?%-?%d*:?%-?%d*:?%-?%d*:?(%-?%d*)")
  if not id then return nil end
  return suf ~= "" and suf ~= "0" and id .. ":" .. suf or tonumber(id)
end
function D.raiz(id) return tonumber(id) or tonumber((tostring(id):match("^%d+"))) end
-- o que o GetItemInfo entende
function D.item(id)
  local r, suf = tostring(id):match("^(%d+):(%-?%d+)$")
  return r and "item:" .. r .. ":0:0:0:0:0:" .. suf or id
end
function D.icone(id) return id and GetItemIcon(D.raiz(id)) or "Interface\\Icons\\INV_Misc_QuestionMark" end

-- eventos: D.em("EVENTO", função)
local ouvintes, q = {}, CreateFrame("Frame")
function D.em(ev, f)
  if not ouvintes[ev] then ouvintes[ev] = {}; q:RegisterEvent(ev) end
  table.insert(ouvintes[ev], f)
end
q:SetScript("OnEvent", function(_, ev, ...) for _, f in ipairs(ouvintes[ev]) do f(...) end end)

-- avisos internos: D.quer("nome", função) / D.avisa("nome")
local av = {}
function D.quer(n, f) av[n] = av[n] or {}; table.insert(av[n], f) end
function D.avisa(n, ...) for _, f in ipairs(av[n] or {}) do f(...) end end

D.em("ADDON_LOADED", function(nome)
  if nome ~= "dgfneer" then return end
  DGFNEER_DB = DGFNEER_DB or {}
  D.db = DGFNEER_DB
  D.db.v, D.db.cfg, D.db.reinos = 1, D.db.cfg or {}, D.db.reinos or {}
  local c = D.db.cfg
  for k, v in pairs({ blizz = true, abrir = true, confirma = true, dPreco = true, dVend = true, dDes = true, dStats = true, baixa = 1, desc = 0, dur = 2, pilha = {}, listas = {}, recentes = {}, giro = { roi = 20, dia = 100, teto = true } }) do if c[k] == nil then c[k] = v end end
end)
D.em("PLAYER_LOGIN", function()
  local k = GetRealmName() .. "-" .. (UnitFactionGroup("player") or "?")
  local r = D.db.reinos[k] or { v = 2 }
  D.db.reinos[k] = r
  r.scans, r.hist = r.scans or {}, r.hist or {}
  r.postei, r.comprei, r.vistos = r.postei or {}, r.comprei or {}, r.vistos or {}
  for id, x in pairs(r.comprei) do if time() - x.t > 86400 then r.comprei[id] = nil end end
  D.reino, D.r, D.eu = k, r, UnitName("player")
  -- cada facção tem os seus dados no dgfneer_historico: fica só com os do personagem e solta o resto da memória
  local horde = DGFNEER_HIST_HORDE
  if horde and horde.reino == k then D.base = horde elseif D.base.reino and D.base.reino ~= k then D.base = { t = 0, itens = {} } end
  if DGFNEER_SERIE_HORDE and DGFNEER_SERIE_HORDE.reino == k then DGFNEER_SERIE = DGFNEER_SERIE_HORDE end
  -- arquivo antigo não diz o reino, e era sempre o da Alliance
  if DGFNEER_SERIE and (DGFNEER_SERIE.reino or "Lordaeron-Alliance") ~= k then DGFNEER_SERIE = nil end
  if D.site and D.site.reino ~= k then D.site = nil end
  -- quem acabou de instalar já abre com o último scan que veio no addon; vale até ter um mais novo
  local p = DGFNEER_PRONTO and DGFNEER_PRONTO[k]
  if p and (not D.site or p.t > D.site.t) then D.site = p end
  DGFNEER_HIST, DGFNEER_HIST_HORDE, DGFNEER_SERIE_HORDE, DGFNEER_PRONTO = nil, nil, nil, nil
  D.avisa("pronto")
end)
-- "Atualizar pelo site" é um extra: só aparece para quem ligou em Opções ou já usa o "Jogar com dgfneer"
function D.extra() local e = D.db.cfg.extra; if e ~= nil then return e end; return D.ajuda ~= nil end
D.em("AUCTION_HOUSE_SHOW", function() D.naAH = true; D.avisa("ah", true) end)
D.em("AUCTION_HOUSE_CLOSED", function() D.naAH = false; D.avisa("ah", false) end)

SLASH_DGFNEER1, SLASH_DGFNEER2 = "/dgf", "/dgfneer"
SlashCmdList["DGFNEER"] = function(t)
  t = (t or ""):lower()
  if t == "scan" then D.scan.iniciar()
  else D.alternar() end
end
