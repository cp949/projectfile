#!/usr/bin/env bash

set -euo pipefail

dry_run=false
if [[ $# -eq 1 && "$1" == --dry-run ]]; then
  dry_run=true
elif [[ $# -ne 0 ]]; then
  printf '사용법: %s [--dry-run]\n' "${0##*/}" >&2
  exit 2
fi

CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
shopt -s nullglob

roots=(.)
# pnpm-workspace.yaml에 지정된 경로에서 실제 패키지 디렉터리만 찾는다.
for parent in apps packages; do
  [[ ! -L "$parent" ]] || continue
  for workspace in "$parent"/*; do
    [[ ! -L "$workspace" && -f "$workspace/package.json" ]] || continue
    roots+=("$workspace")
  done
done

removed=0
for root in "${roots[@]}"; do
  for path in "$root"/{node_modules,.turbo,dist,coverage,.vitest,.vitest-cache} "$root"/*.tsbuildinfo; do
    [[ -d "$path" || -L "$path" || ( "$path" == *.tsbuildinfo && -f "$path" ) ]] || continue
    if [[ "$dry_run" == true ]]; then
      printf '[dry-run] %s\n' "${path#./}"
    else
      rm -rf -- "$path"
      printf '삭제: %s\n' "${path#./}"
    fi
    ((removed += 1))
  done
done

if [[ "$dry_run" == true ]]; then
  printf '삭제 예정: %d개\n' "$removed"
else
  printf '삭제 완료: %d개\n' "$removed"
fi
