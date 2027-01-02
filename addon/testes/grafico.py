# Gráfico do histórico no detalhe do item. DGF_ROTEIRO=grafico.py
import json
lua("PROFS={{'Professions',1},{'Mining',nil,418}} OURO=5000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function CLICA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() then f.scr.OnClick(f) return end end error('sem botão '..t) end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f.txt:find(t,1,true) and f:IsVisible() then return true end end return false end""")
lua("NS.verItem(16204,'Illusion Dust') rodar(8) CLICA('Histórico')"); tela("g1-90")
# os números batem com o banco, até o último scan guardado
pts = [l.split() for l in lua("local o={} for _,x in ipairs(NS.pontos(16204)) do o[#o+1]=string.format('%d %.2f %.2f %d',x.t,x.p or 0,x.m or 0,x.q) end return table.concat(o,'\\n')").split("\n")]
db = con.execute("select ts,buyout_min,buyout_median,quantity from historico where itemid=16204 and ts>? and buyout_min>0 order by ts", (hist - 9 * 86400,)).fetchall()
m = {}
for p in pts: m.setdefault(int(p[0]) // 3600, p)  # o preço de agora pode cair na mesma hora do último scan: vale o do scan
for ts, a, b, c in db:
    p = m.get(ts // 3600); assert p, ts
    assert abs(float(p[1]) / 1e4 / a - 1) < 1e-3 and abs(float(p[2]) / 1e4 / b - 1) < 1e-3 and abs(int(p[3]) / c - 1) < .01, (p, a, b, c)
print("pontos:", len(pts), "conferidos com o banco:", len(db))
lua("""local P for _,f in ipairs(TODOS) do if f.scr.OnUpdate and f.scr.OnLeave and f.tipo=='Frame' and f:IsVisible() then P=f end end P0=P P.scr.OnEnter(P) P.GetLeft=function() return 100 end CX,CY=250,300 rodar(.2) DICA=table.concat(GameTooltip.dica or {},' / ')"""); tela("g2-mouse"); print("no mouse:", lua("return DICA"))
lua("P0.scr.OnLeave(P0)")
for t in ("Tudo", "1 ano", "30 dias", "7 dias"): lua(f"CLICA('{t}') rodar(.1)"); tela("g3-" + t.replace(" ", ""))
lua("CLICA('Dia a dia') rodar(.1) assert(TEM('Menor preço por dia') and not TEM('Unidades à venda'))"); tela("g3-dias")
lua("CLICA('90 dias') NS.verItem(34057,'Abyss Crystal') rodar(8) CLICA('Histórico')"); tela("g4-abyss")
# quem não tem a pasta de histórico: só os próprios scans
lua("local s=DGFNEER_SERIE DGFNEER_SERIE=nil NS.verItem(16204,'Illusion Dust') rodar(8) CLICA('Histórico')"); tela("g5-sem")
lua("NS.r.hist[16204]=nil NS.vivo={} NS.r.vistos={} CLICA('Histórico') assert(TEM('Ainda sem histórico para desenhar'))")
print("grafico: ok")
