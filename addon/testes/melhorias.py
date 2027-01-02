# Melhorias: peças de dungeon melhores do que as equipadas, para a build. DGF_ROTEIRO=melhorias.py
lua("""function ACHA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==t and f:IsVisible() then return f end end end
function CLICA(t) local b=ACHA(t) assert(b,'sem botão '..t) b.scr.OnClick(b) end
function TEM(p) for _,f in ipairs(TODOS) do if f.tipo=='FontString' and f:IsVisible() and f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):find(p,1,true) then return f.txt end end end
M=NS.M P=NS.P VESTE={} NV=80 CLS={'Paladin','PALADIN'} TAL={0,0,0} NT={'Holy','Protection','Retribution'}
UnitLevel=function() return NV end UnitClass=function() return CLS[1],CLS[2] end GetNumTalentGroups=function() return 1 end GetActiveTalentGroup=function() return 1 end
GetTalentTabInfo=function(a) return NT[a],'',TAL[a] end GetInventoryItemLink=function(_,i) return VESTE[i] and '|cffffffff|Hitem:'..VESTE[i]..':0:0:0:0:0:0:0:80|h[x]|h|r' end
local gi=GetItemInfo GetItemInfo=function(l) local id=tonumber(l) or tonumber(tostring(l):match('item:(%d+)')) local x=M.peca(id) if x then return x.nome,'|Hitem:'..id..'|h',x.q,x.il,x.req,'','',1,'' end return gi(l) end
function MOSTRA(a,r) local o,b,c=M.lista(a,r) local t={} for i,x in ipairs(o) do if i<=7 then local z={} for k=1,math.min(4,#x.l) do local p=x.l[k] z[k]=p.nome..' ['..p.i..(p.req>NV and ' nv'..p.req or '')..'] '..string.format('%.0f',p.g) end t[#t+1]=(x.agora and '  ' or '  depois ')..x.d.n..' '..x.nomeDif..' n='..x.n..string.format(' %.0f%%',(x.pc or 0)*100)..': '..table.concat(z,'; ') end end return #o..' linhas, '..b.perfil..'/'..c.estilo..'\\n'..table.concat(t,'\\n') end""")
# peças que não caem em dungeon: os atributos vêm do jogo (GetItemStats)
lua("""JOGO={[2870]={q=3,il=29,inv='INVTYPE_CHEST',s={ITEM_MOD_STRENGTH_SHORT=14,ITEM_MOD_STAMINA_SHORT=6,RESISTANCE0_NAME=214}},
[51312]={q=4,il=277,inv='INVTYPE_HEAD',s={ITEM_MOD_STRENGTH_SHORT=185,ITEM_MOD_STAMINA_SHORT=209,ITEM_MOD_CRIT_RATING_SHORT=114,ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=106,RESISTANCE0_NAME=2239,EMPTY_SOCKET_RED=2}},
[51310]={q=4,il=277,inv='INVTYPE_CHEST',s={ITEM_MOD_STRENGTH_SHORT=193,ITEM_MOD_STAMINA_SHORT=209,ITEM_MOD_CRIT_RATING_SHORT=122,ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=106,RESISTANCE0_NAME=2756,EMPTY_SOCKET_RED=2}}}
local gi=GetItemInfo GetItemInfo=function(l) local id=tonumber(l) or tonumber(tostring(l):match('item:(%d+)')) local x=JOGO[id] if x then return 'Peca '..id,'|Hitem:'..id..'|h',x.q,x.il,1,'','',1,x.inv end return gi(l) end
GetItemStats=function(l) local x=JOGO[tonumber(l:match('item:(%d+)'))] return x and x.s end""")
# 1. todas as classes, árvores e níveis: nada quebra, tudo na faixa e só peça que a classe usa e que melhora
print(lua("""local n,mx,vaz=0,0,0 local T={WARRIOR=1,PALADIN=1,HUNTER=1,ROGUE=1,PRIEST=1,DEATHKNIGHT=1,SHAMAN=1,MAGE=1,WARLOCK=1,DRUID=1}
for c in pairs(T) do CLS={c,c} for a=1,3 do for nv=10,80,7 do NV=nv for _,r in ipairs({false,true}) do
 VESTE={} local o,b=M.lista(a,r) n=n+1 mx=math.max(mx,#o) if #o==0 and not r then vaz=vaz+1 end
 for _,x in ipairs(o) do assert((x.d.rd and true or false)==r) assert(x.lo<=nv+10 and x.hi>=nv-10) assert(#x.l>0 and x.n>0 and x.g>0) if x.agora then assert(nv>=x.lo) end
  for _,p in ipairs(x.l) do assert(p.req<=nv+10) assert(p.x.masc==0 or math.floor(p.x.masc/b.c.masc)%2==1) if p.x.cl==2 then assert(b.c.arma[p.x.sub]) end assert(p.x.fac~=2) end end
 -- veste a melhor de cada lugar: ela some da lista e o total sobe
 if o[1] then local p=o[1].l[1] VESTE[p.i]=p.id for _,x in ipairs((M.lista(a,r))) do for _,q in ipairs(x.l) do assert(q.id~=p.id) if q.i==p.i and p.i<11 then assert(M.nota(q.x,b,nv,M.dps(b,q.i,nv))>M.nota(p.x,b,nv,M.dps(b,p.i,nv))) end end end end
end end end end return n..' combinações, até '..mx..' linhas, '..vaz..' sem dungeon'"""))
lua("local x=M.peca(6440) assert(x.s[2]==-10 and x.s[5]==15,'atributo negativo')")
def caso(nome, cls, tal, nt, nv, veste):
    lua(f"CLS={{'{cls}','{cls}'}} TAL={{{tal}}} NT={{{nt}}} NV={nv} VESTE={{{','.join(f'[{k}]={v}' for k, v in veste.items())}}}"); print("##", nome, lua("return MOSTRA()"))
caso("paladin ret 42", "PALADIN", "0,0,33", "'Holy','Protection','Retribution'", 42, {1: 7719, 5: 2870, 16: 7723})
caso("priest 22 sem talento", "PRIEST", "0,0,0", "'Discipline','Holy','Shadow'", 22, {})
caso("hunter 62", "HUNTER", "0,45,8", "'Beast Mastery','Marksmanship','Survival'", 62, {18: 18713})
caso("rogue 80", "ROGUE", "51,18,2", "'Assassination','Combat','Subtlety'", 80, {})
caso("warrior prot 75", "WARRIOR", "5,5,56", "'Arms','Fury','Protection'", 75, {})
caso("shaman resto 70", "SHAMAN", "0,5,56", "'Elemental','Enhancement','Restoration'", 70, {})
caso("dk unholy 80 de Shadowmourne", "DEATHKNIGHT", "0,18,53", "'Blood','Frost','Unholy'", 80, {16: 49623, 1: 51312, 5: 51310})
# 2. tela: abre pela lista, troca build e raid, peça abre o boss, caminho abre o mapa
lua("CLS={'Paladin','PALADIN'} TAL={0,0,33} NT={'Holy','Protection','Retribution'} NV=42 VESTE={[1]=7719,[5]=2870,[16]=7723} NS.J:Show() NS.abrir('dungeons') rodar(.5)"); tela("m0-lista")
lua("CLICA('Onde melhorar') rodar(.2) assert(TEM('Build em uso: Retribution')) assert(M.v.sel)"); tela("m1-melhorias")
lua("CLICA('Holy') rodar(.2) assert(TEM('Olhando outra build'))"); tela("m2-outra")
lua("CLICA('Retribution') CLICA('Raids') rodar(.2) assert(not TEM('Só aparece dungeon'))"); tela("m3-raid-42")
lua("NV=80 CLICA('Raids') rodar(.2) assert(#M.v.esq.dados>0) for _,x in ipairs(M.v.esq.dados) do assert(x.titulo or x.d.rd) end"); tela("m4-raid-80")
lua("CLICA('Dungeons') rodar(.2) for _,x in ipairs(M.v.esq.dados) do assert(x.titulo or not x.d.rd) end"); tela("m5-80")
lua("for _,l in ipairs({M.v.esq,M.v.dir}) do for _,b in ipairs(l.cb) do b.scr.OnClick(b) b.scr.OnClick(b) b.scr.OnClick(b) end end for _,l in ipairs({M.v.esq,M.v.dir}) do for _,r in ipairs(l.linhas) do if r:IsShown() then r.scr.OnEnter(r) r.scr.OnLeave(r) end end end")
lua("M.v.esq.cb[4].scr.OnClick() M.v.dir.cb[3].scr.OnClick() assert(M.v.esq.ord[2]==-1 and M.v.dir.ord[2]==-1)")
lua("""NV=42 VESTE={[1]=7719} evento('PLAYER_EQUIPMENT_CHANGED') rodar(.1) local x for _,y in ipairs(M.v.sel.l) do if y.b then x=y break end end for _,r in ipairs(M.v.dir.linhas) do if r.dado==x then r.scr.OnClick(r,'LeftButton') end end rodar(.1)
local function q(c,t) assert(c,t) end q(P.v.d==M.v.sel.d,'d') q(P.v.aba=='loot','loot '..tostring(P.v.aba)) q(P.v.pn.b==x.b,'boss') CLICA('Voltar') rodar(.1) q(M.v.f:IsVisible(),'volta para as melhorias') CLICA('Ver caminho') q(P.v.aba=='mapa','mapa') CLICA('Voltar') CLICA('Voltar') q(not M.v.f:IsVisible(),'some') q(ACHA('Onde melhorar'),'botao')""")
lua("NS.abrir('perfil') CLICA('Onde melhorar') rodar(.1) assert(M.v.f:IsVisible())")
lua("NV=42 CLS={'PALADIN','PALADIN'} VESTE={[5]=2870} for _,x in ipairs((M.lista())) do for _,p in ipairs(x.l) do if p.i==5 then assert(p.sai.id==2870) end end end local g=GetItemStats GetItemStats=function() end for _,x in ipairs((M.lista())) do for _,p in ipairs(x.l) do assert(p.i~=5,'sem atributos não compara') end end GetItemStats=g")
lua("""local function tem(id) for _,x in ipairs((M.lista())) do if x.d.id==id then return true end end end CLS={'WARRIOR','WARRIOR'} TAL={0,0,0} NV=15 VESTE={}
local u=UnitFactionGroup UnitFactionGroup=function() return 'Alliance' end assert(not tem('ragefire-chasm'),'RFC é da Horde') NV=24 assert(tem('stockade')) UnitFactionGroup=function() return 'Horde' end assert(not tem('stockade'),'Stockade é da Alliance') NV=15 assert(tem('ragefire-chasm')) UnitFactionGroup=u""")
lua("NS.abrir('dungeons') NV=80 CLS={'ROGUE','ROGUE'} TAL={51,18,2} VESTE={[16]=50736,[17]=50621} NS.P.melhorias() rodar(.1) local function mais() for _,x in ipairs(M.v.esq.dados) do if x.mais then return x end end end local m=mais() assert(m,'lista cortada') local n=#M.v.esq.dados for _,r in ipairs(M.v.esq.linhas) do if r.dado==m then r.scr.OnClick(r,'LeftButton') end end assert(#M.v.esq.dados>n,'ver todas')")
print("tela ok")

# loot com todos os bosses juntos, tipo, melhora e miniatura na esquerda (pedido do usuário, 01/01/2027)
lua("""CLS={'Paladin','PALADIN'} TAL={0,0,51} NT={'Holy','Protection','Retribution'} NV=60 VESTE={[1]=7719,[5]=2870,[16]=7723} local d=P.porId['ubrs'] NS.dungeon(d) CLICA('Loot') rodar(.3)
assert(TEM('Todos os itens') and TEM('Two-Hand') and TEM('Plate')) V=P.v or V local l=P.telaLoot() local n,b,ups={},0,0 for _,x in ipairs(l.dados) do if not n[x.b] then n[x.b]=true b=b+1 end if x.up then ups=ups+1 end end assert(b>=6 and ups>0,b..' bosses '..ups)""")
tela("m8-loot-todos")
lua("CLICA('Mapa') rodar(.2)"); tela("m9-mapa-miniatura")
lua("local d=P.porId['utgarde-keep'] NV=80 NS.dungeon(d) CLICA('Loot') CLICA('Heroic') rodar(.2)"); tela("m10-loot-heroic"); print("loot todos ok")

lua("""NV=60 local d=P.porId['dm-west'] NS.dungeon(d) CLICA('Quests') rodar(.3) assert(TEM('Recompensas')) local n,u=0,0 for _,x in ipairs(P.telaQuests().dados) do n=n+#x.q.premio if x.up then u=u+1 end end assert(n>5,'premios '..n) print('quests com melhora',u,'premios',n) for _,b in ipairs(P.telaQuests().cb) do if b.t and b.t.txt:find('Recompensas') then b.scr.OnClick(b) end end rodar(.2)""")
tela("m11-quests"); lua("CLICA('Loot') rodar(.2) local q=0 for _,x in ipairs(P.telaLoot().dados) do if x.b.quest then q=q+1 end end assert(q>0,'quest no loot')"); tela("m12-loot-quests"); print("quests ok")
