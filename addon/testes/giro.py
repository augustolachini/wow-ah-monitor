# Revender: regra dos degraus contra uma conta à parte, cor e parada nas duas telas, compra seguindo o plano. DGF_ROTEIRO=giro.py
lua("PROFS={{'Professions',1},{'Mining',nil,418}} OURO=5000000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function CLICA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() and (not w or f.w==w) then f.scr.OnClick(f) return end end error('sem botão '..t) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f.txt:find(t,1,true) and f:IsVisible() then return true end end return false end""")
# a melhor parada por força bruta: entre todas, a que deixa mais lucro depois de cobrar 20% do que gasta
def conta(ls, base, v, dia=100, roi=20, teto=True, tem=0):
    lim, ac, g, o = max(1, int(v * dia / 100)), 0, 0, (0, 0)
    pr = lambda k: min(ls[k][0] * .999, base) if k < len(ls) and teto else ls[k][0] * .999 if k < len(ls) else base
    t0 = tem * pr(0) * .95
    for k, (p, u) in enumerate(ls):
        if ac + u + tem > lim or teto and p >= base: break
        ac += u; g += p * u; n = (ac + tem) * pr(k + 1) * .95 - t0 - g - roi / 100 * g
        if n >= o[0] - 1e-6 and n + roi / 100 * g > 0: o = (n, ac)
    return o[1]
import random
random.seed(4); ruim = com = 0
for t_ in range(1500):
    base = random.randint(5000, 60000); n = random.randint(1, 14)
    ls = sorted({random.randint(1000, 70000): random.randint(1, 40) for _ in range(n)}.items())
    v, dia, roi, teto, tem = random.uniform(.2, 150), random.choice((25, 50, 100)), random.choice((10, 20, 30, 50)), random.random() < .7, random.choice((0, 0, 9))
    tab = ",".join(f"{{q={u},b={p*u},l=1}}" for p, u in ls)
    r = lua(f"NS.db.cfg.giro={{roi={roi},dia={dia},teto={str(teto).lower()}}} local g=NS.R.giro((NS.R.linhas({{{tab}}})),{base},{v},{tem}) return tostring(g.un or 0)")
    c = conta(ls, base, v, dia, roi, teto, tem); com += c > 0
    if int(float(r)) != c: ruim += 1; print("DIFERENTE", ls, base, v, dia, roi, teto, tem, r, c) if ruim < 4 else None
print("planos sorteados: 1500, com compra:", com, "diferentes:", ruim); assert not ruim and com > 200
lua("NS.db.cfg.giro={roi=20,dia=100,teto=true}")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
# aba do menu
lua("CLICA('Revender',150) rodar(.5) assert(NS.aberta=='giro' and TEM('itens compensam'))"); tela("g1-aba")
lua("local l=LINHA(function(d) return d.g and d.nome and not d.titulo and d.g.k and d.g.k>=2 and d.g.k<=3 end) or LINHA(function(d) return d.g end) l.scr.OnClick(l) rodar(40) N1,I1=l.dado.nome,l.dado.id assert(TEM('PARE AQUI'))"); tela("g2-item")
print("item:", lua("local g=NS.plano(I1) return N1..' compra '..g.un..' ate '..NS.din(g.ate)..' gasta '..NS.din(g.custo)..' lucro '..NS.din(g.lucro)"))
# faixa: clicar mostra só ela, de novo mostra todas; quadro "Compre até" e botão Começar voltam ao plano
lua("""local function precos() for _,L in ipairs(TODOS) do if L.dados and L:IsVisible() and L.dados[1] and L.dados[1].gasto then return L.dados end end end
local fx for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.u and f.cor and f:IsVisible() then fx=fx or f end end
local n=#precos() fx.scr.OnClick(fx) for _,d in ipairs(precos()) do assert(d.k==1,'faixa') end assert(#precos()<n) fx.scr.OnClick(fx) assert(#precos()==n)""")
lua("""local v=LINHA(function(d) return d.gasto and not d.giro end) or LINHA(function(d) return d.gasto end) v.scr.OnClick(v) assert(not TEM('do plano'))
for _,f in ipairs(TODOS) do if f.scr and f.scr.OnMouseUp and f.Poe and f:IsVisible() then f.scr.OnMouseUp(f) end end assert(TEM('do plano'),'nao voltou')""")
# segue o plano até o fim: gasta o que o plano dizia e para
lua("G0=NS.plano(I1) O1=OURO local n=0 while not TEM('Plano completo') do n=n+1 assert(n<120,'nao terminou') local b for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.w==124 and f.t and f:IsVisible() then b=f end end if b and b:IsEnabled() and b:IsEnabled()~=0 then b.scr.OnClick(b) end rodar(3) end VEZES=n")
print("plano:", lua("return NS.din(G0.custo)..' | gastou '..NS.din(O1-OURO)..' em '..VEZES..' cliques, tem '..NS.R.tenho(I1)..' de '..G0.un")); tela("g3-completo")
assert lua("return tostring(math.abs(G0.custo-(O1-OURO))<2 and NS.R.tenho(I1)==G0.un)") == "true"
assert lua("return tostring(LINHA(function(d) return d.id==I1 and d.g end)==nil)") == "true"  # comprou tudo: sai da lista
# ajustes
lua("CLICA('Rende no mínimo 20%') assert(NS.db.cfg.giro.roi==30) CLICA('Rende no mínimo 30%') CLICA('Rende no mínimo 50%') CLICA('Rende no mínimo 10%') CLICA('100% das vendas do dia') assert(NS.db.cfg.giro.dia==25) CLICA('25% das vendas do dia') CLICA('50% das vendas do dia') OURO=300000 CLICA('Cabe no meu ouro')"); tela("g4-cabe")
lua("for _,L in ipairs(TODOS) do if L.cb and L.dados and L:IsVisible() then for _,d in ipairs(L.dados) do assert(not d.g or not d.g.custo or d.g.custo<=OURO) end end end CLICA('Cabe no meu ouro') OURO=5000000000")
# Auction House: cor sozinha, botão, parada e a compra marcando o próximo
lua("NS.abrir('ah') NS.pesquisar('infinite dust') rodar(60)"); tela("g5-ah-cor")
lua("CLICA('Revender',80) rodar(60)"); tela("g6-ah-botao")
lua("NS.pesquisar('ion dust') rodar(40) assert(not TEM('itens compensam') and not TEM('item compensa'),'Revender ficou ligado') CLICA('Juntar iguais') CLICA('Só baratos') assert(TEM(' baratos em ')) NS.pesquisar('ion dust') rodar(40) assert(not TEM(' baratos em ') and not TEM(' linhas de '),'filtro ficou ligado') CLICA('Revender',80) rodar(60)"); tela("g7-ah-varios")
print("AH:", lua("local o={} for _,L in ipairs(TODOS) do if L.dados and L:IsVisible() then for _,d in ipairs(L.dados) do if d.titulo and d.g then o[#o+1]=d.nome..' '..d.g.un end end end end return table.concat(o,', ')"))
lua("""local function verde() for _,L in ipairs(TODOS) do if L.dados and L:IsVisible() then local n=0 for _,d in ipairs(L.dados) do if d.giro and d.link then n=n+1 end end if n>0 then return n end end end return 0 end
V1=verde() if V1>0 then O1=OURO for _=1,6 do if OURO==O1 then local ok=pcall(CLICA,'Buyout',88) if not ok then CLICA('Confirmar',88) end rodar(5) end end assert(OURO<O1,'nao comprou') V2=verde() end""")
print("verdes antes e depois de comprar um:", lua("return tostring(V1)..' '..tostring(V2)")); tela("g8-ah-comprou")
lua("CLICA('Revender',80) rodar(1)"); tela("g9-ah-desligado")
lua("local l NS.pesquisar('') NS.abrir('oport') rodar(1) l=LINHA(function(d) return d.fx and d.g end) l.scr.OnClick(l) CLICA('Revender',82) rodar(30) assert(NS.aberta=='giro' and TEM(l.dado.nome))"); tela("g10-de-oport")
