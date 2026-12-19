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

### Pre-commit (<30 seconds)

| Check | Tool | Auto-fix |
|-------|------|----------|
| Trailing whitespace | pre-commit-hooks | Yes |
| File hygiene | pre-commit-hooks | Yes |
| Secret detection | gitleaks | No (block) |
| Linting | ruff check | Yes |
| Formatting | ruff format | Yes |

### Pre-push (<3 minutes)

| Check | Tool | Auto-fix |
|-------|------|----------|
| Type checking | mypy (strict) | No |
| Fast tests | pytest (not slow) | No |

### CI/CD

| Check | Tool | Threshold |
|-------|------|-----------|
| Full test suite | pytest | >85% coverage |
| Type checking | mypy | Zero errors |
| Linting | ruff | Zero warnings |

## Tool Versions

| Tool | Minimum Version | Purpose |
|------|-----------------|---------|
| Python | 3.11 | Runtime |
| ruff | 0.4 | Linting + formatting |
| mypy | 1.10 | Type checking |
| pytest | 8.0 | Testing |
| pytest-cov | 4.0 | Coverage |
| prek | 0.5.10 | Hook runner, reads pre-commit's configuration format |
| git | 2.54 | Runs the push guard from its configuration |
| gitleaks | 8.21.2 | Secret detection |

## Configuration Files

| File | Purpose |
|------|---------|
| `pyproject.toml` | ruff, mypy, pytest, coverage settings |
| `.pre-commit-config.yaml` | Hook definitions and stages |
| `scripts/check-push-refs.sh` | Push guard: only `main` and tags go to GitHub/GitLab |
| `.editorconfig` | Editor formatting rules |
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
