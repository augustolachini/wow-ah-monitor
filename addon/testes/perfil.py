# Perfil (código e botão Copiar), ícone do minimapa e página de Interface. DGF_ROTEIRO=perfil.py; grava <saida>/cod.json para conferir no site
import json, time
bag = [(i, n) for i, n in {(x[0], x[1]) for x in an}][:400]; bag = sorted(dict(bag).items())
def poe(k, z): return "{" + ",".join("{id=%d,nome=%s,q=%d}" % (i, q(n), 1 + (i * 7) % 200) for i, n in z) + "}"
lua(f"BAG={poe(0, bag[:60])} BANCO={poe(0, bag[40:100])}")
lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1) NS.abrir('perfil')"); tela("p1-sem-banco")
assert "abra o banco" in lua("local o='' for _,f in ipairs(TODOS) do if f.tipo=='FontString' and f:IsVisible() then o=o..f.txt end end return o")
TXT = "local o='' for _,f in ipairs(TODOS) do if (f.tipo=='FontString' or f.tipo=='EditBox') and f:IsVisible() then o=o..f.txt..'\\n' end end return o"
COD = "local o for _,f in ipairs(TODOS) do if f.tipo=='EditBox' and f:IsVisible() and f.txt:find('#w=') then o=f.txt end end return o"
BT = "for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt=='%s' and f:IsVisible() then f.scr.OnClick(f) return end end error('sem botão')"
lua("evento('BANKFRAME_OPENED') evento('BANKFRAME_CLOSED') NS.abrir('ah') NS.abrir('perfil')"); tela("p2-perfil"); c = lua(COD)
(SAI / "qr.txt").write_text(c + "\n" + lua("local m,n=NS.qr(%s) local o={} for y=0,n-1 do local l={} for x=0,n-1 do l[#l+1]=m[y][x] and '1' or '0' end o[#o+1]=table.concat(l) end return table.concat(o,'\\n')" % q(c)))
QR = "for _,f in ipairs(TODOS) do if f.tela and f.nivel and f.scr.OnClick then f.scr.OnClick(f) return tostring(f.grande) end end error('sem QR')"
assert lua(QR) == "true"; tela("p2b-qr"); assert lua(QR) == "false"
# escrever no campo por engano não estraga o código
lua("for _,f in ipairs(TODOS) do if f.tipo=='EditBox' and f:IsVisible() and f.txt:find('#w=') then f.txt='w' f.scr.OnTextChanged(f,true) end end"); assert lua(COD) == c
# sem ajudante: seleciona e avisa, sem recarregar. Com ajudante: grava, recarrega e volta para a tela
lua("NS.ajuda=nil RELOAD=0"); lua(BT % "Copiar código"); assert lua("return RELOAD") == "0" and "Ctrl+C" in lua(TXT)
lua("NS.ajuda=time()"); lua(BT % "Copiar código"); assert lua("return RELOAD") == "1"
g = lua("return DGFNEER_DB.copiar"); assert g.startswith("https://augustolachini.github.io/wow-ah-monitor/#w=") and lua("return DGFNEER_DB.copiarEm")
lua("NS.J:Hide() evento('PLAYER_LOGIN')"); assert "Pronto. Espere" in lua(TXT) and lua("return DGFNEER_DB.copiar") == "nil"; tela("p3-copiado")
lua(f"BANCO={poe(0, bag[60:400])} evento('BANKFRAME_OPENED') evento('BANKFRAME_CLOSED') NS.gerarPerfil() NS.abrir('ah') NS.abrir('perfil')"); g = lua(COD)
(SAI / "cod.json").write_text(json.dumps({"codigo": c, "grande": g, "bag": {i: 1 + (i * 7) % 200 for i, _ in bag[:60]}, "banco": {i: 1 + (i * 7) % 200 for i, _ in bag[40:100]}}))
assert lua("return tostring(NS.perfil().falhou)") == "nil", lua("return tostring(NS.erroFicha)")
assert lua("return tostring(FT[1][2])..tostring(FT[2][2])") == "truetrue"  # facções fechadas continuam fechadas
lua("CTP=GetTotalAchievementPoints GetTotalAchievementPoints=function() error('sem') end NS.gerarPerfil()"); tela("p2c-falhou"); falho = lua(COD); lua("GetTotalAchievementPoints=CTP NS.gerarPerfil()")
(SAI / "falho.txt").write_text(falho)
print("código:", len(c), "e", len(g), "letras")
# minimapa: some sem o mouse; aparece com ele; segue a opção; borda quadrada; arrastar
ve = lambda: lua("return dgfneerMini:IsShown()")
lua("NS.J:Hide() rodar(4)"); assert ve() == "false"
lua("MOUSE=Minimap rodar(.3)"); assert ve() == "true"
lua("MOUSE=dgfneerMini rodar(2)"); assert ve() == "true"; lua("dgfneerMini.scr.OnClick(dgfneerMini,'LeftButton')"); assert lua("return NS.J:IsShown()") == "true"; lua("dgfneerMini.scr.OnClick(dgfneerMini,'LeftButton')")
lua("MOUSE=nil rodar(1)"); assert ve() == "false"
lua("NS.db.cfg.mini='sempre' rodar(.3)"); assert ve() == "true"; lua("NS.db.cfg.mini='nunca' MOUSE=Minimap rodar(.3)"); assert ve() == "false"
P_ = "local p=dgfneerMini.pts.CENTER return string.format('%.0f %.0f',p[3],p[4])"
lua("NS.db.cfg.mini='mouse' rodar(.3) dgfneerMini.scr.OnDragStart() CX,CY=1370,778 rodar(.1) dgfneerMini.scr.OnDragStop()"); red = lua(P_)
lua("GetMinimapShape=function() return 'SQUARE' end dgfneerMini.scr.OnDragStart() rodar(.1) dgfneerMini.scr.OnDragStop()"); print("minimapa redondo", red, "| quadrado", lua(P_)); assert lua(P_) == "74 74"
# minimapa quadrado do SexyMap com os botões do usuário (graus salvos por ele): acha um espaço livre
lua("""GetMinimapShape=nil NS.db.cfg.miniGraus=nil local pts={{0,1,0},{45,1,1},{135,-1,1},{225,-1,-1},{315,1,-1},{360,1,0}}
local function pos(_,a,r) a=a%360 for i=1,5 do local p,q=pts[i],pts[i+1] if a>=p[1] and a<=q[1] then local t=(a-p[1])/(q[1]-p[1]) return (p[2]+(q[2]-p[2])*t)*r,(p[3]+(q[3]-p[3])*t)*r end end end
SexyMap={GetModule=function(_,n) return n=='Shapes' and {GetPosition=pos} or {db={profile={radius=2}}} end}
BOT={} for n,a in pairs({MinimapZoomIn=-29.4,MinimapZoomOut=-45,MiniMapMailFrame=215.1,Leatrix=121.5,AtlasLoot=199.7,GameTimeFrame=26.9,MiniMapBattlefieldFrame=182.6,Questie=251.3,MiniMapLFGFrame=230.4,BankStack=146.1,DBM=138.7,Tracking=8}) do
 local x,y=pos(nil,a,72) BOT[#BOT+1]={nome=n,cen={1270+x,678+y},GetName=function(s) return s.nome end,GetCenter=function(s) return s.cen[1],s.cen[2] end,GetWidth=function() return 31 end,GetHeight=function() return 31 end,GetEffectiveScale=function() return 1 end} end
BOT[#BOT+1]={nome='TimeManagerClockButton',cen={1270,606},GetName=function(s) return s.nome end,GetCenter=function(s) return s.cen[1],s.cen[2] end,GetWidth=function() return 60 end,GetHeight=function() return 28 end,GetEffectiveScale=function() return 1 end}
Minimap.botoes=BOT MOUSE=nil rodar(1) MOUSE=Minimap rodar(.3)""")
x_, y_ = map(float, lua(P_).split()); outros = [tuple(map(float, l.split())) for l in lua("local o={} for _,f in ipairs(BOT) do o[#o+1]=(f.cen[1]-1270)..' '..(f.cen[2]-678) end return table.concat(o,'\\n')").split("\n")]
folga = min(max(abs(x_ - a), abs(y_ - b)) for a, b in outros); print("SexyMap: goblin em", x_, y_, "| botão mais perto a", round(folga)); assert max(abs(x_), abs(y_)) == 72 and folga >= 27  # o aro visível tem uns 26
(SAI / "mini.json").write_text(json.dumps({"goblin": [x_, y_], "outros": outros}))
# página de Interface
lua("PAGINA:ClearAllPoints() PAGINA:SetWidth(530) PAGINA:SetHeight(555) PAGINA:SetPoint('TOPLEFT',UIParent,'TOPLEFT',20,-20) PAGINA:Show()"); tela("p5-interface")
lua("local a=NS.db.cfg.abrir for _,f in ipairs(TODOS) do if f.pai==PAGINA and f.tipo=='Button' and not f.t then f.scr.OnClick(f) break end end assert(NS.db.cfg.abrir~=a)")
lua("InterfaceOptionsFrame:Show()"); lua(BT % "Abrir dgfneer"); assert lua("return NS.J:IsShown()") == "true" and lua("return InterfaceOptionsFrame:IsShown()") == "false"
lua("PAGINA:Hide()"); lua("NS.abrir('opcoes')"); tela("p6-opcoes")
