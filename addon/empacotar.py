"""Monta outputs/dgfneer.zip: um addon só, igual para todo mundo, com o histórico de preços da nossa coleta (pasta dgfneer_historico).

Leva também o último scan feito no jogo em cada facção (pronto.py): quem instala já abre com preços e oportunidades.
O preço baixado do nerfed fica de fora: cada pessoa baixa no PC dela.
"""
import pathlib
import zipfile

A = pathlib.Path(__file__).resolve().parent / "dgfneer"
H = A.with_name("dgfneer_historico")
S = A.parents[1] / "outputs" / "dgfneer.zip"
# mesmo que a pasta do projeto tenha preços baixados, o zip sai sem eles
VAZIO = {"Auc-ScanData.lua": "AucScanData = nil\n", "Site.lua": "local _, D = ...\nD.site = nil\n"}
LEIA = """dgfneer - Auction House para WoW 3.3.5a (Warmane, Lordaeron, Alliance e Horde)

INSTALAR (uma vez so)
1. Feche o WoW.
2. Copie as pastas "dgfneer" e "dgfneer_historico" para dentro de Interface/AddOns, na pasta do WoW.
3. Entre na pasta "dgfneer" e abra "Jogar com dgfneer (Windows)" ou "Jogar com dgfneer (Mac)".
   Ele cria um icone na Area de Trabalho, busca os precos e abre o jogo.

   Se o Windows mostrar um aviso azul: Mais informacoes, Executar assim mesmo.
   Se o Mac bloquear: Ajustes, Privacidade e Seguranca, Abrir Mesmo Assim.

JOGAR
Abra sempre pelo icone "Jogar com dgfneer". Os precos ja entram atualizados.
Pode minimizar a janela preta, mas deixe ela aberta enquanto joga.
Dentro do jogo, em "Atualizar precos", "Atualizar pelo site" busca online na hora. Em uns 10 segundos aparece
o botao "Carregar agora" no alto da tela: clique nele e fale com o leiloeiro de novo.
Se preferir, "Escanear AH" faz tudo dentro do jogo, em uns 20 minutos.

O QUE TEM
Auction House com filtros, bid e buyout, Meus bids, Meus anuncios, Vender,
Listas de compras, Historico e Oportunidades. Alt+clique num item da bag abre a venda.
Em "Opcoes" da para trocar o idioma para ingles (English).

O HISTORICO
Em Lordaeron, na Alliance e na Horde, ja vem tudo pronto na pasta "dgfneer_historico": o ultimo scan da AH, as oportunidades,
o preco normal, as vendas por dia e o grafico de cada item. Nao precisa escanear para comecar.
O alto da janela diz de quando sao os precos. Escaneie ou atualize quando quiser os de agora.
Se aparecer "Falta a pasta dgfneer_historico", copie essa pasta tambem e ligue as duas na lista de AddOns.
Em outro reino comeca vazio e cresce no teu PC a cada dia que tu escaneia. Com 3 dias aparece o preco normal e as oportunidades.
Nada e enviado para ninguem.
"""
with zipfile.ZipFile(S, "w", zipfile.ZIP_DEFLATED) as z:
    for f in [*sorted(A.rglob("*")), *sorted(H.rglob("*"))]:
        if not f.is_file() or f.name.startswith(".") or f.suffix in (".novo", ".ok"):
            continue
        i = zipfile.ZipInfo.from_file(f, str(f.relative_to(A.parent)))
        i.compress_type = zipfile.ZIP_DEFLATED
        z.writestr(i, VAZIO.get(f.name) or f.read_bytes())
    i = zipfile.ZipInfo("LEIA-ME.txt")  # data fixa: sem mudança, o zip sai idêntico
    i.compress_type, i.external_attr = zipfile.ZIP_DEFLATED, 0o644 << 16
    z.writestr(i, LEIA.replace("\n", "\r\n"))
print(S, S.stat().st_size // 1024, "KB")
