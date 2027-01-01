# Sair da Auction House desliga os três filtros e a pesquisa continua inteira. DGF_ROTEIRO=volta.py
lua("OURO=5000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function BT(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() and (not w or f.w==w) then return f end end error('sem botão '..t) end
function CLICA(t,w) local b=BT(t,w) b.scr.OnClick(b) end
function N() local n=0 for _,L in ipairs(TODOS) do if L.dados and L:IsVisible() then for _,d in ipairs(L.dados) do if d.link and d.l then n=n+1 end end end end return n end
function LIGADOS() return tostring(BT('Revender',80).on or false)..tostring(BT('Juntar iguais').on or false)..tostring(BT('Só baratos').on or false) end
function FILTRA() CLICA('Revender',80) CLICA('Juntar iguais') CLICA('Só baratos') rodar(1) assert(LIGADOS()=='truetruetrue') end
NS.pesquisar('infinite dust') rodar(60) T=N() assert(T>0) C=AH.consultas""")
for sai in ("NS.abrir('vender')", "NS.abrir('meus')", "NS.J:Hide()"):
    lua(f"FILTRA() F1=N() assert(F1<T,'filtro nao escondeu nada') {sai} rodar(.5) NS.abrir('ah') rodar(.5) assert(LIGADOS()=='falsefalsefalse',LIGADOS()) assert(N()==T,N()..' de '..T)")
    print(sai, "-> filtrado", lua("return F1"), "| na volta", lua("return N()"), "de", lua("return T"))
tela("volta")
# trocar para Detalhes e voltar não é sair da tela
lua("FILTRA() CLICA('Detalhes',106) rodar(20) CLICA('Detalhes',106) rodar(.5) assert(LIGADOS()=='truetruetrue')")
print("volta: ok")
