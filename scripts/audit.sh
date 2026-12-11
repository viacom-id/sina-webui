#!/bin/bash
# Phase 0 inventory. Run as the account that operates Open WebUI.
set -u
export LC_ALL=C
shopt -s nullglob

usage() {
  printf '%s\n' 'Usage: bash audit.sh [APP_DIR [DATA_DIR]]' \
    'Defaults: ~/sina-ai and APP_DIR/webui-data. Output goes to stdout.'
}

if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  usage
  exit 0
fi
if (( $# > 2 )) || [[ -z "${HOME:-}" ]]; then
  usage >&2
  exit 2
fi
if [[ "$(uname -s)" != Darwin ]]; then
  printf '%s\n' 'Run on the macOS host that operates Open WebUI.' >&2
  exit 2
fi

app_dir=${1:-"$HOME/sina-ai"}
data_dir=${2:-"$app_dir/webui-data"}
if [[ "$app_dir" != /* || "$data_dir" != /* ]]; then
  printf '%s\n' 'Supply absolute directories.' >&2
  exit 2
fi

presence() {
  local label=$1 path=$2
  if [[ -e "$path" ]]; then
    printf '%s: present\n' "$label"
  else
    printf '%s: not detected at checked path\n' "$label"
  fi
}

# Accept only numeric version strings and conventional package version suffixes.
package_version() {
  awk '/^Version: / {
    sub(/^Version: /, ""); sub(/\r$/, "")
    if ($0 ~ /^[0-9]+\.[0-9]+(\.[0-9]+)?([a-zA-Z0-9.+-]*)$/ && length($0) <= 48) print
    exit
  }' "$1" 2>/dev/null
}

service_counts() {
  awk '
    BEGIN { webui=0; ollama=0; cloudflare=0; python=0; uvicorn=0 }
    {
      name=tolower($0)
      if (name ~ /open[-_. ]?webui|sina[-_. ]?ai/) webui++
      if (name ~ /ollama/) ollama++
      if (name ~ /cloudflared/) cloudflare++
      if (name ~ /(^|[\/ .])python([0-9.]*)?$/) python++
      if (name ~ /(^|[\/ .])uvicorn$/) uvicorn++
    }
    END {
      printf "Open WebUI/SINA=%d Ollama=%d cloudflared=%d Python=%d Uvicorn=%d\n", webui,ollama,cloudflare,python,uvicorn
    }'
}

printf '%s\n' 'SINA AI | Phase 0 inventory'
printf 'Collected (UTC): '; date -u '+%Y-%m-%dT%H:%M:%SZ'
printf 'macOS: '; sw_vers -productVersion 2>/dev/null || printf '%s\n' 'unavailable'
printf 'Architecture: '; uname -m
if command -v sysctl >/dev/null 2>&1; then
  chip=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
  if [[ "$chip" =~ ^Apple\ M[0-9]+(\ (Pro|Max|Ultra))?$ ]]; then
    printf 'Chip: %s\n' "$chip"
  fi
fi
presence 'Checked application directory (APP_DIR)' "$app_dir"
presence 'Checked persistent data directory (DATA_DIR)' "$data_dir"

printf '\n%s\n' 'Installation candidates'
for tool in open-webui python3 uv uvicorn ollama cloudflared docker; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%s: on PATH\n' "$tool"
  fi
done
presence 'Open WebUI checkout marker' "$app_dir/.git"
presence 'Frontend package manifest' "$app_dir/package.json"
presence 'Compose manifest' "$app_dir/compose.yaml"
presence 'Docker Compose manifest' "$app_dir/docker-compose.yml"
found=0
for prefix in "$app_dir/.venv" "$app_dir/venv" \
  "$HOME/.local/share/pipx/venvs/open-webui" "$HOME/.local/share/uv/tools/open-webui" \
  "$app_dir" "$HOME/Library/Python/"* "$HOME/.local" \
  /opt/homebrew /usr/local; do
  [[ -d "$prefix" ]] || continue
  if [[ -r "$prefix/pyvenv.cfg" ]]; then
    printf '%s\n' 'Python venv marker found'
    awk -F ' = ' '
      $1 ~ /^(version|version_info)$/ && $2 ~ /^[0-9]+(\.[0-9]+)+$/ {
        print "Python version from venv metadata: " $2
        exit
      }' "$prefix/pyvenv.cfg" 2>/dev/null
  fi
  for metadata in "$prefix"/lib/python*/site-packages/open_webui-*.dist-info/METADATA \
    "$prefix"/lib/python/site-packages/open_webui-*.dist-info/METADATA \
    "$prefix"/site-packages/open_webui-*.dist-info/METADATA; do
    [[ -f "$metadata" && -r "$metadata" ]] || continue
    version=$(package_version "$metadata")
    if [[ -n "$version" ]]; then
      printf 'Open WebUI Python package candidate: %s\n' "$version"
      found=1
    fi
    package_dir=${metadata%/*}
    package_dir=${package_dir%/*}/open_webui
    presence 'Package frontend bundle' "$package_dir/frontend"
    presence 'Package static assets' "$package_dir/static"
  done
done
if (( ! found )); then
  printf '%s\n' 'Open WebUI Python package version: not detected in checked locations'
fi
printf '%s\n' 'Confirm the running version and executable locally. Installed candidates may differ.'

printf '\n%s\n' 'Processes and automatic startup (matching name counts)'
if processes=$(ps -A -o comm= 2>/dev/null); then
  printf 'Processes: '; printf '%s\n' "$processes" | service_counts
else
  printf '%s\n' 'Process inventory unavailable'
fi
if jobs=$(launchctl list 2>/dev/null); then
  printf 'launchd jobs visible to this account: '
  printf '%s\n' "$jobs" | awk 'NR > 1 {print $3}' | service_counts
else
  printf '%s\n' 'launchd job inventory unavailable'
fi
printf 'LaunchAgent/Daemon files: '
for plist in "$HOME"/Library/LaunchAgents/*.plist /Library/LaunchAgents/*.plist /Library/LaunchDaemons/*.plist; do
  if [[ -f "$plist" ]]; then printf '%s\n' "${plist##*/}"; fi
done | service_counts

printf '\n%s\n' 'Frontend and persistent storage markers'
presence 'Source frontend routes' "$app_dir/src/routes"
presence 'Built frontend entry' "$app_dir/build/index.html"
presence 'Source static assets' "$app_dir/static"
presence 'Backend static assets' "$app_dir/backend/open_webui/static"
presence 'SQLite file' "$data_dir/webui.db"
presence 'SQLite WAL file' "$data_dir/webui.db-wal"
presence 'Uploads directory' "$data_dir/uploads"
presence 'Vector database directory' "$data_dir/vector_db"
presence 'Cache directory' "$data_dir/cache"
presence 'Ollama model directory at default path' "$HOME/.ollama/models"
presence 'Cloudflare YAML at default user path' "$HOME/.cloudflared/config.yml"
presence 'Cloudflare alternative YAML at default user path' "$HOME/.cloudflared/config.yaml"

printf '\n%s\n' 'Operator confirmation pending'
printf '%s\n' \
  'Actual service/executable, launchd domain and startup policy, container image/digest if applicable.' \
  'Actual frontend, branding settings, database backend, backups and restore evidence.' \
  'KB/RAG providers, Ollama integration, Cloudflare route and release-specific license.' \
  'Report only version numbers, feature/provider types, coarse topology and sanitized path roles.'
