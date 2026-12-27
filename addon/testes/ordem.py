# Todas as listas com títulos clicáveis: cada coluna ordena, inverte e volta, sem perder linha. DGF_ROTEIRO=ordem.py
lua("""AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)
NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end
""")
exec((aqui / "ordem_def.py").read_text())
lua("BAG={{id=34054,nome='Infinite Dust',q=43},{id=36909,nome='Cobalt Ore',q=20},{id=2589,nome='Linen Cloth',q=7}}")
for t in ("vender","oport","oficina","listas","meus","bids","scan"):
    lua(f"NS.abrir('{t}') rodar(3)"); print(lua(f"return VER('{t}')")); lua("rodar(.3)"); tela("o-"+t)
lua("NS.verItem(34054,'Infinite Dust') rodar(30)"); print(lua("return VER('comprar')")); tela("o-comprar")
lua("for _,L in ipairs(TODOS) do if L.cb and L.cols and #L.cols==4 and L:IsVisible() then L.cb[3].scr.OnClick(L.cb[3]) end end"); tela("o-comprar-ord")
