# Repository workflow

## `/commit` workflow

Use the single active skill at `.github/skills/commit/SKILL.md`. GitHub Copilot discovers it
as `/commit`; the root `opencode.json` and `setup/COMMIT_COMMAND.md` wire the same workflow
into OpenCode.

The audit is read-only. It prints the requested file paths, tool/configuration PASS/MISSING
checks, branch/remotes presence, and staged, unstaged, and untracked paths. It does not print
file contents, diffs, remote URLs, environment-variable values, or keylogger log contents.
Present the complete report and ask **“Commit these files?”** before any write. Without an
explicit affirmative response, do not modify files, stage or unstage, commit, or push.

After confirmation, commit only already-staged changes and preserve the progression
`CHANGELOG.md` entry, separate `docs(changelog): record progression for <hash>` commit, and
push workflow. Never stage source files, force-push, or expose secrets.

The existing changelog helper remains at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
For the Keylogger Report, check only whether a `.log` file exists; never read its contents.
