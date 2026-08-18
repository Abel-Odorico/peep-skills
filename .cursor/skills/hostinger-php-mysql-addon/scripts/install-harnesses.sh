#!/usr/bin/env bash
# Autoria: PeepConnect [Abel Odorico] - 2026-08-18
# Instala hostinger-php-mysql-addon em Claude, Codex, OpenCode e Cursor.
set -euo pipefail

SKILL_NAME="hostinger-php-mysql-addon"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
SCOPE="project"
HARNESSES="claude,codex,opencode,cursor"

usage() {
  cat <<EOF
Uso: $0 --target <dir> [--scope project|global] [--harnesses lista]

Exemplos:
  $0 --target /caminho/projeto --scope project
  $0 --target "\$HOME" --scope global --harnesses claude,codex,opencode,cursor
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --harnesses) HARNESSES="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Arg desconhecido: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "--target é obrigatório" >&2
  usage
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"

install_one() {
  local dest="$1"
  if [[ "$dest" == "$SKILL_ROOT" ]]; then
    echo "skip (origem) → $dest"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  mkdir -p "$dest"
  rsync -a \
    --exclude '.git' \
    --exclude '*.zip' \
    "$SKILL_ROOT/" "$dest/"
  echo "OK → $dest"
}

IFS=',' read -r -a list <<< "$HARNESSES"
for h in "${list[@]}"; do
  h="$(echo "$h" | tr '[:upper:]' '[:lower:]')"
  h="${h#"${h%%[![:space:]]*}"}"
  h="${h%"${h##*[![:space:]]}"}"
  case "$h" in
    claude)
      if [[ "$SCOPE" == "global" ]]; then
        install_one "$HOME/.claude/skills/$SKILL_NAME"
      else
        install_one "$TARGET/.claude/skills/$SKILL_NAME"
      fi
      ;;
    codex|opencode)
      if [[ "$SCOPE" == "global" ]]; then
        install_one "$HOME/.agents/skills/$SKILL_NAME"
        if [[ "$h" == "opencode" ]]; then
          install_one "$HOME/.config/opencode/skills/$SKILL_NAME"
        fi
      else
        install_one "$TARGET/.agents/skills/$SKILL_NAME"
      fi
      ;;
    cursor)
      if [[ "$SCOPE" == "global" ]]; then
        install_one "$HOME/.cursor/skills/$SKILL_NAME"
      else
        install_one "$TARGET/.cursor/skills/$SKILL_NAME"
      fi
      ;;
    *)
      echo "Harness ignorado: $h" >&2
      ;;
  esac
done

echo
echo "Skill instalada. Invocação:"
echo "  Claude:  /$SKILL_NAME"
echo "  Codex:   \$$SKILL_NAME"
echo "  OpenCode: Use a skill $SKILL_NAME"
echo "  Cursor:  cite $SKILL_NAME"
