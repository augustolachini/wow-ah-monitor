# Passeio pela Auction House: escanear, buscar, comprar e vender, tela por tela.
lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)"); tela("0-vazio")
# scan por páginas (o único: getAll derruba a conexão)
lua("NS.abrir('scan') NS.scan.iniciar() rodar(40)"); tela("9-scan")
lua("local g=0 while NS.scan.est~='parado' and g<200000 do passo(.35) g=g+1 end"); print("minutos simulados:", lua("return math.floor(NS.r.scans[1].dur/60)")); print("scan:", lua("return NS.scan.txt"))
esp = len(an); assert lua("return NS.r.scans[1].n") == str(esp)
# sinais do addon x regras.py
ag = con.execute("select max(ts) from historico").fetchone()[0]
py = {i: s for i, s in regras.agora(ns.DB, ag).items()}
mn = {i: p for i, p in a.execute("select itemid,min(buyout/pilha) from anuncios where scan=? and buyout>0 group by itemid", (scan,))}
r = lua("local o={} for id in pairs(NS.r.scans[1].itens) do local x=NS.R.info(id) local ls=NS.R.linhas(NS.scan.lista(id)) local s=ls[1] and NS.R.sinal(x,ls[1].p) if s then o[#o+1]=id..':'..s.tipo..':'..string.format('%.4f',s.chance)..':'..s.vezes end end return table.concat(o,';')")
lu = {int(x[0]): x[1:] for x in (y.split(":") for y in r.split(";"))}
py = {i: s for i, s in py.items() if i in mn and i not in VARIOS}
dif = [i for i in set(py) | set(lu) if (i in py) != (i in lu) or py[i]["tipo"] != lu[i][0] or abs(py[i]["chance"] - float(lu[i][1])) > 1e-3]
print("sinais python", len(py), "addon", len(lu), "diferentes", len(dif), [(i, py.get(i), lu.get(i)) for i in dif[:3]])
# linhas de preço x livro.faixas
import livro, pandas as pd
A = pd.DataFrame(an, columns=["id", "nome", "pilha", "lance", "buyout"]); A["p"] = (A.buyout / A.pilha).where(A.buyout > 0); A["b"] = A.lance / A.pilha
r = lua("local o={} for id in pairs(NS.r.scans[1].itens) do local ls,t=NS.R.linhas(NS.scan.lista(id)) local g=ls[#ls] and ls[#ls].gasto or 0 o[#o+1]=id..':'..#ls..':'..math.floor(t)..':'..string.format('%.0f',g) end return table.concat(o,';')")
err = 0; A["ch"] = [f"{i}:{-sorted(nomes[i]).index(n) - 1}" if i in VARIOS else str(i) for i, n in zip(A.id, A.nome)]; G = dict(list(A.groupby("ch")))
for x in r.split(";"):
    *i, n, t, g = x.split(":"); z = G[":".join(i)]; z = z[z.p.notna()]
    if z.pilha.sum() != int(t) or abs(z.buyout.sum() * 1e4 - float(g)) > 2 + len(z) or abs(z.p.round(6).nunique() - int(n)) > 1: err += 1
print("itens com linhas conferidas", len(G), "erros", err)
lua("NS.abrir('comprar') rodar(1)"); tela("1-lista"); BK = lua("BK={} for i,v in ipairs(ANUN) do BK[i]=v end")
# lista anúncio por anúncio: categoria, filtros e compra
CLICA = "local function clica(txt,barra) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and (f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==txt and (not barra or not f.nome)) then f.scr.OnClick(f) return f end end error('sem botão '..txt) end "
conta = lambda w: a.execute("select count(*) from (select x.nome, i.tipo, i.sub, i.raridade from anuncios x left join info i using(itemid) where scan=?) where " + w, (scan,)).fetchone()[0]
status = "local o for _,f in ipairs(TODOS) do if f.tipo=='FontString' and f:IsVisible() and f.txt:find(' de .*anúncio') then o=f.txt end end return o"
lua("rodar(3) NS.abrir('ah') rodar(1)"); tela("1a-ah")
lua(CLICA + "clica('Gem') rodar(25)"); print("Gem:", lua(status), "| python:", conta("tipo='Gem'")); tela("1b-categoria")
lua(CLICA + "clica('Red') rodar(25)"); print("Gem Red:", lua(status), "| python:", conta("tipo='Gem' and sub='Red'"))
lua(CLICA + "clica('Raridade') rodar(.3)"); tela("1c-raridade")
lua(CLICA + "clica('Epic') rodar(25)"); print("Gem Red Epic:", lua(status), "| python:", conta("tipo='Gem' and sub='Red' and raridade>=4"))
lua(CLICA + "clica('Limpar') rodar(.5) for _,f in ipairs(TODOS) do if f.tipo=='EditBox' and f:IsVisible() and f.d and f.d.txt=='Nome do item' then f:SetText('pigment') end end clica('Pesquisar') rodar(25)"); print("pigment:", lua(status), "| python:", conta("nome like '%pigment%'"))
lua(CLICA + "clica('Só baratos') rodar(.5)"); print("baratos:", lua(status)); tela("1d-baratos")
lua(CLICA + "clica('Juntar iguais') rodar(.3)"); print('juntos:', lua(status)); tela('1g-juntos'); lua(CLICA + "clica('Juntar iguais') clica('Armor') rodar(20) clica('Cloth') rodar(20)"); tela('1h-armor'); lua(CLICA + "clica('Limpar') rodar(.3) for _,f in ipairs(TODOS) do if f.tipo=='EditBox' and f:IsVisible() and f.d and f.d.txt=='Nome do item' then f:SetText('pigment') end end clica('Pesquisar') rodar(25) clica('Só baratos') rodar(.5)")
lua("LIN=function() for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.link and f:IsVisible() and f.dado.b>0 and not f.dado.meu then return f end end end")
lua(CLICA + "local O,c=OURO,COMPROU or 0 local l=LIN() local d=l.dado l.scr.OnClick(l) clica('Buyout','c') rodar(4) if (COMPROU or 0)==c then clica('Confirmar') rodar(4) end assert(COMPROU==c+1 and OURO==O-d.b) rodar(1)"); print("comprou pela lista:", lua("return LOG[#LOG]")); tela("1e-comprado")
lua(CLICA + "local O,c=OURO,COMPROU local l=LIN() local d=l.dado l.scr.OnClick(l) if d.l<d.b then local O0=OURO clica('Bid','c') rodar(4) assert(COMPROU==c) clica('Confirmar') rodar(4) assert(COMPROU==c+1 and OURO==O-d.l) end"); print("lance:", lua("return LOG[#LOG]"))
# anúncio que sumiu: não compra nada
lua(CLICA + "local l=LIN() local d=l.dado l.scr.OnClick(l) for k=#ANUN,1,-1 do if ANUN[k][1]==d.id then table.remove(ANUN,k) end end AH.pag={} local c=COMPROU clica('Buyout','c') rodar(12) assert(COMPROU==c)")
lua(CLICA + "clica('Limpar') rodar(1) for i=#ANUN,1,-1 do ANUN[i]=nil end for i,v in ipairs(BK) do ANUN[i]=v end")
VB = lua("for id in pairs(NS.r.scans[1].itens) do if NS.nome(id)=='Volatile Blasting Trigger' then return id end end")
lua(f"NS.verItem({VB}) rodar(20)"); tela("2-item"); print("busca:", lua(f"local l,t,v=NS.anuncios({VB}) return #l..' '..tostring(v)"), "no scan:", len(G[str(VB)]))
# comprar 3: cada clique leva no máximo um
lua("""local function acha(t) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() then return f end end end ACHA=acha
O0=OURO for k=1,6 do local b for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt=='Buyout' and f.w==124 then b=f end end b=b or acha('Confirmar compra') if b and b.ligado then local c=COMPROU or 0 b.scr.OnClick(b) assert((COMPROU or 0)-c<=1) end rodar(3) end""")
print("comprou", lua("return COMPROU-2"), "gastou", lua("return O0-OURO")); tela("3-comprado")
for t in ("vende", "armas", "caro"): print(t, lua(f"return #NS.oportunidades().{t}"))
lua("NS.abrir('oport') rodar(.5)"); tela("4-oportunidades")
lua("local b=ACHA('Vender caro') b.scr.OnClick(b)"); tela("5-caro")
import csv
b = [x for x in csv.DictReader(open(RAIZ / "inputs/perfis/lirila.csv")) if x["itemid"].isdigit()]
lua("BAG={" + ",".join("{id=%d,nome=%s,q=%d}" % (int(x["itemid"]), q(x["nome"]), min(int(x["qtd"]), 40)) for x in b) + "}")
lua("NS.abrir('vender') rodar(.5) local l for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.slots and f:IsVisible() then l=f break end end l.scr.OnClick(l) rodar(15)"); tela("6-vender")
lua("local b for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.t and f.t.txt:find('^Anunciar') and f:IsVisible() then b=f end end assert(b and b.ligado,'botão anunciar desligado') b.scr.OnClick(b) rodar(12)")
print("anunciou:", lua("return table.concat(POSTOU,',')")); tela("7-anunciado")
lua("local n=0 for _,a in ipairs(ANUN) do if a[5]>0 and n<9 and _%977==0 then n=n+1 AH.meus[n]={a[1],a[2],a[3],a[4],a[5],'Teste',n==4 and 1 or 0} end end NS.abrir('meus') rodar(1) local b=ACHA('Conferir preços') b.scr.OnClick(b) rodar(60)"); tela("8-meus")
lua("local n=#AH.meus local b=ACHA('Tirar da AH') b.scr.OnClick(b) rodar(1) assert(#AH.meus==n) b=ACHA('Confirmar') b.scr.OnClick(b) rodar(1) assert(#AH.meus==n-1)")
# pausar, fechar a AH e recarregar no meio: nada se perde e continua de onde parou
lua("local s=NS.r.scans[1] NS.scan.iniciar() rodar(20) NS.scan.parar() local g=NS.scan.meio() assert(g and g.pag>5 and NS.r.scans[1]==s) P1=g.pag NS.abrir('scan') rodar(.5)"); print("pausou:", lua("return NS.scan.txt")); tela("9b-pausado")
lua("NS.scan.iniciar() rodar(10) assert(NS.scan.meio().pag>P1) NS.naAH=false rodar(2) assert(NS.scan.est=='parado' and NS.scan.meio().pag>P1) NS.naAH=true")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<200000 do passo(.35) g=g+1 end assert(not NS.r.meio)"); print("continuou até o fim:", lua("return NS.scan.txt..' de '..#ANUN"))
lua("NS.scan.iniciar() rodar(12) NS.scan.parar() local v=NS.scan.meio().t NS.r.meio.t=v-4000 assert(not NS.scan.meio()) NS.r.meio=nil")
# shift+clique
lua("CHAT=nil rodar(3) NS.abrir('vender') rodar(.5) SHIFT=true ChatEdit_InsertLink('|cffffffff|Hitem:36909:0|h[Cobalt Ore]|h|r') rodar(20) SHIFT=nil"); print("shift+clique:", lua("return NS.aberta..' '..("+"(function() "+status+" end)()"+")"), "| python:", conta("nome like '%cobalt ore%'")); tela("1f-shift")
lua("CHAT=true NS.abrir('oport') local l for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.id and f:IsVisible() then l=f end end SHIFT=true GetItemInfo=function(i) return 'x','|Hitem:'..i..'|h[x]|h' end l.scr.OnClick(l) SHIFT=nil CHAT=nil assert(NOCHAT and NS.aberta=='oport')")
lua("GameTooltip.link='|Hitem:%s:0|h' GameTooltip.scr.OnTooltipSetItem(GameTooltip)" % VB); print("dica:", lua("return table.concat(GameTooltip.dica or {},' / ')"))
lua("evento('AUCTION_HOUSE_CLOSED') rodar(1)"); print("fechou:", lua("return tostring(dgfneerJanela:IsShown())"))
print("chat:", lua("return table.concat(LOG,' // ')")[-900:])

# --- atualizar pelo site: clica, recarrega com o Site.lua que o atualizador gravou e confere
if len(sys.argv) > 2:
    site = pathlib.Path(sys.argv[2])
    lua("NS.scan.pelosite() assert(RELOAD==1 and DGFNEER_DB.pedido) COMBATE=1 NS.scan.pelosite() assert(RELOAD==1) COMBATE=nil")
    def recarrega(arq, extra=""):
        lua("LOG={} for _,f in ipairs(TODOS) do if f.pai==UIParent and f~=AuctionFrame then f.vis=false end f.ev={} f.scr={} end NS={}")
        for f in arqs: lua(f"assert(loadfile({q(arq if f == 'Site.lua' else ad/f)}))('dgfneer',NS)", f)
        lua(extra + " evento('ADDON_LOADED','dgfneer') evento('PLAYER_LOGIN')")
        return lua("return table.concat(LOG,' // ')")
    # 1) teu scan é mais novo: continua valendo
    lua("DGFNEER_DB.pedido={de=0,tela='oport'}")
    print("site novo:", recarrega(site)); print("vale o teu scan:", lua("return tostring(not NS.scan.ultimo().site)"))
    # 2) sem scan teu: vale o site, com os mesmos sinais do python
    lua("DGFNEER_DB=nil"); recarrega(site); lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
    print("vale o site:", lua("return tostring(NS.scan.ultimo().site)..' '..NS.scan.ultimo().n"))
    print("sinais pelo site:", lua("local n=0 for id in pairs(NS.scan.ultimo().itens) do local ls=NS.R.linhas(NS.scan.lista(id)) if ls[1] and NS.R.sinal(NS.R.info(id),ls[1].p) then n=n+1 end end return n"), "python:", len(py))
    print("histórico:", lua("local n,m=0,0 for id,h in pairs(NS.r.hist) do n=n+1 if select(2,h:gsub(';',''))>0 then m=m+1 end end return n..' itens, repetidos '..m"))
    lua("NS.abrir('oport') rodar(.5)"); tela("10-site"); lua("NS.abrir('scan') rodar(.5)"); tela("11-site-scan")
    # 3) nada novo, com e sem o programinha aberto
    lua("DGFNEER_DB.pedido={de=9e9}"); print("mesmo scan:", recarrega(site, "NS.siteVisto=time()"))
    lua("DGFNEER_DB.pedido={de=9e9}"); print("fechado:", recarrega(site, "NS.siteVisto=time()-9999"))
    lua("DGFNEER_DB.pedido={de=0}"); print("sem arquivo:", recarrega(aqui / "site_vazio.lua")); print("sem site:", lua("return tostring(NS.scan.ultimo())"))
    recarrega(site, "GetRealmName=function() return 'Icecrown' end"); print("outro reino:", lua("return tostring(NS.scan.ultimo())"))

    # 4) clique -> pedido no disco -> ajudante busca -> recarrega sozinho
    def ajuda(visto="nil", falhou="nil", aj="time()"): return f"NS.ajuda,NS.siteVisto,NS.siteFalhou={aj},{visto},{falhou}"
    lua("DGFNEER_DB=nil"); recarrega(aqui / "site_vazio.lua", "GetRealmName=function() return 'Lordaeron' end " + ajuda()); lua("RELOAD=0 NS.scan.pelosite() assert(RELOAD==1 and DGFNEER_DB.buscar==DGFNEER_DB.pedido.em)")
    print("clique 1:", recarrega(aqui / "site_vazio.lua", ajuda("time()-60"))); print("faixa e recargas:", lua("rodar(9) local a=tostring(NS.J:IsShown()) rodar(3) local v for _,f in ipairs(TODOS) do if f.t and f.t.txt=='Carregar agora' and f:IsVisible() then v=f end end assert(v) local n=RELOAD v.scr.OnClick(v) return n..' '..RELOAD"))
    print("clique 2:", recarrega(site, ajuda("time()"))); print("sobrou pedido:", lua("return tostring(DGFNEER_DB.pedido)"), lua("rodar(60) return RELOAD"))
    lua("RELOAD=0 NS.scan.pelosite()"); recarrega(site, ajuda()); print("demorou:", recarrega(site, ajuda())); lua("rodar(30)"); print("desistiu:", recarrega(site, ajuda()), lua("rodar(60) return RELOAD"))
    lua("NS.scan.pelosite()"); print("sem internet:", recarrega(site, ajuda("nil", "time()")))
    lua("NS.scan.pelosite()"); print("ajudante fechado:", recarrega(site, ajuda(aj="0")))
