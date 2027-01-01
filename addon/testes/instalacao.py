# Primeira instalação: nada escaneado, nada salvo. TODAS as abas têm de abrir e as de preço têm de ter o que mostrar.
# Quem roda é o repositorio.py, com o que saiu do zip, antes de enviar. DGF_PRONTO=1 DGF_ROTEIRO=instalacao.py [DGF_HORDE=1] [DGF_DIAS=30: instala dias depois]
horde = bool(os.environ.get("DGF_HORDE")); fac = "Horde" if horde else "Alliance"; ruim = []; dias = int(os.environ.get("DGF_DIAS", 0))
def confere(ok, t):
    print("ok  " if ok else "ERRO", t)
    if not ok: ruim.append(t)
# relógio logo depois do scan que veio no addon, e um personagem novo da facção
if horde: lua("UnitFactionGroup=function() return 'Horde' end")
txt = (HI / f"Scan_{fac}.lua").read_text(); t = int(re.search(r"\bt = (\d+)", txt)[1])
lua("for _,f in ipairs(TODOS) do if f.pai==UIParent and f~=AuctionFrame then f.vis=false end f.ev={} f.scr={} end DGFNEER_DB=nil DGFNEER_HIST=nil DGFNEER_SERIE=nil DGFNEER_HIST_HORDE=nil DGFNEER_SERIE_HORDE=nil DGFNEER_PRONTO=nil NS={} LOG={}")
lua(f"local d={t + 7200 + dias * 86400}-time() local v=time time=function(x) if x then return v(x) end return v()+d end")
for x in (HI / "dgfneer_historico.toc").read_text().split():
    if x.endswith(".lua"): lua(f"assert(loadfile({q(HI/x)}))()", x)
for f in arqs: lua(f"assert(loadfile({q(ad/f)}))('dgfneer',NS)", f)
lua("PROFS={{'Professions',1},{'Tailoring',nil,300},{'Enchanting',nil,300}} evento('ADDON_LOADED','dgfneer') evento('PLAYER_LOGIN') rodar(1)")
confere(lua("return NS.reino") == f"Lordaeron-{fac}", "personagem na " + fac)
confere(lua("return #NS.r.scans") == "0", "nenhum scan feito pela pessoa")
n = int(lua("local u=NS.scan.ultimo() return u and u.pronto and u.reino==NS.reino and u.n or 0")); confere(n > 20000, f"preços prontos: {n} anúncios")
L = "local L for _,x in ipairs(TODOS) do if x.cb and x.dados and x:IsVisible() and (not L or #x.dados>#L.dados) then L=x end end "
def aba(id):
    lua(f"NS.abrir('{id}') rodar(1)")
    m = int(lua(L + "return L and #L.dados or 0"))
    s = lua("local o={} for _,f in ipairs(TODOS) do if f.txt and f.tipo=='FontString' and f:IsVisible() then o[#o+1]=f.txt end end return table.concat(o,'\\n')")
    tela(f"i-{fac}-{id}"); return m, s
def clica(tx): return lua(f"for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt and f.t.txt:find('{tx}',1,true) and f:IsVisible() then f.scr.OnClick(f) rodar(.5) return 1 end end return 0") == "1"
for dentro in (False, True):  # longe do leiloeiro e com a AH aberta, sem escanear
    if dentro: lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
    onde = "com a AH aberta" if dentro else "longe da AH"
    for id in ("ah", "vender", "meus", "bids", "giro", "oport", "comprar", "oficina", "listas", "scan", "perfil", "opcoes", "dungeons"):
        m, s = aba(id)
        pede = [x for x in ("Escaneie a AH", "Ainda sem preços", "Falta a pasta", "Ainda juntando") if x in s]
        if id == "comprar": pede = [x for x in pede if x != "Escaneie a AH"]
        confere(not pede and len(s) > 40 and (id in ("perfil", "opcoes", "dungeons") or "preços que vieram no addon" in s.lower()), f"{onde}, aba {id}: {m} linhas" + (f", MAS PEDE: {pede}" if pede else ""))
        if id in ("giro", "oficina", "scan", "comprar"): confere(m > 0, f"{onde}, aba {id} tem conteúdo")
    q4 = lua("local o=NS.oportunidades() return #o.vende..' '..#o.armas..' '..#o.caro..' '..#NS.criar()").split()
    for nome, v in zip(("Vende sempre", "Armas e armaduras", "Vender caro", "Criar e vender"), q4): confere(int(v) > 0, f"{onde}, Oportunidades, {nome}: {v}")
# gráfico e detalhes de um item comum, e o Oficina de cada profissão
confere(int(lua("return #NS.pontos(16204)")) > 0, "gráfico do item: " + lua("return #NS.pontos(16204)") + " pontos")
for p in ("Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Inscription", "Jewelcrafting", "Leatherworking", "Tailoring"):
    lua(f"PROFS={{{{'Professions',1}},{{'{p}',nil,450}}}} evento('SKILL_LINES_CHANGED') NS.abrir('oport') NS.abrir('oficina') rodar(.5)")
    m = int(lua(L + "return L and #L.dados or 0")); confere(m > 0, f"Oficina {p}: {m} linhas")
# cada pessoa é uma: o que aparece sai das profissões, do nível e do ouro do personagem dela, nunca dos de quem fez o addon
def pessoa(nome, classe, profs, ouro):
    lua(f"UnitName=function() return '{nome}' end UnitClass=function() return '{classe}','{classe.upper().replace(' ', '')}' end OURO={ouro} PROFS={{{{'Professions',1}}" + "".join(f",{{'{p}',nil,{n}}}" for p, n in profs.items()) + "}")
    lua("NS.eu=UnitName('player') evento('SKILL_LINES_CHANGED') NS.db.cfg.cabe=nil NS.semCache() NS.abrir('oport') NS.abrir('oficina') rodar(.5)")
    x = lua(L + "local o={} for _,d in ipairs(L and L.dados or {}) do if d.r then o[#o+1]=d.r.prof..':'..d.r.sk end end return table.concat(o,',')")
    r = [(a, int(b or 0)) for a, b in (z.split(":") for z in x.split(",") if z)]
    c = lua("local o={} for _,d in ipairs(NS.criar()) do if d.r then o[#o+1]=d.r.prof..':'..d.r.sk end end return table.concat(o,',')")
    c = [(a, int(b or 0)) for a, b in (z.split(":") for z in c.split(",") if z)]
    fora = [z for z in r + c if z[0] != "Combinar" and (z[0] not in profs or z[1] > profs[z[0]])]
    confere(not fora, f"{nome}, {classe}, {profs or 'sem profissão'}: {len(r)} na Oficina, {len(c)} em Criar e vender" + (f", FORA DO PERSONAGEM: {fora[:5]}" if fora else ""))
    confere(int(lua("return #NS.oportunidades().vende")) > 0, f"{nome}: comprar e revender não depende de profissão")
    caro = lua("NS.db.cfg.cabe=true NS.semCache() NS.abrir('giro') rodar(.5) " + L + "local n=0 for _,d in ipairs(L and L.dados or {}) do if d.g and d.g.custo and d.g.custo>OURO then n=n+1 end end NS.db.cfg.cabe=nil NS.semCache() return n")
    confere(caro == "0", f"{nome}: com 'só o que cabe no meu ouro', nada acima de {ouro // 10000}g")
    return r
if not dias:
    x1 = pessoa("Pobre", "Mage", {"Tailoring": 75}, 5000)
    x2 = pessoa("Rico", "Warrior", {"Blacksmithing": 450, "Mining": 450}, 500000000)
    x3 = pessoa("Meio", "Druid", {"Alchemy": 300, "Herbalism": 300}, 2000000)
    x4 = pessoa("Nada", "Rogue", {}, 100000)
    confere(x2 and x3 and not x4 and x2 != x3, "a Oficina muda de um personagem para o outro")
print("RESULTADO", fac + (f"-{dias}-dias" if dias else "") + ":", "TUDO OK" if not ruim else f"{len(ruim)} problemas")
if ruim: raise SystemExit("\n".join(ruim))
