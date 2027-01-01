# Avisos de boss e "não posso agir": desligados de fábrica, canal certo, inglês, tempos aprendidos, DBM. DGF_ROTEIRO=avisos.py
lua("""function ACHA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==t and f:IsVisible() then return f end end end
function CLICA(t) local b=ACHA(t) assert(b,'sem botão '..t) b.scr.OnClick(b) end
C=NS.db.cfg P=NS.P A=NS.A G=NS.G assert(not C.avisos and not C.cc,'vem desligado')
function CC(...) DEBUFFS={...} evento('UNIT_AURA','player') end
function ULT() local x=CHAT[#CHAT] CHAT={} return x end
GRUPO.party=4 CC({'Kidney Shot',408,6}) assert(#CHAT==0,'desligado não fala') CC()""")
# 1. grupo: cada lugar no seu canal, nunca em /say; um aviso por vez; silence só para quem usa mana
print(lua("""C.cc='auto' CC({'Kidney Shot',408,6}) local a=ULT() assert(a=="PARTY: {rt8} STUNNED 6s - can't act (Kidney Shot)",a) CC({'Kidney Shot',408,5}) assert(#CHAT==0) CC() assert(ULT()=='PARTY: {rt4} I can act again')
CC({'Cheap Shot',1833,1}) assert(#CHAT==0) CC({'Bash',5211,2}) assert(ULT():find('STUNNED 2s')) CC() assert(#CHAT==0,'curto não avisa o fim')
GRUPO.raid=10 CC({'Fear',5782,8}) assert(ULT():find('^RAID: .*FEARED 8s')) CC() ULT() GRUPO.onde='pvp' CC({'Polymorph',118,8}) assert(ULT():find('^BATTLEGROUND: .*POLYMORPHED')) CC() ULT()
C.cc='party' CC({'Hex',51514,8}) assert(ULT():find('^PARTY: .*POLYMORPHED')) CC() ULT() GRUPO.raid=0 GRUPO.onde='arena' C.cc='auto' CC({'Sap',6770,8}) assert(ULT():find('^PARTY: .*SAPPED')) CC() ULT()
GRUPO.onde='none' GRUPO.party=0 CC({'Fear',5782,8}) assert(#CHAT==0,'sozinho não fala') CC() GRUPO.party=4
UnitClass=function() return 'Mage','MAGE' end CC({'Silence',15487,5}) assert(ULT():find("SILENCED 5s %- can't cast")) CC() ULT() UnitClass=function() return 'Warrior','WARRIOR' end CC({'Silence',15487,5}) assert(#CHAT==0) CC()
CC({'Power Word: Fortitude',1243,0}) assert(#CHAT==0) CC({'Fear',5782,8}) ULT() MORTO=true CC() assert(#CHAT==0,'morto não fala') MORTO=false
evento('COMBAT_LOG_EVENT_UNFILTERED',0,'SPELL_INTERRUPT','0x1','Ze',0,UnitGUID('player'),'Eu',0,1766,'Kick',1,2060,'Greater Heal',2) return ULT()"""))
# 2. boss: ligado, avisa na hora do cast; aprende o intervalo; interrompido tira a barra; fim da luta limpa
print(lua("""local function guid(c) return string.format('0xF130%06X000001',c) end
function EV(ev,de,para,id,n,nome) evento('COMBAT_LOG_EVENT_UNFILTERED',0,ev,type(de)=='number' and guid(de) or de,'x',0,type(para)=='number' and guid(para) or para,nome or 'y',0,id,n,1) end
function TXT() return dgfneerAvisos.tx.txt end function BARRAS() local o={} for _,b in ipairs(A.barras) do if b.ate then o[#o+1]=b.t.txt end end table.sort(o) return table.concat(o,',') end
MAGIA[5187]={'Healing Touch','x'} local gs=GetSpellInfo GetSpellInfo=function(i) local a,b,c=gs(i) return a,b,c,0,false,0,3000 end
INSTANCIA={'Wailing Caverns','party',1} evento('PLAYER_ENTERING_WORLD') local eu=UnitGUID('player')
EV('SPELL_CAST_START',3671,nil,5187,'Healing Touch') assert(not A.L and not dgfneerAvisos,'desligado não faz nada')
C.avisos='dbm' EV('SPELL_DAMAGE',eu,3671,133,'Fireball') assert(A.L and A.L.b.n=='Lady Anacondra') EV('SPELL_CAST_START',3671,nil,5187,'Healing Touch') assert(TXT()=='INTERROMPA: Healing Touch',TXT()) assert(BARRAS()=='Healing Touch',BARRAS())
evento('COMBAT_LOG_EVENT_UNFILTERED',0,'SPELL_INTERRUPT',eu,'Eu',0,guid(3671),'x',0,1766,'Kick',1,5187,'Healing Touch',8) assert(BARRAS()=='') rodar(12) EV('SPELL_CAST_START',3671,nil,5187,'Healing Touch')
local t=NS.db.tempos['3671:Healing Touch'] assert(t and t>11 and t<13,tostring(t)) assert(BARRAS()=='Healing Touch,Healing Touch',BARRAS()) evento('PLAYER_REGEN_ENABLED') assert(BARRAS()=='')
ADDONS={['DBM-Core']=1,['DBM-Party-WotLK']=1} INSTANCIA={'Utgarde Keep','party',1} evento('PLAYER_ENTERING_WORLD') EV('SPELL_DAMAGE',eu,24201,133,'Fireball') TX0=TXT() assert(not TX0:find('Dalronn'),'com DBM fica quieto')
C.avisos='todas' EV('SPELL_DAMAGE',eu,24201,133,'Fireball') assert(TXT():find('MATE PRIMEIRO: Dalronn'),TXT()) EV('SPELL_CAST_START',24201,nil,43649,'Shadow Bolt') assert(TXT()=='INTERROMPA: Shadow Bolt') evento('PLAYER_REGEN_ENABLED')
-- todas as dicas de todos os bosses viram aviso sem erro
local n=0 for _,d in ipairs(NS.dg) do P.dentro=d for _,b in ipairs(d.b) do EV('SPELL_DAMAGE',eu,b.c[1],133,'Fireball') for s in pairs(A.cod or {}) do if s~='ini' then EV('SPELL_CAST_START',b.c[1],nil,1,s) EV('SPELL_AURA_APPLIED',b.c[1],eu,1,s,'Fulano') n=n+1 assert(not TXT():find('%%s')) end end evento('PLAYER_REGEN_ENABLED') rodar(.1) end end return n..' golpes'"""))
# 3. opções: desligadas, um clique liga e mostra o exemplo
lua("C.avisos=nil C.cc=nil INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') NS.J:Show() NS.abrir('opcoes') rodar(.3)"); tela("a1-geral")
lua("CLICA('Dungeons e grupo') local ps={} for _,b in ipairs(TODOS) do if b.o and b.o.k and (b.o.k=='avisos' or b.o.k=='cc') then ps[b.o.k]=b assert(b:IsVisible() and b.t.txt=='Não') end end BA,BC=ps.avisos,ps.cc rodar(.2)"); tela("a2-dungeons")
lua("BA.scr.OnClick(BA) BC.scr.OnClick(BC) assert(C.avisos=='dbm' and C.cc=='auto' and dgfneerAvisos:IsShown()) rodar(.5)"); tela("a3-exemplo")
lua("BA.scr.OnClick(BA) BA.scr.OnClick(BA) BC.scr.OnClick(BC) BC.scr.OnClick(BC) assert(C.avisos==nil and C.cc==nil and not dgfneerAvisos:IsShown()) CLICA('Geral') rodar(.2)"); tela("a4-geral")
print("avisos: ok")
