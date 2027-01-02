"""Monta outputs/dgfneer.zip: um addon só, igual para todo mundo, com o histórico de preços da nossa coleta (pasta dgfneer_historico).

Leva também o último scan feito no jogo em cada facção (pronto.py): quem instala já abre com preços e oportunidades.
O preço baixado fica de fora: cada pessoa baixa no PC dela.
"""
import pathlib
import zipfile

A = pathlib.Path(__file__).resolve().parent / "dgfneer"
H = A.with_name("dgfneer_historico")
S = A.parents[1] / "outputs" / "dgfneer.zip"
# mesmo que a pasta do projeto tenha preços baixados, o zip sai sem eles
VAZIO = {"Auc-ScanData.lua": "AucScanData = nil\n", "Site.lua": "local _, D = ...\nD.site = nil\n"}
LEIA = """dgfneer - Auction House para WoW 3.3.5a (Warmane, Lordaeron, Alliance e Horde)

INSTALAR
1. Feche o WoW.
2. Copie as pastas "dgfneer" e "dgfneer_historico" para dentro de Interface/AddOns, na pasta do WoW.
3. Abra o jogo como sempre e fale com o leiloeiro. A janela abre sozinha. Longe da AH, digite /dgf.

Ja vem com precos. Para ter os de agora, clique em "Escanear AH" dentro do jogo (uns 20 minutos).

O QUE TEM
Auction House com filtros, bid e buyout, Meus bids, Meus anuncios, Vender,
Listas de compras, Historico e Oportunidades. Alt+clique num item da bag abre a venda.
No alto da janela ficam as partes: Auction House, Dungeons e Raids, Personagem e Opcoes.

DUNGEONS E RAIDS
Todas as 58 dungeons e as 23 raids de vanilla, TBC e Wrath: mapa com o caminho ate cada boss (clique no boss e a luz anda ate ele),
como matar, loot, quests que faltam e como chegar na entrada. Dentro da dungeon, aperte M: abre o nosso mapa.
A seta amarela e tu. O caminho inteiro fica ao fundo, em azul; o trecho ate o boss escolhido fica por cima.
Nas dungeons de vanilla e TBC o jogo nao informa a posicao: o dgfneer calcula pelo teu movimento. Se a seta sair do
lugar, clique em "Estou aqui" e depois no ponto certo do mapa.
O botao "Mapa do jogo" volta ao mapa normal.

Em Dungeons, clique em "Onde melhorar": mostra as dungeons ate 10 niveis acima ou abaixo do teu com peca melhor do que a tua.
Raids ficam a parte, no botao Raids.

OPCIONAIS (vem desligados; ligue em Opcoes > Dungeons e grupo)
- Avisos de boss (dungeons e raids): diz o que fazer na hora do golpe, com barras de tempo. Nao precisa do DBM; se tu tiver
  o DBM, avisa so onde ele nao cobre. Os tempos sao aprendidos enquanto tu joga.
- Avisar que nao posso agir: stun, fear, silence ou sheep em ti viram um aviso em ingles para a party, raid ou battleground.

Em "Opcoes" da para trocar o idioma para ingles (English).

O HISTORICO
Em Lordaeron, na Alliance e na Horde, ja vem tudo pronto na pasta "dgfneer_historico": o ultimo scan da AH, as oportunidades,
o preco normal, as vendas por dia e o grafico de cada item. Nao precisa escanear para comecar.
O alto da janela diz de quando sao os precos. Escaneie quando quiser os de agora.
Se aparecer "Falta a pasta dgfneer_historico", copie essa pasta tambem e ligue as duas na lista de AddOns.
Em outro reino comeca vazio e cresce no teu PC a cada dia que tu escaneia. Com 3 dias aparece o preco normal e as oportunidades.
Nada e enviado para ninguem.

USO LIVRE
Use, copie, mude e compartilhe como quiser. Se repassar, mantenha a mesma liberdade para os outros (arquivos LICENSE e NOTICE).

EXTRA, SO SE QUISER: ATUALIZAR PELO SITE
Traz em segundos os precos de um scan ja pronto. Precisa de um programa aberto junto com o jogo.
1. Na pasta "dgfneer", abra "Jogar com dgfneer (Windows)" ou "Jogar com dgfneer (Mac)" e deixe a janela dele aberta.
   Aviso azul no Windows: Mais informacoes, Executar assim mesmo.
   Mac bloqueou: Ajustes, Privacidade e Seguranca, Abrir Mesmo Assim.
2. No jogo, em "Opcoes", ligue "Atualizar pelo site (extra)".
3. Em "Atualizar precos", clique em "Atualizar pelo site". Em uns 10 segundos aparece "Carregar agora" no alto da tela.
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
    for n in ("LICENSE", "NOTICE"):  # a GPL pede que os dois acompanhem cada cópia
        k = zipfile.ZipInfo("dgfneer/" + n)
        k.compress_type, k.external_attr = zipfile.ZIP_DEFLATED, 0o644 << 16
        z.writestr(k, (pathlib.Path(__file__).resolve().parent / "publico" / n).read_bytes())
    z.writestr(i, LEIA.replace("\n", "\r\n"))
print(S, S.stat().st_size // 1024, "KB")
