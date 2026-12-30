#!/usr/bin/env bash
# Stop/SubagentStop gate for multiagente workers: the worker cannot finish
# until .multiagente/verificar.sh passes. Exit 2 + stderr = keep working.
input=$(cat)
[[ $(jq -r '.stop_hook_active // false' <<<"$input") == true ]] && exit 0

cwd=$(jq -r '.cwd // empty' <<<"$input")
root=$(git -C "${cwd:-.}" rev-parse --show-toplevel 2>/dev/null) || exit 0
script="$root/.multiagente/verificar.sh"
[[ -f $script ]] || exit 0

if ! out=$(cd "$root" && timeout 600 bash "$script" 2>&1); then
  {
    echo "multiagente: .multiagente/verificar.sh falla. Arréglalo antes de terminar"
    echo "(sin tocar tests ni archivos protegidos). Últimas líneas:"
    tail -n 40 <<<"$out"
  } >&2
  exit 2
fi
exit 0
