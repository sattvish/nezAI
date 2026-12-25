This page is the single implementation log for rebuilding Nez from a clean project baseline.

## Reset decision — 25 December 2026

The previous Nez project/repository has been deleted by the user. Treat the application implementation as <b>starting from zero</b>. Do not assume any previous source files, repository, Flutter app, orb prototype, Python environment, dependencies or build outputs still exist.

The product vision and architecture remain documented in the Nez master project guide and technology reference. This reset applies to implementation progress, not to the approved product direction.

## Working approach

- Project name: Nez
- First target: Windows desktop
- Later target: Android; macOS and iOS after that
- IDE: Visual Studio Code
- Development collaboration: user works directly with ChatGPT for explanations, code and troubleshooting.
- Do not use Kiro, Copilot, editor AI agents or another coding assistant as part of the development workflow.
- Teach one small step at a time in beginner-friendly language.
- Give exact instructions and commands, explain what they do, and wait for the user to share results before moving to the next step.
- Do not assume a command succeeded. Verify with its output.
- Do not install packages before the milestone needs them.
- Use Git checkpoints so changes can be recovered.
- Keep the architecture modular, but avoid premature complexity.

## Current project status

<callout icon="🧭" color="yellow_bg">
<b>Implementation progress: 0%.</b> The previous project was deleted. No project repository, source code, application prototype or implementation milestone is currently counted as complete.
</callout>

| Area | Status |
| --- | --- |
| Previous project files and repository | Deleted by user; do not reuse or assume they exist |
| VS Code | To be checked |
| Git | To be checked again |
| Python 3.15 | Selected project target; installation must be re-verified |
| uv | To be checked again |
| Flutter and Dart | Preferred client stack; installation must be re-verified |
| Windows desktop build tools | To be checked |
| Nez source repository | Not created |
| Python core | Not created |
| Flutter application | Not created |
| Local AI runtime and models | Not installed or configured for this fresh project |
| Orb and companion | Not implemented in this fresh project |
| Voice, memory, security and execution tools | Not implemented |

Previously reported versions are historical reference only. They must not be treated as currently installed until checked on the machine.

## Development roadmap

### Step 01 — Prepare the development environment

<b>Status:</b> Not started

<b>Goal:</b> Confirm that the required tools are installed and working.

Planned checks:

1. Visual Studio Code opens.
2. Git is available in the VS Code terminal.
3. Python 3.15 is available.
4. uv is available.
5. Flutter and Dart are available.
6. Windows desktop build tools are available.

Do not install or reinstall tools until we check what is already present.

### Step 02 — Create the Nez project folder and Git repository

<b>Status:</b> Not started

<b>Goal:</b> Create a clean project directory and initialise version control.

Planned actions:

1. Choose the project location.
2. Create the <code>nez</code> folder.
3. Open that folder in VS Code.
4. Initialise Git.
5. Add a minimal README and .gitignore.
6. Make and verify the first commit.

### Step 03 — Create the Python 3.15 environment

<b>Status:</b> Not started

<b>Goal:</b> Create a clean Python project managed by uv.

Planned actions:

1. Initialise the Python project.
2. Create the virtual environment.
3. Verify the interpreter path and version.
4. Add only the initial development tools.
5. Run a minimal Python test.

Python 3.15 remains the selected target. Validate dependency compatibility as each dependency is introduced. Do not downgrade or add another Python version without evidence of a specific blocker.

### Step 04 — Create the Flutter Windows application

<b>Status:</b> Not started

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

A step becomes <b>Complete</b> only after the user runs it and the result is verified. If something fails, mark it <b>Blocked</b> or <b>In progress</b>, record the error and resolve it before moving forward.

## Immediate next action

Start with Step 01. Check whether Visual Studio Code is installed and opens successfully. Then verify the development tools one at a time from its integrated PowerShell terminal.

Do not create the repository or install dependencies until the environment audit is complete.