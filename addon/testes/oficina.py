# Oficina: compara com a mesma conta feita em Python, lê as receitas da janela da profissão e desenha. DGF_ROTEIRO=oficina.py
import json, time
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
t0 = time.time(); lua("NS.abrir('oficina')"); print(f"abrir: {time.time()-t0:.2f} s")
DADOS = "local o={} for _,d in ipairs(NS.oficina({Mining=418,Engineering=373},%s)) do o[#o+1]=d.r.sp..' '..d.id..' '..string.format('%%.1f %%.1f',d.custo,d.rec)..' '..(d.dia or -1)..' '..NS.nome(d.id) end return table.concat(o,'\\n')"
v = [x.split(" ", 5) for x in lua(DADOS % "false").split("\n")]; print(len(v), "com lucro; os primeiros:"); [print("  ", x[5], "custo", float(x[2]) / 1e4, "venda", float(x[3]) / 1e4, "por dia", x[4]) for x in v[:12]]
tela("o1-nivel")
# conferência: mesma regra, escrita à parte
rec = json.loads((RAIZ / "inputs/receitas.json").read_text()); import oficina as of
base = {int(k): float(x) for k, x in (y.split(" ") for y in lua("local o={} for id in pairs(NS.scan.ultimo().itens) do local r=NS.raiz(id) if r==id then local b=NS.R.info(id).base o[#o+1]=id..' '..(b or 0) end end for id in pairs(NS.base.itens) do if type(id)=='number' then o[#o+1]=id..' '..(NS.R.info(id).base or 0) end end return table.concat(o,'\\n')").split("\n"))}
pm = {}
for i, n, p, l_, b in an:
    if b > 0 and i not in VARIOS: c = round(b * 1e4) / p; pm[i] = min(pm.get(i, 9e99), c)
rs = [(r["spell"], r["reag"], [[r["cria"], r["un"]]]) for r in rec["receitas"] if {"Mining": 418, "Engineering": 373}.get(r["prof"], -1) >= r["skill"]]
rs += [(0, [[a_, 10]], [[c_, 1]]) for a_, c_ in of.MOTES + of.CRISTAIS] + [(0, [[c_, 1]], [[a_, 10]]) for a_, c_ in of.CRISTAIS]
vd = {int(k): x * 1e4 for k, x in rec["vendor"].items()}; faz = {}
for r in rs: faz.setdefault(r[2][0][0], []).append(r)
def obter(i, pil=()):
    m = max(pm[i], base.get(i, 0)) if i in pm else 9e99; m = min(m, vd.get(i, 9e99))
    for r in faz.get(i, []):
        if any(x == i or x in pil for x, _ in r[1]): continue
        c = sum(obter(x, pil + (i,)) * n for x, n in r[1]) / r[2][0][1]
        if c < m * .98: m = c
    return m
dif, tot = [], 0
for x in v:
    r = next(r for r in rs if r[0] == int(x[0]) and r[2][0][0] == int(x[1])); c = sum(obter(i) * n for i, n in r[1]); tot += 1
    i, u = r[2][0]; vv = (min(pm[i], base[i]) if i in pm and base.get(i) else base.get(i, 0)) * u * .95
    if abs(c - float(x[2])) > 1 + c * .001 or abs(vv - float(x[3])) > 1 + vv * .001: dif.append((x, c, vv))
print("diferenças para o Python:", len(dif), "de", tot, dif[:3]); assert not dif
# abre a janela da profissão: passa a mostrar só o que sabe
sp = [x[0] for x in v if x[0] != "0"][:3]
lua(f"TS={{{','.join(sp)}}} function GetTradeSkillLine() return 'Engineering',373,450 end function GetNumTradeSkills() return #TS end function GetTradeSkillRecipeLink(i) return '|cffffd000|Henchant:'..TS[i]..'|h[x]|h|r' end evento('TRADE_SKILL_SHOW') evento('TRADE_SKILL_UPDATE') rodar(1)")
tela("o2-sei"); s_ = lua(DADOS % "true").split("\n"); print("só as que sei:", len(s_))
lua("for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt=='Buscar materiais' and f:IsVisible() then f.scr.OnClick(f) break end end rodar(8)"); assert lua("return NS.aberta") == "listas"; tela("o3-materiais")
lua("PROFS={{'Professions',1}} NS.abrir('oficina')"); tela("o4-sem-prof")
