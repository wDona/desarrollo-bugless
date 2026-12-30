#!/usr/bin/env python3
"""PreToolUse guard for multiagente workers (Edit/Write/MultiEdit/NotebookEdit).

Allows a write only if the target is inside the worker's git worktree,
matches a glob registered in <git-dir>/multiagente-mios, and does not match
.multiagente/protegidos. Exit 2 + stderr = block and tell the agent why.
"""
import fnmatch
import json
import os
import subprocess
import sys
from typing import NoReturn


def deny(msg: str) -> NoReturn:
    print(f"multiagente: {msg}", file=sys.stderr)
    sys.exit(2)


def git(cwd: str, *args: str) -> str:
    return subprocess.run(
        ["git", "-C", cwd, *args], capture_output=True, text=True, check=True
    ).stdout.strip()


def globs(path: str) -> list[str]:
    try:
        with open(path) as f:
            return [l.strip() for l in f if l.strip() and not l.startswith("#")]
    except FileNotFoundError:
        return []


def matches(rel: str, patterns: list[str]) -> bool:
    for p in patterns:
        if fnmatch.fnmatch(rel, p):
            return True
        if p.endswith("/**") and (rel == p[:-3] or rel.startswith(p[:-2])):
            return True
    return False


def main() -> None:
    data = json.load(sys.stdin)
    ti = data.get("tool_input", {})
    target = ti.get("file_path") or ti.get("notebook_path")
    if not target:
        return
    cwd = data.get("cwd") or os.getcwd()
    try:
        root = git(cwd, "rev-parse", "--show-toplevel")
        gitdir = git(cwd, "rev-parse", "--absolute-git-dir")
    except subprocess.CalledProcessError:
        deny("no estás en un repositorio git; el worker debe trabajar en su worktree.")

    abs_target = os.path.realpath(os.path.join(cwd, target))
    root = os.path.realpath(root)
    if os.path.commonpath([abs_target, root]) != root:
        deny(f"{target} está fuera de tu worktree ({root}).")
    rel = os.path.relpath(abs_target, root)

    if matches(rel, globs(os.path.join(root, ".multiagente", "protegidos"))):
        deny(f"{rel} está protegido (contrato, tests de aceptación o compartido). "
             "Si necesitas cambiarlo, para y explícalo en tu respuesta.")

    mios = globs(os.path.join(gitdir, "multiagente-mios"))
    if not mios:
        deny("no has registrado tus archivos. Primer paso del encargo: "
             "printf '%s\\n' <globs> > \"$(git rev-parse --git-dir)/multiagente-mios\"")
    if not matches(rel, mios):
        deny(f"{rel} no es de tu bloque (tus archivos: {', '.join(mios)}). "
             "Si hace falta tocarlo, para y dilo en tu respuesta.")


if __name__ == "__main__":
    main()
