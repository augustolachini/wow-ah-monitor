# Mouse na bola do boss: drops da dificuldade certa, os que melhoram a build primeiro, e nada grande demais. DGF_ROTEIRO=mapa_loot.py
print(lua("""local P,V=NS.P,NS.P.v UnitLevel=function() return 62 end LIN={} local function limpa(s) return (tostring(s):gsub('|T.-|t ',''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')) end
GameTooltip.AddDoubleLine=function(_,a,b) LIN[#LIN+1]={limpa(a),limpa(b),a} end local al=GameTooltip.AddLine GameTooltip.AddLine=function(s,t,...) LIN[#LIN+1]={limpa(t)} return al(s,t,...) end
NS.J:Hide() local nome for n,m in pairs(NS.dgMapa) do if m==P.porId['blood-furnace'].m then nome=n end end INSTANCIA={nome,'party',1} evento('PLAYER_ENTERING_WORLD') assert(P.dentro.id=='blood-furnace') P.abreMapa(P.dentro,nil,false) rodar(.3)
local function passa(b) LIN={} for _,p in ipairs(dgfneerMapa.pn.m.pinos) do if p:IsShown() and p.b==b then p.scr.OnEnter(p) p.scr.OnLeave(p) return LIN end end error('sem bola '..b.n) end
local out,ups={},0 for dif=1,2 do P.dif=dif for _,b in ipairs(P.dentro.ordem) do local l=passa(b) out[#out+1]='== '..b.n..' dif '..dif
 local quer={} for _,x in ipairs(P.loot(b)) do if math.floor(x.m/2^(dif-1))%2==1 then quer[x.nome]=true end end
 local n,ant=0,nil for _,z in ipairs(l) do out[#out+1]='   '..z[1]..(z[2] and '  |  '..z[2] or '') if z[2] then n=n+1 assert(quer[z[1]],'dificuldade: '..z[1]) assert(z[3]:find('^|T')) assert(not (ant and z[1]~='Badge of Justice' and z[2]:find('Cloth')),'gema antes de peça') ant=ant or z[1]=='Badge of Justice' end if z[1]:find('^Melhora a tua build') then ups=ups+1 end end
 assert(n>0 and n<=12,b.n..n) end end assert(ups>0,'nenhuma melhora') return table.concat(out,'\\n')"""))
print(lua("""local P=NS.P UnitLevel=function() return 80 end local mx,nb=0,0 for _,d in ipairs(NS.dg) do P.dentro=d P.dif=1 for _,b in ipairs(d.b) do LIN={} P.dicaLoot(GameTooltip,b) nb=nb+1 mx=math.max(mx,#LIN) end end return nb..' bosses, dica maior com '..mx..' linhas'"""))
print(lua("""local P=NS.P local d=P.porId['blood-furnace'] P.dentro=nil P.dif=nil NS.P.v.dif=nil LIN={} P.dicaLoot(GameTooltip,d.ordem[1]) local o,v={},{} for _,z in ipairs(LIN) do o[#o+1]=z[1]..(z[2] and '  |  '..z[2] or '') assert(not (z[2] and v[z[1]]),'repetido') v[z[1]]=true end local t=table.concat(o,'\\n') assert(t:find('todas as dificuldades') and t:find('Heroic')) return t"""))
print("mapa_loot: ok")
