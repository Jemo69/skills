#!/usr/bin/env bash
# Install the `plan` CLI (slop-plan) used by this skill.
#
#   ./install.sh                # install / update
#   ./install.sh --with-deps    # also apt-get install python3 + venv
#
# Idempotent: pulls an existing checkout and reuses the existing venv.
set -euo pipefail

REPO_URL="https://github.com/Jemo69/slop-plan.git"
PLAN_DIR="${PLAN_DIR:-$HOME/.plan-cli}"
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

if [ "$WITH_DEPS" -eq 1 ]; then
  command -v apt-get >/dev/null 2>&1 || die "--with-deps only supports apt-get systems"
  log "Installing system dependencies"
  sudo=""
  [ "$(id -u)" -ne 0 ] && sudo="sudo"
  $sudo apt-get update -qq
  $sudo apt-get install -y --no-install-recommends git ca-certificates python3 python3-venv
fi

command -v git >/dev/null 2>&1 || die "git is required"
command -v python3 >/dev/null 2>&1 || die "python3 is required"
python3 -m venv --help >/dev/null 2>&1 || die "python3-venv is required (rerun with --with-deps)"

repo="$PLAN_DIR/repo"
if [ -d "$repo/.git" ]; then
  log "Updating slop-plan checkout"
  git -C "$repo" pull --ff-only || warn "git pull failed; using existing checkout"
else
  log "Cloning slop-plan"
  mkdir -p "$PLAN_DIR"
  git clone --depth 1 "$REPO_URL" "$repo"
fi

cli="$repo/cli"
[ -d "$cli" ] || die "cli/ not found in checkout: $repo"
cd "$cli"
[ -d .venv ] || python3 -m venv .venv
.venv/bin/pip install -q --upgrade pip
.venv/bin/pip install -q httpx rich typer pyyaml
printf '#!/bin/sh\nPYTHONPATH=%q exec %q -m plan_cli.main "$@"\n' \
  "$cli" "$cli/.venv/bin/python" > .venv/bin/plan
chmod +x .venv/bin/plan

mkdir -p "$BIN_DIR"
ln -sf "$cli/.venv/bin/plan" "$BIN_DIR/plan"
ok "plan -> $BIN_DIR/plan"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "Add to PATH: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

"$BIN_DIR/plan" --help >/dev/null || die "plan --help failed"
ok "plan --help works"
