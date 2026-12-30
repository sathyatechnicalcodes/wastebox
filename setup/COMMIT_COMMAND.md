For `/commit`, follow the single repository skill in
`.github/skills/commit/SKILL.md` exactly. Perform its complete read-only audit first and ask
exactly **“Commit these files?”**. Do not modify files, stage or unstage anything, commit, or
push before the user's explicit affirmative response.

After approval, preserve the existing staged-change workflow: commit only the user's already
staged files, ask for the primary commit message, prepend the progression to `CHANGELOG.md`
with the helper at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`,
create the separate changelog commit, and push both commits to `origin`. Never read keylogger
log contents or expose secrets.
