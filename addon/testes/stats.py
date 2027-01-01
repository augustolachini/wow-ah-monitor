# Passa as armas e armaduras reais do jogo (stats fixos) pela regra de stats: as que a Blizzard fez quase nunca deviam dar "não combinam".
import json, collections
K = {"int": "int", "spi": "spi", "splpwr": "sp", "manargn": "mp5", "str": "str", "agi": "agi", "atkpwr": "ap", "mleatkpwr": "ap", "rgdatkpwr": "ap", "armorpenrtng": "arp", "exprtng": "exp", "defrtng": "def", "dodgertng": "dod",
     "parryrtng": "par", "blockrtng": "blo", "block": "blv", "sta": "sta"}
T = {1: "c", 2: "l", 3: "m", 4: "p"}
P = json.load(open("../inputs/itens_perfil.json"))
n = collections.Counter(); ex = collections.defaultdict(list)
for i, x in P.items():
    nome, q, il, niv, slot, cl, sub, st = x[0], x[1], x[2], x[3], x[4], x[5], x[6], x[9]
    if cl not in (2, 4) or q not in (2, 3): continue
    s = {K[k] for k, v in st.items() if k in K and v > 0}
    t = T.get(sub) if cl == 4 and slot != 16 else None
    r, porque = lua("local a,b=NS.combina({%s},%s,%d) return tostring(a)..'|'..tostring(b)" % (",".join(k + "=true" for k in s), f"'{t}'" if t else "nil", niv)).split("|", 1)
    n[t or "-", r] += 1
    if r == "false": ex[t or "-"].append((nome, niv, sorted(s), porque[:60]))
for k in sorted(n): print(k, n[k])
for t in ex: print("==", t); [print("  ", z) for z in ex[t][:: max(1, len(ex[t]) // 12)][:12]]
