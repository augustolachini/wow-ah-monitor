-- Opções: um clique troca o valor; tudo fica salvo.
local _, D = ...
local TR = D.L
local T, K, H = D.T, D.T.cor, D.T.hex
local bts = {}
local function sn(k, tit, exp) return { sn = true, tit = tit, exp = exp, ler = function(c) return c[k] and TR"Sim" or TR"Não", c[k] end, troca = function(c) c[k] = not c[k] end } end
local function gira(k, vs, ns, tit, exp)
  local function onde(c) for i, v in ipairs(vs) do if v == c[k] then return i end end return 1 end
  return { tit = tit, exp = exp, ler = function(c) return ns[onde(c)] end, troca = function(c) c[k] = vs[onde(c) % #vs + 1] end }
end
function D.opcoes()
  return {
    sn("abrir", TR"Abrir junto com a AH", TR"Mostra o dgfneer assim que tu fala com o leiloeiro."),
    sn("confirma", TR"Confirmar antes do buyout", TR"Pede um segundo clique mostrando o valor. Desligado, compra no primeiro."),
    gira("baixa", { 1, 2, 3, 4, 5 }, { TR"Automático", TR"Igual ao menor", TR"1 cobre", "1%", "5%" }, TR"Quanto baixar do concorrente", TR"Usado no preço sugerido ao vender. Automático baixa 0,1%."),
    gira("desc", { 0, 5, 10, 25, 50 }, { TR"Igual ao buyout", TR"5% menor", TR"10% menor", TR"25% menor", TR"50% menor" }, TR"Bid inicial ao vender", TR"Menor que o buyout, alguém pode levar pelo bid."),
    sn("dPreco", TR"Preço na dica do item", TR"Normal de 30 dias e menor preço na AH."),
    sn("dVend", TR"Preço do vendedor na dica", TR"Quanto um vendedor comum paga pelo item."),
    sn("dDes", TR"Desencantar na dica", TR"Quanto rendem, em média, os materiais. Não confere se o item pode mesmo ser desencantado."),
    gira("mini", { "mouse", "sempre", "nunca" }, { TR"Com o mouse", TR"Sempre", TR"Nunca" }, TR"Ícone no minimapa", TR"Com o mouse: só aparece quando tu passa o mouse no minimapa. Arraste para mudar de lugar."),
    { tit = TR"Idioma", exp = TR"Trocar recarrega a tela.", ler = function(c) return c.en and "English" or "Português" end, troca = function(c)
      if InCombatLockdown() or D.scan.est ~= "parado" then return D.msg(TR"Espere o combate ou o scan terminar.") end
      c.en = not c.en; ReloadUI() end },
    { tit = TR"Visual", exp = TR"Blizzard usa as cores e as peças do próprio jogo. Trocar recarrega a tela.", ler = function(c) return c.blizz and "Blizzard" or "dgfneer", c.blizz end, troca = function(c)
      if InCombatLockdown() or D.scan.est ~= "parado" then return D.msg(TR"Espere o combate ou o scan terminar.") end
      c.blizz = not c.blizz; ReloadUI() end },
  }
end
D.tela("opcoes", TR"Opções", TR"Opções", function(f)
  local OPS = D.opcoes()
  local c = T.quadro(f, f.w, #OPS * 38 + 12, K.sup, K.linha, 12); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  for i, o in ipairs(OPS) do
    local y = -8 - (i - 1) * 38
    local t = T.texto(c, 13); t:SetPoint("TOPLEFT", c, "TOPLEFT", 16, y - 5); t:SetText(o.tit)
    local e = T.texto(c, 11, K.mudo2); e:SetPoint("TOPLEFT", c, "TOPLEFT", 16, y - 21); e:SetText(o.exp)
    local b = T.botao(c, 130, 26, "", function() o.troca(D.db.cfg); f.pinta() end); b:SetPoint("TOPRIGHT", c, "TOPRIGHT", -14, y - 5); bts[i] = b; b.o = o
  end
  local d = T.quadro(f, f.w, f.a - #OPS * 38 - 24, K.sup, K.linha, 12); d:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  local x = T.texto(d, 12, K.mudo, "LEFT", f.w - 32); x:SetPoint("TOPLEFT", d, "TOPLEFT", 16, -12)
  x:SetText(H.txt .. TR"Atalhos|r\n" .. TR"Alt+clique num item da bag: vender.  Shift+clique: procurar.  Ctrl+clique numa linha: provar.\n"
    .. TR"Na busca: \"saronite ore\" com aspas acha só o nome exato. i200 mostra item level 200 ou mais, e i200-213 só essa faixa.")
  function f.pinta() for _, b in ipairs(bts) do local t, on = b.o.ler(D.db.cfg); b:Texto(t); b:Liga(on) end end
end, function(f) f.pinta() end)
