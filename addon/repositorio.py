"""Copia o addon para a pasta addon/ do repositório wow-ah-monitor (o mesmo do site) e, com --enviar, manda para o GitHub.

Uso: python addon/repositorio.py [--enviar]
O histórico (dgfneer_historico) vai sempre, na pasta e no zip, refeito quando o banco tem coleta mais nova (uma vez por dia no máximo:
cada versão dele soma uns 14 MB ao repositório). Vai também o último scan que o usuário fez no jogo em cada facção (pronto.py), para o addon já abrir com preços e oportunidades.
Antes de copiar, testes/instalacao.py abre todas as abas a partir do zip; se uma falhar, nada sai. Ficam de fora o preço baixado e o scan de exemplo dos testes.
O gerar_site.py --publicar também chama copiar(). A página do site não muda nem aponta para cá.
"""
import os
import re
import sqlite3
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

AQUI = Path(__file__).resolve().parent
RAIZ = AQUI.parent
SITE = RAIZ / "site"
DEST = SITE / "addon"
FORA = {"site_exemplo.lua", "Site.lua", "Auc-ScanData.lua"}  # os dois últimos entram vazios
SOLTOS = ("atualizador.py", "empacotar.py", "pronto.py", "repositorio.py", "Jogar com dgfneer.command")


def versao():
    return re.search(r"## Version: (\S+)", (AQUI / "dgfneer/dgfneer.toc").read_text())[1]


def arquivos():
    """{caminho no repositório: conteúdo}"""
    r = {}
    for f in [*(AQUI / "dgfneer").rglob("*"), *(AQUI / "dgfneer_historico").rglob("*"), *(AQUI / "testes").rglob("*"), *(AQUI / n for n in SOLTOS)]:
        p = f.relative_to(AQUI)
        if f.is_file() and f.name not in FORA and "__pycache__" not in p.parts and not f.name.startswith(".") and f.suffix not in (".novo", ".ok"):
            r[p] = f.read_bytes()
    from empacotar import LEIA, VAZIO
    for n, t in VAZIO.items():
        r[Path("dgfneer") / n] = t.encode()
    r[Path("dgfneer.zip")] = (RAIZ / "outputs/dgfneer.zip").read_bytes()
    r[Path("README.md")] = (f"# dgfneer {versao()}\n\nPara instalar, baixe o `dgfneer.zip` desta pasta. O código está em `dgfneer/`.\n\n"
                            f"```text\n{LEIA}```\n").encode()
    return r


def historico_em_dia():
    """Refaz o histórico de cada facção se o banco dela tem um dia ou mais de coleta nova, e põe o último scan do jogo. Se não der, segue com o que já existe."""
    try:
        sys.path.insert(0, str(RAIZ / "codigo"))
        import gerar_addon
        for fac, (db, arq, _) in gerar_addon.FAC.items():
            f = AQUI / f"dgfneer_historico/Dados{arq}.lua"
            tem = int(re.search(r"\bt = (\d+)", f.read_text(encoding="utf-8")[:2000])[1]) if f.exists() else 0
            if not db.exists():
                continue
            con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
            ha = con.execute("SELECT max(ts) FROM historico").fetchone()[0]
            con.close()
            if ha - tem >= 86400:
                gerar_addon.main(fac)
    except Exception as e:
        print("Histórico não refeito, vai o que já existia:", e)
    try:
        import pronto
        pronto.main()
    except Exception as e:
        print("Scan pronto não refeito, vai o que já existia:", e)


def testar_instalacao():
    """Extrai o zip e abre todas as abas como quem acabou de instalar, nas duas facções, no dia e 30 dias depois. Se alguma vier vazia, nada é copiado nem enviado."""
    with tempfile.TemporaryDirectory() as t:
        with zipfile.ZipFile(RAIZ / "outputs/dgfneer.zip") as z:
            z.extractall(t)
        env = {**os.environ, "DGF_PASTA": f"{t}/dgfneer", "DGF_HIST": f"{t}/dgfneer_historico", "DGF_ROTEIRO": "instalacao.py", "DGF_PRONTO": "1", "DGF_BLIZZ": "1"}
        env.pop("DGF_SEM_HIST", None); env.pop("DGF_HORDE", None)
        ps = [(f, subprocess.Popen([sys.executable, str(AQUI / "testes/testar.py"), f"{t}/telas_{f}"], env={**env, **e}, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True))
              for f, e in (("Alliance", {}), ("Horde", {"DGF_HORDE": "1"}), ("Alliance-30-dias", {"DGF_DIAS": "30"}), ("Horde-30-dias", {"DGF_HORDE": "1", "DGF_DIAS": "30"}))]
        for f, p in ps:
            sai = p.communicate()[0]
            if p.returncode or f"RESULTADO {f}: TUDO OK" not in sai:
                for _, o in ps:
                    o.kill()
                raise RuntimeError(f"PRIMEIRA INSTALAÇÃO COM PROBLEMA ({f}). Nada foi copiado nem enviado.\n{sai[-3000:]}")
            print(f"Primeira instalação na {f}: todas as abas abrem com dados.")


def copiar():
    sys.path.insert(0, str(AQUI))
    historico_em_dia()
    import empacotar  # noqa: F401  (ao importar, monta o zip)
    testar_instalacao()
    novo = arquivos()
    if DEST.exists():
        for f in DEST.rglob("*"):
            if f.is_file() and f.relative_to(DEST) not in novo:
                f.unlink()
    for p, b in novo.items():
        f = DEST / p
        if not f.exists() or f.read_bytes() != b:
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(b)
            if p.suffix == ".command":
                shutil.copymode(AQUI / p, f)
    return len(novo)


def git(*a, check=True):
    r = subprocess.run(["git", *a], cwd=SITE, capture_output=True, text=True)
    if check and r.returncode:
        raise SystemExit(f"git {a[0]}: {r.stderr.strip()}")
    return r


if __name__ == "__main__":
    print(copiar(), "arquivos em", DEST)
    if "--enviar" in sys.argv:
        git("add", "-A", "--", "addon")
        if git("diff", "--cached", "--quiet", "--", "addon", check=False).returncode:
            git("commit", "-q", "-m", f"dgfneer {versao()}", "--", "addon")
        git("push", "-q", "origin", "main")
        print("Enviado: https://github.com/augustolachini/wow-ah-monitor/tree/main/addon")
