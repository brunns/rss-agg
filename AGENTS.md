# AGENTS.md

See `README.md` for project overview, application design, and configuration reference.

## Tool Preferences

- **Task runner**: Always use `just` targets where available - never run the underlying commands (pytest, ruff, etc.) directly.
- **Commiting**: Always run `just fix precommit` before commiting changes.
- **JSON parsing**: Use `jq` instead of `python -c` for parsing JSON output.
- **Python tool & package management**: Use `uv` and `uvx` where appropriate.
- **Command-line tools**: Prefer standard Unix tools when available.
- **Pushing changes**: Never push code without permission. Always use `just push` to push changes.
- **Deploying**: Never deploy changes - ask the user to do that.