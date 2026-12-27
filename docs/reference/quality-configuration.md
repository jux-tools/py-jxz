<!-- SPDX-FileCopyrightText: 2026 Georges Martin <jrjsmrtn@gmail.com> -->
<!-- SPDX-License-Identifier: Apache-2.0 -->

# Quality Configuration Reference

Single source of truth for all quality tool settings in py-jxz.

## Formatting Standards

| Setting | Value | Configured In |
|---------|-------|---------------|
| Line length | 88 | pyproject.toml `[tool.ruff]` |
| Quote style | Double | pyproject.toml `[tool.ruff.format]` |
| Indent style | 4 spaces (Python) | .editorconfig, pyproject.toml |
| Indent style | 2 spaces (YAML/JSON/TOML/MD) | .editorconfig |
| Line endings | LF | .editorconfig |
| Trailing whitespace | Trim (except .md) | .editorconfig, pre-commit |
| Final newline | Required | .editorconfig, pre-commit |

## Quality Checks by Stage

| Check | Pre-commit | Pre-push | CI | Notes |
|-------|------------|----------|----|-------|
| File hygiene | Yes | Yes | Yes | Whitespace, final newline, YAML/JSON/TOML syntax, merge markers, files over 1 MB, symlinks, case conflicts |
| Private keys (detect-private-key) | Yes | Yes | Yes | |
| Secrets in the staged changes (gitleaks) | Yes | - | - | Uses `GITLEAKS_CONFIG` if it is set |
| Secrets in the whole history (gitleaks) | - | Yes | Yes | Uses `.gitleaks.toml`; false positives in `.gitleaksignore` |
| Linting (ruff check) | Yes | - | Yes | Auto-fix |
| Formatting (ruff format) | Yes | - | Yes | Auto-fix; Python only, not the code blocks in Markdown |
| Markdown links and tables (rumdl) | Yes | - | Yes | Links within the repository only; rules in `[tool.rumdl]` |
| C4 model (Structurizr validate) | Yes | - | Yes | When a `.dsl` file changes; `scripts/check-c4.sh` needs Apple `container`, podman or docker |
| Type checking (ty) | - | Yes | Yes | Checks src/jxz; with ruff's ANN rules |
| Known vulnerabilities (pip-audit) | - | Yes | Yes | All of `uv.lock`, through `scripts/audit-dependencies.sh` |
| Tests, except slow and integration | - | Yes | Yes | |
| All tests | - | - | Yes | On Python 3.11, 3.12 and 3.13 |
| Coverage of at least 85% | - | - | Yes | Fails the test job |

CI runs the hooks themselves, both stages, in the Code Quality job of
`.github/workflows/test.yml`, so a check added to `.pre-commit-config.yaml` also runs there.
`.github/workflows/security.yml` adds Trivy, and repeats pip-audit every week. Its ruff security
rules (`S`) report only: they do not fail the build.

## Tool Versions

| Tool | Minimum Version | Purpose |
|------|-----------------|---------|
| Python | 3.11 | Runtime |
| ruff | 0.17.8 | Linting and formatting; hooks and CI use the version in `uv.lock` |
| ty | 1.5 | Type checking |
| pytest | 8.0 | Testing |
| pytest-cov | 4.0 | Coverage |
| prek | 0.5.10 | Hook runner, reads pre-commit's configuration format |
| git | 2.54 | Runs the push guard from its configuration |
| gitleaks | 8.30.1 | Secret detection; prek installs it |
| pip-audit | 2.7 | Known vulnerabilities |
| rumdl | 0.4.2 | Markdown links and tables |
| Structurizr | 2026.09.19 | C4 model validation (container image) |

## Configuration Files

| File | Purpose |
|------|---------|
| `pyproject.toml` | ruff, ty, pytest, coverage settings |
| `.pre-commit-config.yaml` | Hook definitions and stages |
| `scripts/check-push-refs.sh` | Push guard: only `main` and tags go to GitHub/GitLab |
| `.editorconfig` | Editor formatting rules |
| `.gitleaks.toml` | Rules for the history scan |
| `scripts/audit-dependencies.sh` | Dependency audit, run by the pre-push hook |
| `.gitleaksignore` | Secret detection exceptions |

## Installing the Hooks

Once per clone:

```bash
prek install --hook-type pre-commit --hook-type pre-push
git config hook.push-refs.event pre-push
git config hook.push-refs.command scripts/check-push-refs.sh
```

The push guard lets only `main` and tags reach GitHub/GitLab. It is set in git's
configuration (git 2.54 or later) rather than in `.pre-commit-config.yaml` because prek
and pre-commit show a hook only the first ref of a push.
