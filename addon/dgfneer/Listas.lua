-- Listas de compras e buscas recentes: vários itens com o menor preço de agora numa tela só.
local _, D = ...
local TR = D.L
local T, K, R, H = D.T, D.T.cor, D.R, D.T.hex
local ba, sug
local esq, dir, campo, nova, tit, bb, bx, bc, atual, buscando, certo, temp
local achado = {} -- nome em minúsculas -> { id, p, un, t }

local function listas()
  local o = {}
  if temp then o[1] = temp end
  for _, l in ipairs(D.db.cfg.listas) do o[#o + 1] = l end
  o[#o + 1] = { nome = TR"Buscas recentes", rec = true, itens = D.db.cfg.recentes }
  return o
end
function D.recente(t)
  local r = D.db.cfg.recentes
  for i = #r, 1, -1 do if r[i]:lower() == t:lower() then table.remove(r, i) end end
  table.insert(r, 1, t); while #r > 20 do table.remove(r) end
end
-- nome -> chave do item, pelo que já se conhece (scan, site e base)
local ids, idsT, nomes
local function porNome(n)
  local u = D.scan.ultimo(); local t = u and u.t or 0
  if not ids or idsT ~= t then
    ids, idsT, nomes = {}, t, {}
    local function poe(id) local x = D.nome(id); if not ids[x:lower()] then nomes[#nomes + 1] = x end; ids[x:lower()] = id end
    for id in pairs(D.base.itens) do poe(id) end
    if u then for id in pairs(u.itens) do poe(id) end end
    table.sort(nomes)
  end
  return ids[n:lower()]
end
-- até 8 nomes que combinam com o que está sendo escrito; quem começa igual vem antes
local function parecidos(t)
  t = t:lower(); porNome(t)
  local a, b = {}, {}
  for _, x in ipairs(nomes) do local p = x:lower():find(t, 1, true); if p == 1 then a[#a + 1] = x elseif p then b[#b + 1] = x end; if #a >= 8 then break end end
  for _, x in ipairs(b) do if #a >= 8 then break end; a[#a + 1] = x end
  return a
end
local function linha(n)
  local a = achado[n:lower()]
  if a and time() - a.t > 600 then a = nil end
  local d = { nome = n, id = a and a.id or porNome(n), vivo = a ~= nil }
  d.nada = a and not a.id and not d.id
  if d.id then
    local ls, tot = R.linhas((D.anuncios(d.id))); d.p, d.un = ls[1] and ls[1].p, tot
    d.x = R.info(d.id); d.tem = GetItemCount(D.raiz(d.id)) or 0
  end
  return d
end
local function pinta()
  if not dir then return end
  local ls = listas(); local ok
  for _, l in ipairs(ls) do if l == atual or atual and l.rec and atual.rec then ok = l end end
  atual = ok or ls[1]
  esq:Dados(ls, true)
  local o, soma, sem = {}, 0, 0
  for k, n in ipairs(atual.itens) do local d = linha(n); d.k = k; o[#o + 1] = d; if d.p then soma = soma + d.p else sem = sem + 1 end end
  dir.vazio:SetText(atual.rec and TR"O que tu pesquisar aparece aqui." or TR"Lista vazia. Escreva o nome de um item acima e clique em Adicionar.")
  dir:Dados(o, true)
  tit:SetText(buscando or #o .. (#o == 1 and TR" item" or TR" itens") .. (soma > 0 and not atual.rec and TR" · um de cada: " .. D.din(soma) or ""))
  bb:Pode(D.naAH and not buscando and #o > 0 and not atual.rec); bb:Texto(buscando and TR"Buscando" or TR"Buscar todos")
  bx:Texto(certo and TR"Confirmar" or atual.rec and TR"Limpar" or TR"Apagar lista"); bx:Pode(#ls > 1 or #o > 0)
  sug:Hide(); if atual.rec then campo:Hide(); ba:Hide(); bc:Hide() else campo:Show(); ba:Show(); bc:Show() end
end
local function criar(n) local l = { nome = n, itens = {} }; table.insert(D.db.cfg.listas, l); return l end
-- "a; b; c" entra de uma vez: serve para colar a lista de outra pessoa
local function por(l, t)
  local n = 0
  for x in (t .. ";"):gmatch("(.-);") do
    x = x:gsub("^%s+", ""):gsub("%s+$", "")
    local ja; for _, y in ipairs(l.itens) do if y:lower() == x:lower() then ja = true end end
    if x ~= "" and not ja and #l.itens < 100 then table.insert(l.itens, x); n = n + 1 end
  end
  return n
end
local function buscarTodos()
  local l, k = atual, 0
  local function vai()
    k = k + 1
    local n = l.itens[k]
    if not n or not D.naAH then buscando = nil; return pinta() end
    buscando = TR"Buscando " .. k .. TR" de " .. #l.itens .. ": " .. n; pinta()
    D.C.buscar(n, nil, "listas", function(r)
      if r then
        local m, id = {}, nil
        for _, a in ipairs(r) do if a.nome:lower() == n:lower() then id = a.id; table.insert(m, a) end end
        id = id or porNome(n)
        if id then D.viu(id, m) end
        achado[n:lower()] = { id = id, t = time() }
      end
      vai()
    end)
  end
  vai()
end
-- receita: lista passageira que já sai buscando
function D.listaTemp(nome, itens)
  temp = { nome = nome, itens = itens, temp = true }; atual, certo = temp, nil
  D.abrir("listas")
  if D.naAH and not buscando then buscarTodos() elseif not D.naAH then D.msg(TR"Abra a Auction House para buscar os preços de agora.") end
end
-- menu "+ Lista" usado em outras telas
local menu
function D.menuListas(pai, nome, x, y)
  if menu and menu:IsShown() then return menu:Hide() end
  local ls = D.db.cfg.listas
  if #ls == 0 then criar(TR"Minhas compras") end
  if not menu then
    menu = T.quadro(pai, 180, 10, K.s3, K.linha2, 10); menu:SetFrameLevel(pai:GetFrameLevel() + 40); menu:EnableMouse(true); menu.b = {}
  end
  menu:ClearAllPoints(); menu:SetPoint("TOPRIGHT", pai, "TOPRIGHT", x, y)
  for i = 1, math.max(#menu.b, math.min(12, #ls)) do
    local b = menu.b[i]
    if not b then
      b = CreateFrame("Button", nil, menu); b:SetWidth(172); b:SetHeight(24); b:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -4 - (i - 1) * 24); b:SetFrameLevel(menu:GetFrameLevel() + 2)
      b.t = T.texto(b, 12, K.txt, "LEFT", 156); b.t:SetHeight(13); b.t:SetPoint("LEFT", b, "LEFT", 8, 0); menu.b[i] = b
      b:SetScript("OnClick", function() menu:Hide(); D.msg(por(b.l, menu.nome) > 0 and menu.nome .. TR" entrou em " .. b.l.nome .. "." or menu.nome .. TR" já está em " .. b.l.nome .. ".") end)
    end
    b.l = ls[i]; if ls[i] and i <= 12 then b.t:SetText(ls[i].nome); b:Show() else b:Hide() end
  end
  menu.nome = nome; menu:SetHeight(8 + math.min(12, #ls) * 24); menu:Show()
end

D.tela("listas", TR"Listas de compras", TR"Listas de compras", function(f)
  local LW = 196
  local function fazNova() local t = nova.e:GetText():gsub("^%s+", ""):gsub("%s+$", ""); if t ~= "" and not buscando then atual, certo = criar(t), nil; nova:Texto(""); pinta() end end
  nova = T.campo(f, LW - 66, 28, TR"Nome da lista", fazNova); nova:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  local bn = T.botao(f, 60, 28, TR"Criar", fazNova); bn:SetPoint("LEFT", nova, "RIGHT", 6, 0)
  local cl = T.quadro(f, LW, f.a - 36, K.sup, K.linha, 12); cl:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -36)
  esq = T.lista(cl, LW - 12, f.a - 36 - 16, function() return 26 end, function(r)
    r.n = T.texto(r, 12, K.txt, "LEFT", LW - 60); r.n:SetHeight(13); r.n:SetPoint("LEFT", r, "LEFT", 8, 0)
    r.q = T.texto(r, 11, K.mudo2, "RIGHT"); r.q:SetPoint("RIGHT", r, "RIGHT", -6, 0)
  end, function(r, d)
    r.n:SetText((d.rec and H.mudo or d.temp and H.bom or "") .. d.nome .. ((d.rec or d.temp) and "|r" or "")); r.q:SetText(#d.itens); if d == atual or d.rec and atual.rec then r:Fundo(K.acentof) end
  end, function(d) if buscando then return end; atual, certo = d, nil; pinta() end)
  esq:SetPoint("TOPLEFT", cl, "TOPLEFT", 6, -8)

  local DW = f.w - LW - 12

  local function add(t)
    if buscando then return end
    if por(atual, t or campo.e:GetText()) > 0 then campo:Texto(""); sug:Hide(); pinta() end
  end
  campo = T.campo(f, DW - 366, 28, TR"Nome do item", function() add() end); campo:SetPoint("TOPLEFT", f, "TOPLEFT", LW + 12, 0)
  ba = T.botao(f, 76, 28, TR"Adicionar", function() add() end); ba:SetPoint("LEFT", campo, "RIGHT", 6, 0)
  sug = T.quadro(f, 230, 10, K.s3, K.linha2, 10); sug:SetPoint("TOPLEFT", campo, "BOTTOMLEFT", 0, -4); sug:SetFrameLevel(f:GetFrameLevel() + 40); sug:EnableMouse(true); sug:Hide(); sug.b = {}
  for i = 1, 8 do
    local b = CreateFrame("Button", nil, sug); b:SetWidth(222); b:SetHeight(22); b:SetPoint("TOPLEFT", sug, "TOPLEFT", 4, -4 - (i - 1) * 22); b:SetFrameLevel(sug:GetFrameLevel() + 2); sug.b[i] = b
    b.t = T.texto(b, 12, K.txt, "LEFT", 206); b.t:SetHeight(13); b.t:SetPoint("LEFT", b, "LEFT", 8, 0)
    b:SetScript("OnClick", function() add(b.nome) end)
  end
  campo.e.muda = function(t, u)
    if not u or #t < 2 or t:find(";") then return sug:Hide() end
    local r = parecidos(t)
    for i, b in ipairs(sug.b) do b.nome = r[i]; if r[i] then b.t:SetText(r[i]); b:Show() else b:Hide() end end
    if #r > 0 then sug:SetHeight(8 + #r * 22); sug:Show() else sug:Hide() end
  end
  bx = T.botao(f, 96, 28, TR"Apagar lista", function()
    if buscando then return end
    if not certo then certo = true; return pinta() end
    certo = nil
    if atual.rec then D.db.cfg.recentes = {} elseif atual.temp then temp = nil
    else for i, l in ipairs(D.db.cfg.listas) do if l == atual then table.remove(D.db.cfg.listas, i); break end end end
    atual = nil; pinta()
  end); bx:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  bc = T.botao(f, 70, 28, TR"Copiar", function() campo:Texto(table.concat(atual.itens, "; ")); campo.e:SetFocus(); campo.e:HighlightText() end); bc:SetPoint("RIGHT", bx, "LEFT", -6, 0)
  bc.dica = TR"Põe a lista inteira no campo para copiar com Ctrl+C. Quem receber cola em Nome do item e clica em Adicionar."
  bb = T.botao(f, 100, 28, TR"Buscar todos", buscarTodos, "cheio"); bb:SetPoint("RIGHT", bc, "LEFT", -6, 0)
  local c = T.quadro(f, DW, f.a - 36, K.sup, K.linha, 12); c:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -36)
  tit = T.texto(c, 11.5, K.mudo); tit:SetPoint("TOPLEFT", c, "TOPLEFT", 14, -10)
  dir = T.lista(c, DW - 16, f.a - 36 - 57, function() return 24 end, function(r)
    r.ic = T.icone(r, 18); r.ic:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.n = T.texto(r, 12, K.txt, "LEFT", 206); r.n:SetHeight(13); r.n:SetPoint("LEFT", r, "LEFT", 30, 0)
    r.p = T.texto(r, 12, K.txt, "RIGHT"); r.p:SetPoint("RIGHT", r, "LEFT", 310, 0)
    r.d = T.texto(r, 11, K.mudo2, "RIGHT"); r.d:SetPoint("RIGHT", r, "LEFT", 354, 0)
    r.u = T.texto(r, 11, K.mudo2, "RIGHT"); r.u:SetPoint("RIGHT", r, "RIGHT", -34, 0)
    r.x = CreateFrame("Button", nil, r); r.x:SetWidth(20); r.x:SetHeight(20); r.x:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    T.img(r.x, "xis", 12, K.mudo2):SetPoint("CENTER", r.x, "CENTER", 0, 0)
    r.x:SetScript("OnClick", function() if buscando then return end; table.remove(atual.itens, r.dado.k); pinta() end)
  end, function(r, d)
    r.ic:SetTexture(D.icone(d.id)); r.n:SetText(d.nome); r.p:SetText(d.p and D.din(d.p) or d.nada and H.ruim .. TR"nada com esse nome|r" or d.vivo and H.mudo .. TR"ninguém vende|r" or "")
    r.d:SetText("")
    if d.p and d.x.base then local _, g = R.nivel(d.p, d.x.base); r.d:SetText((g == 1 and H.bom or g == 3 and H.ruim or H.mudo) .. string.format("%+d%%", math.floor((d.p / d.x.base - 1) * 100 + .5)) .. "|r") end
    r.u:SetText((d.un and d.un > 0 and D.num(d.un) .. TR" un." or "") .. ((d.tem or 0) > 0 and H.kpi .. TR" tem " .. d.tem .. "|r" or ""))
  end, function(d)
    if buscando then return end
    if atual.rec or not d.id then return D.pesquisar(d.nome) end
    D.verItem(d.id, d.nome)
  end)
  dir:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -49)
  local function rel(d) return d.p and d.x and d.x.base and d.p / d.x.base or nil end
  dir:Titulos("listas", { { TR"Item", function(d) return d.nome end, 1, 30, "LEFT" }, { TR"Menor preço", function(d) return d.p end, 1, 310, "RIGHT", TR"Preço de cada unidade." }, { "%", rel, 1, 354, "RIGHT", TR"Quanto está acima ou abaixo do normal." }, { TR"À venda", function(d) return d.un end, -1, DW - 56, "RIGHT" } })
end, function() certo = nil; pinta() end)
D.quer("ah", function(a) if not a then buscando = nil end end)
D.V.tela("listas", 600, function() if buscando then return nil end; return dir and dir.dados or {} end)
D.quer("viu", function() local t = D.telas.listas; if not buscando and t.f and t.f:IsVisible() then pinta() end end)
