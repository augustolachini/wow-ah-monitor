# Árvore de categorias da Auction House, aberta em cada nível. DGF_ROTEIRO=arvore.py
lua("""local o=GetAuctionInvTypes function GetAuctionInvTypes(c) if c~=2 then return o(c) end local r={} for _,n in ipairs({'Head','Shoulder','Chest','Waist','Legs','Feet','Wrist','Hands'}) do local k='INVTYPE_'..n:upper() _G[k]=n r[#r+1]=k r[#r+1]=1 end return unpack(r) end
AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)
function ARV(t) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.fio and f.dado and f.dado.t==t and f:IsVisible() then return f.scr.OnClick(f) end end error('sem '..t) end NS.abrir('ah') rodar(.3)""")
tela("a0"); lua("ARV('Weapon') rodar(9)"); tela("a1"); lua("ARV('Armor') rodar(9)"); tela("a2"); lua("ARV('Plate') rodar(9)"); tela("a3"); lua("ARV('Feet') rodar(9)"); tela("a4")
print("arvore: ok")
