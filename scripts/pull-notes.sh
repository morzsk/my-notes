#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
vault=${NOTES_VAULT:-$root/../my-notes}
remote=git@github.com:morzsk/my-vault.git
git_args=()
if [[ ${GITHUB_ACTIONS:-} == true ]]; then
  remote=https://github.com/morzsk/my-vault.git
  git_args=(-c 'credential.https://github.com.helper=!gh auth git-credential')
fi

if [[ ! -e "$vault" ]]; then
  exec git "${git_args[@]}" clone "$remote" "$vault"
fi
if [[ ! -e "$vault/.git" ]]; then
  echo "Using local vault directory $vault"
  exit 0
fi

changes=$(git -C "$vault" status --porcelain --untracked-files=normal)
if [[ -n "$changes" ]]; then
  echo "Using local edits in $vault"
elif git -C "$vault" rev-parse --verify --quiet '@{upstream}' >/dev/null; then
  git "${git_args[@]}" -C "$vault" pull --ff-only
else
  echo "Using local vault revision in $vault (no tracking branch)"
fi
