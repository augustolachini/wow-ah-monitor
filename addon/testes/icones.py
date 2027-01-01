"""Desenha os ícones do menu (traço branco; a cor é dada no jogo). Só no Mac (usa o sips):
~/miniconda3/envs/astronomia/bin/python3 addon/testes/icones.py
"""
import pathlib, subprocess, tempfile
import numpy as np
from PIL import Image
S = pathlib.Path(__file__).resolve().parents[1] / "dgfneer" / "img"
IC = {  # caixa de 24 por 24
 "ic_ah": '<path d="M4 10V20H20V10M3 9L5 4H19L21 9C21 11.500 18 11.500 18 9C18 11.500 15 11.500 15 9C15 11.500 12 11.500 12 9C12 11.500 9 11.500 9 9C9 11.500 6 11.500 6 9C6 11.500 3 11.500 3 9ZM10 20V15H14V20"/>',
 "ic_vender": '<path d="M3 4H11L21 14L14 21L3 11Z"/><circle cx="7.500" cy="8" r="1.300"/>',
 "ic_bids": '<path d="M12.500 3.500L18.500 9.500M8 8L14 14M13.500 4.500L9 9M17.500 8.500L13 13M11 11L3.500 18.500M12 21H21"/>',
 "ic_meus": '<path d="M5 3H19V21H5ZM9 8H15M9 12H15M9 16H13"/>',
 "ic_oport": '<path d="M3 17L9 11L13 15L21 6M15 6H21V12"/>',
 "ic_comprar": '<circle cx="10.500" cy="10.500" r="7"/><path d="M15.700 15.700L21 21M8 13V11.500M10.500 13V8M13 13V10"/>',
 "ic_listas": '<path d="M2.500 4H5.500L8 15H18.500L21 7H6.500"/><circle cx="9" cy="19.500" r="1.400"/><circle cx="17" cy="19.500" r="1.400"/>',
 "ic_scan": '<path d="M20 11A8 8 0 0 0 5.500 7.500L4 9M4 4V9H9M4 13A8 8 0 0 0 18.500 16.500L20 15M20 20V15H15"/>',
 "ic_perfil": '<circle cx="12" cy="8" r="4.200"/><path d="M4 21C4 16 8 14.500 12 14.500C16 14.500 20 16 20 21"/>',
 "ic_oficina": '<path d="M3 5H15C15 8 18 9 21 9C20 12 17 13 14.500 13V16L17 20H7L9.500 16V13C6 13 4 10 3 5Z"/>',
 "ic_giro": '<circle cx="8.500" cy="14.500" r="6"/><path d="M8.500 11.500V17.500M18 14V4M14.500 7.500L18 4L21.500 7.500"/>',
 "ic_dungeons": '<path d="M3 6L9 3.500L15 6L21 3.500V18L15 20.500L9 18L3 20.500ZM9 3.500V18M15 6V20.500"/>',
 "ic_opcoes": '<path d="M3 7H11M17 7H21M3 17H7M13 17H21"/><circle cx="14" cy="7" r="2.800"/><circle cx="10" cy="17" r="2.800"/>',
}
IC["sobe"] = '<path fill="#000" d="M12 6L20 18H4Z"/>'
IC["desce"] = '<path fill="#000" d="M12 18L20 6H4Z"/>'
with tempfile.TemporaryDirectory() as t:
    for n, d in IC.items():
        f = pathlib.Path(t) / (n + ".svg")
        f.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="256" height="256"><g fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{d}</g></svg>')
        subprocess.run(["sips", "-s", "format", "png", str(f), "--out", str(f) + ".png"], check=True, capture_output=True)
        a = np.asarray(Image.open(str(f) + ".png").convert("RGBA").getchannel("A").resize((64, 64), Image.LANCZOS))[::-1]
        p = np.dstack([np.full((64, 64, 3), 255, "uint8"), a])
        (S / (n + ".tga")).write_bytes(bytes([0, 0, 2] + [0] * 9) + np.array([64, 64], "<u2").tobytes() + bytes([32, 8]) + p.tobytes())
