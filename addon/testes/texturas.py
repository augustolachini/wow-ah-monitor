"""Gera as texturas do dgfneer (TGA 32 bits, branco; a cor é dada no jogo)."""
import struct, math, pathlib
S = pathlib.Path(__file__).resolve().parents[1] / "dgfneer" / "img"
def tga(nome, n, f):
    b = bytearray(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, n, n, 32, 8))
    for y in range(n):
        for x in range(n):
            a = sum(f(x + (i + .5) / 4, y + (j + .5) / 4) for i in range(4) for j in range(4)) / 16
            b += bytes((255, 255, 255, round(255 * a)))
    (S / nome).write_bytes(b)
R, N = 24, 64
def red(x, y):
    dx, dy = max(R - x, x - (N - R), 0), max(R - y, y - (N - R), 0)
    return math.hypot(dx, dy) <= R
tga("redondo.tga", N, red)
tga("bola.tga", 32, lambda x, y: math.hypot(x - 16, y - 16) <= 15)
def lupa(x, y):
    y = 32 - y; r = math.hypot(x - 13, y - 13)
    d = abs((x - 18) - (y - 18)) / 1.414
    return 7 <= r <= 10 or (d <= 2 and 19 <= x <= 28)
tga("lupa.tga", 32, lupa)
tga("xis.tga", 32, lambda x, y: min(abs(x - y), abs(x + y - 32)) / 1.414 <= 2 and 7 <= x <= 25)
tga("seta.tga", 32, lambda x, y: 10 <= y <= 22 and abs(x - 16) <= (y - 10))
# Dungeons: ponto do caminho, luz que anda e o mapa dobrado do menu
def suave(nome, n, al):
    b = bytearray(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, n, n, 32, 8))
    for y in range(n):
        for x in range(n): b += bytes((255, 255, 255, round(255 * max(0, min(1, al(math.hypot(x + .5 - n / 2, y + .5 - n / 2) / (n / 2)))))))
    (S / nome).write_bytes(b)
suave("ponto.tga", 32, lambda r: (.97 - r) * 9)
suave("luz.tga", 64, lambda r: max(0, 1 - r) ** 2.2)
