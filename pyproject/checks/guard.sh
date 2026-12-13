#!/usr/bin/env bash
# Guard: existing commands give byte-identical output and exit codes to stock
# v2.9.0 (checks/stock-guard.txt, recorded from stock with `guard.sh record`),
# both without the opt-in and with PYENV_PYPROJECT=1 where it must not apply
# (a .python-version found, PYENV_VERSION set, no pyproject.toml).
. "$(dirname "$0")/env.sh"
BASE="$(cd "$(dirname "$0")" && pwd)/stock-guard.txt"

# scenarios
proj="$(project proj 'requires-python = ">=3.11"')"                 # pyproject, no .python-version
both="$(project both 'requires-python = ">=3.12"')"; echo 3.11.9 > "$both/.python-version"
mkdir -p "$W/up/deep"; echo 3.10.14 > "$W/up/.python-version"; cp "$proj/pyproject.toml" "$W/up/deep/"
bad="$W/bad"; mkdir -p "$bad"; echo 3.7.99 > "$bad/.python-version"   # not installed
multi="$W/multi"; mkdir -p "$multi"; printf '3.12.4\n3.11.9\n' > "$multi/.python-version"
plain="$W/plain"; mkdir -p "$plain"                                     # nothing local
prefix="$W/prefix"; mkdir -p "$prefix"; echo 3.12 > "$prefix/.python-version"

run() { # <label> <dir> [env...] -- <args>
  local label="$1"; shift
  local out err rc
  out="$(pyenv_in "$@" 2>"$T/err")"; rc=$?
  err="$(cat "$T/err")"
  printf '### %s\n%s\n--stderr--\n%s\n--exit %s\n' "$label" "$out" "$err" "$rc"
}
cmds() { # <prefix label> <dir> [env...]   (read-only commands)
  local l="$1" d="$2"; shift 2
  for c in "version" "version-name" "version-origin" "version-file" "version --bare" "local" "global" "which python" "exec python" "versions" "versions --bare" "sh-shell" "sh-shell 3.12.4" "sh-shell --unset" "latest 3.12" "prefix"; do
    # shellcheck disable=SC2086
    run "$l: $c" "$d" "$@" -- $c
  done
}
matrix() {
  local optin=("$@")
  for d in "$both" "$W/up/deep" "$bad" "$multi" "$plain" "$prefix"; do
    cmds "${d#$W/} ${optin[*]-}" "$d" ${optin[@]+"${optin[@]}"}
  done
  cmds "proj PYENV_VERSION ${optin[*]-}" "$proj" PYENV_VERSION=3.12.4 ${optin[@]+"${optin[@]}"}
  cmds "proj PYENV_VERSION=system ${optin[*]-}" "$proj" PYENV_VERSION=system ${optin[@]+"${optin[@]}"}
  cmds "proj PYENV_VERSION missing ${optin[*]-}" "$proj" PYENV_VERSION=3.6.0 ${optin[@]+"${optin[@]}"}
}
{
  matrix                      # no opt-in
  cmds "proj (not opted in)" "$proj"
  cmds "proj PYENV_PYPROJECT=0" "$proj" PYENV_PYPROJECT=0
  cmds "proj PYENV_PYPROJECT=" "$proj" PYENV_PYPROJECT=
  matrix PYENV_PYPROJECT=1    # opted in, but a .python-version / PYENV_VERSION applies or there is no pyproject.toml
  # writes: local, global
  w="$W/write"; mkdir -p "$w"
  run "local write" "$w" -- local 3.12.4; run "local file" "$w" -- version-file-read "$w/.python-version"
  run "local write 2" "$w" PYENV_PYPROJECT=1 -- local 3.11.9 3.10.14; run "local file 2" "$w" -- version-file-read "$w/.python-version"
  run "local missing" "$w" -- local 3.1.1
  run "local --unset" "$w" -- local --unset; run "after unset" "$w" -- version
  run "global write" "$w" PYENV_PYPROJECT=1 -- global 3.12.10; run "global read" "$w" -- global
  run "global after" "$proj" -- version
} > "$T/now.txt"
sed -e "s#$T#<T>#g" "$T/now.txt" > "$T/norm.txt"

if [ "${1:-}" = record ]; then cp "$T/norm.txt" "$BASE"; echo "recorded $(grep -c '^### ' "$BASE") cases"; exit 0; fi
if cmp -s "$BASE" "$T/norm.txt"; then echo "ok   $(grep -c '^### ' "$BASE") cases byte-identical to stock"; exit 0; fi
diff "$BASE" "$T/norm.txt" | head -40; echo "FAIL output differs from stock"; exit 1
