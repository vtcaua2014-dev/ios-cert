#!/bin/sh
# Baixa um .ipa direto no iPhone (a-Shell / a-Shell mini).
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/vtcaua2014-dev/ios-cert/main/ashell/ipa.sh | sh -s -- "LINK_DO_IPA"
#   (opcional) --app altstore|sidestore|trollstore   envia o link ao instalador
#   (opcional) --name arquivo.ipa                    nome do arquivo salvo
#
# O arquivo fica em ~/Documents/ipa (pasta "a-Shell" no app Arquivos).

set -eu

DEST="${IPA_DIR:-$HOME/Documents/ipa}"
URL=""; APP=""; NAME=""

die() { echo "Erro: $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --app)  [ $# -ge 2 ] || die "--app precisa de um valor"; APP="$2"; shift 2 ;;
    --name) [ $# -ge 2 ] || die "--name precisa de um valor"; NAME="$2"; shift 2 ;;
    -h|--help) sed -n '2,10p' "$0" 2>/dev/null || true; exit 0 ;;
    *) URL="$1"; shift ;;
  esac
done

if [ -z "$URL" ]; then
  printf 'Link do .ipa: '
  read -r URL </dev/tty 2>/dev/null || die "passe o link como argumento (veja o uso no topo do script)"
fi

case "$URL" in
  http://*|https://*) ;;
  *) die "o link precisa começar com http:// ou https://" ;;
esac

if [ -z "$NAME" ]; then
  NAME=$(printf '%s' "$URL" | sed 's/[?#].*//; s|.*/||')
fi
NAME=$(printf '%s' "$NAME" | tr -c 'A-Za-z0-9._-' '_')
case "$NAME" in
  *.ipa) ;;
  *) NAME="${NAME:-app}.ipa" ;;
esac

mkdir -p "$DEST"
OUT="$DEST/$NAME"

echo "Baixando para $OUT"
# -C - retoma o download se o a-Shell for fechado no meio
curl -fL --retry 3 -C - --progress-bar -o "$OUT.part" "$URL" || die "falha no download (o link expirou ou exige login?)"
mv "$OUT.part" "$OUT"

# Um .ipa é um zip com Payload/<App>.app/
if command -v unzip >/dev/null 2>&1; then
  unzip -l "$OUT" 2>/dev/null | grep -q 'Payload/[^/]*\.app/' \
    || { rm -f "$OUT"; die "o arquivo baixado não é um .ipa válido (talvez seja uma página HTML)"; }
else
  [ "$(head -c 2 "$OUT")" = "PK" ] || { rm -f "$OUT"; die "o arquivo baixado não é um .ipa válido"; }
fi

SIZE=$(wc -c < "$OUT" | tr -d ' ')
echo "OK: $NAME ($SIZE bytes)"

enc() { printf '%s' "$1" | sed 's/%/%25/g; s/&/%26/g; s/?/%3F/g; s/=/%3D/g; s/#/%23/g; s/+/%2B/g; s/ /%20/g'; }

case "$APP" in
  "")
    if command -v open >/dev/null 2>&1; then
      echo "Abrindo a folha de compartilhar: escolha AltStore, Sideloadly, TrollStore ou 'Salvar em Arquivos'."
      open "$OUT" || echo "Abra manualmente: Arquivos > a-Shell > ipa > $NAME"
    else
      echo "Abra manualmente: Arquivos > a-Shell > ipa > $NAME"
    fi ;;
  altstore)  open "altstore://install?url=$(enc "$URL")" ;;
  sidestore) open "sidestore://install?url=$(enc "$URL")" ;;
  trollstore) open "apple-magnifier://install?url=$(enc "$URL")" ;;
  *) die "--app deve ser altstore, sidestore ou trollstore" ;;
esac
