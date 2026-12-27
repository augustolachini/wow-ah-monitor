"""Põe no addon o último scan completo de cada facção feito no jogo, para quem instala já abrir com preços e oportunidades.

Uso: python addon/pronto.py   (o repositorio.py chama sozinho antes de montar o zip)
Lê o dgfneer.lua que o jogo grava ao sair ou no /reload e escreve dgfneer_historico/Scan_<facção>.lua, só se for mais novo que o que já está lá.
Usa só os scans feitos com o addon: item, nome, pilha, bid e buyout. Vendedor e personagem não entram.
Os anúncios baixados do ah.nerfed.net não podem ser publicados.
"""
import re
from pathlib import Path

H = Path(__file__).resolve().parent / "dgfneer_historico"
SV = "*/WTF/Account/*/SavedVariables/dgfneer.lua"
FACCOES = ("Alliance", "Horde")
ITEM = re.compile(r'\t*\[(?:\d+|"\d+:-?\d+")\] = "[^"\\|]*(?:\\.[^"\\|]*)*\|[\d:x,]*",?$')


def ler(texto):
    """{reino: [{t, n, completo, itens}]}. O jogo recua com um tab por nível."""
    r, reino, parte, scan, dentro = {}, None, None, None, False
    for l in texto.splitlines():
        s = l.lstrip("\t"); k = len(l) - len(s)
        if k <= 2:
            m = re.match(r'\["([^"]+-(?:Alliance|Horde))"\] = \{', s)
            reino = r.setdefault(m[1], []) if m else None
            parte = None
        elif reino is None:
            continue
        elif k == 3:
            m = re.match(r'\["(\w+)"\] = \{$', s); parte = m[1] if m else None
        elif parte == "scans":
            if k == 4 and s.startswith("{"):
                scan = {"itens": []}; reino.append(scan); dentro = False
            elif k == 5:
                dentro = s.startswith('["itens"] = {')
                m = re.match(r'\["(t|n|completo)"\] = (\w+)', s)
                if m:
                    scan[m[1]] = m[2] == "true" if m[1] == "completo" else int(m[2])
            elif k == 6 and dentro:
                if not ITEM.match(l):
                    raise ValueError("linha de item fora do formato: " + s[:60])
                scan["itens"].append(s.rstrip(","))
    return r


def conta(itens):
    return sum(int(c or 1) for l in itens for c in re.findall(r"[|,]\d+:\d+:\d+x?(\d*)", l))


def main(raiz=Path.home() / "Wow"):
    lidos = [ler(f.read_text(encoding="utf-8", errors="replace")) for f in sorted(raiz.glob(SV))]
    for fac in FACCOES:
        sai, reino = H / f"Scan_{fac}.lua", f"Lordaeron-{fac}"
        tem = int(re.search(r"t = (\d+)", sai.read_text(encoding="utf-8")[:2000])[1]) if sai.exists() else 0
        ok = [s for r in lidos for s in r.get(reino, []) if s.get("completo") and s["itens"]]
        if not ok:
            print(fac, "sem scan completo no jogo; fica o que já estava"); continue
        s = max(ok, key=lambda x: x["t"]); t = s["t"]
        if t <= tem:
            print(fac, "já em dia"); continue
        n = conta(s["itens"])
        if n < s["n"] * .98:
            raise ValueError(f"{fac}: li {n} de {s['n']} anúncios")
        sai.write_text("-- gerado por addon/pronto.py: último scan completo feito no jogo, sem vendedor\nDGFNEER_PRONTO = DGFNEER_PRONTO or {}\n"
                       f'DGFNEER_PRONTO["{reino}"] = {{ t = {t}, n = {n}, reino = "{reino}", completo = true, site = true, pronto = true, itens = {{\n'
                       + ",\n".join(sorted(s["itens"])) + "\n} }\n", encoding="utf-8")
        print(f"{fac}: {n} anúncios de {len(s['itens'])} itens, {sai.stat().st_size / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
