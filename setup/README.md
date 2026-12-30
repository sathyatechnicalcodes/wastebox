# Project Template Setup

Reusable Flutter project template setup with a GitHub Copilot commit skill, a Windows
keylogger, and a progression changelog helper.

## Folder contract

| Folder | Purpose |
|---|---|
| `assets/` | Screenshots in `assets/screenshots/` for README, changelog, and store listings. |
| `.github/skills/commit/` | The single GitHub Copilot Agent Skill, invoked as `/commit`. |
| `setup/` | Commit instructions, the preserved changelog helper, keylogger source, and logs. |
| `apk/` | Release APKs copied here after `flutter build apk --release`. Generated, never hand-edited. |
| `Source-Code/` | The Flutter application. Run all `flutter` commands from this folder. |

## The `/commit` skill

The single active GitHub Copilot skill is `.github/skills/commit/SKILL.md`. Type `/commit`
in GitHub Copilot Chat to invoke it. It performs a read-only audit and asks **“Commit these
files?”** before any write. After approval, it preserves the staged-file commit, separate
`CHANGELOG.md` progression commit, and push to `origin`. It never reads keylogger log contents
or exposes secrets.

The root `opencode.json` points OpenCode to the same skill and delegates `/commit` through
`setup/COMMIT_COMMAND.md`. The existing helper remains at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.

Run the helper from the repository root:

```powershell
python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md --from-git `
  --keylog-dir setup/keylogger/Windows/logs `
  --summary "<3-4 line summary>" `
  --keylog-comparison "<2-3 lines noting log presence and that contents were not read>" `
  --auto-commit --auto-push
```

## The keylogger

`setup/keylogger/Windows/klog_main.cpp` is a low-level Windows keyboard hook.

```powershell
cd setup\keylogger\Windows
.\build.ps1     # builds with Visual Studio Build Tools and the C++ workload
.\run.ps1       # starts it in the background with the expected working directory
.\check.ps1     # reports BUILT / RUNNING / LOGGING
```

It writes `logs\YYYY-MM-DD__HH-MM-SS.log`. The commit workflow reports only whether a log
exists and never reads or displays its contents. If `cl.exe` is unavailable, the build script
reports that plainly.

## Root `.gitignore`

`*.log` is ignored so session logs stay local; `setup/keylogger/Windows/logs/.gitkeep` keeps
the directory in the repository. `android/local.properties` is machine-specific and ignored.
