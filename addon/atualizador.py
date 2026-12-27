"""Copia o addon do projeto para o WoW (só o que mudou) e passa a vez para o "Jogar com dgfneer" do addon, que busca os preços e abre o jogo.

Uso: python atualizador.py [--so-instalar] [--wow PASTA]
"""
import argparse
import os
import shutil
import subprocess
import time
from pathlib import Path

AQUI = Path(__file__).resolve().parent

FICAM = ("Site.lua", "Auc-ScanData.lua")  # dados baixados: nunca trocar por cima
STUB = "local _, D = ...\nD.site = nil\n"


def diz(t):
    print(time.strftime("%H:%M"), t, flush=True)


def achar_wow():
    p = [x.parent for x in (Path.home() / "Wow").glob("*/Wow.exe")]
    if len(p) != 1:
        raise SystemExit("Não achei a pasta do WoW. Rode com --wow e o caminho dela.")
    return p[0]


def gravar(arq, texto):
    """Troca o arquivo de uma vez, para o jogo nunca ler pela metade."""
    t = arq.with_name(arq.name + ".novo")
    t.write_text(texto, encoding="utf-8")
    os.replace(t, arq)


def instalar(dest, nome="dgfneer"):
    """Copia do projeto só o que mudou. Site.lua e o que mais houver na pasta ficam como estão."""
    n = novos = 0
    for f in sorted((AQUI / nome).rglob("*")):
        if not f.is_file() or f.name.startswith(".") or f.name in FICAM:
            continue
        d = dest / f.relative_to(AQUI / nome)
        if not d.exists() or d.read_bytes() != f.read_bytes():
            novos += not d.exists()
            d.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(f, d)
            n += 1
    if nome != "dgfneer":
        return n, novos
    if not (dest / "Site.lua").exists():
        gravar(dest / "Site.lua", STUB)
    if not (dest / "Auc-ScanData.lua").exists():
        gravar(dest / "Auc-ScanData.lua", "AucScanData = nil\n")
    return n, novos


def jogo_aberto():
    ps = subprocess.run(["ps", "axo", "args"], capture_output=True, text=True, errors="replace").stdout.lower().splitlines()
    return any("wow.exe" in x and not any(s in x for s in ("zsh", "bash", "python", "grep")) for x in ps)


def main():
    a = argparse.ArgumentParser()
    a.add_argument("--wow", type=Path); a.add_argument("--so-instalar", action="store_true")
    a = a.parse_args()
    wow = a.wow or achar_wow()
    if not (wow / "Interface" / "AddOns").is_dir():
        raise SystemExit("Essa pasta não tem Interface/AddOns.")
    dest = wow / "Interface" / "AddOns" / "dgfneer"
    n, novos = instalar(dest)
    m, mais = instalar(dest.with_name("dgfneer_historico"), "dgfneer_historico")
    n, novos = n + m, novos + mais
    diz(f"Addon conferido: {n} arquivos atualizados." if n else "Addon já estava em dia.")
    if n and jogo_aberto():
        diz("O jogo já estava aberto: " + ("feche e abra de novo para ele carregar os arquivos novos." if novos else "digite /reload no jogo para usar a versão nova."))
    if not a.so_instalar:
        os.execv("/bin/bash", ["bash", str(dest / "Jogar com dgfneer (Mac).command")])


if __name__ == "__main__":
    main()
