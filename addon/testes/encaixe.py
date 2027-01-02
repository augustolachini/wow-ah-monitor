# Convivência com as janelas do jogo.
# janela original some e volta; vizinha (Mining) vai para o lado; faixa "Carregar agora"
lua("""NEI=CreateFrame('Frame',nil,UIParent) NEI.w=384 NEI.h=512 NEI:SetPoint('TOPLEFT',UIParent,'TOPLEFT',840,-104) NEI:Show()
function GetUIPanel(l) return l=='right' and NEI or l=='doublewide' and AuctionFrame or nil end
AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)""")
v = lambda: lua("return AuctionFrame:GetScale()..' alfa '..tostring(AuctionFrame.al)")
print("com dgfneer:", v()); print("vizinha x:", lua("return NEI:GetLeft()"), "dgfneer vai até", lua("return NS.J:GetRight()"), "tela", lua("return UIParent:GetWidth()"))
lua("NS.J:Hide()"); print("janela original:", v()); lua("NS.abrir('ah')"); print("volta:", v())
lua("evento('AUCTION_HOUSE_CLOSED')"); print("AH fechada:", v(), lua("return tostring(NS.J:IsShown())"))
lua("NS.alternar()"); print("sem AH:", v()); lua("AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)"); print("AH com dgfneer já aberto:", v())
lua("NS.chegou() rodar(.2)"); tela("12-carregar")
lua("RELOAD=0 for _,f in ipairs(TODOS) do if f.tipo=='Button' and f:IsVisible() and f.t and f.t.txt=='Carregar agora' then f.scr.OnClick(f) end end"); print("recarregou:", lua("return RELOAD"))
lua("UIParent.w=1229 NEI:ClearAllPoints() NEI:SetPoint('TOPLEFT',UIParent,'TOPLEFT',840,-104) NS.encaixa()"); print("tela pequena:", lua("return NEI:GetLeft()..' a '..NEI:GetRight()..' de '..UIParent:GetWidth()"))
lua("NEI:ClearAllPoints() NEI:SetPoint('TOPLEFT',UIParent,'TOPLEFT',930,-104) NS.encaixa()"); print("já ao lado, não mexe:", lua("return NEI:GetLeft()"))
