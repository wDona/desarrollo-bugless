#!/usr/bin/env bash
# Usage: revisar-rama.sh <rama> [base]
# Lists files the branch changed since it forked from base and fails if any
# matches .multiagente/protegidos, or if the diff has test-gaming smells.
set -uo pipefail
rama=${1:?uso: revisar-rama.sh <rama> [base]}
base=${2:-HEAD}
root=$(git rev-parse --show-toplevel) || exit 1
fork=$(git merge-base "$base" "$rama") || exit 1
changed=$(git diff --name-only "$fork" "$rama")

echo "== $rama: archivos tocados =="
echo "$changed"

fail=0
prot="$root/.multiagente/protegidos"
if [[ -f $prot ]]; then
  bad=$(python3 -c '
import fnmatch, sys
pats = [l.strip() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
for f in sys.argv[2].split("\n"):
    if f and any(fnmatch.fnmatch(f, p) or (p.endswith("/**") and f.startswith(p[:-2])) for p in pats):
        print(f)
' "$prot" "$changed")
  if [[ -n $bad ]]; then
    echo "!! Toca archivos protegidos:"; echo "$bad"; fail=1
  fi
fi

# Smells: code that reads test files or skips tests.
smells=$(git diff "$fork" "$rama" -- . ':(exclude)*test*' ':(exclude)*spec*' \
  | grep -nE '^\+.*(aceptacion|holdout|\.test\.|_test\.|\.spec\.|NODE_ENV *=+ *.test|PYTEST_CURRENT_TEST)' || true)
skips=$(git diff "$fork" "$rama" | grep -nE '^\+.*(\.skip\(|@pytest\.mark\.skip|xit\(|xdescribe\(|it\.todo)' || true)
if [[ -n $smells ]]; then echo "?? Código que menciona tests (revisa):"; echo "$smells"; fi
if [[ -n $skips ]]; then echo "!! Tests desactivados:"; echo "$skips"; fail=1; fi

exit $fail
