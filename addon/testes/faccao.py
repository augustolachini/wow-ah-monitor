# Cada facção só vê os seus dados, e trocar de personagem não perde nada. DGF_PRONTO=1 DGF_ROTEIRO=faccao.py
def entra(fac):  # como no jogo: outro personagem = tudo carrega de novo, e só o DGFNEER_DB fica
    lua("for _,f in ipairs(TODOS) do if f.pai==UIParent and f~=AuctionFrame then f.vis=false end f.ev={} f.scr={} end NS={}")
    for x in (HI / "dgfneer_historico.toc").read_text().split():
        if x.endswith(".lua"): lua(f"assert(loadfile({q(HI/x)}))()", x)
    for f in arqs: lua(f"assert(loadfile({q(ad/f)}))('dgfneer',NS)", f)
    lua(f"UnitFactionGroup=function() return '{fac}' end evento('ADDON_LOADED','dgfneer') evento('PLAYER_LOGIN')")
    assert lua("return NS.reino") == f"Lordaeron-{fac}"
    assert lua("return NS.base.reino==NS.reino and DGFNEER_SERIE.reino==NS.reino and NS.site.reino==NS.reino") == "true", fac
    assert lua("return DGFNEER_HIST==nil and DGFNEER_HIST_HORDE==nil and DGFNEER_SERIE_HORDE==nil and DGFNEER_PRONTO==nil") == "true"
    return lua("local x=NS.R.info(16204) return x.base..' '..#NS.pontos(16204)..' '..NS.site.t")
a = entra("Alliance"); lua("NS.r.hist[1]='20000:5:5' ALI=NS.r")
h = entra("Horde"); assert h != a and lua("return NS.r.hist[1]==nil and DGFNEER_DB.reinos['Lordaeron-Alliance']==ALI") == "true"
assert entra("Alliance") == a and lua("return NS.r==ALI and NS.r.hist[1]") == "20000:5:5"
# um scan mais novo da pessoa vale mais que o do addon; um mais velho, não
lua("NS.r.scans[1]={t=NS.site.t+60,n=1,completo=true,dur=1,itens={}}"); assert lua("return tostring(NS.scan.ultimo().pronto)") == "nil"
lua("NS.r.scans[1].t=NS.site.t-60"); assert lua("return tostring(NS.scan.ultimo().pronto)") == "true"
print("faccao: ok; Alliance", a, "| Horde", h)
