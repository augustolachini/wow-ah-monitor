"""Mede num print do jogo se o texto está no centro da caixa. Pontos do print, não do jogo.
Uso: medir_print.py print.png nome:x0,y0,x1,y1 ...   (retângulo folgado, uns 5 pontos em volta do botão; webp/jpg: sips -s format png a.webp --out a.png)"""
import sys
from png import ler
w, h, k, o = ler(sys.argv[1])
L = lambda x, y: sum(o[y][x * k:x * k + 3]) / 3
for a in sys.argv[2:]:
    n, r = a.rsplit(":", 1); x0, y0, x1, y1 = map(int, r.split(",")); mx, my = (x0 + x1) // 2, (y0 + y1) // 2
    med = lambda y: sorted(L(x, y) for x in range(x0 + 12, x1 - 12))[(x1 - x0 - 24) // 2]  # a borda atravessa o botão: a mediana ignora a letra
    pico = lambda v: next(y for y in v if med(y) > 40 and med(y) >= med(y - 1) and med(y) >= med(y + 1))  # de fora para dentro: a primeira linha clara
    cima, baixo = pico(range(y0, my)), pico(range(y1, my, -1))
    lin = lambda x: sorted(L(x, y) for y in range(cima + 4, baixo - 3))[(baixo - cima - 7) // 2]
    esq, dir_ = max(range(x0, x0 + 14), key=lin), max(range(x1 - 14, x1), key=lin)
    P = [(x, y, L(x, y)) for x in range(esq + 5, dir_ - 4) for y in range(cima + 5, baixo - 2)]
    t = .62 * max(p[2] for p in P); P = [p for p in P if p[2] > t]
    ys = sorted({y for y in range(h) if sum(p[1] == y for p in P) >= 2})  # letra com rabo (q, g, ç) puxa para baixo: preferir botões sem elas
    cx, cy = (min(p[0] for p in P) + max(p[0] for p in P)) / 2, (ys[0] + ys[-1]) / 2
    print(f"{n}: caixa x {esq}-{dir_} y {cima}-{baixo}; texto y {ys[0]}-{ys[-1]}; desvio x {cx-(esq+dir_)/2:+.1f}  y {cy-(cima+baixo)/2:+.1f} (+ = direita/abaixo)")
