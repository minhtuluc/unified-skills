#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG_ROOT="${HOME}/.gemini/config"
SKILLS_DIR="${CFG_ROOT}/skills"
STAMP="$(date +%Y%m%d-%H%M%S)"
WITH_MCP=0

for arg in "$@"; do
  case "$arg" in
    --with-mcp) WITH_MCP=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [--with-mcp]

Installs config/GEMINI.md and the 12 global skills into ~/.gemini/config/.
  --with-mcp   Merge config/mcp_config.template.json into ~/.gemini/config/mcp_config.json
               (expands {{USER_HOME}} -> $HOME and serena.exe -> serena).
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

mkdir -p "$CFG_ROOT" "$SKILLS_DIR"

if [ -f "${CFG_ROOT}/GEMINI.md" ]; then
  cp "${CFG_ROOT}/GEMINI.md" "${CFG_ROOT}/GEMINI.md.bak-${STAMP}"
  echo "[i] Backed up existing GEMINI.md -> ${CFG_ROOT}/GEMINI.md.bak-${STAMP}"
fi
cp "${REPO_ROOT}/config/GEMINI.md" "${CFG_ROOT}/GEMINI.md"
echo "[+] Installed ${CFG_ROOT}/GEMINI.md"

count=0
for dir in "${REPO_ROOT}/skills/"*; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  rm -rf "${SKILLS_DIR:?}/${name}"
  cp -R "$dir" "${SKILLS_DIR}/${name}"
  count=$((count + 1))
done
echo "[+] Installed ${count} global skills -> ${SKILLS_DIR}"

if [ "$WITH_MCP" -eq 1 ]; then
  if ! command -v python3 >/dev/null 2>&1; then
    echo "[!] python3 is required for --with-mcp JSON merge." >&2
    exit 1
  fi
  if [ -f "${CFG_ROOT}/mcp_config.json" ]; then
    cp "${CFG_ROOT}/mcp_config.json" "${CFG_ROOT}/mcp_config.json.bak-${STAMP}"
    echo "[i] Backed up existing mcp_config.json -> ${CFG_ROOT}/mcp_config.json.bak-${STAMP}"
  fi
  python3 - "$REPO_ROOT/config/mcp_config.template.json" "$CFG_ROOT/mcp_config.json" "$HOME" <<'PY'
import json, os, sys

tpl_path, dst_path, home = sys.argv[1], sys.argv[2], sys.argv[3]
with open(tpl_path, "r", encoding="utf-8") as f:
    tpl = json.load(f)

if os.path.exists(dst_path):
    with open(dst_path, "r", encoding="utf-8") as f:
        dst = json.load(f)
else:
    dst = {"mcpServers": {}}

servers = dst.setdefault("mcpServers", {})
for name, spec in tpl.get("mcpServers", {}).items():
    if name == "arduino":
        # Windows-specific AppData npm/exe paths in template; skip auto-merge on POSIX unless user configures manually
        continue
    text = json.dumps(spec)
    text = text.replace("{{USER_HOME}}/.local/bin/serena.exe", f"{home}/.local/bin/serena")
    text = text.replace("{{USER_HOME}}", home)
    servers[name] = json.loads(text)

with open(dst_path, "w", encoding="utf-8") as f:
    json.dump(dst, f, indent=2)
    f.write("\n")
print(f"[+] Merged MCP servers -> {dst_path} (skipped Windows-specific 'arduino' template entry)")
PY
fi

cat <<'EOF'

Optional local token-hygiene tools (manual one-liners on macOS/Linux):
  # 1. Pure-OSS rtk CLI filter (no proxy/hooks):
  brew install rtk-ai/tap/rtk-oss
  # 2. Serena semantic MCP server (no hooks):
  uv tool install -p 3.13 serena-agent

Start a new Antigravity conversation for changes to take effect.
EOF
