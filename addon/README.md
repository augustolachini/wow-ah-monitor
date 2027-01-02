# dgfneer 0.19.5

Addon para **World of Warcraft 3.3.5a** (Warmane, Lordaeron, Alliance e Horde). Auction House, dungeons e raids e perfil do personagem numa janela só, em português ou inglês.

[**Baixar o dgfneer.zip**](https://github.com/augustolachini/wow-ah-monitor/raw/main/addon/dgfneer.zip) · [Novidades](NOVIDADES.md) · [Guia do código](CODIGO.md)

![Loot de uma dungeon, com o boss de cada item e quanto ele melhora a build](img/loot.webp)

## Instalar

1. Feche o WoW.
2. Copie as pastas `dgfneer` e `dgfneer_historico` para dentro de `Interface/AddOns`.
3. Abra o jogo e fale com o leiloeiro: a janela abre sozinha. Longe da AH, digite `/dgf`.

Para atualizar, troque as duas pastas pelas novas. O que tu salvou continua lá.

## O que ele faz

### Auction House
- Busca com filtros, bid e buyout, e o preço de cada unidade ao lado do preço da pilha.
- **Oportunidades:** o que comprar para revender, quanto gastar e quanto sobra.
- **Vender:** preço sugerido para cada item da bag. Alt+clique no item abre a venda.
- Meus anúncios, Meus bids, listas de compras e histórico de cada item.
- **Oficina:** o que dá lucro criar com as tuas profissões.

### Dungeons e raids
- 58 dungeons e 23 raids, com o caminho até cada boss, como matar e como chegar na entrada.
- **Loot:** todos os itens com boss e tipo. Brilho verde no que é melhor que o teu, para a tua build.
- **Quests:** as que faltam, quem dá e as recompensas.
- **Onde melhorar:** as dungeons perto do teu nível que têm peça melhor do que a tua.
- Dentro da dungeon, a tecla **M** abre o mapa com a tua posição.

![Mapa com o caminho até cada boss](img/mapa.webp)

![Lista das dungeons para o teu nível, com as quests que faltam](img/dungeons.webp)

### Opcionais, desligados de fábrica
- **Avisos de boss:** o que fazer na hora do golpe. Funciona sem o DBM.
- **Avisar que não posso agir:** conta ao grupo, em inglês, quando tu leva stun, fear, silence ou sheep.

Ligue em Opções > Dungeons e grupo.

## Perguntas comuns

**Preciso escanear a AH para começar?**
Não. Em Lordaeron ele já vem com preços das duas facções. O alto da janela diz de quando são. Para ter os de agora, clique em "Escanear AH" (uns 20 minutos).

**Funciona em outro reino?**
Sim, mas começa sem preços. Depois de 3 dias com scan aparecem o preço normal e as oportunidades.

**A seta do mapa está no lugar errado.**
Nas dungeons de vanilla e TBC o jogo não informa a posição, então o addon calcula pelo teu movimento. Clique em "Estou aqui" e depois no ponto certo do mapa. Mount Hyjal e Underbog ainda são os lugares mais fracos.

**Apareceu "Falta a pasta dgfneer_historico".**
Copie também essa pasta e ligue as duas na lista de AddOns.

**Ele envia alguma coisa minha?**
Não envia nada para a internet. No jogo, o grupo vê duas coisas: um ping no minimapa ao entrar em dungeon antiga (serve para calcular a posição) e, só se tu ligar, o aviso de stun.

**O que é "Atualizar pelo site"?**
Um extra que traz os preços em segundos, sem escanear. Abra "Jogar com dgfneer" (Windows ou Mac), que fica na pasta do addon, deixe aberto e ligue a opção no jogo.

## Créditos

- Posições e quests: [AzerothCore](https://www.azerothcore.org/) (GPL).
- Loot: AtlasLoot e AzerothCore.
- Ideia do ping no minimapa: Advanced Maps, de [Zugbonk](https://www.zugbonk.com).

Projeto de fã, sem ligação com a Blizzard Entertainment nem com o Warmane.
