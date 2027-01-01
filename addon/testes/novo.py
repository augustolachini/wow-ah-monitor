# Funções da 0.6: bids, bid com valor, várias compras, venda com bid, arrastar, cancelar cobertos, listas, histórico, dicas, opções. DGF_ROTEIRO=novo.py
lua("local r={} for _,a in ipairs(ANUN) do local n=a[2] if n:find('Saronite') or n:find('Dust') or n:find('Essence') or n:find('Shard') or n:find('Crystal') or n:find(' of the ') then r[#r+1]=a end end ANUN=r")
# conta os valores de fora que cada função usa: o Lua do jogo (5.1) aceita no máximo 60 e 200 locais
lua("UPV={0} debug.sethook(function() local i=debug.getinfo(2,'uS') if i.nups>UPV[1] then UPV={i.nups,i.short_src..':'..i.linedefined} end end,'c')")
lua("""function ACHA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')==t and f:IsVisible() and (not w or f.w==w) then return f end end end
function CLICA(t,w) local b=ACHA(t,w) assert(b,'sem botão '..t) assert(b.ligado,'desligado '..t) b.scr.OnClick(b) return b end
function DINHEIRO(n,v) for i=#TODOS,1,-1 do local f=TODOS[i] if f.din==n and f:IsVisible() then if v then local c=v~='' and NS.lerDin(v) for k,e in ipairs(f.cs) do e.txt=c and string.format('%d',k==1 and c//10000 or k==2 and c//100%100 or c%100) or '' end f.cs[1].scr.OnTextChanged(f.cs[1],true) end return {txt=f.e:GetText()} end end error('sem dinheiro '..n) end
function CAMPO(d,v) if d=='vazio = só bid' then return DINHEIRO('buyout',v) elseif d=='6g 50s' then return DINHEIRO('bid',v) end for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='EditBox' and f.d and f.d.txt==d and f:IsVisible() then if v then f.txt=v f.scr.OnTextChanged(f,true) end return f end end error('sem campo '..d) end
function LINHA(p) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and p(f.dado) then return f end end error('sem linha') end
AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)""")
ult = lambda: re.sub(r"\|c\w{8}|\|r", "", lua("return LOG[#LOG]"))
# dinheiro
print("dinheiro:", lua("local o={} for _,c in ipairs({1,99,100,12345,1234567,123456789}) do assert(NS.lerDin(NS.exato(c))==c) end assert(NS.lerDin('1.234g')==12340000 and NS.lerDin('6,5g')==65000 and NS.lerDin('6.5')==65000 and NS.lerDin('abc')==nil and NS.lerDin('1.234g 50s')==12345000) return NS.exato(12345678)"))
print("chaves:", lua("return NS.id('|Hitem:44732:0:0:0:0:0:-36:1:80|h')..' '..NS.id('|Hitem:36909:0|h')..' '..NS.id('item:5:3789:0:0:0:0:0:9:80')..' '..NS.raiz('44732:-36')..' '..NS.item('44732:-36')"))
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end"); print(ult())
# sufixo: cada nome tem o seu preço
sx = lua("local o={} for id,s in pairs(NS.r.scans[1].itens) do if type(id)=='string' then local r=NS.raiz(id) o[r]=o[r] or {} table.insert(o[r],s:match('^(.*)|')) assert(not NS.r.scans[1].itens[r]) end end for _,v in pairs(o) do if #v>1 then return table.concat(v,' / ') end end"); print("sufixos separados:", sx)
# bid com valor
lua("""NS.pesquisar('i1 infinite dust') rodar(12)
local l=LINHA(function(d) return d.l and d.link and d.b>0 and d.l+500<d.b end) D1=l.dado l.scr.OnClick(l) CLICA('Bid',84) rodar(3) O1=OURO""")
tela("n1-bid")
lua("CAMPO('Teu bid','1c') CLICA('Confirmar') assert(OURO==O1) CAMPO('Teu bid',NS.exato(D1.b)) CLICA('Confirmar') assert(OURO==O1) CAMPO('Teu bid',NS.exato(D1.l+100)) CLICA('Confirmar') rodar(2) assert(OURO==O1-D1.l-100)"); print("bid com valor:", ult())
# buyout pede confirmação; desligando, não
lua("local l=LINHA(function(d) return d.l and d.link and d.b>0 end) D1=l.dado O1=OURO l.scr.OnClick(l) CLICA('Buyout',88) rodar(4) assert(OURO==O1) CLICA('Confirmar') rodar(2) assert(OURO==O1-D1.b)"); print("buyout em 2 cliques:", ult())
# nome exato
print("exato:", lua("NS.pesquisar('\"infinite dust\"') rodar(12) local n=0 for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.link and f:IsVisible() then assert(f.dado.nome=='Infinite Dust') n=n+1 end end return n"))
print("item level:", lua("NS.pesquisar('i60 of the') rodar(25) local n=0 for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.link and f:IsVisible() then assert(IL[f.dado.id and NS.raiz(f.dado.id)][2]>=60) n=n+1 end end return n"))
# comprar várias
lua("""local id=NS.raiz(34054) NS.verItem(34054,'Infinite Dust') rodar(30)
local l=LINHA(function(d) return d.lista and d.an-d.meu>=3 end) D1=l.dado l.scr.OnClick(l) CAMPO('1','3') O1,C1=OURO,COMPROU or 0
CLICA('Buyout',124) rodar(5) assert(OURO==O1)"""); tela("n2-varias")
print("várias:", lua("local k=0 while (ACHA('Confirmar compra') or ACHA('Continuar')) and k<8 do k=k+1 local b=ACHA('Confirmar compra') or ACHA('Continuar') b.scr.OnClick(b) rodar(5) end assert(COMPROU-C1==3,COMPROU-C1) return k..' cliques, '..(O1-OURO)"), ult())
# três iguais em páginas diferentes: um clique por página
lua("for i=#ANUN,1,-1 do if ANUN[i][2]=='Arcane Dust' then table.remove(ANUN,i) end end for k=1,130 do ANUN[#ANUN+1]=(k==10 or k==70 or k==125) and {22445,'Arcane Dust',5,500,10000} or {22445,'Arcane Dust',1,500,9000+k*37} end NS.verItem(22445,'Arcane Dust') rodar(12) local l=LINHA(function(d) return d.lista and d.p==2000 end) assert(l.dado.an==3) l.scr.OnClick(l) CAMPO('1','3') O1,C1=OURO,COMPROU CLICA('Buyout',124) rodar(8)")
print("em 3 páginas:", lua("local k=0 while (ACHA('Confirmar compra') or ACHA('Continuar')) and k<12 do k=k+1 local b=ACHA('Confirmar compra') or ACHA('Continuar') b.scr.OnClick(b) rodar(8) end assert(COMPROU-C1==3 and O1-OURO==30000,(COMPROU-C1)..' '..(O1-OURO)) return k..' cliques'")); lua("NS.verItem(34054,'Infinite Dust') rodar(30)")
# sem ouro para o total não compra nada
lua("local l=LINHA(function(d) return d.lista and d.an-d.meu>=2 end) l.scr.OnClick(l) CAMPO('1','2') local o=OURO OURO=l.dado.lista[1].b C1=COMPROU CLICA('Buyout',124) rodar(4) assert(COMPROU==C1 and not ACHA('Confirmar compra')) OURO=o")
lua("CLICA('Histórico') CLICA('Dia a dia') rodar(.3)"); tela("n3-historico"); exec((aqui / "ordem_def.py").read_text()); print("ordem:", lua("return VER('historico')"))
# atalhos da venda: tamanho da pilha, quantas e jeito de pôr o preço
lua("""BAG={{id=34054,nome='Infinite Dust',q=43}} NS.abrir('vender') rodar(.5) local l=LINHA(function(d) return d.slots end) l.scr.OnClick(l) rodar(12)
function TXT(p) for _,f in ipairs(TODOS) do if f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):find(p) and f:IsVisible() then return (f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')) end end end
function JEITO(k) for _,f in ipairs(TODOS) do if f.k==k and f.pr and f:IsVisible() then f.scr.OnClick(f) return NS.lerDin(CAMPO('vazio = só bid').txt) end end error(k) end""")
print("atalhos:", lua("""local function pilha(n) for _,f in ipairs(TODOS) do if f.val==n and f:IsVisible() and f.scr.OnClick then f.scr.OnClick(f) return end end error('sem ficha '..n) end
local function por(q) local m for _,a in ipairs(ANUN) do if a[2]=='Infinite Dust' and a[5]>0 and (not q or a[3]==q) then m=math.min(m or 1e15,a[5]/a[3]) end end return m end
pilha(5) local a=TXT('^Vende ') assert(a=='Vende 40 de 43, sobra 3',a) assert(TXT('^Anunciar 8 pilhas')) local t=JEITO('todos')
assert(t<=por() and t>por()*.985,'todos '..t..' '..por()) pilha(1) JEITO('igual') local u=NS.lerDin(CAMPO('vazio = só bid').txt) assert(u<=por(1) and u>por(1)*.985,'troca de pilha '..u..' '..por(1))
JEITO('normal') JEITO('sug') return a..' | '..TXT('^Equil')"""))
tela("n4c-atalhos")
# achados da revisão: buyout que some, preço da pilha digitado, sobra, só com bid, sem referência
print("revisão:", lua("""local function pilha(n) for _,f in ipairs(TODOS) do if f.val==n and f.no and f:IsVisible() then f.scr.OnClick(f) return end end error('sem ficha '..n) end
local function b(t) return NS.lerDin(CAMPO(t).txt) end local BO,BI='vazio = só bid','6g 50s'
JEITO('igual') local tem for _,a in ipairs(ANUN) do if a[2]=='Infinite Dust' and a[3]==10 and a[5]>0 then tem=true end end pilha(10) assert(b(BO),'buyout sumiu')
pilha(1) CLICA('Por pilha') CAMPO(BO,'5g') pilha(20) assert(math.abs(b(BO)-1000000)<200,'pilha '..CAMPO(BO).txt) CLICA('Por unidade') assert(math.abs(b(BO)-50000)<20)
-- n qualquer: escrito e com - e +
JEITO('sug') local mm={} for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.t and (f.t.txt=='+' or f.t.txt=='-') and f:IsVisible() then mm[#mm+1]=f end end assert(#mm==4)
local qe for _,f in ipairs(TODOS) do if f.tipo=='EditBox' and f:IsVisible() and f.pai.w==48 then qe=f break end end qe.txt='7' qe.scr.OnTextChanged(qe,true) assert(TXT('^Pilha de 7 na AH'))
for _,f in ipairs(mm) do if f.t.txt=='+' then f.scr.OnClick(f) break end end assert(qe.txt=='8' and TXT('^Vende 40 de 43')) qe.txt='3' qe.scr.OnTextChanged(qe,true) N3=true
JEITO('todos') local era=b(BI) CAMPO(BO,'3g') CAMPO(BO,'') assert(math.abs(b(BI)-era)<2,'bid '..CAMPO(BI).txt) assert(TXT('só com bid$') and TXT('^Sem buyout')) JEITO('sug') return 'ok'"""))
lua("""for _,f in ipairs(TODOS) do if f.val==20 and f.no and f:IsVisible() then f.scr.OnClick(f) break end end local q for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt:find('^Anunciar') then q=f end end assert(q.ligado,'desligado') q.scr.OnClick(q) if q.t.txt=='Confirmar mesmo assim' then q.scr.OnClick(q) end BAG[1].q=3 rodar(12)""")
print("sobra:", lua("return tostring(TXT('^Sobraram'))..' | '..tostring(TXT('^Anunciar'))")); tela("n4d-sobra")
lua("BAG={{id=987654,nome='Coisa Nova',q=4}} NS.abrir('vender') rodar(.5) local l=LINHA(function(d) return d.slots end) l.scr.OnClick(l) rodar(12)"); print("sem referência:", lua("return tostring(TXT('^Escreva o buyout'))")); tela("n4e-sem-preco"); lua("POSTOU=nil NS.vivo={} AH.meus={}")
# venda: bid inicial, só bid, por pilha, memória, arrastar e alt+clique
lua("""BAG={{id=34054,nome='Infinite Dust',q=20},{id=36913,nome='Saronite Bar',q=40},{id=44732,nome='X of the Sorcerer',q=1,suf=-1},{id=44732,nome='X of the Marksman',q=1,suf=-2}}
NS.abrir('vender') rodar(.5) CURSOR=BAG[1] for _,f in ipairs(TODOS) do if f.scr.OnReceiveDrag and f:IsVisible() and f.tipo=='Frame' then f.scr.OnReceiveDrag(f) break end end rodar(12) assert(SLOT and SLOT.id==34054)
CAMPO('vazio = só bid','2g') assert(NS.lerDin(CAMPO('6g 50s').txt)==20000) CAMPO('6g 50s','1g 50s')"""); tela("n4-vender")
lua("local q for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt:find('^Anunciar') then q=f end end CLICA('Por pilha') assert(NS.lerDin(CAMPO('vazio = só bid').txt)==400000 and NS.lerDin(CAMPO('6g 50s').txt)==300000) QB=q q.scr.OnClick(q) rodar(8) assert(not POSTOU and q.t.txt=='Confirmar mesmo assim')")
tela("n4b-aviso"); lua("QB.scr.OnClick(QB) rodar(8)")
print("anunciou bid/buyout:", lua("return table.concat(POSTOU,',')"), ult())
lua("""ALTK=true local pai={GetID=function() return 0 end} ContainerFrameItemButton_OnModifiedClick({GetParent=function() return pai end,GetID=function() return 2 end}) ALTK=nil rodar(12) assert(SLOT.id==36913)
CLICA('Por unidade') CAMPO('vazio = só bid','') CAMPO('6g 50s','1s') local q for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt:find('^Anunciar') then q=f end end assert(q.ligado) q.scr.OnClick(q) if ACHA('Confirmar mesmo assim') then q.scr.OnClick(q) AVISOU=true end rodar(12)"""); print('só bid baixo avisou:', lua("return tostring(AVISOU)"))
print("só bid:", lua("return table.concat(POSTOU,',')"), ult())
print("bag separa sufixo:", lua("local n=0 for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f.dado.slots and f:IsVisible() then n=n+1 end end return n"))
# meus anúncios e cancelar cobertos
lua("""local n=0 AH.meus={} for _,a in ipairs(ANUN) do if a[2]=='Infinite Dust' and a[5]>0 and n<4 then n=n+1 AH.meus[n]={a[1],a[2],a[3],a[4],a[5]*50,'Teste',0,n==2 and 777 or 0,n==2 and 'Fulano' or nil} end end
AH.meus[5]={999999,'Coisa Unica',1,100,200,'Teste',0} NS.vivo={} NS.abrir('meus') rodar(1) CLICA('Tirar os mais caros') rodar(30) assert(#AH.meus==5)"""); tela("n5-meus"); print(ult()); print("ordem:", lua("return VER('meus')"))
lua("CLICA('Confirmar: tirar 3') rodar(1)"); print("sobraram:", lua("local o={} for i,a in ipairs(AH.meus) do o[i]=a[2]..(a[8] and a[8]>0 and ' (bid)' or '') end return table.concat(o,', ')"), "|", ult())
# bids
lua("""AH.bids={{34054,'Infinite Dust',20,1000,900000,'Beltrano',0,5000,nil},{36913,'Saronite Bar',20,1000,0,'Sicrano',0,8000,1},{34054,'Infinite Dust',1,1000,30000,'Beltrano',0,2000,nil}}
NS.abrir('bids') rodar(1) local l=LINHA(function(d) return d.q==20 and d.b>0 end) l.scr.OnClick(l) CLICA('Cobrir bid') rodar(.3)"""); tela("n6-bids"); print("ordem:", lua("return VER('bids')"))
lua("CAMPO('Teu bid','70s') O1=OURO CLICA('Confirmar') rodar(1) assert(BIDOU==7000 and AH.bids[1][9]==1)"); print("cobriu:", ult())
lua("local l=LINHA(function(d) return d.q==1 end) l.scr.OnClick(l) CLICA('Buyout',96) rodar(.3) assert(#AH.bids==3) CLICA('Confirmar') rodar(1) assert(#AH.bids==2)"); print("comprou:", ult())
# listas
lua("NS.abrir('listas') rodar(.3) local e=CAMPO('Nome da lista','Enchant') e.scr.OnEnterPressed(e) e=CAMPO('Nome do item','Infinite Dust; Greater Cosmic Essence;Abyss Crystal; infinite dust;Nada Disso') e.scr.OnEnterPressed(e) CLICA('Buscar todos') rodar(40)"); tela("n7-listas"); print("ordem:", lua("return VER('listas')"))
print("lista:", lua("return table.concat(DGFNEER_DB.cfg.listas[1].itens,';')"), "| recentes:", lua("return table.concat(DGFNEER_DB.cfg.recentes,';')"))
lua("NS.verItem(34057,'Abyss Crystal') rodar(8) CLICA('+ Lista') rodar(.2)"); tela("n8-menu"); lua("CLICA('Enchant')"); print(ult())
lua("NS.abrir('listas') CLICA('Apagar lista') assert(#DGFNEER_DB.cfg.listas==1) CLICA('Confirmar') assert(#DGFNEER_DB.cfg.listas==0)")
# sugestões de nome, adicionar pelo botão, nome que não existe
lua("""local e=CAMPO('Nome da lista','Teste') CLICA('Criar') e=CAMPO('Nome do item','infinite') SUG={} for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.nome and f.t and f:IsVisible() and f.w==222 then SUG[#SUG+1]=f end end assert(#SUG>0 and SUG[1].nome:lower():find('infinite',1,true))"""); tela("n7b-sugestoes")
lua("SUG[1].scr.OnClick(SUG[1]) CAMPO('Nome do item','Outra Coisa') CLICA('Adicionar') assert(#DGFNEER_DB.cfg.listas[1].itens==2) for _,f in ipairs(TODOS) do assert(not(f.txt:find('nada com esse nome',1,true) and f:IsVisible())) end CLICA('Buscar todos') rodar(30)"); print("sugestão:", lua("return DGFNEER_DB.cfg.listas[1].itens[1]"), "| não achado:", lua("for _,f in ipairs(TODOS) do if f.txt:find('nada com esse nome',1,true) and f:IsVisible() then return 'avisou' end end return 'NAO AVISOU'")); tela("n7c-nao-achado")
# ordem do menu e caminho AH -> Comprar várias -> Voltar, com o mesmo preço marcado; Dar bid leva de volta à AH
print("menu:", lua("local o={} for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.w==150 and f.ic then o[#o+1]=f.t.txt end end return table.concat(o,' > ')"))
lua("""NS.pesquisar('i1 infinite dust') rodar(12) local l=LINHA(function(d) return d.l and d.link and d.b>0 end) D1=l.dado l.scr.OnClick(l) CLICA('Detalhes',84) rodar(25) assert(NS.aberta=='ah' and NS.ahDetalhe())"""); tela("n11-varias")
print("total na barra:", lua("for _,f in ipairs(TODOS) do if f.txt:find('^Paga ') and f:IsVisible() then return f.txt:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','') end end return 'NAO ACHOU'"))
lua("CLICA('Detalhes') assert(NS.aberta=='ah' and not NS.ahDetalhe() and LINHA(function(d) return d.l and d.link end)) NS.verItem(34054,'Infinite Dust') rodar(25) CLICA('Bid') rodar(.3) local l=LINHA(function(d) return d.lista end) l.scr.OnClick(l) CLICA('Dar bid') rodar(12) assert(NS.aberta=='ah' and not NS.ahDetalhe())"); print("dar bid leva à AH: ok")
lua("NS.abrir('scan') rodar(.3)"); tela("n12-atualizar")
# receita
lua("""TradeSkillFrame=CreateFrame('Frame',nil,UIParent) TradeSkillFrame.w=384 TradeSkillFrame.h=512 TradeSkillFrame:SetPoint('TOPLEFT',UIParent,'TOPLEFT',930,-104) function TradeSkillFrame_SetSelection() end
function GetTradeSkillSelectionIndex() return 1 end function GetTradeSkillInfo() return 'Titansteel' end function GetTradeSkillItemLink() return '|Hitem:36913:0|h[Saronite Bar]|h' end function GetTradeSkillNumReagents() return 2 end
function GetTradeSkillReagentInfo(_,k) return ({'Infinite Dust','Dream Shard'})[k],'',k,0 end function GetTradeSkillReagentItemLink(_,k) return '|Hitem:'..({34054,34052})[k]..':0|h' end function GetTradeSkillNumMade() return 1,1 end
evento('ADDON_LOADED','Blizzard_TradeSkillUI') TradeSkillFrame_SetSelection(1) CLICA('Buscar materiais') rodar(20)"""); print("receita:", lua("return NS.aberta")); tela("n9-receita")
# dicas: desencantar contra a conta feita à mão
P = lambda i: float(lua(f"return NS.preco({i})"))
lua("IL[1]={2,187,'INVTYPE_CHEST'} IL[2]={3,200,'INVTYPE_WEAPON'} IL[3]={4,213,'INVTYPE_HEAD'} IL[4]={2,187,'INVTYPE_2HWEAPON'} IL[5]={2,200,''}")
esp = [.75 * 5.5 * P(34054) + .22 * 1.5 * P(34055) + .03 * P(34052), .995 * P(34052) + .005 * P(34057), P(34057), .22 * 5.5 * P(34054) + .75 * 1.5 * P(34055) + .03 * P(34052)]
print("desencantar:", all(abs(float(lua(f"return NS.desencantar({i+1})")) - e) < 1 for i, e in enumerate(esp)), lua("return tostring(NS.desencantar(5))"))
lua("GameTooltip.dica=nil GameTooltip.dgf=nil GameTooltip.link='|Hitem:3:0|h' GameTooltip.scr.OnTooltipSetItem(GameTooltip)"); print("dica:", lua("return table.concat(GameTooltip.dica or {},' / ')"))
lua("NS.abrir('opcoes') rodar(.3)"); tela("n10-opcoes")
lua("CLICA('Automático') assert(NS.R.baixar(1000)==1000) for _=1,4 do local b=ACHA('Igual ao menor') or ACHA('1 cobre') or ACHA('1%') or ACHA('5%') b.scr.OnClick(b) end assert(ACHA('Automático')) CLICA('Igual ao buyout') assert(DGFNEER_DB.cfg.desc==5)")
# upgrade da 0.5.1: tira a mistura de sufixos do histórico e dos scans guardados
lua("""KK={} local it,hi={[34054]='Infinite Dust|1:1:1'},{[34054]='1:1:1'} for id,v in pairs(NS.r.scans[1].itens) do if type(id)=='string' then KK[id]=v it[NS.raiz(id)]='x|1:1:1' hi[NS.raiz(id)]='1:1:1' end end
NS.r.v=nil NS.r.scans={{t=time()-9e4,n=9,total=9,dur=1,completo=true,itens=it}} NS.r.hist=hi
NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end""")
print("veio da 0.5.1 (todos os sufixos):", lua("""assert(NS.r.v==2 and #NS.r.scans==2 and NS.r.scans[2].itens[34054] and NS.r.hist[34054],'base') local n,mix,sh=0,'','' for id,v in pairs(KK) do n=n+1 local k=NS.raiz(id)
if NS.r.scans[2].itens[k] or NS.r.hist[k] then mix=mix..k..' ' end if not NS.r.hist[id] then sh=sh..v:sub(1,60)..' ; ' end end return n..' itens | ainda misturados: '..mix..'| sem historico: '..sh"""))
# inglês: o que ainda aparece com acento ou palavra em português
lua("DGFNEER_DB.cfg.en=true evento('PLAYER_LOGIN')")
lua("for _,f in ipairs(TODOS) do if f.pai==UIParent and f~=AuctionFrame then f.vis=false end f.ev={} f.scr={} end NS={} BAG={{id=34054,nome='Infinite Dust',q=20}}")
for f in arqs: lua(f"assert(loadfile({q(ad/f)}))('dgfneer',NS)", f)
lua("evento('ADDON_LOADED','dgfneer') evento('PLAYER_LOGIN') AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
pt = set()
for t_ in ("ah", "comprar", "oport", "vender", "meus", "bids", "listas", "scan", "opcoes", "perfil", "oficina", "giro"):
    lua(f"NS.abrir('{t_}') rodar(.5)" + (" NS.verItem(34054) rodar(20)" if t_ == "comprar" else " NS.pesquisar('dust') rodar(9)" if t_ == "ah" else " LINHA(function(d) return d.slots end).scr.OnClick(LINHA(function(d) return d.slots end)) rodar(20)" if t_ == "vender" else "")); tela("en-" + t_)
    for x in lua("local o={} for _,f in ipairs(TODOS) do if f.txt~='' and f:IsVisible() then o[#o+1]=f.txt end end return table.concat(o,'\\1')").split("\1"):
        if re.search(r"[à-úÀ-Ú]|\b(de|um|para|preço|dias|teu|tu|mais|nada|agora|item(ns)|com)\b", x.replace("Jogar com dgfneer", "")): pt.add(x)
print("sobrou em português:", pt)
lua("debug.sethook()"); print("maior nº de upvalues:", lua("return UPV[1]..' em '..tostring(UPV[2])"))
