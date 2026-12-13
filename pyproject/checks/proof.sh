#!/usr/bin/env bash
# Proof: with PYENV_PYPROJECT=1 and no .python-version, `pyenv version` /
# `pyenv version-name` pick the highest installed CPython that satisfies
# project.requires-python and name the pyproject.toml as origin.
. "$(dirname "$0")/env.sh"
fail=0
expect() { # <label> <expected> <actual>
  if [ "$2" == "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected [$2], got [$3]"; fail=1; fi
}
pick() { # <name> <requires-python value> <expected version>
  local d; d="$(project "$1" "requires-python = \"$2\"")"
  expect "$1 ($2) version-name" "$3" "$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name 2>&1)"
  expect "$1 ($2) version" "$3 (set by $d/pyproject.toml)" "$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version 2>&1)"
}
pick ge       '>=3.11'            3.13.1
pick range    '>=3.10,<3.12'      3.11.9
pick spaced   ' >= 3.10 , < 3.11 ' 3.10.14
pick wild     '==3.12.*'          3.12.10
pick exact    '==3.10.14'         3.10.14
pick lt       '<3.11'             3.10.14
pick tilde3   '~=3.11.0'          3.11.9
pick tilde2   '~=3.10'            3.13.1
pick ne       '>=3.9,!=3.13.*'    3.12.10
pick le       '<=3.12.4'          3.12.4
pick gt       '>3.12.4'           3.13.1

# single quotes, comment after the value, [project] after another table
d="$(project single "requires-python = '>=3.12'   # comment" $'[build-system]\nrequires = ["hatchling"]\n\n')"
expect "single quotes after [build-system]" 3.13.1 "$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name 2>&1)"

# nearest pyproject.toml found walking up; origin is that file
d="$(project parent 'requires-python = ">=3.10,<3.11"')"; mkdir -p "$d/src/pkg"
expect "from a subfolder: version" "3.10.14 (set by $d/pyproject.toml)" "$(pyenv_in "$d/src/pkg" PYENV_PYPROJECT=1 -- version 2>&1)"
expect "from a subfolder: version-origin" "$d/pyproject.toml" "$(pyenv_in "$d/src/pkg" PYENV_PYPROJECT=1 -- version-origin 2>&1)"
expect "which python" "$ROOT/versions/3.10.14/bin/python" "$(pyenv_in "$d/src/pkg" PYENV_PYPROJECT=1 -- which python 2>&1)"
expect "exec python" "Python 3.10.14" "$(pyenv_in "$d/src/pkg" PYENV_PYPROJECT=1 -- exec python 2>&1)"

# .python-version still wins, also one found higher up
d="$(project haslocal 'requires-python = ">=3.12"')"; echo 3.11.9 > "$d/.python-version"
expect ".python-version wins" "3.11.9 (set by $d/.python-version)" "$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version 2>&1)"
mkdir -p "$W/outer"; echo 3.10.14 > "$W/outer/.python-version"
mkdir -p "$W/outer/inner"; cp "$d/pyproject.toml" "$W/outer/inner/"
expect ".python-version further up wins" "3.10.14 (set by $W/outer/.python-version)" "$(pyenv_in "$W/outer/inner" PYENV_PYPROJECT=1 -- version 2>&1)"
# PYENV_VERSION still wins
d="$W/ge"
expect "PYENV_VERSION wins" "3.12.4 (set by PYENV_VERSION environment variable)" "$(pyenv_in "$d" PYENV_PYPROJECT=1 PYENV_VERSION=3.12.4 -- version 2>&1)"

# nothing installed matches: clear error, exit 1
d="$(project nomatch 'requires-python = ">=3.20"')"
out="$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name 2>&1)"; rc=$?
expect "no match: exit" 1 "$rc"
expect "no match: message" "pyenv: no installed Python version satisfies requires-python \`>=3.20' (set by $d/pyproject.toml)" "$out"
pyenv_in "$d" PYENV_PYPROJECT=1 -- version >/dev/null 2>&1; expect "no match: pyenv version exit" 1 "$?"
d="$(project exact0 'requires-python = "==3.12"')"
pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name >/dev/null 2>&1; expect "==3.12 means 3.12.0, not installed: exit" 1 "$?"

# unsupported or hostile values are refused, never evaluated
d="$(project hostile 'requires-python = "$(touch '"$T"'/pwned)>=3.10"')"
out="$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name 2>&1)"; rc=$?
expect "hostile value: exit" 1 "$rc"
case "$out" in *"unsupported requires-python"*) echo "ok   hostile value: message";; *) echo "FAIL hostile value: message [$out]"; fail=1;; esac
[ ! -e "$T/pwned" ] && echo "ok   hostile value: nothing run" || { echo "FAIL hostile value ran"; fail=1; }
d="$(project triple 'requires-python = "===3.12.4"')"
pyenv_in "$d" PYENV_PYPROJECT=1 -- version-name >/dev/null 2>&1; expect "=== is unsupported: exit" 1 "$?"

# no requires-python in [project] (only in another table): stock behaviour (global)
d="$W/other"; mkdir -p "$d"; printf '[project]\nname = "x"\n\n[tool.x]\nrequires-python = ">=3.12"\n' > "$d/pyproject.toml"
expect "key only outside [project]: global" "3.9.19 (set by $ROOT/version)" "$(pyenv_in "$d" PYENV_PYPROJECT=1 -- version 2>&1)"

# without the opt-in: stock (global version)
expect "not opted in: global" "3.9.19 (set by $ROOT/version)" "$(pyenv_in "$W/ge" -- version 2>&1)"

exit $fail
