#!/usr/bin/env bash
set -euo pipefail

SCRIPT_NAME="$(basename -- "${BASH_SOURCE[0]}")"
TARGET_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false

for arg in "$@"; do
  case "$arg" in
    -n|--dry-run)
      DRY_RUN=true
      ;;
    *)
      TARGET_DIR="$arg"
      ;;
  esac
done

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Erro: diretório '$TARGET_DIR' não encontrado." >&2
  exit 1
fi

mapfile -d '' FILES_TO_REMOVE < <(
  find "$TARGET_DIR" -maxdepth 1 -type f \
    ! -iname '*.tex' \
    ! -iname '*.pdf' \
    ! -iname '*.ipynb' \
    ! -iname '*.md' \
    ! -name '.gitignore' \
    ! -name "$SCRIPT_NAME" \
    -print0 | sort -z
)

if [[ ${#FILES_TO_REMOVE[@]} -eq 0 ]]; then
  echo "Nenhum arquivo auxiliar para remover em '$TARGET_DIR'."
  exit 0
fi

for file in "${FILES_TO_REMOVE[@]}"; do
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] Removeria: $(basename -- "$file")"
  else
    rm -f -- "$file"
    echo "Removido: $(basename -- "$file")"
  fi
done
