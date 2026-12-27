# Oportunidades: confere as faixas com uma conta feita à parte e desenha cada aba. DGF_ROTEIRO=oport.py
import time
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
exec((aqui / "ordem_def.py").read_text())
# exemplo do pedido: 2 de 2g, 1 de 3g, 2 de 4g e o próximo a 5g -> gasta 15g e vende as 5 logo abaixo de 5g
print("exemplo:", lua("""NS.db.cfg.baixa=1 local l={{q=2,b=40000,l=1},{q=1,b=30000,l=1},{q=1,b=40000,l=1,n=2},{q=1,b=50000,l=1}}
local o={} for _,f in ipairs(NS.R.faixas((NS.R.linhas(l)),50000,50)) do o[#o+1]=f.un..' un. gasta '..f.custo..' vende '..f.venda..' lucro '..math.floor(f.lucro) end return table.concat(o,' | ')"""))
t0 = time.time(); lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
t0 = time.time(); lua("NS.oportunidades()"); print(f"calcular: {time.time()-t0:.2f} s", lua("local o=NS.oportunidades() return #o.vende..' vende, '..#o.armas..' armas, '..#o.caro..' caro'"))
D_ = lambda m: [x.split("\t") for x in lua(f"local o={{}} for _,d in ipairs(NS.oportunidades().{m}) do for _,f in ipairs(d.fx) do o[#o+1]=table.concat({{d.id,f.un,f.custo,f.venda,f.lucro,0,d.x.base,d.v,d.nome}},'\\t') end end return table.concat(o,'\\n')").split("\n") if x]
liv = {}
for i, n, p, l_, b in an:
    if b > 0: liv.setdefault(i, []).append((round(b * 1e4) / p, p))
ruim = n = 0
for m in ("vende", "armas"):
    for i, un, cu, ve, lu, es, base, v, nome in D_(m):
        if ":" in i or int(float(i)) in VARIOS: continue
        L = sorted(liv[int(float(i))]); un, cu, ve, lu, base, v = map(float, (un, cu, ve, lu, base, v)); n += 1
        tira = [p for p, q in L for _ in range(q)]; c = sum(tira[:int(un)]); prox = tira[int(un)] if len(tira) > un else None
        ok = abs(c - cu) < 2 + c * .001 and ve <= base + 1 and abs(un * ve * .95 - cu - lu) < 2 + cu * .001 and un <= max(1, int(v)) and (prox is None or ve < prox + 1)
        if not ok: ruim += 1; print("RUIM", nome, un, cu, c, ve, prox, base, lu, es)
print("faixas conferidas:", n, "erradas:", ruim); assert not ruim and n > 15
for m in ("vende", "armas"): print(m, [(x[8], x[1], round(float(x[2]) / 1e4, 1), round(float(x[4]) / 1e4, 1)) for x in D_(m)[:14]])
B = lambda t: lua(f"for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt=='{t}' and f:IsVisible() then f.scr.OnClick(f) return end end error('sem botão {t}')")
lua("NS.abrir('oport') rodar(.5)"); tela("q1-vende"); print(lua("return VER('vende')"))
lua("for _,f in ipairs(TODOS) do if f.f and f.e and f.m and f:IsVisible() then f.scr.OnClick(f) break end end"); tela("q1b-faixa")
B("Armas e armaduras"); tela("q2-armas"); print(lua("return VER('armas')"))
t0 = time.time(); B("Criar e vender"); print(f"criar: {time.time()-t0:.2f} s"); tela("q3-criar"); print(lua("return VER('criar')"))
B("Vender caro"); tela("q4-caro"); print(lua("return VER('caro')"))
B("Vende sempre"); lua("OURO=500000"); B("Cabe no meu ouro"); assert lua("for _,L in ipairs(TODOS) do if L.cb and L.tv then return tostring(#L.dados>0) end end") == "true"; tela("q5-cabe"); B("Cabe no meu ouro")
lua("OURO=50000000 PROFS={{'Professions',1},{'Jewelcrafting',nil,450},{'Enchanting',nil,450}} evento('SKILL_LINES_CHANGED')"); t0 = time.time(); B("Criar e vender"); print(f"com Enchanting: {time.time()-t0:.2f} s")
print(lua("local c,o={},{} for _,d in ipairs(NS.criar()) do c[d.tipo]=(c[d.tipo] or 0)+1 end for k,v in pairs(c) do o[#o+1]=k..' '..v end return table.concat(o,', ')")); tela("q6-enchanting")
for k in ("dez", "criadez", "prosp"):
    print(k, lua(f"local n,o=0,{{}} for _,d in ipairs(NS.criar()) do if d.tipo=='{k}' and n<6 then n=n+1 local f=d.fx[#d.fx] o[#o+1]=d.nome..' gasta '..NS.din(d.fx[1].custo)..' recebe '..NS.din(d.fx[1].rec) end end return table.concat(o,' | ')"))
    lua(f"local L for _,x in ipairs(TODOS) do if x.cb and x.tv then L=x end end for i,d in ipairs(L.dados) do if d.tipo=='{k}' then L.ini=i L:Mostra() for _,r in ipairs(L.linhas) do if r.dado==d and r:IsVisible() then r.scr.OnClick(r) return end end end end"); tela("q7-" + k)
lua("PROFS={{'Professions',1}} evento('SKILL_LINES_CHANGED') NS.abrir('oport')"); tela("q8-sem-prof")
for p_ in ("Tailoring", "Blacksmithing", "Leatherworking", "Jewelcrafting"):
    print(p_, lua(f"PROFS={{{{'Professions',1}},{{'{p_}',nil,450}},{{'Enchanting',nil,450}}}} evento('SKILL_LINES_CHANGED') local n,o=0,'' for _,d in ipairs(NS.criar()) do if d.tipo=='criadez' then n=n+1 if n<4 then o=o..d.nome..' '..d.fx[1].custo..' '..d.fx[1].rec..'; ' end end end return n..' '..o"))
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} evento('SKILL_LINES_CHANGED') NS.abrir('oport')")
for m in ("Armas e armaduras", "Vender caro", "Criar e vender", "Vende sempre"):
    B(m); print("por vendas:", m, lua("for _,L in ipairs(TODOS) do if L.cb and L.tv then local c,a=L.cols[L.ord[1]],1e9 assert(c[1]=='Vendas' and L.ord[2]<0) for _,d in ipairs(L.dados) do local v=c[2](d) or -1 assert(v<=a) a=v end return #L.dados..' '..L.dados[1].nome end end"))
