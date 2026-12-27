# Detalhes dentro da Auction House, menu Detalhes e o caminho Oportunidades -> AH. DGF_ROTEIRO=detalhe.py
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function CLICA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() and (not w or f.w==w) then f.scr.OnClick(f) return end end error('sem botão '..t) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f.txt:find(t,1,true) and f:IsVisible() then return true end end return false end""")
# sem pesquisa: mostra o que tem do scan; pesquisando com Detalhes aberto, abre o item sozinho
lua("NS.abrir('ah') CLICA('Detalhes',109) rodar(.5) assert(NS.ahDetalhe() and NS.aberta=='ah')"); tela("d1-vazio")
lua("NS.pesquisar('infinite dust') rodar(40) assert(NS.ahDetalhe()) assert(TEM('Acumulado') and TEM('Infinite Dust'))"); tela("d2-pesquisa")
lua("NS.pesquisar('ion dust') rodar(60)"); tela("d3-varios")
print("itens ao lado:", lua("local n=0 for _,L in ipairs(TODOS) do if L.cb and L:IsVisible() and L.dados and #L.dados>0 and L.dados[1].lista and L.dados[1].nome then n=#L.dados end end return n"))
lua("local l=LINHA(function(d) return d.lista and d.nome=='Vision Dust' end) l.scr.OnClick(l) rodar(30) assert(NS.aberta=='ah' and TEM('Vision Dust'))")
# volta para a lista de anúncios; clica num anúncio e abre os detalhes dele
lua("CLICA('Detalhes',109) assert(not NS.ahDetalhe()) local l=LINHA(function(d) return d.l and d.link and d.b>0 end) N1=l.dado.nome l.scr.OnClick(l) CLICA('Detalhes',84) rodar(30) assert(NS.ahDetalhe() and TEM(N1))"); tela("d4-marcado")
# compra por dentro da Auction House
lua("OURO=500000000 local l=LINHA(function(d) return d.lista and d.an and d.meu<d.an end) l.scr.OnClick(l) O1=OURO CLICA('Buyout',124) rodar(6) if OURO==O1 then CLICA('Confirmar compra') rodar(6) end assert(OURO<O1,'nao comprou')"); print("comprou por dentro da AH: ok")
# menu
lua("CLICA('Detalhes do item') rodar(.5) assert(NS.aberta=='comprar')"); tela("d5-menu")
lua("CLICA('Vender') rodar(.5) assert(not TEM('Acumulado'))")
# Oportunidades leva para a lista de anúncios, com o mais barato marcado
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
lua("NS.abrir('oport') rodar(.3) CLICA('Armas e armaduras') local l=LINHA(function(d) return d.fx and d.ls end) l.scr.OnClick(l) N1,P1=l.dado.nome,l.dado.ls[1].p"); tela("d6-oport")
lua("CLICA('Comprar na AH') rodar(40) assert(NS.aberta=='ah' and not NS.ahDetalhe())"); tela("d7-ah")
print("Oportunidades -> AH:", lua("local m,todos=nil,true for _,L in ipairs(TODOS) do if L.dados and L.dados[1] and L.dados[1].link and L:IsVisible() then for _,d in ipairs(L.dados) do todos=todos and d.nome==N1 m=math.min(m or 1e15,d.u or 1e15) end end end assert(todos and math.abs(m-P1)<1) return N1..' '..m/1e4"))
lua("O1=OURO CLICA('Buyout',88) rodar(5) if OURO==O1 then CLICA('Confirmar') rodar(5) end local n=(O1-OURO)/P1 assert(n>=1 and math.abs(n-math.floor(n+.5))<.01,n)"); print("o marcado era o mais barato: ok")
lua("NS.abrir('oport') rodar(.2) CLICA('Detalhes') rodar(30) assert(NS.aberta=='comprar')"); tela("d8-detalhes")
