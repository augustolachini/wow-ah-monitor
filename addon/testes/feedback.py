# Feedback de 01/01/2027: filtro de nível, Tab, campos de dinheiro, itens sem histórico, stats que combinam e o site como extra. DGF_ROTEIRO=feedback.py
lua("""function ACHA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==t and f:IsVisible() then return f end end end
function CLICA(t) local b=ACHA(t) assert(b,'sem botão '..t) b.scr.OnClick(b) end
function TEM(p) for _,f in ipairs(TODOS) do if f.tipo=='FontString' and f:IsVisible() and f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):find(p,1,true) then return f.txt end end end
function CAMPO(d) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='EditBox' and f.d and f.d.txt==d and f:IsVisible() then return f end end error('sem campo '..d) end
function ESCREVE(f,v) f.txt=v f.scr.OnTextChanged(f,true) end
function LINHAS() for _,x in ipairs(TODOS) do if x.dados and x:IsVisible() and x.dados[1] and x.dados[1].link and x.dados[1].k then return x.dados end end return {} end
AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1) NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<200000 do passo(.35) g=g+1 end rodar(2)""")
# 1. nível: só o de, só o até, os dois, ao contrário, e sem apertar Pesquisar
lua("NS.abrir('ah') ESCREVE(CAMPO('Nome do item'),'of the bear') CLICA('Pesquisar') rodar(25)"); todos = int(lua("return #LINHAS()"))
def nivel(de, ate):
    lua(f"ESCREVE(CAMPO('Nív.'),'{de}') ESCREVE(CAMPO('até'),'{ate}') rodar(25)")
    return [int(float(x)) for x in lua("local o={} for _,a in ipairs(LINHAS()) do o[#o+1]=a.nivel end return table.concat(o,',')").split(",") if x]
for de, ate, lo, hi in (("", "35", 1, 35), ("60", "", 60, 99), ("30", "40", 30, 40), ("40", "30", 30, 40), ("", "", 0, 99)):
    v = nivel(de, ate); assert v and lo <= min(v) and max(v) <= hi, (de, ate, v[:9])
    print(f"nível {de or '-'} até {ate or '-'}: {len(v)} de {todos}, do {min(v)} ao {max(v)}")
nivel("30", "40"); tela("f1-nivel")
# 2. Tab: nome > de > até > nome; Shift+Tab volta
lua("FOCO=nil for _,f in ipairs(TODOS) do if f.tipo=='EditBox' then f.SetFocus=function(s) FOCO=s end end end")
lua("local a,b,c=CAMPO('Nome do item'),CAMPO('Nív.'),CAMPO('até') a.scr.OnTabPressed(a) assert(FOCO==b) b.scr.OnTabPressed(b) assert(FOCO==c) c.scr.OnTabPressed(c) assert(FOCO==a) SHIFT=true a.scr.OnTabPressed(a) assert(FOCO==c) SHIFT=nil")
# 3. venda: gold, silver e copper; itens do print e um sem nada
lua("""BAG={{id=10231,nome='Engraved Cape of Agility',q=1,suf=-77},{id=17034,nome='Maple Seed',q=20},{id=10107,nome="Wanderer's Bracers of the Monkey",q=1,suf=-78},{id=34054,nome='Infinite Dust',q=20}}
NS.abrir('vender') rodar(1) function LB(n) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.slots and f.dado.nome:find(n,1,true) and f:IsVisible() then return f end end error(n) end""")
print("lista:", lua("local o={} for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.slots and f:IsVisible() then o[#o+1]=f.dado.nome..' '..f.p.txt..' '..f.e.txt end end return table.concat(o,' | ')"))
lua("""function DIN(n) for _,f in ipairs(TODOS) do if f.din==n and f:IsVisible() then return f end end error(n) end
local l=LB('Infinite') l.scr.OnClick(l) rodar(12) local c=DIN('buyout') ESCREVE(c.cs[1],'6') ESCREVE(c.cs[2],'50') ESCREVE(c.cs[3],'') assert(NS.lerDin(c.e:GetText())==65000,c.e:GetText())
assert(NS.lerDin(DIN('bid').e:GetText())==65000,'bid segue o buyout') CLICA('Por pilha') assert(NS.lerDin(c.e:GetText())==65000*20 and c.cs[1].txt=='130',c.e:GetText()) CLICA('Por unidade') assert(c.cs[1].txt=='6' and c.cs[2].txt=='50')
for i=1,3 do ESCREVE(c.cs[i],'') end assert(c.e:GetText()=='' and TEM('só com bid')) ESCREVE(c.cs[2],'45') assert(NS.lerDin(c.e:GetText())==4500)
for _,f in ipairs(TODOS) do if f.tipo=='EditBox' then f.SetFocus=function(s) FOCO=s end end end
local b=DIN('bid') local e=b.cs[1] for _,q in ipairs({b.cs[2],b.cs[3],c.cs[1],c.cs[2],c.cs[3]}) do e.scr.OnTabPressed(e) assert(FOCO==q,'ordem do Tab') e=q end""")
tela("f2-dinheiro")
lua("local l=LB('Engraved') l.scr.OnClick(l) rodar(12)"); tela("f3-estimado")
print("capa:", lua("return DIN('buyout').e:GetText()..' | '..tostring(TEM('Com estes stats'))")); assert lua("return DIN('buyout').cs[1].txt") not in ("", "0")
# histórico na própria tela de venda: abre, troca com Parecidos, acompanha o item e volta
lua("CLICA('Histórico') rodar(.3) assert(TEM('Histórico da peça') and TEM('Mediana'))"); tela("f11-historico-capa")
lua("local l=LB('Infinite') l.scr.OnClick(l) rodar(12) assert(TEM('Histórico de preço'))"); tela("f12-historico"); lua("CLICA('Dia a dia') rodar(.3)"); tela("f13-dia-a-dia"); lua("CLICA('90 dias') CLICA('Voltar') assert(not TEM('Histórico de preço') and ACHA('Por pilha')) local l=LB('Engraved') l.scr.OnClick(l) rodar(12)")
lua("CLICA('Parecidos') rodar(.3)"); tela("f4-parecidos")
print("parecidos da capa:", lua("local o={} for i,d in ipairs(NS.parecidos('10231:-77')) do if i<8 then o[#o+1]=d.nome..' il'..d.il..' '..NS.din(d.p) end end return table.concat(o,' | ')"))
lua("CLICA('Voltar') local l=LB('Maple') l.scr.OnClick(l) rodar(12) assert(not ACHA('Parecidos'))"); tela("f5-maple"); print("maple:", lua("return tostring(TEM('O vendedor comum'))"))
# nada disso entra em Oportunidades: a estimativa não vira preço normal
assert lua("return tostring(NS.R.info('10231:-77').base)") == "nil"
# 4. stats: os dois exemplos do print e os casos de cada tipo
N = dict(INTELLECT="Intellect", SPIRIT="Spirit", SPELL_POWER="Spell Power", STRENGTH="Strength", AGILITY="Agility", ATTACK_POWER="Attack Power", DEFENSE_SKILL_RATING="Defense Rating", STAMINA="Stamina")
lua("".join(f"ITEM_MOD_{k}_SHORT='{v}' " for k, v in N.items()))
lua("LT={} for i=1,9 do _G['dgfneerLupaTextLeft'..i]={GetText=function() return LT[i] end} end dgfneerLupa.NumLines=function() return #LT end")
# a mesma coisa na tela: leather com spirit e strength, e leather com agility
lua("GI0=GetItemInfo GetItemInfo=function(l) local _,_,c,d,_,f,g,h,i,j,k=GI0(l) return 'Peca',l,c,d,50,f,g,h,i,j,k end")
for nome, l2, tx in (("f9-nao-combina", "'+9 Spirit','+9 Strength'", "Stats não combinam"), ("f10-combina", "'+9 Agility','+9 Stamina'", "Stats combinam")):
    lua(f"SF=(SF or -90)-1 LT={{'x',{l2}}} BAG={{{{id=10107,nome=\"Wanderer's Bracers of Teste\",q=1,suf=SF}}}} NS.abrir('opcoes') NS.abrir('vender') rodar(1) local l=LB('Wanderer') l.scr.OnClick(l) rodar(12) assert(TEM('{tx}'),'sem aviso de stats')"); tela(nome)
lua("GetItemInfo=GI0")
for linhas, tipo, niv, quer in ((["+9 Intellect", "+9 Spirit", "+12 Spell Power"], "l", 50, "true"), (["+9 Spirit", "+9 Strength"], "l", 50, "false"), (["+9 Agility", "+9 Stamina"], "l", 50, "true"), (["+9 Strength", "+9 Stamina"], "l", 50, "true"),
    (["+9 Strength"], "m", 30, "true"), (["+9 Strength"], "m", 50, "false"), (["+9 Agility", "+9 Intellect"], "m", 50, "true"), (["+9 Agility", "+9 Intellect"], "l", 50, "false"), (["+9 Stamina"], "c", 50, "nil"), (["|cff00ff00+9 Agility|r"], "c", 50, "false"),
    (["+9 Strength", "+5 Defense Rating"], "p", 70, "true"), (["+9 Intellect"], "p", 70, "true"), (["+9 Agility", "+9 Strength"], None, 50, "true"),
    (["+9 Agility", "+9 Intellect"], None, 50, "true"), (["+9 Agility", "+9 Intellect"], "l", 30, "true"), (["+9 Agility", "+9 Intellect"], "p", 50, "false"), (["+9 Spirit", "+9 Stamina"], "m", 50, "false"), (["+9 Agility", "+5 Defense Rating"], "p", 70, "true"), (["+5 mana per 5 sec."], "l", 50, "true")):
    lua("LT={'x'," + ",".join(q(x) for x in linhas) + "}")
    r = lua(f"local a,b=NS.combina(NS.stats('item:1'),{q(tipo) if tipo else 'nil'},{niv}) return tostring(a)..' '..tostring(b)"); assert r.startswith(quer), (linhas, tipo, r); print("  ", tipo or "-", linhas, "->", r)
# 5. site: escondido até ligar em Opções
lua("NS.abrir('scan') rodar(.3) assert(not ACHA('Atualizar pelo site') and not TEM('Jogar com'))"); tela("f6-scan")
lua("NS.abrir('opcoes') rodar(.2)"); tela("f7-opcoes"); lua("NS.opcoes()[11].troca(NS.db.cfg) assert(NS.db.cfg.extra) NS.abrir('scan') rodar(.3) assert(ACHA('Atualizar pelo site') and TEM('Jogar com'))"); tela("f8-scan-extra")
print("feedback: ok")
