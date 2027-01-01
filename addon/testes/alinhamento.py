# Texto no centro do que se vê de cada botão, em todas as telas do visual Blizzard. DGF_BLIZZ=1 DGF_ROTEIRO=alinhamento.py
# A caixa visível sai dos pontos opacos da textura do jogo (inputs/blp), não do tamanho do botão: a sombra não conta.
from png import ler as lerpng; from fonte import Fonte
assert os.environ.get("DGF_BLIZZ"), "rodar com DGF_BLIZZ=1"
B = RAIZ / "inputs/blp"; QUEDA = .23  # a letra do jogo cai .23 abaixo do ponto (medido num print, 26/12/2026)
fontes = {n: Fonte(B / f"{n}.ttf") for n in ("FRIZQT__", "ARIALN", "MORPHEUS")}; cache = {}
def opaco(tex, uv):
    """fração (x0, y0, x1, y1) da parte opaca da textura dentro do recorte uv"""
    k = (tex, uv)
    if k not in cache:
        w, h, c, o = lerpng(B / (tex[10:].replace("\\", "_") + ".png")); u = list(map(float, uv.split(",")))
        x0, x1, y0, y1 = u[0] * w, u[1] * w, u[2] * h, u[3] * h
        px = [(x, y) for y in range(int(y0), int(y1 + .99)) for x in range(int(x0), int(x1 + .99)) if o[y][x * c + 3] >= 180]
        cache[k] = ((min(p[0] for p in px) - x0) / (x1 - x0), (min(p[1] for p in px) - y0) / (y1 - y0), (max(p[0] for p in px) + 1 - x0) / (x1 - x0), (max(p[1] for p in px) + 1 - y0) / (y1 - y0))
    return cache[k]
lua(r"""function BOTOES() local o={}
 for i,f in ipairs(TODOS) do if f.tipo=='Button' and f.t and (f.t.txt and f.t.txt~='' or f.ic) and f:IsVisible() and f.t:IsVisible() then
  local l,t,r,b=RET(f) local tl,tt,tr,tb=RET(f.t) local p,anc=next(f.t.pts) f.t.txt=f.t.txt or '' local pai={RET(f.pai)}
  local pc={} for k=1,3 do local x=f.pz and f.pz[k] if x and x:IsVisible() and x.tex then local a,b2,c,d=RET(x) pc[#pc+1]=table.concat({a,b2,c,d,x.tex,table.concat(x.uv,',')},';') end end
  o[#o+1]=table.concat({i,(f.t.txt:gsub('[\n\t]',' ')),l,t,r,b,tl,tt,tr,tb,p,(f.t.fonte or ''):match('([%w_]+)%.%a+$') or '',f.t.tam,f.bd and 1 or 0,table.concat(pc,'#'),tostring(f.pai),pai[1],pai[2],pai[3],pai[4],f.ic and 1 or 0,f.pz and 1 or 0},'\t') end end return table.concat(o,'\n') end""")
achados, vistos = {}, 0
def confere(nome):
    global vistos
    tela("al-" + nome); filas = {}
    for ln in filter(None, lua("return BOTOES()").split("\n")):
        c = ln.split("\t"); txt = re.sub(r"\|c[0-9a-f]{8}|\|r", "", c[1]); l, t, r, b, tl, tt, tr_, tb = map(float, c[2:10]); anc, fo, tam = c[10], c[11], float(c[12])
        if c[21] == "0": continue
        x0, y0, x1, y1 = l, t, r, b
        if c[14]:
            cx = []
            for p in c[14].split("#"):
                a, d, e, g, tex, uv = p.split(";"); a, d, e, g = map(float, (a, d, e, g)); q = opaco(tex, uv)
                cx.append((a + (e - a) * q[0], d + (g - d) * q[1], a + (e - a) * q[2], d + (g - d) * q[3]))
            x0, y0, x1, y1 = min(q[0] for q in cx), min(q[1] for q in cx), max(q[2] for q in cx), max(q[3] for q in cx)
        vistos += 1; w = fontes.get(fo.upper() if fo.upper() in fontes else "ARIALN").largura(c[1], tam) * (1.16 if "FRIZ" in fo.upper() else 1.1)
        dy = (tt + tb) / 2 + QUEDA - (y0 + y1) / 2; dx = (tl + tr_) / 2 - (x0 + x1) / 2 if anc == "CENTER" else 0
        def acha(tipo, d, txt=txt): achados.setdefault((tipo, txt[:26], d), []).append(nome)
        so = not txt.strip()  # caixa só com ícone
        if so: dy = dx = w = 0; txt = '(ícone)'
        if abs(dy) > .6: acha("vertical", f"{abs(dy):.1f} {'abaixo' if dy > 0 else 'acima'} do centro")
        if abs(dx) > 1: acha("horizontal", f"{abs(dx):.1f} para {'a direita' if dx > 0 else 'a esquerda'}")
        livre = x1 - x0 - 6 if anc == "CENTER" else x1 - tl - 3
        if w > livre: acha("aperto", f"texto {w:.0f}, cabe {livre:.0f}")
        p = list(map(float, c[16:20]))
        if p[3] - p[1] > 1 and (l < p[0] - 1 or t < p[1] - 1 or r > p[2] + 1 or b > p[3] + 1): acha("sai da caixa", f"botão {l:.0f},{t:.0f},{r:.0f},{b:.0f} em {p[0]:.0f},{p[1]:.0f},{p[2]:.0f},{p[3]:.0f}")
        filas.setdefault(c[15], []).append((l, t, r, b, txt[:26], fo, tam, acha))
    for g in filas.values():
        g.sort(key=lambda q: q[0])
        for i, q in enumerate(g):
            for z in g[i + 1:]:
                alt = min(q[3], z[3]) - max(q[1], z[1])
                if alt > 3 and z[0] - q[2] < 4 and min(q[2], z[2]) - z[0] > -4 and (z[0], z[2]) != (q[0], q[2]): z[7]("colado", f"a {z[0]-q[2]:.0f} de {q[4]}")
                if alt < .5 * min(q[3] - q[1], z[3] - z[1]) or not -1 <= z[0] - q[2] <= 14: continue
                if abs((q[1] + q[3]) - (z[1] + z[3])) > 1: z[7]("fila torta", f"ao lado de {q[4]}: centro {((z[1]+z[3])-(q[1]+q[3]))/2:+.1f}")
                if abs((q[3] - q[1]) - (z[3] - z[1])) > .5: z[7]("altura", f"{z[3]-z[1]:.0f}, ao lado de {q[4]} com {q[3]-q[1]:.0f}")
                if '(ícone)' not in (q[4], z[4]) and (q[5], q[6]) != (z[5], z[6]): z[7]("letra", f"{z[5]} {z[6]:g}, ao lado de {q[4]} com {q[5]} {q[6]:g}")
if os.environ.get("DGF_EN"): lua("DGFNEER_DB.cfg.en=true evento('PLAYER_LOGIN')")
lua("""PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} OURO=5000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)
function CLICA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and (f.t.txt==t or f.t.txt==NS.L(t)) and f:IsVisible() and (not w or f.w==w) then f.scr.OnClick(f) return end end error('sem botão '..t) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
local n=0 for k,a in ipairs(ANUN) do if a[5]>0 and k%977==0 and n<6 then n=n+1 AH.meus[n]={a[1],a[2],a[3],a[4],a[5],'Teste',0} end end
AH.bids={{36909,'Cobalt Ore',20,100,900000,'Outro',0,500,1},{36912,'Saronite Ore',20,100,900000,'Outro',0,500}}""")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
lua("NS.abrir('ah') rodar(.3)"); confere("ah-vazia")
lua("NS.pesquisar('infinite dust') rodar(40)"); confere("ah-lista")
lua("local l=LINHA(function(d) return d.link and d.b>0 end) l.scr.OnClick(l) rodar(.2)"); confere("ah-marcado")
lua("CLICA('Juntar iguais') CLICA('Que eu uso') rodar(9)"); confere("ah-filtros"); lua("CLICA('Raridade') rodar(.2)"); confere("ah-raridade"); lua("CLICA('Limpar')")
for g in (2, 3, 1): lua(f"NS.abrir('opcoes') NS.opGrupo({g}) rodar(1)"); confere(f'opcoes{g}')
for i in ("vender", "meus", "bids", "giro", "oport", "oficina", "listas", "scan", "perfil", "opcoes"): lua(f"NS.abrir('{i}') rodar(3)"); confere(i)
for i, k in enumerate(("lista", "Mapa", "Loot", "Quests", "Como chegar")):
    lua("NS.abrir('dungeons') rodar(.3)" if not i else f"if not NS.P.v.d then NS.dungeon(NS.P.porId['utgarde-keep']) end CLICA('{k}') rodar(.3)"); confere("dungeons-" + k.split()[0].lower())
lua("INSTANCIA={'Scarlet Monastery','party'} evento('PLAYER_ENTERING_WORLD') NS.J:Hide() dgfneerTeclaMapa.scr.OnClick(dgfneerTeclaMapa) rodar(.3)"); confere("dungeons-m"); lua("dgfneerMapa:Hide() INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD')")
lua("NS.P.melhorias() rodar(.3)"); confere("melhorias"); lua("CLICA('Raids') rodar(.3)"); confere("melhorias-raids"); lua("CLICA('Voltar') CLICA('Dungeons')")
lua("NS.abrir('meus') rodar(1) CLICA('Tirar da AH') rodar(.2)"); confere("meus-confirma")
lua("NS.abrir('bids') rodar(1) local l=LINHA(function(d) return d.bid end) l.scr.OnClick(l) rodar(.2)"); confere("bids-marcado")
for i in ("Armas e armaduras", "Criar e vender", "Vender caro"): lua(f"NS.abrir('oport') CLICA('{i}') rodar(1) local l=LINHA(function(d) return d.id end) if l then l.scr.OnClick(l) rodar(6) end"); confere("oport-" + i.split()[0].lower())
lua("NS.verItem(16204,'Illusion Dust') rodar(8)"); confere("detalhes"); lua("CLICA('Histórico') rodar(.2)"); confere("detalhes-grafico"); lua("CLICA('Dia a dia') rodar(.2)"); confere("detalhes-dias")
print(f"{vistos} botões em {len(list(SAI.glob('al-*.html')))} telas; {len(achados)} problemas")
for (tipo, txt, d), ts in sorted(achados.items()): print(f"  {tipo}: [{txt}] {d}  ({', '.join(ts[:3])}{'...' if len(ts) > 3 else ''})")
print("alinhamento:", "ok" if not achados else "CORRIGIR")
