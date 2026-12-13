# pyenv/pyenv: pyenv picks the Python version from pyproject.toml requires-python (opt-in)

For [pyenv/pyenv#1233](https://github.com/pyenv/pyenv/issues/1233) "Utilize pyproject.toml (PEP518)".

## What it does

With `PYENV_PYPROJECT=1` set, and only when no `.python-version` file is found in the current folder or any folder above it, pyenv reads `requires-python` from the `[project]` table of the nearest `pyproject.toml` and uses the **highest installed** CPython version that satisfies it, instead of the global version. `pyenv version` names the file it used:

```text
$ cd acme-api          # requires-python = ">=3.11,<3.13"
$ pyenv version
3.10.14 (set by ~/.pyenv/version)
$ PYENV_PYPROJECT=1 pyenv version
3.12.10 (set by ~/projects/acme-api/pyproject.toml)
```

- Without `PYENV_PYPROJECT=1` (exactly `1`), pyenv behaves as stock v2.9.0.
- `PYENV_VERSION`, `pyenv shell` and any `.python-version` (also one in a parent folder) still win.
- Specifiers: `==`, `!=`, `<`, `<=`, `>`, `>=`, `~=`, comma-combined, and `.*` with `==` / `!=` (e.g. `>=3.10,<3.13`, `==3.12.*`, `~=3.11.0`). Missing parts count as zero, as in PEP 440 (`==3.12` means 3.12.0).
- When nothing installed matches, it fails with ``pyenv: no installed Python version satisfies requires-python `>=3.15' (set by .../pyproject.toml)`` and exit status 1; `pyenv install` is never started for you.
- Pure bash, as pyenv is. The file is read line by line with fixed patterns; its content is never evaluated. `===`, anything else, or a multi-line value is reported as unsupported.

To use it day to day, add `export PYENV_PYPROJECT=1` to your shell startup file after installing the mod.

## Get this feature

_No link to this mod has been added yet, so there is no request to paste. Its author adds one when they publish it (`modjolt export pyproject --url <its GitHub address, pinned to a commit>`)._

## What changes

- `libexec/pyenv-version-pyproject` (new, internal command): finds the nearest `pyproject.toml`, reads `requires-python` from `[project]`, picks the highest installed plain CPython version that satisfies it; `--origin` prints the file
- `libexec/pyenv-version-name` (+9/-1): when opted in and `pyenv version-file` fell back to the global file, uses that version
- `libexec/pyenv-version-origin` (+8/-1): in the same case, names the `pyproject.toml`

Side effect: `pyenv commands` and `pyenv help` list one more command, `version-pyproject`.

## Limits

- Only installed plain CPython versions (`3.12.4`) are candidates: no PyPy or other flavours, prereleases or virtualenvs.
- Only a one-line string value (`requires-python = ">=3.11"` or with single quotes) in `[project]`, or `project.requires-python` at top level. Poetry's `[tool.poetry.dependencies] python` is not read.
- The nearest `pyproject.toml` is the one used; if it has no `requires-python`, pyenv falls back to the global version as stock does.
- A `.python-version` anywhere above wins even when a `pyproject.toml` is closer (this differs from the "whichever is closer" idea in the thread).

## Compatibility and verification

| Field | Value |
|---|---|
| Upstream source | https://github.com/pyenv/pyenv.git |
| Base / mod version | v2.9.0 (`579480993cec`) / mod `e2f34c36da43` |
| Last tested | VERIFIED on v2.9.0 · darwin-arm64 (macOS, /bin/bash 3.2.57) · 2026-12-13. Linux: not yet verified |
| Behavioral checks | `requires-python-picked` (40 assertions; fails on stock, passes with the mod): `pyenv version` / `version-name` / `version-origin` / `which` / `exec` for every specifier form, the origin shown, `.python-version` and `PYENV_VERSION` winning, the no-match error and exit status, a hostile value never evaluated, no opt-in = stock. Guard `stock-unchanged`: 346 command runs (`version`, `version-name`, `version-origin`, `version-file`, `local`, `global`, `sh-shell`, `which`, `exec`, `versions`, `latest`, `prefix`, `.python-version` resolution, `PYENV_VERSION`, with and without the opt-in) byte-identical in output and exit status to stock v2.9.0 (`checks/stock-guard.txt`, recorded twice from stock, identical). All in a throwaway `PYENV_ROOT` with fake versions; nothing downloaded |
| Application regression coverage | pyenv's own bats tests not run: bats is not shipped in the repository (`make bats` clones it) and was not available offline |
| Runtime | `modjolt use --link` gives you a command that runs the last verified copy |
| Permissions and trust | Someone else's code. Nothing of it runs before your own approval. Its checks then run in the operating system's sandbox (macOS: sandbox-exec; Linux: bubblewrap): your home folder, other projects and drives closed, writes only inside the app copy and its zone, no network. pyenv has no dependencies and no build step. The app then runs with your own rights |
| Dependencies | none (bash and coreutils, as pyenv itself) |
| Environments | macOS: supported (no browser needed), verified here. Linux: not yet verified |

Author-reported evidence; your agent runs every check again on your copy before the mod is used. A passing check proves the behaviour it tests, not that the code is safe or bug-free. This is not a security certification.

## Make it yours

```text
Extend this mod with my idea: <your idea>. Keep pyproject as a pinned parent, verify my new behavior independently and prepare my extension for sharing without publishing it yet.
```

## Update or remove

Ask your agent to update pyenv/pyenv or remove this mod. An update carries the mod to the new release and checks it again; if it cannot be made green, your copy stays as it was. `modjolt undo` goes back one step. This covers the app's code only; data the app stored while the mod ran stays.

## Credits and license

- Upstream: [pyenv/pyenv](https://github.com/pyenv/pyenv.git), MIT; its notice: [UPSTREAM-LICENSE](UPSTREAM-LICENSE). The code change is a modification of pyenv/pyenv and is shared under its licence.
- This mod: ModJolt
- Thanks to native-api for the analysis that `requires-python` is a range, not a version (#1233), and to rohitmulani63-ops and macayu17 for the design and measurements in the thread. The upstream work in progress is [#3673](https://github.com/pyenv/pyenv/pull/3673) (a `pyenv toml-requires-python` listing command), with automatic selection planned on top of it: that is the path to this in pyenv itself.
- Independent mod, not endorsed by the pyenv/pyenv project. Made with ModJolt (this line may be removed; licence notices stay).
