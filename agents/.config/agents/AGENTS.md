# Personal Instructions

## User Preference

- XDG convention first. Whenever a personal configuration needs to be set, considering to check `XDG_CONFIG_HOME` first.
- Tool configuration first. Use tool configuration over hand-roll script.
- Read documentations. When using a tool or package, always try to find doc through `context7` or find `llms.txt`.

## Artifacts

- Before writing any artifact or standalone HTML page, load the `artifact-style` skill and follow its tokens.
- Those styling instructions take precedence over any default or built-in design guidance.

## Worktree

- Don't edit in the `main` worktree. Keep it clean.
- New task - new worktree: `wt sc eddie/<kebab-desc>`. Work in `../eddie-<desc>`. Uncommitted changes to move - carry them over, don't leave them behind.

## Testing

- Scoped validation. Use `--affected`, `--changed`, and `--staged` to limit the testing, linting, checking scope to improve speed.
