# PC do amigo: zip sem dados + arquivo de preços baixado. Uso: DGF_PASTA=<pasta dgfneer com Auc-ScanData.lua baixado> DGF_ROTEIRO=amigo.py python testar.py <saida>
import anuncios, time
t0 = time.time(); lua(f"local a={{}} for i=1,1 do a.D={{}} assert(loadfile({q(ad/'Auc-ScanData.lua')}))() assert(loadfile({q(ad/'LerPrecos.lua')}))('x',a.D) assert(a.D.site) end"); print(f"ler o arquivo: {time.time()-t0:.1f} s")
print("Auctioneer devolvido:", lua("return tostring(AucScanData)"))
fim, linhas, _ = anuncios.ler((ad / "Auc-ScanData.lua").read_bytes().decode("utf-8", "replace"))
from collections import Counter
P = Counter((l[1], l[4], round(l[5] * 1e4), round(l[6] * 1e4)) for l in linhas)
L = Counter()
for x in lua("local o={} for id,s in pairs(NS.site.itens) do id=NS.raiz(id) for q,l,b,c in (s:match('|([^|]*)$')..','):gmatch('(%d+):(%d+):(%d+)x?(%d*),') do o[#o+1]=id..':'..q..':'..l..':'..b..':'..(c=='' and 1 or c) end end return table.concat(o,';')").split(";"):
    i, a1, b1, c1, n = map(int, x.split(":")); L[(i, a1, b1, c1)] += n
print("anúncios python", sum(P.values()), "addon", sum(L.values()), "iguais", P == L, "| hora", fim == int(lua("return NS.site.t")))
nm = {l[1]: l[2] for l in linhas}; r = lua("local o={} for id,s in pairs(NS.site.itens) do o[#o+1]=NS.raiz(id)..'\\1'..s:match('^(.*)|') end return table.concat(o,'\\2')")
print("nomes diferentes:", sum(1 for x in r.split("\2") for i, n in [x.split("\1")] if n not in {z[2] for z in linhas if z[1] == int(i)}) if len(nm) < 0 else sum(1 for x in r.split("\2") for i, n in [x.split("\1")] if '"' in nm[int(i)] and '\\' in n))
print("vendedor guardado:", any(l[8] and len(l[8]) > 5 and l[8] in r for l in linhas[:200]))
lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("NS.abrir('oport') rodar(.5)"); tela("a1-oport"); lua("NS.abrir('comprar') rodar(.5) NS.verItem(36909) rodar(15)"); tela("a2-item")
lua("for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt=='Auction House' then f.scr.OnClick(f) end end ChatEdit_InsertLink('|Hitem:1|h[Saronite Bar]|h') rodar(20)"); tela("a3-ah")
# 4 dias de histórico próprio: aparece o normal dele e as oportunidades sem nota
lua("for id,h in pairs(NS.r.hist) do local d,p,q=h:match('(%d+):(%d+):(%d+)') d=tonumber(d) p=tonumber(p) local o={} for k=3,1,-1 do o[#o+1]=(d-k)..':'..math.floor(p*(NS.raiz(id)%7==0 and 1.6 or 1.02))..':'..q end o[#o+1]=h NS.r.hist[id]=table.concat(o,';') end NS.R.limpar() NS.avisa('precos') NS.abrir('oport') rodar(.5)")
print("oportunidades no 4o dia:", lua("return #NS.oportunidades().vende")); tela("a4-dia4")
lua("NS.abrir('vender') rodar(.5) NS.abrir('meus') rodar(.5) NS.abrir('scan') rodar(.5)")
