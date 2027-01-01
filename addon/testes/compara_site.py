# Gera outputs/cmp_tmp.json: cinco personagens, a lista do addon e o código de cada um, para comparar com o site no navegador. DGF_ROTEIRO=compara_site.py
import pathlib as pl_, json
exec(pl_.Path("testes/melhorias.py").read_text().split("# 1. todas")[0])
o=[]
for nome,cls,tal,nt,nv,v,hd in [("Ret","PALADIN","0,0,33","'Holy','Protection','Retribution'",42,{1:7719,5:2870,16:7723},0),("Uh","DEATHKNIGHT","0,18,53","'Blood','Frost','Unholy'",80,{16:49623,1:51312,5:51310,11:50447,13:50198},1),("Dis","PRIEST","51,20,0","'A','B','C'",71,{16:28771,5:28600,17:27477},0),("Enh","SHAMAN","0,40,0","'A','B','C'",65,{16:28767,17:27846},1),("Nova","WARRIOR","0,0,0","'A','B','C'",15,{},0)]:
    lua("CLS={'%s','%s'} TAL={%s} NT={%s} NV=%d VESTE={%s} UnitFactionGroup=function() return '%s' end UnitName=function() return '%s' end"%(cls,cls,tal,nt,nv,','.join('[%d]=%d'%z for z in v.items()),'Horde' if hd else 'Alliance',nome))
    for r in ("false","true"):
        o.append([nome,r,lua("local o=M.lista(nil,"+r+") local t={} for i,x in ipairs(o) do t[i]=(x.agora and 'A' or 'D')..x.d.id..'|'..(x.dif-1)..'|'..x.n..'|'..string.format('%.1f',x.g) end return table.concat(t,';')")])
    o.append([nome,"cod",lua("return NS.codigo(NS.perfil())")])
open("../outputs/cmp_tmp.json","w").write(json.dumps(o)); print("gravou",len(o))
