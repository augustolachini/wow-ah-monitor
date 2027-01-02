# Módulo Dungeons: dados, lista, caminho animado, loot, quests, como chegar, tecla M e progresso. DGF_ROTEIRO=dungeons.py
lua("""function ACHA(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==t and f:IsVisible() then return f end end end
function CLICA(t) local b=ACHA(t) assert(b,'sem botão '..t) assert(b.ligado~=false,'desligado '..t) b.scr.OnClick(b) end
function TEM(p) for _,f in ipairs(TODOS) do if f.tipo=='FontString' and f:IsVisible() and f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):find(p,1,true) then return f.txt end end end
P=NS.P V=P.v UnitLevel=function() return 72 end
NS.J:Show() NS.abrir('dungeons') rodar(.5)""")
tela("d1-lista")
# 1. todos os dados desenham: cada dungeon, cada boss, cada aba, sem erro e com a bolinha chegando
print(lua("""local nd,nb,nl,nq,mx=0,0,0,0,0
for _,d in ipairs(NS.dg) do nd=nd+1 NS.dungeon(d)
 assert(#V.esq.dados>=#d.b) for _,p in ipairs(d.en1) do assert(p[1]>=0 and p[1]<=1 and p[2]>=0 and p[2]<=1,d.id) end
 for _,b in ipairs(d.ordem) do nb=nb+1 V.pn.escolhe(b) local t=P.dicas(b) assert(#t>0,b.n) for _,x in ipairs(t) do assert(not x:find('%%s'),x) end
  for _,x in ipairs(P.loot(b)) do nl=nl+1 assert(x.nome~='?',b.n..x.id) end
  if b.rt then assert(V.pn.m.total>=0) for _,s in ipairs(b.rt) do assert(d.a[s.a],d.id) end
   local g=0 while V.pn.m.q and g<400 do V.pn.m.corpo.scr.OnUpdate(V.pn.m.corpo,.1) g=g+1 end assert(g<400,b.n) mx=math.max(mx,g/10) end end
 nq=nq+#P.quests(d) for _,a in ipairs({'loot','quests','ir','mapa'}) do for k,bt in pairs(V.ab) do if k==a then bt.scr.OnClick(bt) end end end end
return nd..' dungeons, '..nb..' bosses, '..nl..' de loot, '..nq..' quests da Alliance; caminho mais demorado '..mx..'s'"""))
# 2. bolinha anda, troca de andar e para; tudo em ordem visita os bosses na ordem
print(lua("""NS.dungeon(P.porId['utgarde-keep'],nil,true) local m=V.pn.m local b=V.pn.b assert(b.num==1 and m.q)
local o={} CLICA('Passear por todos') local ant for i=1,900 do m.corpo.scr.OnUpdate(m.corpo,.1) if V.pn.b~=ant then ant=V.pn.b o[#o+1]=ant.num end if not m.q then break end end assert(not m.q,'não parou') return table.concat(o,' > ')"""))
for i, (k, n) in enumerate((("utgarde-keep", 2), ("wailing-caverns", 4), ("mechanar", 3), ("gundrak", 2), ("deadmines", 3), ("halls-of-reflection", 2), ("forge-of-souls", 0))):
    if lua(f"return tostring(P.porId['{k}']~=nil)") == "true":
        lua(f"NS.dungeon(P.porId['{k}'],P.porId['{k}'].ordem[{n}],true) for i=1,28 do V.pn.m.corpo.scr.OnUpdate(V.pn.m.corpo,.1) end"); tela(f"d2-{k}")
    else: print("sem", k, lua("local o={} for _,d in ipairs(NS.dg) do o[#o+1]=d.id end return table.concat(o,' ')"))
# 3. loot, quests (com as de antes abertas) e como chegar
lua("NS.dungeon(P.porId['utgarde-keep']) CLICA('Loot') rodar(.2)"); tela("d3-loot")
lua("""NS.dungeon(P.porId['wailing-caverns']) QFEITAS={} CLICA('Quests') rodar(.2) local qs=P.quests(V.d) QFEITAS[qs[1].id]=true QLOG={{qs[2].nome,10,qs[2].id}} evento('QUEST_QUERY_COMPLETE') evento('QUEST_LOG_UPDATE')
assert(P.estado(qs[1])==1 and P.estado(qs[2])==2) for _,x in ipairs(V.quests.dados) do if #x.q.antes>0 then V.qa=x.q.id end end evento('QUEST_LOG_UPDATE')"""); tela("d4-quests")
lua("MAPAEU='Barrens' EUX,EUY=.55,.42 CLICA('Como chegar') rodar(.3)"); tela("d5-ir")
# 4. ordenar todas as tabelas
lua("for _,l in ipairs({V.lista,V.loot,V.quests}) do for _,b in ipairs(l.cb) do b.scr.OnClick(b) b.scr.OnClick(b) b.scr.OnClick(b) end end")
# 5. dentro da dungeon: M abre o nosso, botão leva ao do jogo e volta; fora, M é do jogo
lua("""NS.J:Hide() assert(not TECLAS.M) INSTANCIA={'Utgarde Keep','party'} evento('PLAYER_ENTERING_WORLD') assert(P.dentro and P.dentro.id=='utgarde-keep' and TECLAS.M=='dgfneerTeclaMapa')
EUX,EUY,EUN=.5,.6,1 dgfneerTeclaMapa.scr.OnClick(dgfneerTeclaMapa) assert(dgfneerMapa:IsShown()) for i=1,30 do dgfneerMapa.scr=dgfneerMapa.scr end rodar(3)"""); tela("d6-tecla-m")
lua("""CLICA('Mapa do jogo') assert(not dgfneerMapa:IsShown() and not TECLAS.M and not NS.db.cfg.mapaJogo) WorldMapFrame:Show() assert(WorldMapFrame:IsShown() and not TECLAS.M) CLICA('Mapa dgfneer') assert(not WorldMapFrame:IsShown() and dgfneerMapa:IsShown() and TECLAS.M)
local b=P.dentro.ordem[1] evento('COMBAT_LOG_EVENT_UNFILTERED',0,'UNIT_DIED','0x0','',0,string.format('0xF130%06X000001',b.c[1]),b.n,0) assert(P.morto(b) and P.proximo(P.dentro)==P.dentro.ordem[2])
dgfneerTeclaMapa.scr.OnClick(dgfneerTeclaMapa) assert(not dgfneerMapa:IsShown())
local c=InCombatLockdown InCombatLockdown=function() return true end INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') assert(TECLAS.M) InCombatLockdown=c evento('PLAYER_REGEN_ENABLED') assert(not TECLAS.M and not P.dentro)
INSTANCIA={'Scarlet Monastery','party'} evento('PLAYER_ENTERING_WORLD') dgfneerTeclaMapa.scr.OnClick(dgfneerTeclaMapa) rodar(1)"""); tela("d7-alas")
print("ala:", lua("return P.dentro.id"))

# 5b. regras da visita: raros não travam, dupla só com os dois, visita nova zera, reset do grupo zera, quest entregue na hora
print(lua("""dgfneerMapa:Hide() INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA')
local function entra(n,dif) INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') INSTANCIA={n,'party',dif} evento('PLAYER_ENTERING_WORLD') end
local function mata(c) evento('COMBAT_LOG_EVENT_UNFILTERED',0,'UNIT_DIED','0x0','',0,string.format('0xF130%06X000001',c),'x',0) end
local function boss(id,n) for _,b in ipairs(P.porId[id].b) do if b.n:find(n,1,true) then return b end end error(n) end
entra('The Nexus',1) assert(P.proximo(P.dentro).n:find('Telestra'))
entra('Deadmines',1) mata(644) assert(P.proximo(P.dentro).n:find('Sneed')) mata(642) assert(not P.morto(boss('deadmines','Sneed'))) mata(643) assert(P.morto(boss('deadmines','Sneed')) and P.proximo(P.dentro).n=='Gilnid')
entra('Utgarde Keep',1) P.zera(P.dentro) local b=boss('utgarde-keep','Skarvald') mata(24200) assert(not P.morto(b)) mata(24201) assert(P.morto(b)) mata(23954) assert(not P.morto(boss('utgarde-keep','Ingvar')))
mata(23980) assert(P.morto(boss('utgarde-keep','Ingvar')) and not P.proximo(P.dentro)) entra('Utgarde Keep',1) assert(P.proximo(P.dentro).num==1,'visita nova')
mata(23953) evento('CHAT_MSG_SYSTEM','Utgarde Keep has been reset.') assert(not P.morto(boss('utgarde-keep','Keleseth')),'reset')
mata(23953) entra('Utgarde Keep',2) assert(not P.morto(boss('utgarde-keep','Keleseth')),'dificuldade')
for _,d in ipairs(NS.dg) do for k=1,d.nrota do assert(d.ordem[k].num==k and not d.ordem[k].f) end assert(d.nrota>0,d.id) end
local q=P.quests(P.porId['wailing-caverns'])[1] return 'visita ok'"""))
# 5c. raids: lista própria, dificuldades, morte por fala, progresso por personagem e tamanho até o reset
lua("UnitLevel=function() return 80 end dgfneerMapa:Hide() INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') NS.J:Show() NS.abrir('dungeons') CLICA('Voltar') CLICA('Raids') rodar(.3)"); tela("r1-lista")
lua("CLICA('Todas') rodar(.3) assert(#V.lista.dados==23,#V.lista.dados)"); tela("r2-todas")
lua("V.lista.ini=12 V.lista:Mostra() rodar(.2)"); tela("r2-todas-fim")
lua("V.busca.e:SetText('Ragnaros') V.busca.e.muda() assert(TEM('1 resultado')) V.busca.e:SetText('kar') V.busca.e.muda() rodar(.2)"); tela("r3-busca")
lua("CLICA('Dungeons') assert(not V.raid) CLICA('Raids') NS.dungeon(P.porId['icecrown-citadel']) CLICA('Loot') local n=#V.loot.dados CLICA('25 Heroic') rodar(.2) assert(#V.loot.dados>0 and #V.loot.dados<n) for _,x in ipairs(V.loot.dados) do assert(x.b.quest or math.floor(x.m/8)%2==1) end"); tela("r4-loot")
lua("local d=P.porId['mechanar'] NS.dungeon(d,d.ordem[1]) CLICA('Loot') assert(TEM('Sem loot anotado') and not ACHA('Heroic')) NS.dungeon(d,d.ordem[d.nrota]) CLICA('Loot') CLICA('Heroic') rodar(.2)"); tela("r5-loot-heroic")
lua("NS.dungeon(P.porId['molten-core']) CLICA('Quests') rodar(.2)"); tela("r6-quests")
lua("CLICA('Como chegar') rodar(.2)"); tela("r7-ir")
lua("NS.dungeon(P.porId['naxxramas']) CLICA('Como chegar') rodar(.2)"); tela("r7b-ir")
for i,n in (('ulduar',6),('naxxramas',5),('karazhan',4),('black-temple',5),('icecrown-citadel',8),('blackwing-lair',8),('mount-hyjal',5),('sunwell-plateau',5),('zulgurub',3),('aq-temple',8),('molten-core',9),('serpentshrine-cavern',5)):
    lua(f"local d=P.porId['{i}'] NS.dungeon(d,d.ordem[math.min({n},d.nrota)],true) for i=1,28 do V.pn.m.corpo.scr.OnUpdate(V.pn.m.corpo,.1) end"); tela(f"m-{i}")
print(lua("""NS.J:Hide()
local function entra(n,dif) INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') INSTANCIA={n,'raid',dif} evento('PLAYER_ENTERING_WORLD') end
local function mata(c) evento('COMBAT_LOG_EVENT_UNFILTERED',0,'UNIT_DIED','0x0','',0,string.format('0xF130%06X000001',c),'x',0) end
local function boss(id,n) for _,b in ipairs(P.porId[id].b) do if b.n:find(n,1,true) then return b end end error(n) end
SALVAS={} GetNumSavedInstances=function() return #SALVAS end GetSavedInstanceInfo=function(i) return unpack(SALVAS[i]) end
entra('Ulduar',1) assert(P.dentro.id=='ulduar' and TECLAS.M) mata(33113) assert(P.morto(boss('ulduar','Leviathan')))
evento('CHAT_MSG_MONSTER_YELL','I... I am released from his grasp... at last.') assert(P.morto(boss('ulduar','Hodir')) and P.proximo(P.dentro).n=='Thorim')
SALVAS={{'Ulduar',77,86400,1,true}} evento('UPDATE_INSTANCE_INFO') entra('Ulduar',3) assert(P.morto(boss('ulduar','Hodir')),'normal e heroic dividem') entra('Ulduar',2) assert(not P.morto(boss('ulduar','Hodir')),'25 e outro')
entra('Ulduar',1) assert(P.morto(boss('ulduar','Hodir'))) SALVAS={{'Ulduar',78,86400,1,true}} evento('UPDATE_INSTANCE_INFO') assert(not P.morto(boss('ulduar','Hodir')),'outro reset')
entra('Molten Core',1) mata(12018) assert(not P.morto(boss('molten-core','Majordomo'))) evento('CHAT_MSG_MONSTER_YELL','Impossible! I submit! I submit!') assert(P.morto(boss('molten-core','Majordomo')) and P.proximo(P.dentro).n=='Ragnaros')
entra('Icecrown Citadel',4) NS.abrir('dungeons') NS.J:Show() NS.dungeon(P.dentro) assert(V.dif==4) NS.J:Hide()
for _,d in ipairs(NS.dg) do if d.rd then entra('x',1) for n,m in pairs(NS.dgMapa) do if m==d.m then entra(n,1) end end assert(P.dentro==d,d.id) for _,b in ipairs(d.b) do assert(#P.loot(b)>0 or b.f or d.m==724 or b.n:find('Chess'),d.id..b.n) end end end
return 'raids ok'"""))
lua("INSTANCIA={'Kalimdor','none'} evento('ZONE_CHANGED_NEW_AREA') NS.J:Show()")
# 6. três partes separadas: só a Auction House tem menu ao lado; cada uma lembra a última tela
lua("""dgfneerMapa:Hide() NS.abrir('vender') assert(TEM('Meu ouro') and ACHA('Meus bids') and ACHA('Dungeons e Raids') and ACHA('Personagem')) CLICA('Dungeons e Raids') assert(not TEM('Meu ouro') and not ACHA('Meus bids') and NS.aberta=='dungeons') CLICA('Auction House') assert(NS.aberta=='vender')""")
tela("d8-vender"); lua("CLICA('Personagem') rodar(.5)"); tela("d9-personagem"); lua("NS.abrir('opcoes')"); tela("d10-opcoes")
lua("CLICA('Dungeons e grupo') assert(TEM('Mapa do dgfneer (dungeons e raids)'))")
lua("NS.abrir('dungeons') AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1) assert(NS.aberta=='vender','a AH abre na parte dela')")

# 9. posição calculada no mapa do M: seta, texto, "Estou aqui" e caminho completo ao fundo
lua("""for _=1,2 do INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') for n,m in pairs(NS.dgMapa) do if m==230 then INSTANCIA={n,'party',1} end end evento('PLAYER_ENTERING_WORLD') end assert(P.dentro.id=='blackrock-depths')
P.abreMapa(P.dentro,P.dentro.ordem[3],false) rodar(.5) assert(TEM('Tua posição (calculada)'),'na porta já sabe') local k,u,v=P.pos(P.dentro) local e=P.dentro.en1[1] assert(math.abs(u-e[1])<.02 and math.abs(v-e[2])<.02,'entrada')""")
lua("NS.P.X.perdido() rodar(.5) assert(TEM('Procurando onde tu está'))")
lua("""CLICA('Estou aqui') rodar(.2) assert(TEM('Clique no mapa')) local m=dgfneerMapa.pn.m PEGA=nil for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.scr.OnHide and f.scr.OnClick and not f.t and f:IsVisible() then PEGA=f end end assert(PEGA)
local al=P.dentro.ordem[8].rt al=al[#al] local p=al[math.floor(#al/2)] m.GetLeft=function() return 100 end m.GetTop=function() return 700 end GetCursorPosition=function() return m:GetLeft()+3+p[1]*(m.w-6), m:GetTop()-3-p[2]*(m.h-6) end PEGA.scr.OnClick(PEGA) rodar(.5)
assert(not PEGA:IsShown() and TEM('Tua posição (calculada)')) local k,u,v=P.pos(P.dentro) assert(math.abs(u-p[1])<.02 and math.abs(v-p[2])<.03,'apontou') P.abreMapa(P.dentro,P.dentro.ordem[8],false) FACE=5.5 rodar(.5)"""); tela("p1-posicao")
lua("CLICA('Mostrar rota inteira') rodar(.2) assert(NS.db.cfg.soTrecho) CLICA('Mostrar rota inteira') assert(not NS.db.cfg.soTrecho)")
lua("NS.P.X.perdido() rodar(.5)"); tela("p2-procurando"); print("posição ok")
# a ponta da seta segue o jogador: norte = cima, oeste = esquerda
lua("""P.abreMapa(P.dentro,P.dentro.ordem[1],false) P.X.entrada() local eu for _,f in ipairs(TODOS) do if type(f.tex)=='string' and f.tex:find('eu.tga',1,true) then eu=f end end assert(eu,'sem seta')
for _,c in ipairs({{0,0,1},{math.pi/2,-1,0},{math.pi,0,-1},{math.pi*1.5,1,0}}) do FACE=c[1] rodar(.4) local t=assert(eu.uv8) -- cantos na tela: UL LL UR LR
 local dx,dy,n=0,0,0 for i,p in ipairs({{-1,1},{-1,-1},{1,1},{1,-1}}) do if t[i*2]<.1 then dx,dy,n=dx+p[1],dy+p[2],n+1 end end
 assert(n==2 and dx/2==c[2] and dy/2==c[3],'giro '..c[1]..' '..dx..' '..dy) end""")
print("giro ok")

# várias portas: entra por onde estava do lado de fora, ou pela ala do Dungeon Finder
lua("""NOMED={} for n,m in pairs(NS.dgMapa) do NOMED[m]=n end
function PORTA(m,mapa,X1,Y1,lfg,nome) INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') MAPAEU=mapa local z=mapa and NS.posZ[mapa] if z then EUX=(z[2]-Y1)/(z[2]-z[3]) EUY=(z[4]-X1)/(z[4]-z[5]) else EUX,EUY=0,0 end for i=1,10 do P.X.olhaRua(.5) end
 IsPartyLFG=function() return lfg end GetLFGProposal=function() return true,1,lfg end if lfg then evento('LFG_PROPOSAL_SHOW') end INSTANCIA={NOMED[m],'party',1} evento('PLAYER_ENTERING_WORLD') do local g,e,m=P.X.G,P.X.pp[1],1e9 for i,c in ipairs(g.cel) do local q=(g.x+(c%g.w+.5)*g.c-e.x)^2+(g.y+(math.floor(c/g.w)+.5)*g.c-e.y)^2+(g.z[i]-g.z[e.i])^2 if q<m and g.a[i]>0 then m=q AREA=g.ar[g.a[i]][1] ABERTO=g.ar[g.a[i]][2] end end if AREA=='' then AREA=nil end end for i=1,8 do P.X.passo(.3) end
 assert(P.dentro.id==nome,(P.dentro and P.dentro.id or '?')..' era '..nome) if lfg then return end local d=P.dentro assert(P.X.ala==nome,'ala') local k,u,v,_,c=P.pos(d) assert(k and c>.8,'certeza') end
PORTA(429,'Feralas',-3525,1066,nil,'dm-north') PORTA(429,'Feralas',-3738,934,nil,'dm-east') PORTA(429,'Feralas',-3830,1250,nil,'dm-west') PORTA(429,'Feralas',-4028,126,nil,'dm-east')
PORTA(429,nil,0,0,38,'dm-north') PORTA(189,'Tirisfal',2878,-836,nil,'sm-armory') PORTA(189,'Tirisfal',2860,-823,nil,'sm-library') PORTA(189,'Tirisfal',2924,-800,nil,'sm-graveyard') PORTA(329,'EasternPlaguelands',3392,-3395,nil,'strat-undead')
-- na certeza, clicar noutra ala só mostra; o texto diz onde está
PORTA(429,'Feralas',-3525,1066,nil,'dm-north') P.abreMapa(P.dentro,nil,false) CLICA('East') rodar(.5) assert(P.dentro.id=='dm-north' and TEM('Tu está em Dire Maul: North'))""")
lua("""-- sem pista nenhuma: dizer a ala procura só nela
IsPartyLFG=nil rua=nil dgfneerMapa:Hide() INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') MAPAEU=nil EUX,EUY=0,0 T0=T0 INSTANCIA={NOMED[429],'party',1} local g=GetTime GetTime=function() return g()+500 end evento('PLAYER_ENTERING_WORLD') GetTime=g
P.abreMapa(P.dentro,nil,false) P.X.ala=nil CLICA('North') rodar(.3) assert(P.dentro.id=='dm-north') local n=0 for _,p in ipairs(P.X.pp) do local d=(p.x-255)^2+(p.y+16)^2 if d<100 then n=n+1 end end assert(n>75,'na porta da north: '..n) P.abreMapa(P.dentro,nil,false)"""); tela("p3-north"); print("portas ok")
# sala sem nome de área ao lado de corredor com nome (print do usuário em Dire Maul East, 01/01/2027); perdido, a seta fica como aproximada
lua("""PORTA(429,'Feralas',-4028,126,nil,'dm-east') local X=P.X AREA=nil local function conta() local n,t=0,0 for _,p in ipairs(X.pp) do t=t+p.p if p.y>-385 then n=n+p.p end end return n/t end
-- metade dos palpites na sala, metade no corredor, sem andar: o nome decide
for k,p in ipairs(X.pp) do local s=k%2==0 p.x,p.y,p.p=-100,s and -405 or -369,1/#X.pp for i,z in ipairs(X.G.z) do local c=X.G.cel[i] if z<-50 or z>-20 then local a=X.G.x+(c%X.G.w+.5)*X.G.c local b=X.G.y+(math.floor(c/X.G.w)+.5)*X.G.c if math.abs(a+100)<2 and math.abs(b-p.y)<2 and z>-20 then p.i=i break end end end end
VELO=0 for i=1,30 do X.passo(.3) end assert(conta()<.05,'sala: '..conta()) AREA='The Conservatory' for i=1,40 do X.passo(.3) end assert(conta()>.5,'corredor: '..conta()) AREA=nil
P.abreMapa(P.dentro,nil,false) X.perto=nil X.firme=0 rodar(.4) assert(TEM('proximad'),'aproximada') AREA='The Shrine of Eldretharr' X.teve=nil for i=1,30 do X.passo(.3) X.perto=nil end rodar(.4) assert(TEM('Aproximado: The Shrine'),'lugar') local k,u,v=P.pos(P.dentro) assert(k and v<.45 and u<.65,'no anel')"""); tela("p4-aprox"); print("área ok")

# clicou na ala errada sem querer: o nome da área traz de volta para a certa
lua("""PORTA(429,'Feralas',-4028,126,nil,'dm-east') P.abreMapa(P.dentro,nil,false) P.X.ala=nil CLICA('North') rodar(.2) AREA='The Conservatory' for i=1,40 do P.X.passo(.3) end local n=0 for _,p in ipairs(P.X.pp) do if P.X.G.ar[P.X.G.a[p.i]] and P.X.G.ar[P.X.G.a[p.i]][1]=='the conservatory' then n=n+1 end end assert(n>200,'voltou '..n)""")
print("ala errada ok")

# ping do minimapa: o passo medido vale mais que tecla e velocidade; ping de colega não atrapalha; minimapa girando volta à conta
lua("""PORTA(429,'Feralas',-4028,126,nil,'dm-east') local X=P.X assert(X.L.viu,'pingou ao entrar') RX,RY=0,0 X.pinga() for i=1,20 do X.passo(.05) end
VELO=7 FACE=0 X.L.d=240 for i=1,10 do RY=RY+.35 X.passo(.05) end assert(X.medido,'mede') PINGA(50,50) X.passo(.05) assert(not X.medido,'ping novo: espera') for i=1,12 do RY=RY+.35 X.passo(.05) end assert(X.medido,'volta a medir')
local gc=GetCVar GetCVar=function(n) if n=='rotateMinimap' then return '1' end return gc and gc(n) end X.passo(.05) assert(not X.medido,'girando') GetCVar=gc VELO=0""")
print("ping ok")

# Dungeon Finder com o grupo já dentro: o jogo põe ao lado dele, no meio da dungeon (print do usuário, 01/01/2027)
lua("""P.ala={} evento('PLAYER_LEAVING_WORLD') INSTANCIA={'Kalimdor','none'} AREA=nil evento('PLAYER_ENTERING_WORLD') IsPartyLFG=function() return 1 end GetLFGProposal=function() return 1,1,34 end evento('LFG_PROPOSAL_SHOW')
INSTANCIA={'Dire Maul','party',1} evento('PLAYER_ENTERING_WORLD') local X=P.X assert(P.dentro.id=='dm-east','ala '..P.dentro.id) assert(not X.perto,'teleportado: sem certeza') assert(#X.pp>1000,'muitos palpites '..#X.pp)
local n=0 for _,p in ipairs(X.pp) do if (p.x+100)^2+(p.y+405)^2<1600 then n=n+1 end end assert(n>10,'procura na sala do meio '..n)
assert(#NS.db.dgLog>0 and NS.db.dgLog[#NS.db.dgLog]:find('teleporte'),'registro') IsPartyLFG=nil GetLFGProposal=nil""")
print("teleporte ok")

# registro real do usuário (01/01/2027, 20:25): na troca de área a medida parou um instante e um NPC de outro canto puxou a seta 200 jardas
lua("""PORTA(429,'Feralas',-4028,126,nil,'dm-east') local X=P.X X.sem=0 X.perto=true X.medido=false local a=NS.posAgora() local x,y=a.x,a.y local id for i,l in pairs(X.G.n) do local q,w=l:match('^(%-?%d+),(%-?%d+),%-?%d+%s*$') if q and (q-x)^2+(w-y)^2>22500 then id=i break end end assert(id,'npc longe')
DIST=5 ALVO={target=string.format('0xF130%06X000001',id)} evento('PLAYER_TARGET_CHANGED') for i=1,4 do X.passo(.3) end a=NS.posAgora() assert((a.x-x)^2+(a.y-y)^2<400,'pulou') ALVO=nil""")
print("pulo ok")
