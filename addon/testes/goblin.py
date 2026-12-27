"""Passa o desenho inputs/arte/goblin.svg para as imagens do site e do addon. Só no Mac (usa o sips):
~/miniconda3/envs/astronomia/bin/python3 addon/testes/goblin.py
"""
import pathlib, subprocess
import numpy as np
from PIL import Image
R = pathlib.Path(__file__).resolve().parents[2]; A = R / "inputs/arte"
subprocess.run(["sips", "-s", "format", "png", "-Z", "1024", str(A / "goblin.svg"), "--out", str(A / "goblin.png")], check=True, capture_output=True)
o = Image.open(A / "goblin.png").convert("RGBa"); t = lambda n: o.resize((n, n), Image.LANCZOS).convert("RGBA")
t(160).save(A / "goblin_site.webp", quality=92, method=6)
p = np.asarray(t(256))[::-1, :, [2, 1, 0, 3]]  # 32 bits sem compressão, de baixo para cima, como o jogo lê
(R / "addon/dgfneer/img/goblin.tga").write_bytes(bytes([0, 0, 2] + [0] * 9) + np.array([256, 256], "<u2").tobytes() + bytes([32, 8]) + p.tobytes())
# retrato redondo com aro dourado (desenho próprio), usado no visual Blizzard
from PIL import ImageDraw
N = 1024; y, x = np.mgrid[0:N, 0:N]; d = np.hypot(x - N / 2 + .5, y - N / 2 + .5); R0, R1 = 415, 505
g = Image.new("RGBA", (N, N), (22, 17, 10, 255)); z = o.convert("RGBA").resize((960, 960), Image.LANCZOS); g.alpha_composite(z, (32, 32)); a = np.asarray(g).astype(float)
t0 = np.clip((d - R0) / (R1 - R0), 0, 1); luz = (.55 + .45 * np.sin(np.pi * t0)) * (1 - .35 * ((x + y) / (2 * N)))
aro = np.stack([luz * 235, luz * 178, luz * 78], -1); escuro = (t0 < .1) | (t0 > .9); aro[escuro] = (18, 12, 5)
a[..., :3] = np.where((d >= R0)[..., None], aro, a[..., :3]); a[..., 3] = np.clip(R1 - d, 0, 1) * 255
m = Image.fromarray(a.astype("uint8")).convert("RGBa").resize((256, 256), Image.LANCZOS).convert("RGBA"); m.save(A / "goblin_redondo.png")
p = np.asarray(m)[::-1, :, [2, 1, 0, 3]]; (R / "addon/dgfneer/img/goblin_redondo.tga").write_bytes(bytes([0, 0, 2] + [0] * 9) + np.array([256, 256], "<u2").tobytes() + bytes([32, 8]) + p.tobytes())
# o mesmo retrato pequeno e sem aro, para o botão do minimapa: o aro de lá é o do próprio jogo
g = Image.new("RGBA", (N, N), (22, 17, 10, 255)); z = o.convert("RGBA").resize((1080, 1080), Image.LANCZOS); g.paste(z, (-28, -28), z); a = np.asarray(g).copy(); a[..., 3] = np.clip(N / 2 - 4 - d, 0, 1) * 255
p = np.asarray(Image.fromarray(a).convert("RGBa").resize((64, 64), Image.LANCZOS).convert("RGBA"))[::-1, :, [2, 1, 0, 3]]; (R / "addon/dgfneer/img/goblin_mini.tga").write_bytes(bytes([0, 0, 2] + [0] * 9) + np.array([64, 64], "<u2").tobytes() + bytes([32, 8]) + p.tobytes())
