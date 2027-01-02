# Percurso de verdade: lê o dgLog do jogador e refaz os passos (linha reta entre duas leituras). DGF_ROTEIRO=percurso.py DGF_LOG=arquivo
import os, re
T=[]; on=False
for lin in open(os.environ["DGF_LOG"],encoding="utf8",errors="replace"):
    m=re.search(r'"\d+ ([\d:]+) (\S+) (\d+) .*p=(-?[\d.]+),(-?[\d.]+) v=.*em=(\S+?),(\S+) ruim.*\[(.*)\|(.*)\]',lin)
    if m and m[2]!="-": on=True; T=[]
    if m and on: T.append((m[1],44.4-float(m[5])*300,-154.8+float(m[4])*300,m[8]))
lua("P=NS.P X=P.X INSTANCIA={'Kalimdor','none'} evento('PLAYER_ENTERING_WORLD') INSTANCIA={'Dire Maul','party',1} evento('PLAYER_ENTERING_WORLD') P.dentro=P.porId['dm-east'] X.entrada({X.G.e[1]}) X.perto=true math.randomseed(5)")
lua("local m=1e9 local q for _,e in ipairs(X.G.e) do local d=(e[1]-44)^2+(e[2]+155)^2 if d<m then m,q=d,e end end X.entrada({q}) RX,RY=44.4,-154.8 Minimap:PingLocation(0,0)")
ruim=0; n=0
for a,b in zip(T,T[1:]):
    r=lua(f"local x,y,a,b={a[1]},{a[2]},{b[1]},{b[2]} AREA={('nil' if not b[3] else repr(b[3]))} local L=math.sqrt((a-x)^2+(b-y)^2) VELO=7 FACE=math.atan2(b-y,a-x) _G.MoveForwardStart() local k=math.max(1,math.ceil(L/.35)) for i=1,k do RX,RY=x+(a-x)*i/k,y+(b-y)*i/k X.passo(.05) end VELO=0 for i=1,12 do X.passo(.1) end local R=NS.posAgora() return R and math.sqrt((R.x-a)^2+(R.y-b)^2) or 999")
    n+=1
    if float(r)>20: ruim+=1; print(b[0],"erro %.0f"%float(r),b[3])
print(f"PERCURSO {n} trechos, {ruim} com erro acima de 20 jardas; ultimo ponto real {T[-1][1]:.0f},{T[-1][2]:.0f}")
