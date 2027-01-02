# Guia do código

Esta página é montada por programa, a partir do comentário que abre cada arquivo.

O addon é Lua 5.1, o do cliente 3.3.5a, sem bibliotecas de terceiros. A ordem de carga está em [`dgfneer.toc`](dgfneer/dgfneer.toc).

## Base e janela

| Arquivo | O que faz |
|---|---|
| [`Nucleo.lua`](dgfneer/Nucleo.lua) | Base do addon (dinheiro, banco, eventos) |
| [`Janela.lua`](dgfneer/Janela.lua) | Janela principal: faixa do título, menu ao lado e uma tela por vez, como no site |
| [`Tema.lua`](dgfneer/Tema.lua) | Peças visuais de todas as telas: cores, botões, listas ordenáveis e ícones, nos visuais Blizzard e dgfneer |
| [`Opcoes.lua`](dgfneer/Opcoes.lua) | Opções: um clique troca o valor; tudo fica salvo |
| [`Atalho.lua`](dgfneer/Atalho.lua) | Dois jeitos de abrir fora da AH: o goblin no minimapa e a página em Interface > AddOns |
| [`Ingles.lua`](dgfneer/Ingles.lua) | Textos em inglês |
| [`Dicas.lua`](dgfneer/Dicas.lua) | Preço na dica de qualquer item e lucro na janela de profissão |
| [`Antes.lua`](dgfneer/Antes.lua) | O arquivo de preços baixado usa o mesmo nome global do Auctioneer: guarda o dele e devolve depois (LerPrecos.lua) |

## Auction House: comprar

| Arquivo | O que faz |
|---|---|
| [`Lista.lua`](dgfneer/Lista.lua) | Auction House anúncio por anúncio, como na janela original: categorias ao lado, filtros em cima e a comparação com o preço normal |
| [`Comprar.lua`](dgfneer/Comprar.lua) | Comprar: procura um item, mostra cada preço numa linha (lucro só daquela linha, custo acumulado) e compra um anúncio por clique |
| [`Revender.lua`](dgfneer/Revender.lua) | Revender: a lista do que compensa comprar e revender em um dia, com os ajustes da regra |
| [`Oportunidades.lua`](dgfneer/Oportunidades.lua) | Oportunidades: o que comprar para revender (coisas que vendem sempre, armas e armaduras), o que criar com a tua profissão e o que vender caro |
| [`Parecidos.lua`](dgfneer/Parecidos.lua) | Item sem histórico: o que custa a mesma peça com outros stats, o que tem de parecido à venda e se os stats combinam |
| [`Concorrentes.lua`](dgfneer/Concorrentes.lua) | Na AH agora: quem mais vende o item escolhido em Vender, onde o teu anúncio entra na fila e se compensa comprar o barato para revender |
| [`Listas.lua`](dgfneer/Listas.lua) | Listas de compras e buscas recentes: vários itens com o menor preço de agora numa tela só |
| [`Bids.lua`](dgfneer/Bids.lua) | Meus bids: onde tu deu bid, se ainda está ganhando, e cobrir ou comprar dali mesmo |

## Auction House: vender

| Arquivo | O que faz |
|---|---|
| [`Vender.lua`](dgfneer/Vender.lua) | Minha bag: vender, segurar ou testar cada item, com preço sugerido e anúncio pronto |
| [`Anuncios.lua`](dgfneer/Anuncios.lua) | Meus anúncios: o que já vendeu, o que alguém cobriu por menos e cancelar com um clique |
| [`Oficina.lua`](dgfneer/Oficina.lua) | Oficina: o que dá lucro criar com as tuas profissões, com os preços da AH |
| [`Desencantar.lua`](dgfneer/Desencantar.lua) | Quanto rende desencantar, em média, com os preços de agora |

## Preços e contas

| Arquivo | O que faz |
|---|---|
| [`Regras.lua`](dgfneer/Regras.lua) | As contas do site (regras.py, livro.py e sinal_venda.py), em cobre por unidade |
| [`Scan.lua`](dgfneer/Scan.lua) | Scan da AH inteira |
| [`TelaScan.lua`](dgfneer/TelaScan.lua) | Scan: pegar a AH inteira, ver o andamento e os scans guardados |
| [`Consulta.lua`](dgfneer/Consulta.lua) | Uma fila só para falar com a Auction House: respeita o intervalo do Warmane, espera nomes atrasados e repete se falhar |
| [`Vivo.lua`](dgfneer/Vivo.lua) | Preços sozinhos: com a AH e o dgfneer abertos, confere um item por vez enquanto a fila está livre |
| [`Historico.lua`](dgfneer/Historico.lua) | Histórico de um item: menor preço de cada dia guardado e o que tu já anunciou dele |
| [`LerPrecos.lua`](dgfneer/LerPrecos.lua) | Lê o arquivo de preços baixado e deixa pronto como D.site |

## Dungeons e raids

| Arquivo | O que faz |
|---|---|
| [`Dungeons.lua`](dgfneer/Dungeons.lua) | Dungeons: lista por nível, mapa com o caminho que anda de boss em boss, como matar, loot, quests e como chegar |
| [`Posicao.lua`](dgfneer/Posicao.lua) | Onde o jogador está nas dungeons em que o jogo não informa (todas as de vanilla e TBC) |
| [`Melhorias.lua`](dgfneer/Melhorias.lua) | Melhorias: quais dungeons até 10 níveis para cima ou para baixo têm peça melhor do que a equipada, para a build em uso |
| [`Avisos.lua`](dgfneer/Avisos.lua) | Avisos de boss nas dungeons e raids: o que fazer na hora em que o boss conjura, e a barra da próxima vez |
| [`Grupo.lua`](dgfneer/Grupo.lua) | Avisa o grupo, sempre em inglês, quando tu não pode agir (stun, fear, silence, sheep...) |

## Personagem

| Arquivo | O que faz |
|---|---|
| [`Perfil.lua`](dgfneer/Perfil.lua) | Meu perfil: junta personagem, bag e banco num código para colar no site |
| [`Qr.lua`](dgfneer/Qr.lua) | QR code em Lua puro (modo byte, correção L), seguindo a norma ISO/IEC 18004 |

## Dados, gerados por programa

| Arquivo | O que faz |
|---|---|
| [`DungeonsDados.lua`](dgfneer/DungeonsDados.lua) | Gerado por codigo/dungeons/gera.py |
| [`PosicaoDados.lua`](dgfneer/PosicaoDados.lua) | Gerado por codigo/dungeons/posicao.py: chão de cada dungeon que o jogo não mapeia, NPCs e entradas |
| [`MelhoriasDados.lua`](dgfneer/MelhoriasDados.lua) | Gerado por codigo/melhorias_addon.py |
| [`ControleDados.lua`](dgfneer/ControleDados.lua) | Gerado por codigo/dungeons/controle.py: magias que tiram o controle (diferenças em base 36) |
| [`Equip.lua`](dgfneer/Equip.lua) | Armas e armaduras: item, raridade, item level e tipo |
| [`Receitas.lua`](dgfneer/Receitas.lua) | Receitas do jogo, geradas por codigo/receitas_addon.py: feitiço,treinador,skill,cria:un,reagentes |

## Testes e ferramentas

Os testes rodam o addon fora do jogo: `jogo.lua` imita o cliente e `testar.py` abre as telas, clica e confere as contas.
Eles usam os preços e as texturas da máquina do autor, que não estão aqui; servem como referência de como cada parte é conferida.

| Arquivo | O que faz |
|---|---|
| [`alinhamento.py`](testes/alinhamento.py) | Texto no centro do que se vê de cada botão, em todas as telas do visual Blizzard |
| [`amigo.py`](testes/amigo.py) | PC do amigo: zip sem dados + arquivo de preços baixado |
| [`arvore.py`](testes/arvore.py) | Árvore de categorias da Auction House, aberta em cada nível |
| [`avisos.py`](testes/avisos.py) | Avisos de boss e "não posso agir": desligados de fábrica, canal certo, inglês, tempos aprendidos, DBM |
| [`compara_site.py`](testes/compara_site.py) | Gera outputs/cmp_tmp.json: cinco personagens, a lista do addon e o código de cada um, para comparar com o site no navegador |
| [`concorrentes.py`](testes/concorrentes.py) | Vender: quadro Na AH agora, barato solto que não derruba o preço, e o caminho até a compra |
| [`desencantar.py`](testes/desencantar.py) | Oficina com Tailoring e Enchanting: criar e desencantar, desencantar o que está na bag |
| [`detalhe.py`](testes/detalhe.py) | Detalhes dentro da Auction House, menu Detalhes e o caminho Oportunidades -> AH |
| [`dicas.py`](testes/dicas.py) | Dica completa ao passar o mouse, X que reage e os caminhos para a Auction House |
| [`donos.py`](testes/donos.py) | O nome do vendedor chega depois do anúncio: a busca espera por ele antes de trocar de página |
| [`dungeons.py`](testes/dungeons.py) | Módulo Dungeons: dados, lista, caminho animado, loot, quests, como chegar, tecla M e progresso |
| [`encaixe.py`](testes/encaixe.py) | Convivência com as janelas do jogo |
| [`faccao.py`](testes/faccao.py) | Cada facção só vê os seus dados, e trocar de personagem não perde nada |
| [`feedback.py`](testes/feedback.py) | Feedback de 01/01/2027: filtro de nível, Tab, campos de dinheiro, itens sem histórico, stats que combinam e o site como extra |
| [`filtros.py`](testes/filtros.py) | Filtros de Oportunidades conferidos com conta à parte, direto dos anúncios |
| [`fonte.py`](testes/fonte.py) | Largura de um texto numa fonte TTF, em pontos (só o que o teste de alinhamento precisa) |
| [`giro.py`](testes/giro.py) | Revender: regra dos degraus contra uma conta à parte, cor e parada nas duas telas, compra seguindo o plano |
| [`goblin.py`](testes/goblin.py) | Passa o desenho inputs/arte/goblin.svg para as imagens do site e do addon |
| [`grafico.py`](testes/grafico.py) | Gráfico do histórico no detalhe do item |
| [`icones.py`](testes/icones.py) | Desenha os ícones do menu (traço branco; a cor é dada no jogo) |
| [`instalacao.py`](testes/instalacao.py) | Primeira instalação: nada escaneado, nada salvo |
| [`mapa_loot.py`](testes/mapa_loot.py) | Mouse na bola do boss: drops da dificuldade certa, os que melhoram a build primeiro, e nada grande demais |
| [`medir_print.py`](testes/medir_print.py) | Mede num print do jogo se o texto está no centro da caixa |
| [`melhorias.py`](testes/melhorias.py) | Melhorias: peças de dungeon melhores do que as equipadas, para a build |
| [`novo.py`](testes/novo.py) | Funções da 0.6: bids, bid com valor, várias compras, venda com bid, arrastar, cancelar cobertos, listas, histórico, dicas, opções |
| [`oficina.py`](testes/oficina.py) | Oficina: compara com a mesma conta feita em Python, lê as receitas da janela da profissão e desenha |
| [`oport.py`](testes/oport.py) | Oportunidades: confere as faixas com uma conta feita à parte e desenha cada aba |
| [`ordem.py`](testes/ordem.py) | Todas as listas com títulos clicáveis: cada coluna ordena, inverte e volta, sem perder linha |
| [`ordem_def.py`](testes/ordem_def.py) | Função VER: clica em todos os títulos da tela aberta e confere a ordem (usada por ordem.py e novo.py) |
| [`percurso.py`](testes/percurso.py) | Percurso de verdade: lê o dgLog do jogador e refaz os passos (linha reta entre duas leituras) |
| [`perfil.py`](testes/perfil.py) | Perfil (código e botão Copiar), ícone do minimapa e página de Interface |
| [`png.py`](testes/png.py) | Lê e grava PNG sem biblioteca |
| [`posicao.py`](testes/posicao.py) | Posição calculada: um jogador percorre o caminho de cada dungeon e a conta tem de seguir |
| [`roteiro.py`](testes/roteiro.py) | Passeio pela Auction House: escanear, buscar, comprar e vender, tela por tela |
| [`seta_eu.py`](testes/seta_eu.py) | Desenha dgfneer/img/eu.tga: a seta do jogador no mapa (aponta para cima) |
| [`stats.py`](testes/stats.py) | Passa as armas e armaduras reais do jogo (stats fixos) pela regra de stats: as que a Blizzard fez quase nunca deviam dar "não combinam" |
| [`sumiu.py`](testes/sumiu.py) | O anúncio barato some entre o scan e o clique: a lista, os detalhes e Oportunidades têm de se corrigir |
| [`testar.py`](testes/testar.py) | Roda o dgfneer fora do jogo com os anúncios reais do último scan, confere as contas com o Python do site e desenha as telas em html |
| [`texturas.py`](testes/texturas.py) | Gera as texturas do dgfneer (TGA 32 bits, branco; a cor é dada no jogo) |
| [`vivo.py`](testes/vivo.py) | Preços e listas que se atualizam sozinhos, e tirar um anúncio da AH |
| [`volta.py`](testes/volta.py) | Sair da Auction House desliga os três filtros e a pesquisa continua inteira |

## Montar o pacote

| Arquivo | O que faz |
|---|---|
| [`atualizador.py`](atualizador.py) | Copia o addon do projeto para o WoW (só o que mudou) e passa a vez para o "Jogar com dgfneer" do addon, que busca os preços e abre o jogo |
| [`empacotar.py`](empacotar.py) | Monta outputs/dgfneer.zip: um addon só, igual para todo mundo, com o histórico de preços da nossa coleta (pasta dgfneer_historico) |
| [`pronto.py`](pronto.py) | Põe no addon o último scan completo de cada facção feito no jogo, para quem instala já abrir com preços e oportunidades |
| [`repositorio.py`](repositorio.py) | Copia o addon para a pasta addon/ do repositório wow-ah-monitor (o mesmo do site) e, com --enviar, manda para o GitHub |
