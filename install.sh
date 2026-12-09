#!/usr/bin/env bash
set -euo pipefail

TARGET="antigravity"
WITH_RULE=0
PROJECT_DIR="$(pwd)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="${2:-antigravity}"; shift 2 ;;
    --with-rule) WITH_RULE=1; shift ;;
    --project-dir) PROJECT_DIR="${2:-$(pwd)}"; shift 2 ;;
    -h|--help)
      echo "Usage: ./install.sh [--target antigravity|claude|codex|cursor|all] [--with-rule] [--project-dir <path>]"
      exit 0 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$REPO_ROOT/skills/strict-blind-audit/SKILL.md"
PROFILES_SRC="$REPO_ROOT/profiles"
RULE_SRC="$REPO_ROOT/rules/strict-blind-audit.md"
CURSOR_SRC="$REPO_ROOT/rules/strict-blind-audit.mdc"

install_skill_bundle() {
  local dest="$1"
  mkdir -p "$dest/profiles"
  cp "$SKILL_SRC" "$dest/SKILL.md"
  cp "$PROFILES_SRC"/*.md "$dest/profiles/"
  echo "[OK] Installed skill + profiles -> $dest"
}

TARGETS=("$TARGET")
if [[ "$TARGET" == "all" ]]; then
  TARGETS=("antigravity" "claude" "codex" "cursor")
fi

for t in "${TARGETS[@]}"; do
  case "$t" in
    antigravity)
      install_skill_bundle "$HOME/.gemini/config/skills/strict-blind-audit"
      if [[ "$WITH_RULE" -eq 1 ]]; then
        mkdir -p "$HOME/.gemini/config/rules"
        cp "$RULE_SRC" "$HOME/.gemini/config/rules/strict-blind-audit.md"
        echo "[OK] Installed Antigravity rule -> $HOME/.gemini/config/rules/strict-blind-audit.md"
      fi
      ;;
    claude)
      install_skill_bundle "$HOME/.claude/skills/strict-blind-audit"
      ;;
    codex)
      install_skill_bundle "$HOME/.codex/skills/strict-blind-audit"
      ;;
    cursor)
      mkdir -p "$PROJECT_DIR/.cursor/rules"
      cp "$CURSOR_SRC" "$PROJECT_DIR/.cursor/rules/strict-blind-audit.mdc"
      echo "[OK] Installed Cursor rule      -> $PROJECT_DIR/.cursor/rules/strict-blind-audit.mdc"
      ;;
    *)
      echo "Unsupported target: $t"; exit 1 ;;
  esac
done

echo ""
echo "Done! Start a new session to activate strict-blind-audit."
