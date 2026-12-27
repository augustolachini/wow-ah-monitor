# O nome do vendedor chega depois do anúncio: a busca espera por ele antes de trocar de página. DGF_ROTEIRO=donos.py
lua("""AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)
ANUN={} for k=1,230 do ANUN[k]={36913,'Saronite Bar',1,500,9000+k} end
VISTO,ATRASO,NUNCA={},1.2,{} local o=GetAuctionItemInfo
function GetAuctionItemInfo(t,i) local r={o(t,i)} if t~='list' or not r[1] then return table.unpack(r,1,13) end
  local n=r[9]-9000 local v='Vend'..math.floor((n-1)/3) VISTO[v]=VISTO[v] or AGORA
  r[12]=(AGORA-VISTO[v]>=ATRASO and not NUNCA[v]) and v or nil return table.unpack(r,1,13) end
local real=NS.C.ler LIDOS={} NS.C.ler=function(i,t) local a=real(i,t) if a and (t or 'list')=='list' then LIDOS[a.b]=a end return a end
function BUSCA(limite) LIDOS={} NS.pesquisar('Saronite Bar','lista') rodar(.1) local t=AGORA while NS.C.ocupado() and AGORA-t<limite do passo(.05) end assert(not NS.C.ocupado(),'não terminou')
  local n,s=0,0 for _,a in pairs(LIDOS) do n=n+1 if not a.dono then s=s+1 end end return n..' anúncios, '..s..' sem vendedor, '..string.format('%.1f s',AGORA-t) end""")
r = lua("return BUSCA(60)"); print("nome atrasa 1,2 s:", r); assert r.startswith("230 anúncios, 0 sem"), r; tela("j1-donos")
r = lua("return BUSCA(60)"); print("de novo, nomes já conhecidos:", r); assert ", 0 sem" in r
r = lua("VISTO={} for k=0,80,7 do NUNCA['Vend'..k]=true end return BUSCA(60)"); print("alguns nunca chegam:", r); assert r.startswith("230 ")
r = lua("ATRASO=99 VISTO={} return BUSCA(60)"); print("nenhum chega:", r); assert r.startswith("230 anúncios, 230 sem")
# aperto: nome de 12 letras, preço de milhar, nível e a conta no menu
lua("""NUNCA={} ATRASO=0 ANUN={} for k=1,40 do ANUN[k]={23482,'Fel Iron Plate Gloves',1,k%2==0 and 9500000 or 236000,k%2==0 and 10580000 or 249000,'Wwmayhemzord'} end
local o=GetAuctionItemInfo function GetAuctionItemInfo(t,i) local r={o(t,i)} if t=='list' and r[1] then r[12]='Wwmayhemzord' end return table.unpack(r,1,13) end
NS.pesquisar('Fel Iron','lista') rodar(8) NS.conta('meus',16)"""); tela("j2-aperto")
