# Shared setup for the pyproject checks. Sourced, never executed.
# A throwaway PYENV_ROOT with fake installed versions (stub python scripts);
# nothing is downloaded and the real ~/.pyenv is never read.
set -u
APP="${APP:-$PWD}"
[ -x "$APP/libexec/pyenv" ] || { echo "run from the pyenv checkout (no libexec/pyenv in $APP)" >&2; exit 2; }
T="$(mktemp -d "${TMPDIR:-/tmp}/pyproject-check.XXXXXX")"
T="$(cd "$T" && pwd -P)"
trap 'rm -rf "$T"' EXIT
ROOT="$T/root"; W="$T/w"
mkdir -p "$ROOT/versions" "$W" "$T/home"
for v in 3.9.19 3.10.14 3.11.9 3.12.4 3.12.10 3.13.1 3.13.0rc2 pypy3.10-7.3.17; do
  mkdir -p "$ROOT/versions/$v/bin"
  printf '#!/bin/sh\necho "Python %s"\n' "$v" > "$ROOT/versions/$v/bin/python"
  chmod +x "$ROOT/versions/$v/bin/python"
done
echo 3.9.19 > "$ROOT/version"

# pyenv <dir> [VAR=value ...] -- <args...>: run pyenv in <dir> with a clean environment
pyenv_in() {
  local dir="$1"; shift
  local envs=()
  while [ "$1" != "--" ]; do envs+=("$1"); shift; done
  shift
  ( cd "$dir" && env -i HOME="$T/home" PATH="/usr/bin:/bin" PYENV_ROOT="$ROOT" ${envs[@]+"${envs[@]}"} "$APP/libexec/pyenv" "$@" )
}

# project <name> <requires-python line or ""> [extra toml before]: make a project folder
project() {
  local d="$W/$1"; mkdir -p "$d"
  printf '%s' "${3:-}" > "$d/pyproject.toml"
  printf '[project]\nname = "demo"\nversion = "0.1.0"\n%s\n\n[tool.demo]\nx = 1\n' "$2" >> "$d/pyproject.toml"
  echo "$d"
}
