# Vender: quadro Na AH agora, barato solto que não derruba o preço, e o caminho até a compra. DGF_ROTEIRO=concorrentes.py
lua("OURO=5000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f:IsVisible() and f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):find(t,1,true) then return true end end return false end
function CLICA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() then f.scr.OnClick(f) return end end error('sem botão '..t) end""")
# a regra, em números
lua("""local function S(x,t) local l={} for _,a in ipairs(t) do l[#l+1]={q=a[2],b=a[1]*a[2],l=1,meu=a[3]} end local ls=NS.R.linhas(l) return NS.R.solto(ls,x),ls end
local x={base=1000,v=.5} assert(S(x,{{400,1},{950,1},{1000,3}})==1,'um barato') assert(not S(x,{{400,1},{420,1},{950,1}}),'dois passam do dia') assert(not S(x,{{400,1},{500,1}}),'tudo barato')
assert(not S(x,{{400,1,true},{950,1}}),'meu') assert(not S(x,{{790,1},{900,1}}),'perto') assert(not S(x,{{400,1}}),'sozinho') assert(not S({base=1000,v=5},{{400,20},{950,1}}),'pilha grande') assert(S({base=1000,v=5},{{400,2},{450,2},{950,9}})==2,'dois degraus')
local k,ls=S({base=1000,v=.3},{{200,1},{950,1},{1000,3}}) local p=NS.R.anunciar({base=1000,v=.3},ls) assert(p>940 and p<950,'sugerido '..p)""")
# um item da base que vende: um vendedor muito barato, o resto no normal
lua("""for id,s in pairs(NS.base.itens) do local x=NS.R.info(id) if x.base and x.base>50000 and (x.v or 0)>2 and x.v<8 and x.q80>0 and not NS.equip(id) and (not ID or id<ID) then ID,X=id,x end end
for k=#ANUN,1,-1 do if ANUN[k][1]==ID then table.remove(ANUN,k) end end local b=math.floor(X.base)
for _,z in ipairs({{.4,'Baratinho'},{.98,'Fulano'},{1.0,'Fulano'},{1.05,'Beltrano'},{1.2,'Sicrano'},{1.2,'Fulano'},{1.5,'Outro'},{2,'Outro'}}) do local p=math.floor(b*z[1]) table.insert(ANUN,{ID,X.nome,1,p,p,z[2]}) end
BAG={{id=ID,nome=X.nome,q=2},{id=36909,nome='Cobalt Ore',q=40},{id=987654,nome='Coisa Nova',q=4}} NS.abrir('vender') rodar(.5)""")
tela("c0-vazio"); assert lua("return tostring(TEM('Escolha um item para ver os concorrentes'))") == "true"
lua("local l=LINHA(function(d) return d.slots and d.id==ID end) l.scr.OnClick(l) rodar(15)"); tela("c1-solto")
print("sinal:", lua("local l=LINHA(function(d) return d.slots and d.id==ID end) return X.nome..' '..l.dado.s"))
lua("""assert(TEM('Baratinho') and TEM('Teu anúncio') and TEM('8 un. em 8 anúncios de 5 concorrentes'),'quadro') assert(TEM('Não precisa baixar o teu'),'aviso')
assert(LINHA(function(d) return d.slots and d.id==ID end).dado.s~='SEGURAR','sinal') local e=LINHA(function(d) return d.eu end).dado.p assert(e>X.base*.9,'sugerido '..e/X.base)
local f=LINHA(function(d) return d.lista and d.p>X.base*.99 and d.p<X.base*1.03 end) f.scr.OnEnter(f) f.scr.OnLeave(f) f.scr.OnClick(f) local n=LINHA(function(d) return d.eu end).dado.p assert(n>X.base*.985 and n<X.base,'clique '..n/X.base) assert(TEM('Preço escrito por ti'))""")
tela("c2-clicou")
lua("assert(TEM('Revende e lucra')) CLICA('Revender') rodar(30) assert(NS.aberta=='vender' or NS.aberta=='giro',NS.aberta)")
if lua("return NS.aberta") != "giro": lua("for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.w==110 and f.t and f.t.txt=='Revender' and f:IsVisible() then f.scr.OnClick(f) break end end rodar(30)")
tela("c3-revender"); assert lua("return tostring(NS.aberta=='giro' and TEM(X.nome))") == "true"
lua("NS.abrir('vender') rodar(1) local l=LINHA(function(d) return d.slots and d.id==36909 end) l.scr.OnClick(l) rodar(40)"); tela("c4-minerio")
lua("local l=LINHA(function(d) return d.slots and d.id==987654 end) l.scr.OnClick(l) rodar(12) assert(TEM('Ninguém está vendendo este item'))"); tela("c5-ninguem")
# o que mudou desde o último scan
lua("""for k=#ANUN,1,-1 do if k%40~=0 and ANUN[k][1]~=ID then table.remove(ANUN,k) end end NS.abrir('scan') NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end
local v=time function time() return v()+6*86400 end for _,a in ipairs(ANUN) do if a[1]==ID and a[6]=='Baratinho' then a[4],a[5]=a[4]*2,a[5]*2 end end
NS.abrir('vender') rodar(1) local l=LINHA(function(d) return d.slots and d.id==ID end) l.scr.OnClick(l) rodar(15)""")
tela("c6-mudou"); assert lua("return tostring(TEM('Há 6 dias: menor ') and TEM('subiu 100%'))") == "true"
print("concorrentes: ok")
