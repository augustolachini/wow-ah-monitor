-- Opções: um clique troca o valor; tudo fica salvo.
local _, D = ...
local TR = D.L
local T, K, H = D.T, D.T.cor, D.T.hex
local bts = {}
local function sn(k, tit, exp) return { sn = true, tit = tit, exp = exp, ler = function(c) return c[k] and TR"Sim" or TR"Não", c[k] end, troca = function(c) c[k] = not c[k] end } end
local function gira(k, vs, ns, tit, exp)
  local function onde(c) for i, v in ipairs(vs) do if v == c[k] then return i end end return 1 end
  return { k = k, tit = tit, exp = exp, ler = function(c) return ns[onde(c)], type(vs[1]) == "boolean" and c[k] and true or nil end, troca = function(c) c[k] = vs[onde(c) % #vs + 1] end }
end
local function dg(o, depois) local t = o.troca; o.troca = function(c) t(c); if not c[o.k] then c[o.k] = nil end; depois() end; o.liga = true; return o end
function D.opcoes()
  return {
    sn("abrir", TR"Abrir junto com a AH", TR"Mostra o dgfneer assim que tu fala com o leiloeiro."),
    sn("confirma", TR"Confirmar antes do buyout", TR"Pede um segundo clique mostrando o valor. Desligado, compra no primeiro."),
    gira("baixa", { 1, 2, 3, 4, 5 }, { TR"Automático", TR"Igual ao menor", TR"1 cobre", "1%", "5%" }, TR"Quanto baixar do concorrente", TR"Usado no preço sugerido ao vender. Automático baixa 0,1%."),
    gira("desc", { 0, 5, 10, 25, 50 }, { TR"Igual ao buyout", TR"5% menor", TR"10% menor", TR"25% menor", TR"50% menor" }, TR"Bid inicial ao vender", TR"Menor que o buyout, alguém pode levar pelo bid."),
    sn("dPreco", TR"Preço na dica do item", TR"Normal de 30 dias e menor preço na AH."),
    sn("dVend", TR"Preço do vendedor na dica", TR"Quanto um vendedor comum paga pelo item."),
    sn("dDes", TR"Desencantar na dica", TR"Quanto rendem, em média, os materiais. Não confere se o item pode mesmo ser desencantado."),
    sn("dStats", TR"Stats combinam na dica", TR"Diz se os stats da peça servem juntos para alguma classe."),
    gira("mini", { "mouse", "sempre", "nunca" }, { TR"Com o mouse", TR"Sempre", TR"Nunca" }, TR"Ícone no minimapa", TR"Com o mouse: só aparece quando tu passa o mouse no minimapa. Arraste para mudar de lugar."),
    { tit = TR"Mapa do dgfneer (dungeons e raids)", exp = TR"Lá dentro, a tecla do mapa (M) abre o nosso, com o caminho. Desligado, abre o do jogo.",
      ler = function(c) return c.mapaJogo and TR"Não" or TR"Sim", not c.mapaJogo end, troca = function(c) c.mapaJogo = not c.mapaJogo or nil; D.P.tecla() end },
    { tit = TR"Atualizar pelo site (extra)", exp = TR"Precisa de um programa à parte, o \"Jogar com dgfneer\", na pasta do addon. Sem ele, use Atualizar preços.",
      ler = function() return D.extra() and TR"Sim" or TR"Não", D.extra() end, troca = function(c) c.extra = not D.extra(); if not c.extra then D.ajuda = nil end end },
    { tit = TR"Idioma", exp = TR"Trocar recarrega a tela.", ler = function(c) return c.en and "English" or "Português" end, troca = function(c)
      if InCombatLockdown() or D.scan.est ~= "parado" then return D.msg(TR"Espere o combate ou o scan terminar.") end
      c.en = not c.en; ReloadUI() end },
    { tit = TR"Visual", exp = TR"Blizzard usa as cores e as peças do próprio jogo. Trocar recarrega a tela.", ler = function(c) return c.blizz and "Blizzard" or "dgfneer", c.blizz end, troca = function(c)
      if InCombatLockdown() or D.scan.est ~= "parado" then return D.msg(TR"Espere o combate ou o scan terminar.") end
      c.blizz = not c.blizz; ReloadUI() end },
    dg(gira("avisos", { false, "dbm", "todas" }, { TR"Não", TR"Onde falta o DBM", TR"Em todas" }, TR"Avisos de boss (dungeons e raids)", TR"O que fazer na hora do golpe, com barras de tempo. Funciona com ou sem o DBM instalado."), function() D.A.exemplo() end),
    dg(gira("cc", { false, "auto", "party" }, { TR"Não", TR"No meu grupo", TR"Só na party" }, TR"Avisar que não posso agir", TR"Stun, fear, silence, sheep: o grupo lê em inglês. No meu grupo: party, raid ou battleground, onde tu estiver."), function() D.G.exemplo() end),
  }
end
-- três grupos, como as partes da janela; os números são a ordem em D.opcoes()
local GRUPOS = { { "Auction House", { 1, 2, 3, 4, 5, 6, 7, 8, 11 } }, { TR"Dungeons e grupo", { 10, 14, 15 } }, { TR"Geral", { 9, 12, 13 } } }
local gb, aberto = {}, 1
D.tela("opcoes", TR"Opções", TR"Opções", function(f)
  local OPS = D.opcoes()
  local c = T.quadro(f, f.w, 9 * 38 + 12, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -36)
  local x = 0
  for g, s in ipairs(GRUPOS) do
    local b = T.botao(f, 150, 28, TR(s[1]), function() aberto = g; f.pinta() end); b:SetPoint("TOPLEFT", f, "TOPLEFT", x, 0); x = x + 156; gb[g] = b
    for i, n in ipairs(s[2]) do
      local o = OPS[n]; local l = CreateFrame("Frame", nil, c); l:SetWidth(f.w); l:SetHeight(38); l:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -6 - (i - 1) * 38)
      local t = T.texto(l, 13); t:SetPoint("TOPLEFT", l, "TOPLEFT", 16, -5); t:SetText(o.tit)
      local e = T.texto(l, 11, K.mudo2); e:SetPoint("TOPLEFT", l, "TOPLEFT", 16, -21); e:SetText(o.exp)
      local b = T.botao(l, 140, 26, "", function() o.troca(D.db.cfg); f.pinta() end); b:SetPoint("TOPRIGHT", l, "TOPRIGHT", -14, -6); b.o, b.g, b.l = o, g, l; bts[#bts + 1] = b
    end
  end
  local d = T.quadro(f, f.w, f.a - 36 - 9 * 38 - 18, K.sup, K.linha, 12); d:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  local x = T.texto(d, 12, K.mudo, "LEFT", f.w - 32); x:SetPoint("TOPLEFT", d, "TOPLEFT", 16, -12)
  x:SetText(H.txt .. TR"Atalhos|r\n" .. TR"Alt+clique num item da bag: vender.  Shift+clique: procurar.  Ctrl+clique numa linha: provar.\n"
    .. TR"Na busca: \"saronite ore\" com aspas acha só o nome exato. i200 mostra item level 200 ou mais, e i200-213 só essa faixa.")
  function f.pinta() for g, b in ipairs(gb) do b:Liga(g == aberto) end; for _, b in ipairs(bts) do if b.g == aberto then b.l:Show() else b.l:Hide() end; local t, on = b.o.ler(D.db.cfg); b:Texto(t); b:Liga(on) end end
  function f.grupo(g) aberto = g; f.pinta() end; D.opGrupo = f.grupo
end, function(f) f.pinta() end)
D.telas.opcoes.frase = function() return TR"Como o dgfneer funciona para ti. Tudo fica salvo." end
