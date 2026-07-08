#!/usr/bin/env bash
# MCP server, Claude Desktop'a hiç dokunulmadan komut satırından denenir: el sıkışılır,
# araçlar listelenir, CPU/RAM metrikleri ve namespace'ler çekilir. Server, Claude Desktop'ın
# kullanacağı kısıtlı PATH ortamının aynısıyla çalıştırılır.
set -uo pipefail

NPX="${NPX:-$(command -v npx)}"
KCFG="${KUBECONFIG:-$HOME/.kube/config}"
NPXDIR="$(dirname "$NPX")"
OUT="$(mktemp)"

echo "npx       : $NPX"
echo "kubeconfig: $KCFG"
echo "deneniyor... (~10 sn)"
echo

# Server, stdin kapandığında hemen çıkar. Erken kapanmaması için sona kısa bir bekleme eklenir.
( printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test-mcp","version":"0"}}}' \
  '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"pods_top","arguments":{}}}' \
  '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"namespaces_list","arguments":{}}}' ; \
  sleep 8 ) \
| env -i PATH="$NPXDIR:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" HOME="$HOME" \
    "$NPX" -y kubernetes-mcp-server@latest --kubeconfig "$KCFG" >"$OUT" 2>/dev/null

python3 - "$OUT" <<'PY'
import json, sys
lines = [l for l in open(sys.argv[1]) if l.strip()]
if not lines:
    print("Server'dan cevap gelmedi.")
    print("  minikube durumu  -> minikube status")
    print("  cluster erisimi  -> kubectl get nodes")
    sys.exit(1)
ok = True
for l in lines:
    try:
        m = json.loads(l)
    except Exception:
        continue
    rid, err = m.get("id"), m.get("error")
    if err:
        ok = False
        print(f"  id={rid} hata: {err.get('message')}")
        continue
    r = m.get("result", {})
    if rid == 1:
        si = r.get("serverInfo", {})
        print(f"server ayakta: {si.get('name')} {si.get('version')}")
    elif rid == 2:
        print(f"{len(r.get('tools', []))} arac bildirildi")
    elif rid == 3:
        c = r.get("content", []); txt = c[0].get("text", "") if c else ""
        print("CPU/RAM (pods_top):")
        for ln in txt.splitlines()[:8]:
            print("  " + ln)
    elif rid == 4:
        print("namespace listesi alinabiliyor")
print("\nSonuclar tamamsa Claude Desktop'ta da calisir." if ok else "\nBazi cagrilar hata verdi.")
PY
rm -f "$OUT"
