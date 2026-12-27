# Preços e listas que se atualizam sozinhos, e tirar um anúncio da AH. DGF_ROTEIRO=vivo.py
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} OURO=5000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function BT(t) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() then return f end end end
function CLICA(t) local b=BT(t) assert(b,'sem botão '..t) b.scr.OnClick(b) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f.txt:find(t,1,true) and f:IsVisible() then return true end end return false end""")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end NS.vivo={} NS.r.vistos={}")
# anúncios meus: três baratos e um caro, que também estão na lista geral
lua("""local n,ja=0,{} for k=#ANUN,1,-977 do local a=ANUN[k] if a[5]>0 and not ja[a[2]] and n<4 then ja[a[2]]=true n=n+1 local m for _,z in ipairs(ANUN) do if z[1]==a[1] and z[5]>0 and (not m or z[5]/z[3]<m) then m=z[5]/z[3] end end
 local p=n==4 and math.floor(m*2) or math.max(1,math.floor(m*.5)) AH.meus[n]={a[1],a[2],1,p,p,'Teste',0} table.insert(ANUN,AH.meus[n]) end end
local v=time function time() return v()+7200 end""")
lua("NS.abrir('meus') rodar(.1)"); tela("v1-abriu"); assert lua("return tostring(TEM('Conferindo...') and not TEM('Primeiro da fila'))") == "true"
lua("rodar(40)"); tela("v2-sozinho"); assert lua("return tostring(TEM('Primeiro da fila') and TEM('Tem mais barato') and TEM('preços de agora') and not TEM('Conferindo...'))") == "true"
q = int(float(lua("return AH.consultas"))); lua("rodar(100)"); assert int(float(lua("return AH.consultas"))) == q, "consulta sem precisar"
# alguém anuncia mais barato: aparece sem clicar, e o número do menu muda em outra tela
lua("local a=AH.meus[1] table.insert(ANUN,{a[1],a[2],1,1,math.max(1,a[5]-60),'Outro',0}) A1=a[2] NS.abrir('opcoes') local v=time function time() return v()+200 end rodar(60)")
lua("NS.abrir('meus') rodar(.1)"); tela("v3-coberto"); print("na fila:", lua("local l=LINHA(function(d) return d.nome==A1 end) return l.dado.est..' vivo='..tostring(l.dado.vivo)"))
# bid coberto por outra pessoa aparece sozinho
lua("AH.bids={{36909,'Cobalt Ore',20,100,900000,'Outro',0,500,1}} NS.abrir('bids') rodar(1) assert(TEM('Ganhando')) AH.bids[1][9]=nil AH.bids[1][8]=600 rodar(25) assert(TEM('Cobriram'),'bid nao atualizou')"); tela("v4-bids")
# tirar da AH: dois cliques; o servidor não avisa, o addon pergunta
lua("NS.abrir('meus') AH.mudo=true N=#AH.meus CLICA('Tirar da AH') rodar(1) assert(#AH.meus==N and TEM('perde o depósito'))"); tela("v5-confirma")
lua("CLICA('Confirmar') assert(#AH.meus==N-1) "); lua("rodar(3)"); assert "Saiu da AH" in lua("return table.concat(CHAT_ or {},' ')") or lua("return tostring(BT('Tirando...')==nil)") == "true"
# servidor recusa: avisa e libera
lua("AH.trava=true N=#AH.meus CLICA('Tirar da AH') CLICA('Confirmar') rodar(1) assert(TEM('Tirando...'))"); lua("rodar(10) assert(not TEM('Tirando...') and #AH.meus==N and BT('Tirar da AH')) AH.trava=nil")
# pela lista da Auction House
lua("""local a=AH.meus[1] NS.abrir('ah') NS.pesquisar(a[2]) rodar(20) local l=LINHA(function(d) return d.meu end) assert(l,'nao achei o meu') l.scr.OnClick(l) rodar(.2) N=#AH.meus CLICA('Tirar da AH')"""); tela("v6-lista")
lua("CLICA('Confirmar') rodar(4) assert(#AH.meus==N-1,'nao tirou') assert(not LINHA(function(d) return d.meu end),'ficou na lista')")
# as outras telas se conferem; a lista da AH parada não consulta nada
q = int(float(lua("return AH.consultas"))); lua("rodar(60)"); assert int(float(lua("return AH.consultas"))) == q, "consultou na tela da AH"
for t in ("vender", "oport", "oficina", "listas"):
    lua(f"if '{t}'=='listas' then NS.db.cfg.listas={{{{nome='L',itens={{'Cobalt Ore','Saronite Ore'}}}}}} end NS.vivo={{}} NS.r.vistos={{}} NS.V.tentei={{}} C0=AH.consultas NS.abrir('{t}') rodar(30)"); print(t, "consultas:", lua("return AH.consultas-C0")); tela("v7-" + t)
# durante o scan, nada roda por fora; fechou a AH, para
lua("NS.abrir('meus') NS.scan.iniciar() rodar(10) assert(NS.V.agora==nil) evento('AUCTION_HOUSE_CLOSED') rodar(5)")
print("vivo: ok")
