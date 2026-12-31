# Repository Workflow — AGENTS.md

## Commit workflow

Every commit in this repository uses the two-commit progression workflow defined in
[`.agents/skills/commit-progression-changelog-builder/SKILL.md`](../.agents/skills/commit-progression-changelog-builder/SKILL.md)
and wired to OpenCode via the root `opencode.json` and `setup/COMMIT_COMMAND.md`.

For each checkpoint:

1. Commit the intended staged changes (`<new_commit>`).
2. Prepend a progression entry to `CHANGELOG.md` (Progression Summary + Keylogger Report note).
3. Commit `CHANGELOG.md` separately as `docs(changelog): record progression for <hash>`.
4. Push both commits to `origin`.

## Safety & privacy rules

- Never force-push.
- Never commit secrets or `android/local.properties`.
- Keylogger log contents must not be accessed; report only whether a log exists and explicitly state that its contents were not read.
- Do not commit large release `.apk`/`.aab` binaries unless explicitly requested.
