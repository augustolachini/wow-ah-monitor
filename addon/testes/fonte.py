"""Largura de um texto numa fonte TTF, em pontos (só o que o teste de alinhamento precisa)."""
import re, struct
class Fonte:
    def __init__(z, p):
        d = open(p, "rb").read(); u = lambda f, o: struct.unpack_from(">" + f, d, o)
        t = {d[12 + 16 * i:16 + 16 * i]: u("I", 20 + 16 * i)[0] for i in range(u("H", 4)[0])}
        z.em = u("H", t[b"head"] + 18)[0]; n = u("H", t[b"hhea"] + 34)[0]
        z.av = [u("H", t[b"hmtx"] + 4 * i)[0] for i in range(n)]; z.g = {}
        c = t[b"cmap"]
        for i in range(u("H", c + 2)[0]):
            o = c + u("I", c + 8 + 8 * i)[0]
            if u("H", o)[0] != 4: continue
            s = u("H", o + 6)[0] // 2; R = lambda k: u(f"{s}H", o + k)
            fim, ini, dl, ro = R(14), R(16 + 2 * s), R(16 + 4 * s), R(16 + 6 * s)
            for k in range(s):
                for ch in range(ini[k], min(fim[k], 0x2FFF) + 1):
                    g = (ch + dl[k]) & 65535 if not ro[k] else u("H", o + 16 + 6 * s + 2 * k + ro[k] + 2 * (ch - ini[k]))[0]
                    if ro[k] and g: g = (g + dl[k]) & 65535
                    if g: z.g[ch] = g
    def largura(z, s, tam):
        s = re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", s)
        return max(sum(z.av[min(z.g.get(ord(c), 0), len(z.av) - 1)] for c in l) for l in s.split("\n")) * tam / z.em
