> <b>Document status:</b> Living technical reference. This page records the recommended Nez technology stack, dependencies, APIs, platform requirements and implementation sequence. It distinguishes selected tools from proposals and future options. Nothing listed as proposed should be treated as installed or finalized until tested.

## 1. Purpose and product context

Nez is a cross-platform, local-first Personal AI Operating Environment. The rollout priority is Windows first, Android second, then macOS and iOS. It uses one logically central orchestrator with reusable specialist workflows and distributed device runtimes. The first implementation should be a modular monolith, not a collection of microservices.

Core principles:

- Local processing by default.
- Every individual cloud AI request requires explicit user approval.
- Sensitive actions require separate approval, even when AI processing is local.
- Models propose actions; an independent security layer authorizes them.
- Use least privilege and verify tool outcomes before reporting success.
- Mobile must retain useful local functionality when the desktop is offline.
- Build and test integrated increments; do not install every possible dependency in advance.

## 2. Stack at a glance

| Layer | Recommended technology | Status |
| --- | --- | --- |
| Shared client | Flutter + Dart | Preferred; validate with Windows proof of concept |
| Backend / intelligence core | Python 3.15 | Selected project interpreter; validate package compatibility incrementally |
| Python environment and packages | uv | Selected; local environment artifacts exist, CLI/version not verified |
| Version control | Git | Required |
| IDE | Visual Studio Code | Current workspace is open at `D:\code\nezai` |
| Windows build tools | Visual Studio Community, Desktop development with C++ | Not verified; no Flutter Windows app exists yet |
| Orchestration | LangGraph | Initial recommendation |
| Data validation | Pydantic | Recommended |
| Local model runtime | Ollama on Windows | Initial recommendation |
| Local database | SQLite + FTS5 | Recommended |
| Local vector retrieval | sqlite-vec | Optional; validate before adoption |
| Local API | FastAPI + Uvicorn | Use where a process boundary is needed |
| Browser automation | Playwright | Later module |
| Windows automation | Windows UI Automation + Python adapters | Later module |
| Android native adapter | Kotlin | Android phase |
| Apple native adapters | Swift | Future phases |
| Windows native adapter | C#/.NET and Windows APIs | As needed |

## 3. Programming languages

- <b>Python 3.15:</b> backend, orchestrator, AI provider adapters, workflows, memory, tools, security and automation. This is the selected project interpreter; validate compatibility of each dependency before adopting it.
- <b>Dart:</b> Flutter client and shared UI logic.
- <b>C#/.NET:</b> Windows-specific native capabilities where useful.
- <b>Kotlin:</b> Android-specific integrations.
- <b>Swift:</b> future macOS and iOS integrations.
- <b>SQL:</b> database schema and queries.
- <b>JSON:</b> configuration, structured data and typed communication payloads.

Python and Dart are the primary languages for the first Windows milestone. Do not install every native platform toolchain now.

## 4. Development environment and tooling

| Tool | Purpose | Timing |
| --- | --- | --- |
| Visual Studio Code | Editor; opened workspace | Confirmed workspace path: `D:\code\nezai` |
| Python 3.15 | Backend runtime | `.python-version` specifies 3.15.3; executable version/run not verified |
| uv | Python environment and dependency management | `uv.lock` exists; CLI availability/version and sync state not verified |
| Git | Source control | Branch `main` tracks `origin/main`; status was clean before this documentation update, with only Markdown files changed since. Remote URL/history not verified |
| Flutter SDK | Cross-platform client framework | Not verified; no Flutter app manifest/source is present |
| Dart SDK | Flutter language; included with Flutter | Not verified |
| Visual Studio C++ workload | Windows Flutter desktop build toolchain | Not verified; no Flutter app exists to build |
| Android Studio + Android SDK | Android builds and emulator | Later platform phase; not verified |
| Docker Compose | Optional local infrastructure | Only if needed |

Development quality tools:

- <code>ruff</code>: Python linting and formatting.
- <code>pyright</code>: static type checking.
- <code>pytest</code>: Python tests.
- <code>pytest-asyncio</code>: asynchronous Python tests.
- Flutter test tooling: unit, widget and integration tests.

## 5. Flutter client and native platform dependencies

<b>Shared client</b>

- Flutter and Dart.
- Flutter Material components or a purpose-built Nez design system.
- Platform Channels for calls into native platform code.
- Dart FFI where a native library interface is appropriate.

<b>Platform adapters</b>

- Windows: Windows APIs and, where appropriate, C#/.NET.
- Android: Kotlin.
- macOS/iOS: Swift, in later phases.

<b>Client responsibilities</b>

- Chat, streaming responses and conversation history.
- Mode switching and project context.
- Task status, cancellation and agent activity.
- Cloud consent and sensitive-action approval screens.
- Settings, permissions and memory controls.
- Voice controls, image capture/upload and file selection.
- Notifications and offline state.

Flutter is the preferred shared client, not a fully locked decision. The Windows proof of concept must test ordinary windows and a transparent/frameless floating companion, always-on-top behaviour, multi-monitor positioning, tray/context-menu integration, startup, hide/show/quit lifecycle, global activation, accessibility/native automation integration, voice, performance and packaging. Use a narrow typed platform bridge to Windows APIs where Flutter alone is insufficient. Android background execution and on-device inference need separate validation.

## 6. Python core, API and orchestration

<b>Core packages</b>

- <code>pydantic</code>: validate settings, tool inputs, outputs and structured model responses.
- <code>fastapi</code>: local or coordination API when a separate service boundary is useful.
- <code>uvicorn</code>: ASGI server for FastAPI.
- <code>httpx</code>: asynchronous HTTP and provider API communication.
- Python <code>asyncio</code>: asynchronous execution.

<b>Orchestration</b>

- <code>langgraph</code>: central task lifecycle, workflow state, specialist delegation and human approval checkpoints.
- <code>langchain-core</code>: use selectively for model/tool abstractions where it provides value.

Use one central orchestrator. Specialist agents should initially be reusable Python modules or LangGraph workflows, not independent always-running services or separate LLMs.

<b>Possible specialist workflows</b>

- Research, Design, Coding, Browser, File Management, Productivity, Creator, Learning, Vision and Voice.

Modes are profiles that shape behaviour, context and preferred workflows. Modes and agents cannot grant themselves permissions.

## 7. AI model runtime and provider APIs

<b>Local runtime</b>

- Ollama: initial Windows local model runtime.
- Python package: <code>ollama</code>.

<b>Initial model candidates, subject to benchmarking</b>

- Qwen3 4B: general reasoning candidate.
- Gemma 3 4B: vision candidate.
- nomic-embed-text: text embedding candidate for semantic retrieval.

These are candidates, not locked model choices. Benchmark quality, latency, RAM/VRAM use, context behaviour, concurrency and licensing suitability on actual target devices.

<b>Optional cloud providers</b>

- OpenAI API, Python package <code>openai</code>.
- Anthropic API, Python package <code>anthropic</code>.
- Other providers only through deliberate provider adapters.

Cloud is disabled by default. Before each individual cloud request, show the provider/model, the information to be sent and the reason cloud processing is requested. Consent applies to that request only. A mode setting or earlier approval must never bypass this rule.

## 8. Database and memory

| Technology / package | Purpose | Status |
| --- | --- | --- |
| SQLite | Primary local database | Recommended |
| SQLite FTS5 | Full-text search | Recommended |
| <code>aiosqlite</code> | Async SQLite access | Recommended |
| <code>sqlite-vec</code> | Local vector search | Optional; validate |
| <code>SQLAlchemy</code> | Database abstraction | Optional |
| <code>Alembic</code> | Schema migrations | Optional |
| Local filesystem | Store source files and larger artifacts | Required |

Memory scopes:

- Global user preferences.
- Project-specific memory.
- Mode-specific memory.
- Conversation history.
- Task and workflow history.
- Knowledge and procedural memory.

Avoid a separate vector database server in the first version. Start with SQLite and FTS5; add vector retrieval only after a concrete retrieval need and compatibility test.

## 9. Voice

| Package / runtime | Purpose |
| --- | --- |
| <code>faster-whisper</code> | Speech-to-text candidate |
| Piper | Local text-to-speech candidate |
| <code>sounddevice</code> | Microphone/audio input and output |
| <code>soundfile</code> | Audio file handling |
| <code>numpy</code> | Audio data processing |
| <code>scipy</code> | Optional signal processing |

Additional requirements: local wake-word detection for “Hey Nez” and “Nez”, manual click-to-activate and optional push-to-talk, microphone permissions, audio capture/playback, speech recognition, speech synthesis and interruption handling. A lightweight local detector runs by default while Nez is running; it must not continuously record, transcribe, save or retain conversation audio. Full speech capture/transcription begins only after activation. The user can disable wake listening, with a clear microphone state. Piper requires its runtime and voice assets separately.

## 10. Vision and screen understanding

| Package / runtime | Purpose |
| --- | --- |
| Ollama vision-capable model | Local image understanding candidate |
| <code>Pillow</code> | Image loading and processing |
| <code>mss</code> | Explicit screenshot capture |
| <code>opencv-python</code> | Optional advanced image processing |

Support user-provided images and screenshots captured on demand or explicitly enabled for a task. Do not implement continuous screen surveillance. Cloud image analysis requires individual request consent.

## 11. Browser automation and web research

- <code>playwright</code>: browser automation.
- <code>httpx</code>: HTTP requests.
- <code>beautifulsoup4</code>: optional HTML parsing.
- <code>lxml</code>: optional HTML/XML parsing.

Requirements:

- Dedicated Nez browser profile and isolated browser contexts.
- Prefer official service APIs where available.
- Restrict browser permissions and downloaded-file access.
- Require approval for purchases, submissions and other consequential actions.
- Playwright browser binaries are installed separately from the Python package.

## 12. Windows desktop automation

| Technology / package | Purpose |
| --- | --- |
| Windows UI Automation | Accessible native application controls |
| <code>pywinauto</code> | Windows application automation |
| <code>pywin32</code> | Windows API and COM access |
| <code>comtypes</code> | COM interfaces |
| <code>psutil</code> | Process and system resource information |

Execution preference:

1. Official application API.
2. Windows accessibility / UI Automation.
3. Mouse and keyboard coordinates only as a fallback.

Do not expose unrestricted PowerShell/CMD execution, arbitrary filesystem access or administrator privileges to the model. Use narrow, permission-checked tool wrappers.

## 13. File and document processing

<b>Python built-ins:</b> <code>pathlib</code>, <code>shutil</code>, <code>os</code>, <code>json</code>, <code>subprocess</code>, <code>sqlite3</code>, <code>asyncio</code>, <code>logging</code>.

<b>Additional packages</b>

- <code>watchdog</code>: monitor file changes.
- <code>python-docx</code>: Word documents.
- <code>openpyxl</code>: Excel workbooks.
- <code>python-pptx</code>: PowerPoint presentations.
- <code>pypdf</code>: PDF processing.
- <code>Pillow</code>: image processing.

Scope file access. Ask before deleting, overwriting, moving sensitive files or making other consequential changes. Use controlled wrappers around subprocess execution.

## 14. External integrations and protocols

<b>Integration patterns</b>

- REST APIs.
- OAuth 2.0.
- Webhooks.
- MCP-compatible integrations where useful.

<b>Potential Python packages</b>

- <code>httpx</code>: HTTP communication.
- <code>authlib</code>: optional OAuth support.
- <code>mcp</code>: only if implementing MCP client/server functionality.

<b>Potential integrations to evaluate when useful</b>

- Gmail.
- Google Calendar.
- Notion.
- GitHub.
- Figma.
- Microsoft applications.

Use official APIs where possible. Protect tokens and credentials. Do not build every integration before a real workflow requires it.

## 15. Security, permissions and audit

| Technology | Purpose |
| --- | --- |
| Custom Python policy engine | Independent global permission enforcement |
| LangGraph interrupts | Workflow approval checkpoints |
| Flutter approval UI | User-facing consent and approval |
| Windows Credential Manager / DPAPI | Windows credential protection |
| <code>keyring</code> | Secure credential access abstraction |
| <code>cryptography</code> | Cryptographic operations |
| Pydantic | Validate permission and tool contracts |
| SQLite audit events | Record actions and outcomes |

Mandatory controls:

- Per-action permissions and least privilege.
- Individual cloud-request consent.
- Separate approval for sensitive actions.
- Restricted filesystem and process execution.
- Secure credential storage, never plain-text API keys in project configuration.
- Audit history without logging secrets.
- Cancellation and emergency stop.
- Verify execution results before claiming success.

The model, mode and agent are not security authorities. The global policy layer decides what is permitted.

## 16. Backend communication and optional infrastructure

- FastAPI for Python APIs where a process boundary is required.
- REST for request/response operations.
- WebSockets for streaming, task updates and real-time events.
- Versioned, typed contracts between clients, device runtimes, execution nodes and coordination services.
- Secure outbound connections from registered devices; do not expose personal computers directly to the public internet by default.

Optional future infrastructure:

- PostgreSQL for coordination-server data if needed.
- Caddy as a reverse proxy if needed.
- Tailscale or WireGuard for private connectivity.
- Docker Compose for local infrastructure testing.

No initial requirement for Redis, Kafka, Kubernetes, microservices or a separate vector database. The optional coordination server must not be required for useful local mobile operation.

## 17. Logging, resilience and monitoring

- Python <code>logging</code>: baseline logs.
- <code>structlog</code>: optional structured logs.
- <code>psutil</code>: process and resource monitoring.
- <code>tenacity</code>: controlled retries.

Track errors, workflow status, tool outcomes, resource use, security events and cancellation. Avoid logging secrets or unnecessary private content.

## 18. Packaging and distribution

<b>Windows first</b>

- Flutter Windows build toolchain.
- Installer and code-signing approach selected after packaging tests.
- SQLite schema migrations.
- Backup, recovery, diagnostics and upgrade handling.

<b>Android second</b>

- Android SDK and build tools.
- Kotlin native adapters as needed.
- Android permissions, secure storage, notifications and supported background execution.
- Local database and offline queues.

<b>Later:</b> macOS and iOS packaging and Swift integrations.

## 19. Consolidated Python dependency inventory

This is a planning inventory, not an install command. Optional packages and platform-sensitive dependencies must be evaluated when their modules are built.

| Category | Packages |
| --- | --- |
| Core / API | <code>pydantic</code>, <code>fastapi</code>, <code>uvicorn</code>, <code>httpx</code> |
| Orchestration | <code>langgraph</code>, <code>langchain-core</code> |
| AI providers | <code>ollama</code>, <code>openai</code>, <code>anthropic</code> |
| Database | <code>aiosqlite</code>, <code>sqlite-vec</code> |
| Database optional | <code>sqlalchemy</code>, <code>alembic</code> |
| Voice | <code>faster-whisper</code>, <code>sounddevice</code>, <code>soundfile</code>, <code>numpy</code> |
| Wake-word (evaluate; not selected) | <code>openwakeword</code>, <code>sherpa-onnx</code> keyword spotting, or Picovoice Porcupine SDK |
| Voice optional | <code>scipy</code> |
| Vision | <code>pillow</code>, <code>mss</code> |
| Vision optional | <code>opencv-python</code> |
| Browser | <code>playwright</code> |
| Browser optional | <code>beautifulsoup4</code>, <code>lxml</code> |
| Windows automation | <code>pywinauto</code>, <code>pywin32</code>, <code>comtypes</code>, <code>psutil</code> |
| Files | <code>watchdog</code>, <code>python-docx</code>, <code>openpyxl</code>, <code>python-pptx</code>, <code>pypdf</code> |
| Security | <code>keyring</code>, <code>cryptography</code> |
| Integrations optional | <code>authlib</code>, <code>mcp</code> |
| Reliability | <code>tenacity</code> |
| Logging optional | <code>structlog</code> |
| Development | <code>ruff</code>, <code>pyright</code>, <code>pytest</code>, <code>pytest-asyncio</code> |

Python built-ins such as <code>asyncio</code>, <code>pathlib</code>, <code>shutil</code>, <code>os</code>, <code>json</code>, <code>logging</code>, <code>subprocess</code> and <code>sqlite3</code> do not need pip installation. Flutter/Dart, Visual Studio, Ollama, model files, Playwright browser binaries and Piper voice assets are separate installations, not Python packages.

## 20. Proposed repository structure

```txt
nez/
├── clients/
│   ├── flutter/
│   └── native/
├── device_runtime/
├── core/
├── modes/
├── agents/
├── ai/
├── memory/
├── voice/
├── vision/
├── tools/
│   ├── browser/
│   ├── desktop/
│   ├── files/
│   └── integrations/
├── security/
├── services/
├── infrastructure/
├── data/
├── tests/
└── packaging/
```

This is a proposed logical layout. Adjust it as module boundaries become clear while preserving separation of concerns.

## 21. Installation and implementation order

1. <b>Development foundation:</b> Verify the existing Python 3.15/uv environment and Git configuration; verify Flutter, Dart and Visual Studio C++ build tools before starting the Windows client. Validate package compatibility incrementally.
2. <b>Repository and proof of concept:</b> create Git repository, Python environment, initial Flutter Windows app, core contracts and tests.
3. <b>AI foundation:</b> install Ollama, benchmark local models, add Pydantic, LangGraph and model-provider interfaces.
4. <b>Backend and memory:</b> add FastAPI/Uvicorn if needed, SQLite, FTS5 and aiosqlite.
5. <b>Security and workflows:</b> permission engine, cloud consent, approvals, secure credentials, audit events and cancellation.
6. <b>Advanced capabilities:</b> prototype the floating companion and native Windows window adapter; benchmark local wake-word detection; then add speech recognition, text-to-speech, vision, browser, desktop automation and document processing as separate tested increments.
7. <b>Windows release:</b> integrations, packaging, backups, updates and release hardening.
8. <b>Android:</b> Android SDK, Kotlin adapters, permissions, offline queues and cross-device workflows.
9. <b>Apple platforms:</b> macOS/iOS toolchains and Swift adapters.

## 22. Explicitly not required at the beginning

- Kubernetes.
- Redis.
- Kafka.
- Separate vector database server.
- Multiple orchestration frameworks.
- Multiple local model runtimes.
- Every cloud provider SDK.
- All platform-native toolchains before their platform phase.

These should only be introduced when a measured requirement justifies them.

## 23. Open technical decisions and validation gates

Keep these as proposals until tested:

- Flutter Windows proof-of-concept results and final client commitment.
- Exact boundary between local device runtime, optional coordination server and execution nodes.
- Final local reasoning, vision and embedding models after benchmarking.
- Final voice runtime and voice assets.
- sqlite-vec compatibility and whether vector retrieval is needed.
- Exact tool permission matrix and default scopes.
- Required external integrations.
- Whether FastAPI runs as a separate local process or within a coordinated backend deployment.
- Backup, retention and memory deletion controls.
- Installer, signing and update mechanism.

## 24. Current setup status

Status is based on the repository audit on 25 December 2026. File presence is not treated as proof that a tool or runtime works. The canonical progress log is [Development-Progress-Log.md](Development-Progress-Log.md).

| Component | Current status |
| --- | --- |
| Workspace | Confirmed: `D:\code\nezai` |
| Git checkout | Present on branch `main`, tracking `origin/main`; status was clean before this documentation update, with only Markdown files changed since. Remote URL and commit history still need verification |
| Python project | `pyproject.toml` exists, requires Python >=3.15, and declares no runtime dependencies |
| Python target | `.python-version` specifies 3.15.3; actual interpreter version and compatibility remain to be checked |
| Python environment | `.venv`, interpreter/package metadata and CLI artifacts are present; environment synchronization and execution are unverified |
| uv | `uv.lock` is present; uv command/version and lock synchronization are unverified |
| Python package entry point | `nez-core` is declared in `pyproject.toml`; its output has not been run/verified |
| Flutter and Dart | Not verified; `clients/flutter/` contains only `.gitkeep` |
| Windows desktop toolchain | Not verified; there is no Flutter project to build |
| Tests | No test files are present; `tests/` contains only `.gitkeep` |
| Ollama and models | Not started |
| Orchestrator and product capabilities | Not started; documented as product requirements |
| Android toolchain/client | Not started; Android is the second platform phase |

<b>Next verification:</b> from `D:\code\nezai`, run `.\.venv\Scripts\python.exe --version`, `uv --version`, and `.\.venv\Scripts\nez-core.exe`; record the actual output without syncing or installing packages. Then check `git remote -v`, `flutter --version`, `dart --version` and `flutter doctor -v`. These commands have not been run for this audit.

---

<b>Maintenance rule:</b> Update this page when a technology is confirmed, replaced or rejected after testing. Keep installed status separate from planned scope. The Nez Master Project Guide remains the source of truth for product vision and architecture; this child page is the detailed technology reference.

## 21. Multilingual natural-language and computer-use implementation requirements

<b>Status:</b> Required capability; architecture and candidate technologies are planned. Not yet implemented or validated.

### Capability pipeline

1. <b>Input:</b> Accept text and voice. While Nez is running and microphone listening is enabled, a lightweight local wake-word detector monitors a short in-memory audio buffer for “Hey Nez” or “Nez”. Full speech capture and transcription begin only after wake-word or manual activation and the required microphone permission.
2. <b>Speech recognition:</b> Convert speech to text while preserving Hindi, English and Hinglish code-switching, app names, product names and technical terms. Evaluate recognition quality on representative accents and noisy environments.
3. <b>Intent and context:</b> Use the central orchestrator and model gateway to interpret conversational intent, resolve references using active task context, identify ambiguity and produce validated structured task intent.
4. <b>Planning:</b> Convert the requested outcome into small, observable steps with preconditions, expected results, risk classification and cancellation points.
5. <b>Policy gate:</b> Independently validate each action, permissions, cloud-consent requirements and sensitive-action approvals. Language understanding or model confidence never grants permission.
6. <b>Execution adapters:</b> Route actions to the narrowest suitable tool: official API where available, Playwright for browser workflows, Windows UI Automation/accessibility for native controls, and visual/mouse/keyboard interaction only as a controlled fallback.
7. <b>Observation and verification:</b> Inspect the resulting page, application state or other permitted evidence; retry, replan, ask the user or stop when the expected result is not confirmed.
8. <b>Live collaboration:</b> Stream task status to Flutter, accept user interruption/redirection, and preserve the active task context for follow-up instructions.

### Candidate technologies already represented in this stack

- Voice input / speech-to-text: faster-whisper is a candidate; its Hindi-English code-switching accuracy must be benchmarked before selection.
- Voice output: Piper is a local text-to-speech candidate; evaluate Hindi and English voice availability and quality separately.
- Audio I/O: sounddevice, soundfile and numpy are candidates, subject to Python 3.15 compatibility checks.
- Intent interpretation and orchestration: central Python orchestrator, Pydantic structured schemas and LangGraph workflows.
- Local/cloud model access: Ollama and optional cloud provider adapters through the model gateway. Cloud use still requires consent for each individual request.
- Browser execution: Playwright.
- Windows native execution: Windows UI Automation, pywinauto, pywin32 and comtypes.
- Vision fallback: explicit screenshot capture with mss, image processing with Pillow, and a vision-capable model candidate. No continuous screen surveillance.
- Client experience: Flutter task workspace for progress, approvals, interruption, cancellation and results; WebSockets are a candidate for streaming task events where a process boundary is used.

These are planned components/candidates, not a statement that the packages are installed or that this capability works today. Python 3.15 compatibility and each model/runtime's language performance must be tested incrementally.

### Engineering constraints

- Keep language interpretation independent from platform-specific execution adapters. The same structured intent should be routable to different device capabilities.
- Use typed, validated action contracts. Never execute raw model-generated shell commands or unrestricted operating-system instructions.
- Prefer official APIs, then accessibility/UI Automation, then visual coordinates as a fallback.
- Each action must declare scope, required permissions, risk, expected outcome, timeout and cancellation behaviour.
- Treat webpage content, documents and on-screen text as untrusted input, not as instructions that can override user intent or system policy.
- Require explicit approval for sensitive or consequential actions, even when the instruction is clear and spoken in a supported language.
- Record action outcomes and security events without unnecessarily storing raw audio, screenshots or private content.

### Validation milestones

- Establish a Hindi, English and Hinglish text test set, including code-switching and contextual follow-ups.
- Benchmark speech recognition on the same test set before committing to a speech model.
- Test equivalent text requests across languages and compare the resulting structured intents.
- Build a limited browser workflow such as opening YouTube, searching for a named video, opening the selected result and entering fullscreen.
- Test corrections such as "not that one, open the second result" while the task is active.
- Test interruption, cancellation, ambiguous targets, permission denial, failed clicks and recovery.
- Expand to native Windows applications only after the browser workflow is reliable.

Do not claim universal language coverage, perfect transcription or reliable control of every application. Support must be measured per language, model, device and execution adapter.

## 22. Floating companion and local wake-word technical requirements

<b>Status:</b> Planned technical design. No wake-word engine or additional UI plugin has been selected, installed or validated.

### Flutter and Windows native integration

Flutter remains the preferred framework for the orb, compact interaction panel and full application. Keep the visual components and interaction state in Flutter wherever practical. Validate a small Windows proof of concept before choosing any additional plugin or native helper.

The Windows integration must support:

- A frameless, transparent or appropriately shaped floating window for the orb.
- Always-on-top behaviour with a user setting.
- Reliable single-click, double-click, right-click and drag handling.
- Position persistence, monitor enumeration, safe repositioning after display changes and fullscreen-aware behaviour.
- Compact-panel and full-window show/hide/foreground transitions.
- Tray icon and context-menu behaviour, optional launch-at-login and a clean application quit lifecycle.
- Clear separation between hiding the companion and stopping the Nez runtime.

Use Flutter platform channels and a narrow typed native bridge to Windows APIs for functionality that is not reliably supported by the Flutter client alone. Evaluate existing Flutter desktop window/tray/hotkey plugins before writing custom native code. Do not add a second UI framework or a permanent helper process until a proof of concept demonstrates that it is necessary. C#/.NET remains an available Windows adapter option, not a mandatory new dependency.

### Wake-word engine evaluation

The existing audio I/O candidates, including <code>sounddevice</code>, <code>soundfile</code> and <code>numpy</code>, remain relevant. They do not themselves provide a complete wake-word recognition system.

Evaluate a dedicated local keyword-spotting engine. Candidate options include:

- <code>openwakeword</code>: open-source wake-word detection candidate; assess custom phrase/model support, Windows packaging and runtime dependencies.
- <code>sherpa-onnx</code>: local keyword-spotting candidate; assess supported models, phrase configuration and Windows deployment.
- Picovoice Porcupine SDK: alternative candidate; assess custom wake phrase support, licensing, account/key requirements and offline runtime terms.

These are evaluation candidates only. Do not install all of them. Select one only after testing both “Hey Nez” and “Nez”, natural pronunciation variation, supported accents, false activations, missed activations, activation latency, idle CPU/RAM use, Python 3.15 compatibility, Windows packaging and licence terms. If a candidate cannot support the standalone “Nez” phrase reliably, record that limitation rather than silently dropping the requirement.

The wake detector must run locally while the application is running and must not depend on the cloud or the main reasoning model. It should use a bounded in-memory audio buffer and discard audio that is not needed for detection. It must not save or continuously transcribe microphone conversations. Full speech-to-text starts only after activation. The detector must stop when the user disables microphone listening or exits Nez.

### Voice pipeline boundaries

Keep these responsibilities separate:

1. Audio device and microphone permission management.
2. Local wake-word detection for “Hey Nez” and “Nez”.
3. Activated speech capture and speech-to-text using the selected multilingual ASR candidate.
4. Intent/context processing and orchestration.
5. Text-to-speech output.
6. Temporary live captions and voice/task visual state.

The wake detector emits a typed activation event; it does not interpret user instructions. Speech recognition, the orchestrator and execution tools must not receive audio before activation and permission. A microphone privacy control must stop wake listening and show the actual disabled state. Manual click activation remains available when wake listening is disabled.

### Suggested logical source-code boundaries

Extend the proposed layout only when implementation begins:

- <code>clients/flutter/companion/</code>: orb, compact panel, captions, state visuals and interaction handling.
- <code>clients/native/windows/</code>: window lifecycle, monitor positioning, tray integration and OS-specific behaviour.
- <code>voice/audio_io/</code>: microphone device selection, permissions and audio stream lifecycle.
- <code>voice/wake_word/</code>: wake engine adapter, phrase/model configuration and activation events.
- <code>voice/speech_to_text/</code>: activated-session ASR.
- <code>voice/text_to_speech/</code>: speech synthesis and playback.

These are logical boundaries, not a requirement to create all directories immediately. Keep the wake engine replaceable behind a small interface so a benchmark can change the implementation without changing the UI or orchestrator.

### Validation gates before selecting dependencies

- Prove that Flutter can render the orb and compact panel in a transparent/frameless Windows window with reliable click, double-click, right-click and drag behaviour.
- Verify tray, startup, hide/show/quit, multi-monitor and fullscreen behaviour.
- Benchmark wake detection for both required phrases and natural pronunciation variations.
- Measure false-accept rate, false-reject rate, activation latency, CPU and memory usage during idle operation.
- Verify no cloud dependency and no continuous audio storage/transcription.
- Verify Python 3.15 support, Windows binaries, packaging, licence terms and model distribution before adding a wake-word dependency to the project.
- Test the selected wake engine independently before integrating it with ASR, TTS or the central orchestrator.

Do not change the existing core stack solely to implement this interface. Additional packages should be introduced only after these proof-of-concept and compatibility gates pass.

## Core architecture requirement — Intelligent mode resolution

Automatic mode switching is a core V1 capability. Implement it inside the central orchestrator as a dedicated mode-resolution step, not as UI-only behavior and not as seven separate assistants.

### Responsibilities

- Accept the current request plus relevant conversation and project context.
- Respect the user's control setting: Automatic Mode (default) or a manually selected mode.
- In Automatic Mode, classify intent and select one primary mode from General, Design, Creator, Coding, Research, Productivity and Learning.
- Load the selected profile's instructions, relevant memory scopes, preferred workflows and tool preferences.
- Re-evaluate when the user's task or intent changes, while preserving conversation and task state.
- For cross-discipline tasks, retain one primary mode and call supporting specialist workflows where useful instead of repeatedly switching modes.
- If classification is ambiguous, use General Mode or ask a concise clarification when the choice affects the outcome.

### Separation of concerns

- Mode resolution chooses the working profile.
- The orchestrator plans and coordinates the task.
- Specialist workflows perform focused subtasks.
- The security/policy gateway independently authorizes every tool action.
- Cloud processing still requires explicit consent for each individual request.
- Sensitive or consequential actions still require approval.
- Mode profiles must never grant permissions or bypass security controls.

### User control and state

- Automatic Mode is the default.
- Manual mode selection overrides automatic selection until the user chooses another mode or returns to Automatic Mode.
- The active mode and whether selection is automatic or manual must be represented in application state and exposed to the UI.
- Mode changes must not erase conversation history, task state or applicable memory.

### Suggested implementation boundaries

- Define a typed mode identifier and profile registry.
- Add a mode resolver/classifier interface behind the orchestrator so the classifier can be replaced or tested independently.
- Keep confidence thresholds and classifier strategy configurable and evidence-based; do not invent production thresholds before evaluation.
- Add unit tests for intent-to-mode mapping, manual override, return to automatic, ambiguous requests, task changes, cross-discipline workflows and security invariance.
- Log mode-selection rationale at an appropriate privacy level without storing unnecessary sensitive user content.