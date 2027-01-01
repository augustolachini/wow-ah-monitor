-- Avisa o grupo, sempre em inglês, quando tu não pode agir (stun, fear, silence, sheep...). Desligado de fábrica: Opções > Dungeons e grupo.
local _, D = ...
local TR = D.L
local G = {}; D.G = G
local NOME = { S = "STUNNED", F = "FEARED", P = "POLYMORPHED", L = "ASLEEP", Z = "SAPPED", G = "FROZEN", I = "INCAPACITATED", Y = "BANISHED", H = "HORRIFIED", O = "DISORIENTED", M = "MIND CONTROLLED", C = "SILENCED" }
local ESCOLA = { [1] = "Physical", [2] = "Holy", [4] = "Fire", [8] = "Nature", [16] = "Frost", [32] = "Shadow", [64] = "Arcane" }
local tipo
-- a lista vem em diferenças, na base 36; só abre quando a opção está ligada
function G.tipo(id)
  if not tipo then
    tipo = {}
    for t, s in pairs(D.controle) do local n = 0; for x in s:gmatch("[^,]+") do n = n + tonumber(x, 36); tipo[n] = t end end
  end
  return tipo[id]
end
-- para onde vai: battleground, raid ou party, conforme onde se está. Nunca em /say
function G.canal()
  local m = D.db.cfg.cc; if not m then return end
  local raid, party = GetNumRaidMembers() > 0, GetNumPartyMembers() > 0
  if m == "party" then return party and "PARTY" or nil end
  local _, onde = IsInInstance()
  if onde == "pvp" then return "BATTLEGROUND" elseif raid and onde ~= "arena" then return "RAID" end
  return party and "PARTY" or nil
end
local function diz(t) local c = G.canal(); if c then SendChatMessage(t, c) end end
function G.frase(t, nome, seg) return "{rt8} " .. NOME[t] .. (seg and string.format(" %.0fs", seg) or "") .. " - can't " .. (t == "C" and "cast" or "act") .. " (" .. nome .. ")" end
local SEMMANA = { WARRIOR = true, ROGUE = true }
local ate, longo
local function ve()
  if not G.canal() then ate = nil; return end
  if UnitIsDeadOrGhost("player") then ate = nil; return end
  local _, classe = UnitClass("player"); local agora, fim, qual, nome, dur = GetTime()
  for i = 1, 40 do
    local n, _, _, _, _, d, e, _, _, _, id = UnitDebuff("player", i); if not n then break end
    local t = id and G.tipo(id)
    if t and not (t == "C" and SEMMANA[classe]) then
      e = (d or 0) > 0 and e or math.huge
      if not fim or e > fim then fim, qual, nome, dur = e, t, n, (d or 0) > 0 and e - agora or nil end
    end
  end
  if fim then
    -- um aviso por vez: outro stun por cima só avisa se prender por mais tempo
    if (not ate or fim > ate + 1) and (not dur or dur >= 1.5) then
      diz(G.frase(qual, nome, dur)); longo = longo or ate or not dur or dur >= 3; ate = fim
    end
  elseif ate then
    ate = nil; if longo then diz("{rt4} I can act again") end; longo = nil
  end
end
D.em("UNIT_AURA", function(u) if u == "player" and D.db and D.db.cfg.cc then ve() end end)
-- cast interrompido: a escola de magia fica presa alguns segundos
D.em("COMBAT_LOG_EVENT_UNFILTERED", function(_, ev, _, _, _, para, _, _, _, nome, _, _, _, escola)
  if ev ~= "SPELL_INTERRUPT" or not D.db or not D.db.cfg.cc or para ~= UnitGUID("player") then return end
  diz("{rt8} INTERRUPTED - " .. (ESCOLA[escola] and ESCOLA[escola] .. " spells locked" or "can't cast") .. " (" .. (nome or "?") .. ")")
end)
function G.exemplo()
  if D.db.cfg.cc then D.msg(TR"O grupo vai ler: " .. G.frase("S", "Kidney Shot", 6)) end
end
