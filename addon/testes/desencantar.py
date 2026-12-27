# Oficina com Tailoring e Enchanting: criar e desencantar, desencantar o que está na bag. DGF_ROTEIRO=desencantar.py
import time
lua("PROFS={{'Professions',1},{'Tailoring',nil,232},{'Enchanting',nil,235}} BAG={} AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
if os.environ.get("DGF_HORDE"): lua("UnitFactionGroup=function() return 'Horde' end evento('PLAYER_LOGIN')")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
# dois itens verdes que não estão à venda (um preso à alma) e um que vale mais inteiro
lua("""local o,caro={},nil for l,s in pairs(NS.equipes) do for i,q,il in s:gmatch('(%d+),(%d+),(%d+)') do i=tonumber(i)
 if q=='2' and tonumber(il)>=25 and tonumber(il)<=55 and NS.renda(i,235) then local p=NS.cauteloso(i) if not p then o[#o+1]=i elseif p>NS.renda(i,235)*3 then caro=caro or i end end end end
table.sort(o) A,B,C=o[1],o[2],caro BAG={{id=A,nome='Verde solto',q=1},{id=A,nome='Verde solto',q=1},{id=B,nome='Verde preso',q=1},{id=C,nome='Vale mais inteiro',q=1}}
local v=NS.vendavel NS.vendavel=function(b,s) return s~=3 and v(b,s) end""")
b = lua("local o={} for _,d in ipairs(NS.dezBag(235)) do o[#o+1]=d.nome..'|'..d.un..'|'..tostring(d.preso)..'|'..d.rec..'|'..d.outro end return table.concat(o,'\\n')").split("\n"); print("bag:", b)
assert len(b) == 2 and b[0].startswith("Verde solto|2|false") and b[1].startswith("Verde preso|1|true")
t0 = time.time(); lua("NS.abrir('oficina') rodar(1)"); print(f"abrir: {time.time()-t0:.2f} s")
B = lambda t: lua(f"for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt=='{t}' and f:IsVisible() then f.scr.OnClick(f) rodar(.2) return end end error('sem botão {t}')")
L = "local L for _,x in ipairs(TODOS) do if x.cb and x.dados and x:IsVisible() then L=x end end "
conta = lambda: lua(L + "local c={receita=0,criadez=0,bag=0,ah=0} for _,d in ipairs(L.dados) do local k=d.bag and 'bag' or not d.r and 'ah' or d.desenc and 'criadez' or 'receita' c[k]=c[k]+1 end return c.receita..' receita, '..c.criadez..' criar e desencantar, '..c.bag..' bag, '..c.ah..' comprar e desencantar'")
print("todas:", conta()); tela("d1-todas")
B("Enchanting 235"); print("Enchanting:", conta()); tela("d2-enchanting")
# contas à parte, item por item: o que sai vezes o preço cauteloso, menos 5%, menos o custo
ruim = lua(L + """local n,r=0,0 for _,d in ipairs(L.dados) do if d.desenc then n=n+1 local s=0 for _,x in ipairs(d.sai) do s=s+(NS.cauteloso(x[1]) or 0)*x[2] end
 local rec=s*.95*(d.r and d.r.outs[1][2] or 1) if math.abs(rec-d.rec)>1 or math.abs(d.rec-d.custo-d.lucro)>1 or d.lucro<100 or not NS.podeDesencantar(select(1,NS.equip(d.id)),select(2,NS.equip(d.id)),235) then r=r+1 end end end return n..' '..r""").split()
print("conferidos:", *ruim); assert ruim[1] == "0" and int(ruim[0]) > 2 and conta().endswith(" 0 comprar e desencantar")
for k, c in (("bag", "d.bag"), ("criadez", "d.r and d.desenc")):
    x = lua(L + f"for i,d in ipairs(L.dados) do if {c} then L.ini=math.max(1,i-1) L:Mostra() for _,r in ipairs(L.linhas) do if r.dado==d and r:IsVisible() then r.scr.OnClick(r) return NS.nome(d.id)..' custo '..d.custo..' recebe '..d.rec..' un '..tostring(d.un) end end end end return 'nenhum'"); print(k + ":", x); tela("d3-" + k)
if "nenhum" not in x:
    B("Tailoring 232"); print("Tailoring:", conta()); tela("d4-tailoring"); B("Enchanting 235")
n0 = conta(); lua("BAG={} evento('BAG_UPDATE') rodar(1)"); assert " 0 bag" in conta(); print("bag vazia:", conta())
# receita com 9 linhas (6 materiais + 3 que saem): todas à vista e nenhuma em cima dos totais
lua("PROFS={{'Professions',1},{'Blacksmithing',nil,450},{'Enchanting',nil,450}} evento('SKILL_LINES_CHANGED') local R=NS.renda NS.renda=function(i,e) local v,d,c,s=R(i,e) if v and i==3490 then return 1e9,d,c,s end return v,d,c,s end NS.V.fila={} NS.abrir('oficina') rodar(.5)")
x = lua(L + """for i,d in ipairs(L.dados) do if d.id==3490 and d.desenc then L.ini=math.max(1,i-1) L:Mostra() for _,r in ipairs(L.linhas) do if r.dado==d then r.scr.OnClick(r)
 local n,p=0,{} for _,s in ipairs(d.sai) do for _,f in ipairs(TODOS) do if f.id==s[1] and f.p and f.ic and f:IsVisible() then n=n+1 break end end end return n..' '..#d.sai..' '..#d.r.reag end end end end return 'nenhum'""")
print("9 linhas:", x); assert x == "3 3 6", x; tela("d5-nove")
print("desencantar: ok")
