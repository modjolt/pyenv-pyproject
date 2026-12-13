# pyenv: pick the Python version from pyproject.toml (opt-in)

> **Official ModJolt catalog mod.**

In [pyenv](https://github.com/pyenv/pyenv) **v2.9.0**, with `PYENV_PYPROJECT=1` set, a project with no `.python-version` gets the highest installed Python that satisfies `requires-python` in its `pyproject.toml`, and `pyenv version` says so. Without the variable, pyenv behaves exactly as before.

![Terminal: with PYENV_PYPROJECT=1, pyenv version picks 3.12.10 from requires-python >=3.11,<3.13 in pyproject.toml; .python-version still wins; no match exits 1](images/demo.png)

## Try this mod

**Where it works** (ModJolt 0.4.0-rc.2, adding this mod as someone else's code):

| System | This mod | How we know |
|---|---|---|
| macOS (Apple silicon) | Supported | No browser checks. Its checks passed on the maintainers' Mac (2026-12-13). |
| Linux | Not yet verified | This mod's checks have not been run on Linux yet. |

Build notes: No install or build step: pyenv is plain bash. Set `PYENV_PYPROJECT=1` in your shell to opt in.

Paste this into Claude Code on your Mac (on Linux this mod is not yet verified):

```text
Give me pyenv/pyenv with this exact mod: https://github.com/modjolt/pyenv-pyproject/tree/686e582a12feda02aa734bc4a311f36f35c1ca6c/pyproject and nothing else. If ModJolt is not installed, get it only from its official release https://github.com/modjolt/modjolt/releases/tag/v0.4.0-rc.2 and, before installing, verify the release and asset attestations with gh and check that the archive's SHA-256 is 09773da947a08d640c4d4aff7e0b2ada770cc4765cc15750557ea306b13207db. Use a fresh copy of the pyenv version the mod names. Show me what the mods change and stop for my own approval before any third-party code runs. Then open the working app. Stop if any verification fails.
```

This link is pinned to one exact version (commit `686e582a12feda02aa734bc4a311f36f35c1ca6c`); this page can change, the pinned files can't.

**Before you paste it:**
- Check that the ModJolt link in it really is `github.com/modjolt/modjolt`. An attestation shows the file came from that release; it doesn't make the code safe.
- It needs Claude Code on macOS (Apple silicon) or Linux ([see PLATFORMS](https://github.com/modjolt/modjolt/blob/main/docs/PLATFORMS.md)), Node.js 22, git, the GitHub CLI (`gh`) signed in to any GitHub account (to verify the release), on Linux also bubblewrap, and a few GB free ([full list](https://github.com/modjolt/modjolt/blob/main/docs/QUICKSTART.md)).
- Use a test setup: the customised app runs with your own rights, and undo restores code, not data.

**What it does and doesn't do:** Only when opted in and no `.python-version` is found walking up: reads `requires-python` from the `[project]` table of the nearest `pyproject.toml` (one line, fixed patterns, never evaluated) and picks the highest installed plain CPython that satisfies it (`==`, `!=`, `<`, `<=`, `>`, `>=`, `~=`, comma-combined, `.*`); `pyenv version` shows `(set by …/pyproject.toml)`. `PYENV_VERSION`, `pyenv shell` and `.python-version` still win; if nothing installed matches it says so and exits 1. Not read: PyPy, prereleases, virtualenvs, multi-line values, Poetry's `tool.poetry.dependencies`. It picks the highest match, not the "exactly one qualifies" rule discussed upstream. Checked with fake installed versions in a throwaway `PYENV_ROOT` under `/bin/bash` 3.2 (40 assertions), and a guard of 346 runs of `version`, `version-name`, `local`, `global`, `which`, `exec`, `versions` and more that stay byte-identical to stock; pyenv's own bats tests were not run. Pure bash, no dependencies, no build. It answers [pyenv#1233](https://github.com/pyenv/pyenv/issues/1233); the upstream route is [#3673](https://github.com/pyenv/pyenv/pull/3673) plus selection on top.

**[What it changes, its checks and evidence →](pyproject/README.md)** · **Did it work for you? [Tell us](https://github.com/modjolt/modjolt/issues/new?template=it-worked.yml&title=Worked%3A%20modjolt%2Fpyenv-pyproject%20on%20%3Csystem%3E)** (two minutes, optional) · Problems with this mod: open an issue here (no tokens, private URLs or credentials). ModJolt itself: [its repository](https://github.com/modjolt/modjolt).

Made with [ModJolt](https://github.com/modjolt/modjolt): *Don't rebuild it. Make it yours.* Independent mod, not endorsed by the pyenv project; the code change follows pyenv's MIT licence ([UPSTREAM-LICENSE](pyproject/UPSTREAM-LICENSE)); this repository's own files (checks, docs) are MIT ([LICENSE](LICENSE)).

---

**This is a ModJolt mod:** one feature for your own copy of pyenv, with the checks that show it works and the exact version it was built on. [ModJolt](https://github.com/modjolt/modjolt) brings game-style modding to the open-source apps you use every day, powered by AI: create features, install and combine other people's mods, share your own, and keep them working as the app evolves.

**[More mods in the catalog →](https://github.com/modjolt/modjolt#the-catalog)** · **[Make your own →](https://github.com/modjolt/modjolt#what-would-you-change)** · *Make the feature. Keep the change.*
