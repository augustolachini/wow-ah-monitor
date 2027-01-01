# Dica completa ao passar o mouse, X que reage e os caminhos para a Auction House. DGF_ROTEIRO=dicas.py
lua("PROFS={{'Professions',1},{'Mining',nil,418},{'Engineering',nil,373}} AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function ACHA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() and (not w or f.w==w) then return f end end error('sem botão '..t) end
function CLICA(t,w) local f=ACHA(t,w) f.scr.OnClick(f) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end error('sem linha') end
function PASSA(f) f.scr.OnEnter(f) return table.concat(GameTooltip.dica or {},' / ') end
function DET() for _,L in ipairs(TODOS) do end end""")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
# item que o jogo ainda não viu: nome e preços na hora, e completa quando o servidor responde
lua("NS.abrir('comprar') rodar(.3) L1=LINHA(function(d) return d.id and d.nome and d.p end)")
a = lua("return PASSA(L1)"); print("ainda carregando:", a); assert "Carregando" in a
lua("GII=GetItemInfo function GetItemInfo(l) local id=tostring(l):match('item:(%d+)') or tostring(l):match('^(%d+)') local a={GII(l)} return a[1] or 'x','|Hitem:'..id..':0:0:0:0:0:0:0|h[x]|h',a[3],a[4],1,'','',20,a[9],'',1234 end rodar(1)")
a = lua("return table.concat(GameTooltip.dica,' / ')"); print("completou:", a); assert a.startswith("ITEM item:") and "Carregando" not in a and a.count("dgfneer") == 1
lua("L1.scr.OnLeave(L1) L1.scr.OnClick(L1) rodar(30)"); tela("i1-detalhes")
lua("N1=L1.dado.nome CLICA('Ver na AH') rodar(20) assert(NS.aberta=='ah' and not NS.ahDetalhe())"); print("Detalhes -> AH:", lua("return N1"))
# cada tela com lista de itens
for t in ("oport", "vender", "meus", "bids", "oficina"):
    lua("NS.abrir('%s') rodar(20)" % t)
    print(t, lua("local ok,l=pcall(LINHA,function(d) return d.id end) if not ok then return 'sem itens' end return PASSA(l)")[:110])
# Oportunidades > Criar: três botões, material com dica, item para vender procurado na AH
lua("NS.abrir('oport') CLICA('Criar e vender') rodar(.5) local l=LINHA(function(d) return d.r end) l.scr.OnClick(l) N1=l.dado.nome ID1=l.dado.id M1=l.dado.r.reag[1][1]"); tela("i2-criar")
print("material:", lua("for _,f in ipairs(TODOS) do if f.h==15 and f.w==272 and f.scr.OnEnter and f:IsVisible() then local s=PASSA(f) assert(s:find('item:'..M1,1,true)) return s end end error('sem zona')")[:120])
lua("CLICA('Ver na AH') rodar(20) assert(NS.aberta=='ah' and not NS.ahDetalhe())"); tela("i3-ah"); print("Criar -> AH: ok")
# X
lua("for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.scr.OnMouseDown and f.w==26 and f:IsVisible() then X=f end end X.scr.OnEnter(X)"); tela("i4-x")
print("X:", lua("return table.concat(GameTooltip.dica,'')")); lua("X.scr.OnMouseDown(X) X.scr.OnMouseUp(X) X.scr.OnLeave(X) X.scr.OnClick(X) assert(not NS.J:IsVisible())")
# todo item leva para a AH: botão nas telas e botão direito em qualquer linha
lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1) function NAAH() rodar(20) assert(NS.aberta=='ah' and not NS.ahDetalhe(), NS.aberta) end")
for t in ("oport", "oficina", "comprar"):
    lua("NS.abrir('%s') rodar(20) local l=LINHA(function(d) return d.id and not d.titulo end) l.scr.OnClick(l,'RightButton') NAAH()" % t); print("botão direito em", t, "ok")
lua("NS.abrir('oficina') rodar(5) local l=LINHA(function(d) return d.r end) l.scr.OnClick(l) rodar(3)"); tela("i5-oficina")
lua("CLICA('Ver na AH') NAAH()")
# vendedor na lista, inclusive quando o nome chega depois do anúncio
lua("local o,k={},0 for _,a in ipairs(ANUN) do if a[2]=='Saronite Bar' then k=k+1 end if a[2]~='Saronite Bar' or k<=45 then o[#o+1]=a end end for i=#ANUN,1,-1 do ANUN[i]=o[i] end")  # uma página só, para o teste não depender do scan do dia
lua("DONO=nil local k=0 for _,a in ipairs(ANUN) do if a[2]=='Saronite Bar' then k=k+1 a[6]='Vendedor'..(k%4) if k%5==0 then a[6]=nil end end end NS.pesquisar('\"Saronite Bar\"','lista') rodar(20)")
print("antes:", lua("local n,v=0,0 for _,f in ipairs(TODOS) do if f.dado and f.a and f.a.dono and f:IsVisible() then n=n+1 if not f.dado.dono then v=v+1 end end end return n..' linhas, sem nome '..v"))
lua("for _,a in ipairs(ANUN) do if a[2]=='Saronite Bar' and not a[6] then a[6]='Atrasado' end end evento('AUCTION_ITEM_LIST_UPDATE') rodar(1)")
r = lua("local v,at=0,0 for _,f in ipairs(TODOS) do if f.dado and f.a and f.a.dono and f:IsVisible() then if not f.dado.dono and f.dado.pag==NS.C.pagina.pag then v=v+1 end if f.a.dono.txt=='Atrasado' then at=at+1 end end end return v..' '..at"); print("depois:", r); assert r.startswith("0 ") and r != "0 0"; tela("i6-vendedor")
