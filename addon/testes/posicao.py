# Posição calculada: um jogador percorre o caminho de cada dungeon e a conta tem de seguir. DGF_ROTEIRO=posicao.py DGF_CAM=caminhos.json [DGF_SO=ids] [DGF_MEIO=1: abre o jogo já no meio da dungeon]
import json, os, random
CAM = json.load(open(os.environ["DGF_CAM"])); so = os.environ.get("DGF_SO", "").split(); meio = os.environ.get("DGF_MEIO")
lua("""P=NS.P X=P.X local nomeDe={} for n,m in pairs(NS.dgMapa) do nomeDe[m]=n end
function IRPARA(m) INSTANCIA={nomeDe[m],'party',1} end
function ENTRA(m,porta) AREA=nil if porta then INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') NS.db.dgPos=nil else NS.db.dgPos=nil INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') end IRPARA(m) evento('PLAYER_ENTERING_WORLD') end
local T={} function PONTO(x,y,z,a) T[#T+1]={x,y,z,a} end function LIMPA() T={} end
local function tecla(n,on) _G[n..(on and 'Start' or 'Stop')]() end
-- anda pelos pontos; devolve jarda andada, erro, certeza a cada ~7 jardas
function ANDA(id,meio) local d=P.porId[id] P.ala[d.m]=id P.dentro=d if TELE then X.talvez(#P.porMapa[d.m]>1 and id or nil) elseif meio then X.perdido() end
 local alvo=20 NPCS={} ALVO=nil for id,l in pairs(NS.pos[d.m].n) do for a,b,c in l:gmatch('(%-?%d+),(%-?%d+),(%-?%d+)') do NPCS[#NPCS+1]={id,tonumber(a),tonumber(b),tonumber(c)} end end
 local o,s,modo,prox={},0,'f',0 local x,y=T[1][1],T[1][2] RX,RY=x,y if not SEMPING then Minimap:PingLocation(0,0) end local function g(v) return (math.random()+math.random()+math.random()-1.5)*v end
 for i=2,#T do local t=T[i] local dx,dy=t[1]-x,t[2]-y local L=math.sqrt(dx*dx+dy*dy)
  if L>.3 then
   if s>prox then prox=s+30+math.random()*40 for _,n in ipairs({'MoveForward','MoveBackward','StrafeLeft','StrafeRight'}) do tecla(n,false) end local r=math.random()
     modo=r<.7 and 'f' or r<.85 and 'fe' or r<.93 and 'd' or 't' if modo=='f' or modo=='fe' then tecla('MoveForward',true) end if modo=='fe' then tecla('StrafeLeft',true) end if modo=='d' then tecla('StrafeRight',true) end if modo=='t' then tecla('MoveBackward',true) end end
   local dir=math.atan2(dy,dx) FACE=dir-({f=0,fe=math.pi/4,d=-math.pi/2,t=math.pi})[modo]+g(.05) VELO=modo=='t' and 4.5 or 7
   if math.abs(t[3]-T[i-1][3])>4 then local v=VELO VELO=0 for _=1,80 do X.passo(.1) end VELO=v end local tempo=L/VELO local tt=tempo while tempo>0 do local q=math.min(.05,tempo) tempo=tempo-q RX,RY=t[1]-dx*tempo/tt,t[2]-dy*tempo/tt X.passo(q) end
   x,y=t[1],t[2] s=s+L if ALVO then DIST=math.sqrt((NP[2]-x)^2+(NP[3]-y)^2+(NP[4]-t[3])^2) end AREA=t[4]:sub(2)~='' and t[4]:sub(2) or nil ABERTO=t[4]:sub(1,1)=='o' if ABERTOZ~=ABERTO then ABERTOZ=ABERTO evento('MINIMAP_UPDATE_ZOOM') end
   if DURO and math.random()<.008 then PINGA(x+g(40),y+g(40)) end
   if #o==0 or s-o[#o][1]>7 then local k,u,v,r,c=P.pos(d) local R=NS.posAgora() o[#o+1]={s,R and math.sqrt((R.x-x)^2+(R.y-y)^2) or 999,R and (X.folha(d,x,y,t[3])==k and 0 or math.abs(R.z-t[3])) or 99,k and c or 0} end
   if DURO then
    -- empurrando parede: o jogo diz que corre, mas não sai do lugar
    if math.random()<.004 then VELO=7 FACE=math.random()*6.28 for _=1,20+math.random(20) do X.passo(.05) end end
    -- alvo: um NPC parado que está perto
    if s>alvo then alvo=s+25+math.random()*50 ALVO=nil local l={} for _,n in ipairs(NPCS) do local q=math.sqrt((n[2]-x)^2+(n[3]-y)^2+(n[4]-t[3])^2) if q<38 then l[#l+1]={n[1],q,n} end end
     if #l>0 then local n=l[math.random(#l)] DIST=n[2] NP=n[3] ALVO={target=string.format('0xF130%06X000001',n[1])} evento('PLAYER_TARGET_CHANGED') end elseif ALVO then ALVO=nil end
   end
   if math.random()<.004 then VELO=0 for _=1,40 do X.passo(.1) end end
  end end VELO=0 return o end""")
if os.environ.get("DGF_TELE"): lua("TELE=true")
if os.environ.get("DGF_SEMPING"): lua("SEMPING=true")
if os.environ.get("DGF_DURO"): lua("""DURO=true local AL={S10=10,S30=30,S40=40} GetSpellName=function(i) return ({'S10','S30','S40'})[i] end local gi=GetSpellInfo GetSpellInfo=function(n) if AL[n] then return n,'','',0,false,0,0,0,AL[n] end return gi(n) end
IsSpellInRange=function(n) return DIST and DIST<=AL[n]+2 and 1 or 0 end""")
SEM = int(os.environ.get("DGF_SEM", 7)); random.seed(SEM); lua(f"math.randomseed({SEM})"); tot = []
for i, cam in CAM.items():
    if so and i not in so: continue
    p = cam["p"]
    if len(p) < 30: print(i, "sem caminho"); continue
    if meio: p = p[len(p) // 3:]
    # luta: volta uns passos e anda de novo
    q = []; k = 0
    while k < len(p):
        q.append(p[k]); k += 1
        if random.random() < .012 and k > 14: n = random.randint(4, 12); q += p[k - n:k][::-1] + p[k - n:k]
    q = q[:3000]
    lua("LIMPA()"); [lua("".join(f"PONTO({x},{y},{z},{json.dumps(a)})" for x, y, z, a in q[j:j + 400])) for j in range(0, len(q), 400)]
    lua(f"ENTRA({cam['m']},{'false' if meio else 'true'})"); r = lua(f"local o=ANDA('{i}',{'true' if meio else 'false'}) local t={{}} for k,v in ipairs(o) do t[k]=string.format('%.0f,%.1f,%.1f,%.2f',v[1],v[2],v[3],v[4]) end return table.concat(t,';')")
    r = [tuple(map(float, z.split(","))) for z in r.split(";")]; e = sorted(z[1] for z in r); mostra = [z for z in r if z[3] >= .4]; bom = [z for z in mostra if z[1] < 15 and z[2] < 12]; errado = [z for z in mostra if z[1] >= 30 or z[2] >= 15]
    acha = next((z[0] for k, z in enumerate(r) if all(w[1] < 20 for w in r[k:k + 6])), None)
    tot.append((i, len(bom) / len(r), len(errado) / len(r))); print(f"{i:24s} {r[-1][0]:5.0f} jardas  erro do meio {e[len(e)//2]:5.1f}  90% {e[int(len(e)*.9)]:6.1f}  certa {100*len(bom)/len(r):3.0f}%  errada {100*len(errado)/len(r):3.0f}%  achou em {acha}", flush=True)
print(f"MEDIA certa {100*sum(t[1] for t in tot)/len(tot):.0f}% errada {100*sum(t[2] for t in tot)/len(tot):.0f}%")
