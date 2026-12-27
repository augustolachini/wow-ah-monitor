# Personagem da Horde não vê nem perde dados da Alliance. DGF_ROTEIRO=faccao.py
n = lambda: int(lua("return #NS.pontos(16204)"))
ali = n(); assert ali > 100 and lua("return NS.base.t>0") == "true", ali
lua("NS.r.hist[1]='20000:5:5' ALI=NS.r")
lua("UnitFactionGroup=function() return 'Horde' end evento('PLAYER_LOGIN')")
assert lua("return NS.reino") == "Lordaeron-Horde"
assert lua("return DGFNEER_SERIE==nil and NS.site==nil and NS.base.t==0 and next(NS.r.hist)==nil") == "true"
assert n() == 0, n()
lua("local d=math.floor(time()/86400) NS.r.hist[16204]=(d-2)..':500:10;'..(d-1)..':600:12'")
assert n() == 2, n()
assert lua("return DGFNEER_DB.reinos['Lordaeron-Alliance']==ALI and ALI.hist[1]=='20000:5:5' and ALI.hist[16204]~=NS.r.hist[16204]") == "true"
print("faccao: ok; Alliance", ali, "pontos; Horde só os próprios scans")
