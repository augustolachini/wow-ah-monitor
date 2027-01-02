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


# Ordem do guia do código (CODIGO.md). O que cada arquivo faz sai do comentário do começo dele; arquivo novo sem grupo cai em "Outros".
GRUPOS = {
    "Base e janela": "Nucleo Janela Tema Opcoes Atalho Ingles Dicas Antes",
    "Auction House: comprar": "Lista Comprar Revender Oportunidades Parecidos Concorrentes Listas Bids",
    "Auction House: vender": "Vender Anuncios Oficina Desencantar",
    "Preços e contas": "Regras Scan TelaScan Consulta Vivo Historico LerPrecos",
    "Dungeons e raids": "Dungeons Posicao Melhorias Avisos Grupo",
    "Personagem": "Perfil Qr",
    "Dados, gerados por programa": "DungeonsDados PosicaoDados MelhoriasDados ControleDados Equip Receitas",
}


def resumo(f):
    """A primeira frase do comentário que abre o arquivo"""
    c = []
    for l in f.read_text(encoding="utf-8").splitlines():
        l = l.strip()
        if not c and l.startswith('"""'):
            l = l[3:]
        elif re.match(r"(--|#|//)", l):
            l = re.sub(r"^(--|#|//)+\s*", "", l)
        elif not c:
            return ""
        else:
            break
        c.append(l)
        if re.search(r'[.](\s|$|""")', l):
            break
    x = re.split(r'[.](?=\s|$|""")|"""', " ".join(c))[0].strip()
    return (x[:1].upper() + x[1:]).replace("|", "\\|")


def guia():
    """CODIGO.md: o que cada arquivo faz, tirado dos próprios comentários"""
    o = ["# Guia do código", "", "Esta página é montada por programa, a partir do comentário que abre cada arquivo.", "",
         "O addon é Lua 5.1, o do cliente 3.3.5a, sem bibliotecas de terceiros. A ordem de carga está em [`dgfneer.toc`](dgfneer/dgfneer.toc).", ""]
    ha = {f.stem: f for f in (AQUI / "dgfneer").glob("*.lua") if f.name not in FORA}
    grupos = {g: [n for n in l.split() if n in ha] for g, l in GRUPOS.items()}
    grupos["Outros"] = sorted(set(ha) - {n for l in grupos.values() for n in l})
    for g, l in grupos.items():
        if l:
            o += [f"## {g}", "", "| Arquivo | O que faz |", "|---|---|", *(f"| [`{n}.lua`](dgfneer/{n}.lua) | {resumo(ha[n])} |" for n in l), ""]
    o += ["## Testes e ferramentas", "", "Os testes rodam o addon fora do jogo: `jogo.lua` imita o cliente e `testar.py` abre as telas, clica e confere as contas.",
          "Eles usam os preços e as texturas da máquina do autor, que não estão aqui; servem como referência de como cada parte é conferida.", "",
          "| Arquivo | O que faz |", "|---|---|"]
    o += [f"| [`{f.name}`](testes/{f.name}) | {resumo(f).split(' DGF_')[0]} |" for f in sorted((AQUI / "testes").glob("*.py")) if resumo(f)]
    o += ["", "## Montar o pacote", "", "| Arquivo | O que faz |", "|---|---|", *(f"| [`{n}`]({n}) | {resumo(AQUI / n)} |" for n in SOLTOS if n.endswith(".py")), ""]
    return "\n".join(o)


def paginas():
    """As páginas que se leem no GitHub: {caminho a partir da raiz do repositório: texto}. Os textos ficam em addon/publico/."""
    le = lambda n: (AQUI / "publico" / n).read_text(encoding="utf-8").replace("{versao}", versao())
    if f"## {versao()} " not in le("NOVIDADES.md"):
        raise SystemExit(f"Falta contar a {versao()} em addon/publico/NOVIDADES.md")
    return {"README.md": le("RAIZ.md"), "addon/README.md": le("ADDON.md"), "addon/NOVIDADES.md": le("NOVIDADES.md"), "addon/CODIGO.md": guia()}


def versao():
    return re.search(r"## Version: (\S+)", (AQUI / "dgfneer/dgfneer.toc").read_text())[1]


def arquivos():
    """{caminho no repositório: conteúdo}"""
    r = {}
    for f in [*(AQUI / "dgfneer").rglob("*"), *(AQUI / "dgfneer_historico").rglob("*"), *(AQUI / "testes").rglob("*"), *(AQUI / n for n in SOLTOS)]:
        p = f.relative_to(AQUI)
        if f.is_file() and f.name not in FORA and "__pycache__" not in p.parts and not f.name.startswith(".") and f.suffix not in (".novo", ".ok"):
            r[p] = f.read_bytes()
    from empacotar import VAZIO
    for n, t in VAZIO.items():
        r[Path("dgfneer") / n] = t.encode()
    r[Path("dgfneer.zip")] = (RAIZ / "outputs/dgfneer.zip").read_bytes()
    for f in (AQUI / "publico/img").glob("*.webp"):  # prints do jogo, só a janela: sem personagem, nome ou chat
        r[Path("img") / f.name] = f.read_bytes()
    for n, t in paginas().items():
        if n.startswith("addon/"):
            r[Path(n[6:])] = t.encode()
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
    (SITE / "README.md").write_text(paginas()["README.md"], encoding="utf-8")
    for n in ("LICENSE", "NOTICE"):
        shutil.copyfile(AQUI / "publico" / n, SITE / n)
    return len(novo)


def git(*a, check=True):
    r = subprocess.run(["git", *a], cwd=SITE, capture_output=True, text=True)
    if check and r.returncode:
        raise SystemExit(f"git {a[0]}: {r.stderr.strip()}")
    return r


def lancar():
    """Cria a versão em Releases, com o zip e o trecho dela em NOVIDADES.md. Se já existe, não mexe; se falhar, o envio do código já foi feito."""
    gh, v, repo = str(Path.home() / "miniconda3/envs/astronomia/bin/gh"), "v" + versao(), "augustolachini/wow-ah-monitor"
    if subprocess.run([gh, "release", "view", v, "--repo", repo], capture_output=True).returncode == 0:
        return print("Release", v, "já existe")
    novo = re.search(rf"## {re.escape(versao())} .*?\n(.*?)(?=\n## |\Z)", paginas()["addon/NOVIDADES.md"], re.S)[1].strip()
    nota = f"{novo}\n\n**Instalar:** feche o WoW, baixe o `dgfneer.zip` abaixo e copie as duas pastas para `Interface/AddOns`.\n"
    ponta = git("rev-parse", "HEAD").stdout.strip()
    r = subprocess.run([gh, "release", "create", v, str(RAIZ / "outputs/dgfneer.zip"), "--repo", repo, "--target", ponta, "--title", f"dgfneer {versao()}", "--notes", nota], capture_output=True, text=True)
    print("Release:", r.stdout.strip() or r.stderr.strip())


if __name__ == "__main__":
    print(copiar(), "arquivos em", DEST)
    if "--enviar" in sys.argv:
        git("add", "-A", "--", "addon", "README.md", "LICENSE", "NOTICE")
        if git("diff", "--cached", "--quiet", "--", "addon", "README.md", "LICENSE", "NOTICE", check=False).returncode:
            git("commit", "-q", "-m", f"dgfneer {versao()}", "--", "addon", "README.md", "LICENSE", "NOTICE")
        git("push", "-q", "origin", "main")
        print("Enviado: https://github.com/augustolachini/wow-ah-monitor/tree/main/addon")
        lancar()
