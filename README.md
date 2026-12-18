# pyenv: pick the Python version from pyproject.toml (opt-in)

<!-- modjolt:generated start -->
<img src="images/modjolt-mark.png" alt="ModJolt" width="160">

**Official [ModJolt](https://github.com/modjolt/modjolt) mod.** ModJolt: you describe the feature you want in an app, Claude Code builds it, and ModJolt keeps it working when the app updates. Not endorsed by the pyenv project.

![Terminal: with PYENV_PYPROJECT=1, pyenv version picks 3.12.10 from requires-python >=3.11,<3.13 in pyproject.toml; .python-version still wins; no match exits 1](images/demo.png)

In [pyenv](https://github.com/pyenv/pyenv) **v2.9.0**, with `PYENV_PYPROJECT=1` set, a project with no `.python-version` gets the highest installed Python that satisfies `requires-python` in its `pyproject.toml`, and `pyenv version` says so. Without the variable, pyenv behaves exactly as before.

**Asked for in** [pyenv #1233](https://github.com/pyenv/pyenv/issues/1233) ([our answer](https://github.com/pyenv/pyenv/issues/1233#issuecomment-7674445078)).

## Install

**Runs on macOS.** Not tried on Linux yet.

**1.** Once, in Claude Code:

```text
/plugin install modjolt --marketplace modjolt/modjolt
```

**2.** Paste:

```text
Give me pyenv/pyenv with this exact mod: https://github.com/modjolt/pyenv-pyproject/tree/686e582a12feda02aa734bc4a311f36f35c1ca6c/pyproject and nothing else. Use ModJolt from its Claude Code plugin; if ModJolt is not installed, stop and ask me to run /plugin install modjolt --marketplace modjolt/modjolt first. Use a fresh copy of the pyenv version the mod names. Show me what the mod changes and stop for my own approval before any third-party code runs. Then open the working app.
```

Nothing from the mod runs until you approve it in your own terminal. The link is pinned to commit `686e582a12feda02aa734bc4a311f36f35c1ca6c`.

## What it does and does not do

Only when opted in and no `.python-version` is found walking up: reads `requires-python` from the `[project]` table of the nearest `pyproject.toml` (one line, fixed patterns, never evaluated) and picks the highest installed plain CPython that satisfies it (`==`, `!=`, `<`, `<=`, `>`, `>=`, `~=`, comma-combined, `.*`); `pyenv version` shows `(set by …/pyproject.toml)`. `PYENV_VERSION`, `pyenv shell` and `.python-version` still win; if nothing installed matches it says so and exits 1. Not read: PyPy, prereleases, virtualenvs, multi-line values, Poetry's `tool.poetry.dependencies`. It picks the highest match, not the "exactly one qualifies" rule discussed upstream. Checked with fake installed versions in a throwaway `PYENV_ROOT` under `/bin/bash` 3.2 (40 assertions), and a guard of 346 runs of `version`, `version-name`, `local`, `global`, `which`, `exec`, `versions` and more that stay byte-identical to stock; pyenv's own bats tests were not run. Pure bash, no dependencies, no build. It answers [pyenv#1233](https://github.com/pyenv/pyenv/issues/1233); the upstream route is [#3673](https://github.com/pyenv/pyenv/pull/3673) plus selection on top.

**Create.** Ask Claude to extend this mod and keep these checks. That stays on your machine until you share it.

**Share.** A mod you publish is a community mod under your name. It is not an official ModJolt mod.

## Checks and the tested code

| | Application runtime | Check record |
|---|---|---|
| macOS | Native. | 2026-12-13, on a Mac, with ModJolt 0.4.0-rc.2. Code: pyenv v2.9.0, mod tree `686e582a12feda02aa734bc4a311f36f35c1ca6c`. Evidence: `pyproject/images/demo.png` in that tree. Checks: `requires-python-picked` and `stock-unchanged`. |
| Linux | The app can run on Linux. | Not recorded. |

No Node.js requirement. No install or build step: pyenv is plain bash. Set `PYENV_PYPROJECT=1` in your shell to opt in.

## Licence

Independent mod, not endorsed by the pyenv project; the code change follows pyenv's MIT licence ([UPSTREAM-LICENSE](pyproject/UPSTREAM-LICENSE)); this repository's own files (checks, docs) are MIT ([LICENSE](LICENSE)).

Made with [ModJolt](https://github.com/modjolt/modjolt). Make the feature. Keep the change. Share the feature, not the fork.
<!-- modjolt:generated end -->
