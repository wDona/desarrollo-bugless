#!/usr/bin/env bash
# Instala o actualiza desarrollo-bugless y multiagente en ~/.claude.
# No sobrescribe nada que ya tengas y no venga de este repo.
set -euo pipefail

repo=${REPO:-https://github.com/wDona/desarrollo-bugless}
skills="$HOME/.claude/skills"
agents="$HOME/.claude/agents"
dest="$skills/desarrollo-bugless"

command -v git >/dev/null || { echo "Falta git." >&2; exit 1; }
mkdir -p "$skills" "$agents"

if [[ -d $dest/.git ]]; then
  git -C "$dest" pull --quiet --ff-only
elif [[ -e $dest || -L $dest ]]; then
  echo "Ya existe $dest y no es un clon de este repo. Muévelo y vuelve a ejecutar." >&2
  exit 1
else
  git clone --quiet "$repo" "$dest"
fi
echo "✓ desarrollo-bugless"

enlazar() { # origen destino nombre
  if [[ -L $2 && $(readlink "$2") == "$1" ]]; then echo "✓ $3"
  elif [[ -e $2 || -L $2 ]]; then echo "- $3: ya tienes $2, no lo toco"
  else ln -s "$1" "$2"; echo "✓ $3"; fi
}
enlazar "$dest/multiagente" "$skills/multiagente" "multiagente"
enlazar "$dest/agents/multiagente-worker.md" "$agents/multiagente-worker.md" "multiagente-worker (agente)"

for c in python3 jq; do
  command -v "$c" >/dev/null || echo "Aviso: multiagente necesita $c y no está instalado."
done
echo "Listo. Reinicia Claude Code y escribe /desarrollo-bugless <historia de usuario>"
