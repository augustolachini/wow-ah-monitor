# Função VER: clica em todos os títulos da tela aberta e confere a ordem (usada por ordem.py e novo.py)
lua("""function VER(nome)
  local n,cl,lin=0,0,0
  local ls={} for _,L in ipairs(TODOS) do if L.cb and L.cols and L:IsVisible() then ls[#ls+1]=L end end
  for _,L in ipairs(ls) do n=n+1 lin=lin+#L.cru
    for i=1,#L.cols do local b=L.cb[i]
      for v=1,(L.padrao and L.padrao[1]==i) and 2 or 3 do
        b.scr.OnClick(b); cl=cl+1
        assert(#L.dados==#L.cru, nome..' perdeu linha')
        if v<3 then local ant,vi=nil,false
          assert(L.ord and L.ord[1]==i, nome..' coluna '..i)
          for _,d in ipairs(L.dados) do if d.titulo then ant,vi=nil,false else
            local x=L.cols[i][2](d) if type(x)=='string' then x=x:lower() end
            assert(not(vi and x~=nil), nome..': vazio antes de valor na coluna '..i) if x==nil then vi=true end
            if ant~=nil and x~=nil then assert(L.ord[2]>0 and ant<=x or L.ord[2]<0 and ant>=x, nome..' fora de ordem na coluna '..i) end ant=x end end
        elseif L.padrao then assert(L.ord==L.padrao) else assert(not L.ord) for k,d in ipairs(L.dados) do assert(d==L.cru[k]) end end
      end end end
  assert(n>0, nome..' sem títulos') return nome..': '..n..' lista(s), '..lin..' linhas, '..cl..' cliques'
end""")
