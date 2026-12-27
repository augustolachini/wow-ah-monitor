# O anúncio barato some entre o scan e o clique: a lista, os detalhes e Oportunidades têm de se corrigir. DGF_ROTEIRO=sumiu.py
lua("PROFS={{'Professions',1},{'Mining',nil,418}} OURO=5000000000 AuctionFrame:Show() evento('AUCTION_HOUSE_SHOW') rodar(1)")
lua("""function CLICA(t,w) for i=#TODOS,1,-1 do local f=TODOS[i] if f.tipo=='Button' and f.t and f.t.txt==t and f:IsVisible() and (not w or f.w==w) then f.scr.OnClick(f) return end end error('sem botão '..t) end
function LINHA(fn) for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.dado and f:IsVisible() and fn(f.dado) then return f end end end
function TEM(t) for _,f in ipairs(TODOS) do if f.txt and f.txt:find(t,1,true) and f:IsVisible() then return true end end return false end
function SOME(id,ate) for i=#ANUN,1,-1 do local x=ANUN[i] if x[1]==id and x[5]>0 and x[5]/x[3]<=ate+1 then table.remove(ANUN,i) end end end""")
lua("NS.scan.iniciar() local g=0 while NS.scan.est~='parado' and g<9000 do passo(.35) g=g+1 end")
lua("CLICA('Revender',150) rodar(.5)"); tela("s1-lista")
# 1) o barato some: clicar corrige a lista e explica
lua("local l=LINHA(function(d) return d.rev and d.g and type(d.id)=='number' and #NS.R.linhas((NS.anuncios(d.id)))>d.g.k end) assert(l) I,N,M=l.dado.id,l.dado.nome,l.dado.p SOME(I,NS.plano(I).ate) l.scr.OnClick(l) rodar(40)")
print("sumiu:", lua("return N..' era '..NS.din(M)..', agora '..NS.din((NS.menorAgora(I)))..', compensa '..tostring(NS.plano(I).un)")); tela("s2-sumiu")
assert lua("return tostring(LINHA(function(d) return d.id==I and d.rev and d.g end)==nil or NS.plano(I).un~=nil)") == "true"
assert lua("return tostring(TEM('esse já saiu da AH') or NS.plano(I).un~=nil)") == "true"
assert lua("return tostring(LINHA(function(d) return d.id==I and d.rev and not d.g end)~=nil or NS.plano(I).un~=nil)") == "true"  # fica na lista, avisado
# 2) depois de 10 minutos e depois de recarregar, não volta a acreditar no scan velho
lua("local z=time() local v=time function time() return v()+900 end assert(NS.menorAgora(I)>M*1.0001) assert(select(3,NS.anuncios(I))==false) time=v assert(NS.r.vistos[I] and not NS.r.vistos[I].lista[1].link and not NS.r.vistos[I].lista[1].dono)")
# 3) conferir preços: some metade dos baratos e a lista toda se corrige; o resultado é igual a refazer tudo
lua("QT={} for _,k in ipairs({'vende','armas'}) do for i,d in ipairs(NS.oportunidades()[k]) do if i%2==0 then SOME(d.id,d.g.ate) end end end NS.db.cfg.cabe=nil CLICA('Conferir preços',92) rodar(3)"); tela("s3-conferindo")
lua("local n=0 while not TEM('Conferir preços') do rodar(10) n=n+1 assert(n<400,'nao terminou') end")
lua("""local function foto() local o={} for _,k in ipairs({'vende','armas','caro'}) do for _,d in ipairs(NS.oportunidades()[k]) do o[#o+1]=k..d.id..':'..tostring(d.g and d.g.un)..':'..NS.din(d.g and d.g.lucro or d.p) end end table.sort(o) return table.concat(o,' ') end
A=foto() NS.semCache() assert(A==foto(),'refaz um a um difere de refazer tudo')
local n=0 for _,k in ipairs({'vende','armas'}) do for _,d in ipairs(NS.oportunidades()[k]) do n=n+1 local m for _,x in ipairs(ANUN) do if x[1]==d.id and x[5]>0 and (not m or x[5]/x[3]<m) then m=x[5]/x[3] end end if type(d.id)=='number' then assert(m and math.abs(m-d.ls[1].p)<.02, d.nome) end end end SOBROU=n""")
print("depois de conferir compensam", lua("return tostring(SOBROU)")); tela("s4-conferido")
# 4) Oportunidades: menor preço na linha e no quadro; o que some fica avisado até escolher outro
lua("NS.abrir('oport') rodar(30)"); tela("s5-oport")
assert lua("return tostring(TEM('Menor preço (') and TEM('menor '))") == "true"
lua("NS.vivo={} NS.r.vistos={} NS.semCache() NS.abrir('oport') rodar(30) local n=0 local l=LINHA(function(d) if d.g and type(d.id)=='number' then n=n+1 end return n==3 end) I,N=l.dado.id,l.dado.nome SOME(I,1e12) NS.vivo[I]=nil l.scr.OnClick(l) rodar(30) assert(TEM('Não tem mais ninguém vendendo agora.') and TEM('não compensa mais'))"); tela("s6-oport-sumiu")
lua("local l=LINHA(function(d) return d.g and d.id~=I end) l.scr.OnClick(l) rodar(30) assert(not LINHA(function(d) return d.id==I and d.fora end))")
for k,t in (("armas","Armas e armaduras"),("criar","Criar e vender"),("caro","Vender caro")): lua(f"CLICA('{t}') rodar(20)"); tela("s7-"+k)
# 5) scan velho: abrir Revender confere sozinha; clicar num item que compensa para e deixa comprar; Parar desliga
lua("""local v=time function time() return v()+7200 end NS.db.cfg.giro={roi=20,dia=100,teto=true} NS.abrir('giro') rodar(8) assert(not TEM('Conferir preços') and TEM('Parar  '),'nao comecou')
local l=LINHA(function(d) return d.rev and d.g and type(d.id)=='number' and d.g.k<=3 end) I=l.dado.id l.scr.OnClick(l) rodar(30) assert(NS.plano(I).un and TEM('Conferir preços'),'nao parou')
O1=OURO CLICA('Buyout',124) rodar(6) if OURO==O1 then CLICA('Confirmar compra') rodar(6) end assert(OURO<O1,'nao comprou')
NS.abrir('ah') NS.abrir('giro') rodar(4) assert(TEM('Parar  ')) local b for _,f in ipairs(TODOS) do if f.tipo=='Button' and f.t and f.t.txt:find('Parar  ',1,true) and f:IsVisible() then b=f end end b.scr.OnClick(b)
NS.abrir('ah') NS.abrir('giro') rodar(4) assert(TEM('Conferir preços'),'voltou sozinha')""")
print("ao vivo sozinha: ok")
# 6) pesquisar na Auction House corrige a conta sem scan; só quando vieram todas as páginas
lua("""NS.vivo={} NS.r.vistos={} NS.semCache() local a,b for _,d in ipairs(NS.oportunidades().vende) do if type(d.id)=='number' and #d.ls>d.g.k then if not a then a=d elseif not b and not d.nome:find(a.nome,1,true) then b=d end end end
SOME(a.id,a.g.ate) SOME(b.id,1e12) NS.pesquisar(a.nome) rodar(60) NS.pesquisar('"'..b.nome..'"') rodar(30)
local function op(id) for _,d in ipairs(NS.oportunidades().vende) do if d.id==id then return d end end end
local m for _,x in ipairs(ANUN) do if x[1]==a.id and x[5]>0 and (not m or x[5]/x[3]<m) then m=x[5]/x[3] end end
assert(math.abs(NS.menorAgora(a.id)-m)<.02,'nao corrigiu') local n=op(a.id) assert(not n or math.abs(n.ls[1].p-m)<.02) assert(not NS.menorAgora(b.id) and not op(b.id),'sumido ficou')
NS.vivo={} NS.r.vistos={} NS.pesquisar('dust') rodar(60) local c=0 for _ in pairs(NS.vivo) do c=c+1 end assert(c==0,'usou pesquisa pela metade') NOME=a.nome..' / '..b.nome""")
print("pesquisa corrige:", lua("return NOME"))
