---
name: commit
description: Run a read-only repository audit, then optionally commit already-staged changes with the existing progression changelog workflow. Use when the user invokes /commit.
user-invocable: true
disable-model-invocation: true
---

# Commit audit and progression workflow

Run this workflow only when the user invokes `/commit`.

## 1. Print the repository file inventory

Print file paths only for files under `Source-Code/`, `apk/`, `assets/`, and `setup/`.
Exclude every `.dart_tool/`, `build/`, and `.idea/` directory, every `*.iml` file, and
`android/local.properties`. Do not open or print file contents.

On Windows PowerShell, run from the repository root:

```powershell
$excluded = '\\(\.dart_tool|build|\.idea)\\'
Get-ChildItem Source-Code, apk, assets, setup -File -Recurse -Force |
  Where-Object {
    $_.FullName -notmatch $excluded -and
    $_.Extension -ne '.iml' -and
    $_.Name -ne 'local.properties'
  } |
  ForEach-Object { Resolve-Path -Relative $_.FullName }
```

If a requested directory is absent or unreadable, report that explicitly; do not silently
omit it.

## 2. Check required tools and configuration

Check Flutter, Git, Python, ADB, and OpenCode. Report each installation/configuration check
as `PASS` or `MISSING`; do not print environment-variable values, configuration contents,
credentials, tokens, or remote URLs.

Check each executable by running its version command, but suppress all command output:

```powershell
foreach ($tool in 'flutter', 'git', 'python', 'adb', 'opencode') {
  if (Get-Command $tool -ErrorAction SilentlyContinue) {
    & $tool --version *> $null
    if ($LASTEXITCODE -eq 0) {
      "$tool installation: PASS"
    } else {
      "$tool installation: MISSING"
    }
  } else {
    "$tool installation: MISSING"
  }
}
```

Also check configuration without displaying its contents:

- Flutter: `Source-Code/pubspec.yaml` exists.
- Git: the current directory is a Git worktree and `origin` is configured. Do not print
  `git remote -v` or any remote URL.
- ADB configuration: `ANDROID_HOME` or `ANDROID_SDK_ROOT` is set to an existing directory.
  Report status only.
- OpenCode configuration: root `opencode.json` is valid JSON, and the configured skill and
  commit command files exist.
- Copilot: `.github/skills/commit/SKILL.md` exists with `name: commit`.

Report each configuration check as `PASS` or `MISSING`, with a short check label only.
Never dump environment variables or configuration files.

Example status-only configuration checks:

```powershell
if (Test-Path Source-Code\pubspec.yaml) { 'Flutter project config: PASS' } else { 'Flutter project config: MISSING' }
git rev-parse --show-toplevel *> $null
$isWorktree = $LASTEXITCODE -eq 0
$hasOrigin = (git remote) -contains 'origin'
if ($isWorktree -and $hasOrigin) { 'Git config: PASS' } else { 'Git config: MISSING' }
$sdk = $env:ANDROID_HOME
if (-not $sdk) { $sdk = $env:ANDROID_SDK_ROOT }
if ($sdk -and (Test-Path $sdk -PathType Container)) { 'ADB config: PASS' } else { 'ADB config: MISSING' }
python -c "import json,pathlib; c=json.load(open('opencode.json', encoding='utf-8')); assert pathlib.Path(c['skills'][0], 'commit', 'SKILL.md').is_file(); assert pathlib.Path(c['commands']['commit']['template'].split(':',1)[1].rstrip('}')).is_file()" *> $null
if ($LASTEXITCODE -eq 0) { 'OpenCode config: PASS' } else { 'OpenCode config: MISSING' }
if ((Test-Path .github\skills\commit\SKILL.md) -and (Select-String -Quiet -Path .github\skills\commit\SKILL.md -Pattern '^name: commit$')) { 'Copilot config: PASS' } else { 'Copilot config: MISSING' }
```

## 3. Verify the Git worktree state

Report the current branch, whether `origin` exists, and staged, unstaged, and untracked
paths. Use read-only commands and path/status output only:

```text
git branch --show-current
git remote
git diff --cached --name-only
git diff --name-only
git ls-files --others --exclude-standard
```

Do not print remote URLs, diffs, file contents, or credential material. Do not run commands
that alter the index or worktree during the audit.

## 4. Present the complete audit and ask for approval

Present one complete report containing:

- The requested file inventory.
- PASS/MISSING tool and configuration checks.
- Branch and origin presence.
- Staged, unstaged, and untracked file lists.
- Any missing/unreadable directories or other audit limitations.

Then ask exactly:

**Commit these files?**

Wait for an explicit affirmative answer. Until then, do not modify files, stage or unstage
anything, commit, or push. A negative or unclear answer ends the workflow without writes.

## 5. After explicit approval

The audit itself remains read-only. Only after an explicit affirmative response may the
user-requested commit workflow continue:

1. If nothing is staged, stop and ask the user to stage the intended files themselves.
   Never stage source files or change the index on the user's behalf.
2. If `CHANGELOG.md` is staged, stop and ask the user to unstage it themselves before
   retrying; do not use `git reset`.
3. Ask for the primary commit message and wait for the user's reply.
4. Confirm that the staged file list has not changed since the audit. If it has changed,
   stop and repeat the audit for fresh approval. Commit only the already-staged changes; do
   not include unstaged or untracked files.
5. Prepare a 3-4 line plain-English Progression Summary based on the committed changes.
6. Do not read keylogger logs. Determine only whether a latest `.log` file exists in
   `setup/keylogger/Windows/logs/`. Supply a 2-3 line Keylogger Report stating whether a log
   exists and that its contents were not read or compared. Never infer or invent logged
   activity.
7. Run the existing helper from the repository root to prepend the progression section to
   `CHANGELOG.md`, create its separate changelog commit, and push both commits to `origin`:

   ```powershell
   python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
     --changelog CHANGELOG.md --from-git `
     --keylog-dir setup/keylogger/Windows/logs `
     --summary "<3-4 plain-English lines>" `
     --keylog-comparison "<2-3 lines; report log presence and that contents were not read>" `
     --auto-commit --auto-push
   ```

   The helper remains at
   `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
   Do not replace it with a second helper or edit it as part of the audit.
8. Report both commit hashes and the push result. If any operation fails, report the failure
   and do not claim success.

Never force-push, expose secrets, or commit files that were not part of the user's approved
staged changes (apart from the generated changelog entry in its separate commit).
