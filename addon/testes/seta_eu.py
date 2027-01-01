# desenha dgfneer/img/eu.tga: a seta do jogador no mapa (aponta para cima)
import numpy as np, pathlib
N, K = 64, 8; g = (np.arange(N * K) + .5) / K; X, Y = np.meshgrid(g, g)
def poli(p):
    d = np.full(X.shape, False); n = len(p)
    for i in range(n):
        (x1, y1), (x2, y2) = p[i], p[(i + 1) % n]
        if y1 != y2: d ^= ((y1 > Y) != (y2 > Y)) & (X < (x2 - x1) * (Y - y1) / (y2 - y1) + x1)
    return d
red = lambda a: a.reshape(N, K, N, K).mean((1, 3))
fora, dentro, esq = poli([(32, 9), (51, 54), (32, 44), (13, 54)]), poli([(32, 17), (45, 48), (32, 39.5), (19, 48)]), poli([(32, 17), (32, 39.5), (19, 48)])
a, b, c = red(fora), red(dentro), red(esq); im = np.zeros((N, N, 4))
for i, (cheio, sombra) in enumerate(((255, 226), (236, 168), (92, 28))): im[..., 2 - i] = (c * cheio + (b - c) * sombra) + (1 - b) * (10, 6, 4)[i]
im[..., 3] = a * 255
f = pathlib.Path(__file__).resolve().parent.parent / "dgfneer/img/eu.tga"
f.write_bytes(bytes([0, 0, 2] + [0] * 9) + np.array([N, N], "<u2").tobytes() + bytes([32, 8]) + im[::-1].round().astype("u1").tobytes())
