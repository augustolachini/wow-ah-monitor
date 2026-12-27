# Filtros de Oportunidades conferidos com conta à parte, direto dos anúncios. DGF_ROTEIRO=filtros.py
lua("PROFS={{'Professions',1},{'Tailoring',nil,450},{'Enchanting',nil,450}} OURO=50000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1) NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end NS.V.fila={} NS.abrir('oport') rodar(.2)")
L = "local L for _,x in ipairs(TODOS) do if x.cb and x.tv then L=x end end "
B = lambda t: lua(f"for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt=='{t}' and f:IsVisible() then f.scr.OnClick(f) return end end error('sem botão {t}')")
F = lambda k, v: lua(f"for _,f in ipairs(TODOS) do if f.k=='{k}' and f.v=={v} and f:IsVisible() then f.scr.OnClick(f) return end end error('sem filtro')")
vis = lambda: int(lua(L + "return #L.dados"))
liv = {}
for i, n, p, l_, b in an:
    if b > 0: liv.setdefault(i, []).append(round(b * 1e4) / p)
def linhas():  # id, custo, lucro e unidades da faixa que aparece na linha (colunas Gasta e Ganha), e a coluna Na AH
    r = lua(L + "local c={} for _,x in ipairs(L.tv) do c[x[1]]=x[2] end local o={} for _,d in ipairs(L.dados) do local cu,lu=c['Gasta'](d),c['Ganha'](d) local un,p=0,0 for _,z in ipairs(d.fx) do if z.custo==cu then un=z.un p=z.k and d.ls and d.ls[z.k].p or 0 end end o[#o+1]=table.concat({d.id,cu,lu,un,p,tostring(c['Na AH'](d)),d.r and 1 or 0},';') end return table.concat(o,'|')")
    return [x.split(";") for x in r.split("|") if x]
def confere(conc=None, gasta=None, ganha=None):
    n = 0
    for i, cu, lu, un, p, na, r in linhas():
        assert gasta is None or float(cu) <= gasta * 1e4, (i, cu); assert ganha is None or float(lu) >= ganha * 1e4, (i, lu)
        if conc is not None: assert na != "nil"
        if ":" in i or int(i) in VARIOS or na == "nil": continue
        ps = liv.get(int(i), []); n += 1
        assert len(ps) == int(na), (i, na, len(ps))
        sobra = len(ps) if r == "1" else sum(1 for q_ in ps if q_ > float(p) + .02)
        assert conc is None or sobra <= conc, (i, sobra, conc)
    return n
for aba in ("Vende sempre", "Armas e armaduras", "Criar e vender"):
    B(aba); tudo = vis(); confere(); tela("f-" + aba.split()[0]); r = []
    for c in (1, 3, 5): F("conc", c); confere(conc=c); r.append(vis()); F("conc", c)
    assert r == sorted(r) and r[-1] <= tudo and vis() == tudo; s = []
    for g in (10, 50, 200): F("gasta", g); confere(gasta=g); s.append(vis()); F("gasta", g)
    m = []
    for g in (5, 20, 100): F("ganha", g); confere(ganha=g); m.append(vis()); F("ganha", g)
    assert s == sorted(s) and m == sorted(m, reverse=True) and vis() == tudo
    F("conc", 3); F("gasta", 200); F("ganha", 5); confere(3, 200, 5); print(aba, tudo, "| até 1,3,5 concorrentes:", r, "| gasta:", s, "| ganha:", m, "| os três juntos:", vis()); tela("f3-" + aba.split()[0])
    F("conc", 3); F("gasta", 200); F("ganha", 5)
B("Vender caro"); tudo = vis(); F("conc", 3); print("Vender caro", tudo, "->", vis()); tela("f-caro")
assert lua(L + "for _,d in ipairs(L.dados) do if d.an>3 then return 'ruim' end end return 'ok'") == "ok" and vis() < tudo
assert lua("for _,f in ipairs(TODOS) do if f.k=='gasta' and f.v and f:IsVisible() then return 'ruim' end end return 'ok'") == "ok"
B("Armas e armaduras"); F("gasta", 10); F("ganha", 100); lua("OURO=1"); B("Cabe no meu ouro"); assert vis() == 0; tela("f-vazio"); assert "Nada passa nestes filtros" in lua(L + "return L.vazio.txt")
print("filtros: ok")
# o painel da direita: botões, linhas e observação nunca se encostam, em nenhum item das 4 abas, e a faixa escolhida está sempre à vista
F("gasta", 10); F("ganha", 100); lua("NS.db.cfg.opf=nil NS.db.cfg.cabe=nil OURO=50000000")
lua("""function PAINEL(L) local det for _,x in ipairs(TODOS) do if x.q3 and x.obs then det=x end end
 local pior,n=1e9,0 local todos={} for i,d in ipairs(L.dados) do todos[i]=d end
 for i,d in ipairs(todos) do n=n+1 L.ini=i L:Mostra() local ok for _,r in ipairs(L.linhas) do if r.dado==d and r:IsVisible() then r.scr.OnClick(r) ok=true break end end assert(ok,'sem linha: '..d.nome)
  local _,y0=RET(det.obs) local fundo=0
  for _,l in ipairs(det.l) do if l.a.txt~='' then local _,_,_,b=RET(l.a) fundo=math.max(fundo,b) end end
  if d.fx and not d.fora then local viu,ult=false,0 for _,b in ipairs(det.fx) do if b:IsVisible() then local _,_,_,y=RET(b) ult=math.max(ult,y) if b.on then viu=true end end end
   local _,q=RET(det.q2) assert(viu,'faixa escolhida some: '..d.nome) assert(q>=ult,'titulo sobre botao: '..d.nome)
   if y0-fundo<pior then pior=y0-fundo PIORN=d.nome end end end return n..' itens, menor folga '..math.floor(pior*10)/10 end""")
for p_ in ("{'Tailoring',nil,450},{'Enchanting',nil,450}", "{'Blacksmithing',nil,450},{'Engineering',nil,450}"):
    lua("PROFS={{'Professions',1}," + p_ + "} evento('SKILL_LINES_CHANGED')")
    for aba in ("Vende sempre", "Armas e armaduras", "Criar e vender"):
        B(aba); x = lua(L + "return PAINEL(L)"); print(aba, x, lua("return PIORN")); assert float(x.split()[-1]) >= 0, x; tela("p-" + aba.split()[0])
print("painel: ok")
# altura de verdade da observação: quebra de linha medida com a letra do jogo, em português e inglês
if os.environ.get("DGF_BLIZZ"):
    from fonte import Fonte
    fo = Fonte(RAIZ / "inputs/blp/ARIALN.ttf")
    def quantas(t, larg, tam=11):
        t = re.sub(r"\|c[0-9a-f]{8}|\|r", "", t); n = 0
        for par in t.split("\n"):
            x = ""; n += 1
            for w in par.split(" "):
                y = (x + " " + w).strip()
                if fo.largura(y, tam) > larg and x: n += 1; x = w
                else: x = y
        return n
    r = lua(L + """local det for _,x in ipairs(TODOS) do if x.q3 and x.obs then det=x end end local o={}
     for _,p in ipairs({"{'Tailoring',nil,450},{'Enchanting',nil,450}","{'Blacksmithing',nil,450},{'Engineering',nil,450}","{'Jewelcrafting',nil,450},{'Inscription',nil,450}"}) do
      PROFS=load("return {{'Professions',1},"..p.."}")() evento('SKILL_LINES_CHANGED')
      for _,a in ipairs({'Vende sempre','Armas e armaduras','Criar e vender'}) do for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==a and f:IsVisible() then f.scr.OnClick(f) break end end
       local t={} for i,d in ipairs(L.dados) do t[i]=d end
       for i,d in ipairs(t) do L.ini=i L:Mostra() for _,r in ipairs(L.linhas) do if r.dado==d and r:IsVisible() then r.scr.OnClick(r) break end end
        local u=0 for k,l in ipairs(det.l) do if l.a.txt~='' then u=k end end local _,_,_,b=RET(det.l[math.max(1,u)].a) local _,_,_,h=RET(det)
        o[#o+1]=(h-b)..'\\1'..d.nome..'\\1'..det.obs.txt end end end return table.concat(o,'\\2')""")
    pior = min((float(a) - 45 - 12 * quantas(t, 268), quantas(t, 268), n) for a, n, t in (x.split("\1") for x in r.split("\2")))
    print("menor folga real, linhas da observação, item:", pior); assert pior[0] >= 2, pior
