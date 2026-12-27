-- Lê o scan baixado do ah.nerfed.net (formato do Auctioneer) e deixa pronto como D.site. O vendedor não é guardado.
local _, D = ...
local arq = AucScanData
AucScanData, D.aucAntigo = D.aucAntigo, nil

local function ler(reino, faccao, s)
  local st = s.scanstats and s.scanstats[0]
  if not (st and st.endTime and type(s.ropes) == "table") then return end
  if D.site and D.site.t >= st.endTime then return end
  local tmp, itens, n = {}, {}, 0
  for _, corda in ipairs(s.ropes) do
    for id, suf, nome, q, l, b in corda:gmatch('|Hitem:(%d+):%-?%d*:%-?%d*:%-?%d*:%-?%d*:%-?%d*:(%-?%d*)[^|]*|h%[(.-)%]|h|r",[^{]-"Interface[^"]*",(%d+),%-?%d+,[^,]*,%d+,(%d+),%d+,(%d+),') do
      n = n + 1; id = suf ~= "" and suf ~= "0" and id .. ":" .. suf or tonumber(id) -- cada sufixo é um item
      local x = tmp[id]
      if not x then x = { nome = nome:gsub('\\"', '"'):gsub("|", ""), m = {}, o = {} }; tmp[id] = x end
      local k = q .. ":" .. l .. ":" .. b
      if x.m[k] then x.m[k] = x.m[k] + 1 else x.m[k] = 1; x.o[#x.o + 1] = k end
    end
  end
  if n == 0 or n < (st.currentCount or 0) * .98 then D.siteErro = true; return end
  for id, x in pairs(tmp) do
    for i, k in ipairs(x.o) do if x.m[k] > 1 then x.o[i] = k .. "x" .. x.m[k] end end
    itens[id] = x.nome .. "|" .. table.concat(x.o, ",")
  end
  D.site = { t = st.endTime, n = n, reino = reino .. "-" .. faccao, completo = true, site = true, itens = itens }
end
if type(arq) == "table" and type(arq.scans) == "table" then
  for reino, f in pairs(arq.scans) do for faccao, s in pairs(f) do ler(reino, faccao, s) end end
end
