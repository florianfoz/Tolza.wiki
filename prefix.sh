#!/usr/bin/env bash

set -euo pipefail

DIR="${1:-.}"

for file in "$DIR"/*; do
    [[ -f "$file" ]] || continue

    filename=$(basename "$file")
    mv -- "$file" "$DIR/Language-$filename"
done

echo "Renommage terminé."
