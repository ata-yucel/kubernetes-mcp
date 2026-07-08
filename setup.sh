#!/usr/bin/env bash
# Claude Desktop için MCP kurulumunu kolaylaştıran yardımcı betik (macOS).
# Gerekenler kontrol edilir, minikube ve metrics-server hazırlanır, ardından
# yapıştırmaya hazır config bloğu ekrana basılır.
set -uo pipefail

echo "Gerekli araçlar kontrol ediliyor:"
MISSING=0
for c in minikube kubectl npx; do
  if command -v "$c" >/dev/null 2>&1; then
    echo "  var   $c -> $(command -v "$c")"
  else
    echo "  YOK   $c"; MISSING=1
  fi
done
[ "$MISSING" = 1 ] && { echo "Eksik olanlar kurulduktan sonra betik yeniden çalıştırılmalıdır."; exit 1; }

echo; echo "minikube:"
if minikube status >/dev/null 2>&1; then
  echo "  çalışıyor."
else
  echo "  kapalı, başlatılıyor..."
  minikube start
fi

echo; echo "metrics-server (CPU/RAM verisi için):"
minikube addons enable metrics-server >/dev/null 2>&1 \
  && echo "  açıldı; metrikler birkaç dakika sonra gelir." \
  || echo "  zaten açık görünüyor."

NPX="$(command -v npx)"
KCFG="${KUBECONFIG:-$HOME/.kube/config}"
NPXDIR="$(dirname "$NPX")"
PATHVAL="$NPXDIR:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

echo
echo "Aşağıdaki blok Claude Desktop config dosyasına eklenir:"
echo "  ~/Library/Application Support/Claude/claude_desktop_config.json"
echo "  (Dosyada başka ayarlar bulunuyorsa silinmemeli, yalnızca mcpServers eklenmelidir.)"
echo "-----------------------------------------------------------"
cat <<EOF
{
  "mcpServers": {
    "kubernetes": {
      "command": "$NPX",
      "args": ["-y", "kubernetes-mcp-server@latest", "--kubeconfig", "$KCFG"],
      "env": { "PATH": "$PATHVAL" }
    }
  }
}
EOF
echo "-----------------------------------------------------------"
echo
echo "Sonrasında Claude Desktop tamamen kapatılıp (Cmd+Q) yeniden açılır."
echo "Doğrulama için: ./test-mcp.sh"
