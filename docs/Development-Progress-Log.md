This page is the canonical implementation-status record for Nez. Product direction is documented in [Nez.md](Nez.md); this log records repository evidence and verified progress.

## Audit baseline — 25 December 2026

<b>Confirmed workspace:</b> <code>D:\code\nezai</code> (the opened workspace and active repository root).

The checkout exists and contains a small Python package scaffold and local virtual-environment artifacts. These files do not by themselves prove that the environment or application works. The earlier claim that the repository was deleted and implementation had reset to zero is outdated.

## Collaboration and verification

- GitHub Copilot is being used for Markdown documentation inspection and synchronization. The previous instruction prohibiting Copilot is obsolete.
- Do not infer successful setup or runtime behavior from a directory, manifest, lock file or executable artifact alone.
- Record exact evidence for completed steps. Mark unrun checks as pending and include their commands.
- Keep product requirements separate from implemented capabilities.
- Do not install packages or change the environment just to complete a status audit.

## Current project status

Status labels: <b>Confirmed complete</b> means the outcome is supported by direct evidence; <b>In progress</b> means work has started but is unfinished; <b>Not started</b> means no implementation is present; <b>Needs verification</b> means artifacts exist but functionality is unconfirmed; <b>Blocked</b> means a specific issue prevents progress.

| Area | Status |
| --- | --- |
| Workspace and repository | Confirmed complete for checkout/path/status inspection: <code>D:\code\nezai</code>, branch <code>main</code> tracking <code>origin/main</code>; working tree was clean before this update and now contains only the five documentation changes listed in Git status. Remote URL and commit history need verification. |
| Python project configuration | Confirmed complete as project metadata: <code>pyproject.toml</code>, <code>.python-version</code> (3.15.3), and <code>uv.lock</code> are present. Runtime behavior needs verification. |
| Python package and CLI | Needs verification: minimal package and entry-point declaration, local <code>.venv</code>, package metadata and entry-point artifact are present; interpreter and CLI execution were not verified. |
| Flutter and Dart | Not started for the application; <code>clients/flutter/</code> contains only <code>.gitkeep</code>. SDK availability needs verification. |
| Tests | Not started; <code>tests/</code> contains only <code>.gitkeep</code>. |
| Orchestrator, modes, AI, memory, voice, vision, security and computer-use | Not started; these are product requirements, not implemented capabilities. |
| Windows build and Android client | Not started; no Flutter application is present to build. |

### Verified development environment

Verified from the opened workspace and repository files:

- Workspace path is <code>D:\code\nezai</code>.
- Git reports branch <code>main</code> tracking <code>origin/main</code> with no working-tree changes at audit time.
- <code>.python-version</code> specifies 3.15.3; <code>pyproject.toml</code> requires Python >=3.15.
- A <code>.venv</code> directory, Python executable, installed-package metadata and <code>nez-core.exe</code> artifact are present.
- <code>uv.lock</code> is present.

Python/uv executable versions, environment synchronization, CLI output, Git remote URL, Flutter/Dart SDKs and Windows build tools were not verified. No runtime or tool-version commands were run for this audit.

### Completed setup steps

- Repository checkout, workspace root, branch and working-tree status confirmed.
- Python project metadata and the minimal <code>nez_core</code> package/CLI declaration confirmed in tracked files.
- Local environment and CLI artifacts confirmed present, but not confirmed runnable.
- Repository directory scaffold and project documentation confirmed present.

### In-progress steps

- Verify the existing Python environment and CLI without syncing/installing packages.
- Verify Git remote configuration and tool availability before desktop setup.

### Pending / not-started steps

- Verify Python and uv versions and run the existing CLI artifact without syncing or installing packages.
- Add and run focused tests for the Python package.
- Verify Flutter, Dart and Windows build tools; create a Flutter app only as a later implementation step.
- Implement the orchestrator, model boundary and remaining product capabilities in tested increments.

### Known blockers

No external blocker is confirmed. Runtime and toolchain checks remain outstanding. A Windows Flutter build cannot yet be attempted because the repository has no Flutter application. No step is currently marked Blocked.

<b>Out-of-scope metadata discrepancy:</b> <code>pyproject.toml</code> still describes the package as “Nez AI”; the current product name is Nez. It was not changed because this task is documentation-only.

### Verification commands still pending

Run from <code>D:\code\nezai</code> in PowerShell. These checks have not been run as part of this audit:

```powershell
git status --short --branch
git remote -v
.\.venv\Scripts\python.exe --version
uv --version
.\.venv\Scripts\nez-core.exe
flutter --version
dart --version
flutter doctor -v
```

The Flutter commands check tool availability only; a Windows build remains pending until a Flutter app exists.

## Development roadmap

### Step 01 — Verify the development environment

<b>Status:</b> In progress — workspace and project files are confirmed; executable and SDK checks remain pending.

<b>Goal:</b> Confirm that the configured project environment and required Windows development tools are available and working.

Planned checks:

1. Verify Git status, branch and remote configuration.
2. Verify the project Python interpreter and uv.
3. Run the existing <code>nez-core.exe</code> entry-point artifact directly, without triggering an environment sync.
4. Check Flutter, Dart and Windows build tooling before beginning desktop work.

### Step 02 — Verify repository configuration

<b>Status:</b> In progress — checkout and current branch/status are confirmed; remote configuration and commit history remain unverified.

<b>Goal:</b> Confirm the existing repository's remote and history. Do not create another project directory or reinitialize Git.

### Step 03 — Verify the Python 3.15 environment

<b>Status:</b> Needs verification — project configuration and local environment artifacts exist; usable/synchronized state is unconfirmed.

<b>Goal:</b> Verify the existing Python project and environment managed by uv; do not recreate or modify it during the audit.

Planned actions:

1. Verify the interpreter path and version.
2. Run the existing CLI entry-point artifact directly.
3. Record any actual runtime error; do not synchronize or install dependencies as part of this audit.

Python 3.15 remains the selected target. Validate dependency compatibility as each dependency is introduced. Do not downgrade or add another Python version without evidence of a specific blocker.

### Step 04 — Create the Flutter Windows application

<b>Status:</b> Not started — <code>clients/flutter/</code> is a placeholder only.

<b>Goal:</b> Build the smallest working Nez desktop application.

Planned actions:

1. Create the Flutter Windows project.
2. Run the untouched starter application.
3. Confirm it opens on Windows.
4. Run Flutter analysis and tests.
5. Save a Git checkpoint.

### Step 05 — Define and connect the Flutter and Python boundary

<b>Status:</b> Not started

<b>Goal:</b> Establish a clear, testable communication path between the desktop UI and local Python core.

Planned actions:

1. Define a small typed request/response contract.
2. Choose the simplest suitable local communication mechanism.
3. Start the Python core.
4. Send a test request from Flutter.
5. Display the real Python response in Flutter.
6. Test error handling and process shutdown.

Do not add FastAPI or a separate service process unless the proof of concept justifies that boundary.

### Step 06 — Establish the Nez application foundation

<b>Status:</b> Not started

<b>Goal:</b> Create the first real application structure without implementing every future feature.

Planned modules:

- Application configuration and lifecycle.
- Central request/task orchestration.
- Model-provider interface.
- Logging and error handling.
- Initial tests.

### Step 07 — Add local AI

<b>Status:</b> Not started

<b>Goal:</b> Connect a local model runtime and produce genuine model responses.

Planned actions:

1. Evaluate and install Ollama if appropriate.
2. Benchmark a suitable local model on the actual PC.
3. Connect through a replaceable provider adapter.
4. Stream a real response to Flutter.
5. Test unavailable-model and runtime-error cases.

### Later milestones

8. Automatic mode resolution and specialist workflows.
9. Conversation and project memory.
10. Independent security policy, permissions and approvals.
11. Floating companion and orb.
12. Voice activation, speech recognition, speech output and captions.
13. Vision, browser and desktop tools.
14. Integrations and Windows release hardening.
15. Android client and offline capabilities.

These are future milestones, not current implementation progress.

## Progress recording rules

For every step, record:

- Goal.
- Exact actions and commands performed.
- Files or settings changed.
- Decisions made.
- Verification output.
- Problems and how they were resolved.
- Next step.

A step becomes <b>Complete</b> only when repository or runtime evidence verifies its outcome. If a command has not been run, mark the check pending. If something fails, mark it <b>Blocked</b> or <b>In progress</b> and record the exact error.

## Next recommended action

From <code>D:\code\nezai</code>, run <code>.\.venv\Scripts\python.exe --version</code>, <code>uv --version</code> and <code>.\.venv\Scripts\nez-core.exe</code>, then record the actual output. These read-only checks do not sync or install packages and are still pending.

## Progress history

### 25 December 2026 — Repository and documentation audit

- Confirmed the opened workspace and repository root are <code>D:\code\nezai</code>.
- Inspected the tracked tree, Markdown files, Git branch/status and Python project files.
- Corrected the stale claim that the repository had been deleted and implementation was at zero.
- Recorded setup conservatively; Python/uv runtime and Flutter/toolchain verification remain pending.
- Synchronized current status across the README, technology reference, master guide and UX specification.