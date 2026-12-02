---
name: just
description: Run project workflows using the just task runner. Use when testing, linting, formatting, committing, pushing, or deploying. Always prefer just tasks over running underlying commands directly.
---

Run the requested workflow using `just`. If $ARGUMENTS is provided, focus on that workflow (test, lint, commit, push, deploy). Otherwise, follow the appropriate workflow for the current task.

## Available Tasks

### Testing
- `just unit` — Unit tests with 100% coverage requirement
- `just integration` — Integration tests (starts Colima/Docker if needed)
- `just test` — All tests concurrently (unit + integration)

### Code Quality
- `just format` — Format with ruff (run before linting)
- `just lint` — Lint with ruff + pyright

### Pre-commit & Push
- `just pc` — Pre-commit: runs test + lint concurrently (required before every commit)
- `just push` — Runs `pc`, then pushes and watches CI workflow

### Deploy
- `just deploy` — Triggers CD workflow via GitHub Actions and watches it

## Workflows

### Making a commit
1. `just pc` — run full test suite + linter
2. `git add <specific files>` — stage only the files you changed (never `git add -A` or `git add .`)
3. `git commit -m "..."` — write a clear, concise commit message
4. Optionally: `just push` to push and monitor CI

### Pushing to origin
Use `just push` instead of `git push` directly — it runs `just pc` first, then pushes and watches the CI run.

### Deploying
Deploy only via GitHub Actions, never locally:
1. Ensure changes are pushed (`just push`)
2. `just deploy` — triggers the CD workflow and watches it complete

## Rules
- **Always use `just` tasks** — never run the underlying commands (pytest, ruff, etc.) directly
- **Never `git add -A` or `git add .`** — add specific files only to avoid accidentally staging secrets or binaries
- **No `Co-Authored-By` trailers** in commit messages
- **`just web` must be killed after use** — gunicorn workers persist; use `lsof -i :8080` to find and kill them
- Integration tests need Docker/Colima — `just integration` handles starting Colima automatically
