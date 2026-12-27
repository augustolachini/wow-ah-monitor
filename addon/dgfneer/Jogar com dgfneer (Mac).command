#!/bin/bash
# dgfneer: busca os preços do ah.nerfed.net, abre o WoW e continua buscando enquanto o jogo estiver aberto
EU="$0"; [ -L "$EU" ] && EU="$(readlink "$EU")"
cd "$(dirname "$EU")" || exit 1
EU="$PWD/$(basename "$EU")"
aberto() { pgrep -fi 'wow\.exe' >/dev/null; }
# conta para o addon: ajudante aberto, busca certa, busca falhou
marca() { printf 'local _, D = ...\nD.ajuda, D.siteVisto, D.siteFalhou = %s, %s, %s\n' "$1" "$2" "$3" > Site.novo && mv -f Site.novo Site.lua; }
# o clique em "Atualizar pelo site" deixa a hora dele no arquivo que o jogo grava ao recarregar
pedido() { grep -hs '"buscar"' ../../../WTF/Account/*/SavedVariables/dgfneer.lua | tr -dc '0-9\n' | sort -n | tail -1; }
# o botão "Copiar código" (Meu perfil) deixa o código no mesmo arquivo: vai para a área de transferência do Mac
copia() { grep -hs '"copiarEm"' ../../../WTF/Account/*/SavedVariables/dgfneer.lua | tr -dc '0-9\n' | sort -n | tail -1; }
copiar() {
  local a c; a="$(grep -ls "\"copiarEm\"\] = $1" ../../../WTF/Account/*/SavedVariables/dgfneer.lua | head -1)"; [ -n "$a" ] || return 1
  c="$(grep '"copiar"' "$a" | grep -oE 'https://augustolachini\.github\.io/wow-ah-monitor/#w=[A-Za-z0-9_-]+' | head -1)"; [ -n "$c" ] || return 1
  printf %s "$c" | pbcopy && echo " $(date +%H:%M) Código do perfil copiado: é só colar no navegador."
}
baixar() {
  echo " Buscando os preços no ah.nerfed.net..."
  if curl -s -L --fail --max-time 180 -o Auc-ScanData.novo "https://ah.nerfed.net/realm/getfile?id=14&faction=2" && [ "$(wc -c < Auc-ScanData.novo)" -gt 1000000 ] && mv -f Auc-ScanData.novo Auc-ScanData.lua; then
    marca "$(date +%s)" "$(date +%s)" nil; echo " $(date +%H:%M) Preços atualizados."
  else
    rm -f Auc-ScanData.novo; marca "$(date +%s)" nil "$(date +%s)"; echo " Não consegui buscar agora. Seguem os preços que já estavam aqui."
  fi
}
echo; echo " dgfneer: abre o WoW com os preços da Auction House atualizados."; echo
if [ ! -e atalho.ok ] && { [ -e "$HOME/Desktop/Jogar com dgfneer.command" ] || ln -s "$EU" "$HOME/Desktop/Jogar com dgfneer.command"; }; then
  echo ok > atalho.ok; echo ' Tem um ícone "Jogar com dgfneer" na tua Mesa. Use ele daqui pra frente.'; echo
fi
baixar
if aberto; then echo " O WoW já está aberto: no jogo, clique em Atualizar pelo site."
elif open -a WoWSilicon 2>/dev/null; then echo " Abrindo o WoW..."
else echo " Abra o WoW do teu jeito de sempre."; fi
echo; echo " Pode minimizar, mas deixe esta janela aberta: é ela que busca online quando tu clica em Atualizar pelo site."
viu=0; fora=0; n=0; feito="$(pedido)"; copiado="$(copia)"
while sleep 2; do
  p="$(pedido)"
  if [ -n "$p" ] && [ "$p" != "$feito" ]; then feito="$p"; echo " Pedido do jogo."; baixar; fi
  p="$(copia)"
  if [ -n "$p" ] && [ "$p" != "$copiado" ] && copiar "$p"; then copiado="$p"; fi
  n=$((n + 1))
  if [ $((n % ${DGF_VOLTAS:-20})) = 0 ]; then
    if aberto; then viu=1; fora=0; else fora=$((fora + 1)); { [ $viu = 1 ] || [ $fora -ge 20 ]; } && break; fi
  fi
  [ $n -ge 3600 ] && { n=0; baixar; }
done
marca 0 nil nil
echo " O jogo fechou. Até a próxima."
