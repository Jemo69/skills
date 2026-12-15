#!/usr/bin/env bash
# Install the `boaz` CLI used by this skill.
#
#   ./install.sh                # install / update
#   ./install.sh --with-deps    # also apt-get install Xvfb/xdotool/ffmpeg/scrot/tesseract
#
# Idempotent: pulls an existing checkout and reuses the existing uv env.
set -euo pipefail

REPO_URL="https://github.com/Jemo69/boaz.git"
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/projects}"
PROJECT_DIR="${BOAZ_DIR:-$PROJECTS_DIR/boaz}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
WITH_DEPS=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  warn\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m  fail\033[0m %s\n' "$*" >&2; exit 1; }

case "${1:-}" in
  -h|--help)
    sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
  --with-deps) WITH_DEPS=1 ;;
  "") ;;
  *) die "Unknown argument: $1" ;;
esac

command -v git >/dev/null 2>&1 || die "git is required"

if ! command -v uv >/dev/null 2>&1; then
  log "Installing uv"
  if command -v curl >/dev/null 2>&1; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- https://astral.sh/uv/install.sh | sh
  else
    die "curl or wget is required to install uv"
  fi
  export PATH="$HOME/.local/bin:$PATH"
fi
command -v uv >/dev/null 2>&1 || die "uv is not on PATH"

if [ "$WITH_DEPS" -eq 1 ]; then
  command -v apt-get >/dev/null 2>&1 || die "--with-deps only supports apt-get systems"
  log "Installing system dependencies"
  sudo=""
  [ "$(id -u)" -ne 0 ] && sudo="sudo"
  $sudo apt-get update -qq
  $sudo apt-get install -y --no-install-recommends \
    ca-certificates xvfb xdotool ffmpeg scrot tesseract-ocr || warn "some packages failed"
fi

if [ -d "$PROJECT_DIR/.git" ]; then
  log "Updating boaz checkout"
  git -C "$PROJECT_DIR" pull --ff-only || warn "git pull failed; using existing checkout"
else
  log "Cloning boaz"
  mkdir -p "$(dirname "$PROJECT_DIR")"
  git clone --depth 1 "$REPO_URL" "$PROJECT_DIR"
fi

log "Syncing Python environment"
( cd "$PROJECT_DIR" && uv sync ) || die "uv sync failed"

mkdir -p "$BIN_DIR"
cmd="$(printf '%q ' uv --directory "$PROJECT_DIR" run python "$PROJECT_DIR/main.py")"
printf '#!/bin/sh\nexec %s"$@"\n' "$cmd" > "$BIN_DIR/boaz"
chmod +x "$BIN_DIR/boaz"
ok "boaz -> $BIN_DIR/boaz"

missing=()
for c in Xvfb xdotool ffmpeg scrot tesseract; do
  command -v "$c" >/dev/null 2>&1 || missing+=("$c")
done
if [ ${#missing[@]} -gt 0 ]; then
  warn "Missing system tools: ${missing[*]} (rerun with --with-deps)"
else
  ok "Xvfb/xdotool/ffmpeg/scrot/tesseract present"
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "Add to PATH: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

"$BIN_DIR/boaz" --help >/dev/null || die "boaz --help failed"
ok "boaz --help works"
