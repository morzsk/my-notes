#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
if [[ -z ${QUARTZ_SOURCE:-} ]]; then
  exec nix develop "$root" --command bash "$root/scripts/build-quartz.sh" "$@"
fi
vault=$(cd "${NOTES_VAULT:-$root/../my-notes}" && pwd)
[[ -f "$vault/Notes/index.md" ]] || { echo "Missing $vault/Notes/index.md" >&2; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
cp -R "$QUARTZ_SOURCE/." .
chmod -R u+w .
mkdir -p plugins content/Resources
cp -R "$root/plugins/excalidraw" plugins/obsidian-plugin-excalidraw
cp "$root/config/quartz.config.yaml" .
# Stage publishable notes, respecting the vault's intended Solutions exclusion.
for entry in "$vault"/Notes/*; do
  [[ ${entry##*/} == Solutions ]] || cp -pR "$entry" content/
done
for assets in Images Exports; do
  if [[ -d "$vault/Resources/$assets" ]]; then
    cp -pR "$vault/Resources/$assets" content/Resources/
  fi
done
npm ci --no-audit --no-fund
(
  cd plugins/obsidian-plugin-excalidraw
  npm ci --no-audit --no-fund
  npm run build
  # The compiled plugin resolves shared runtime packages from Quartz.
  rm -rf node_modules
)
node quartz/bootstrap-cli.mjs plugin install --from-config
node quartz/bootstrap-cli.mjs build -d content -o "$root/docs" "$@"
