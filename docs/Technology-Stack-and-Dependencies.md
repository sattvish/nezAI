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
| Shared client | Flutter + Dart | Windows desktop client implemented; staged UI updates need fresh validation; Android application has not been implemented |
| Backend / intelligence core | Python | Implemented; current device foundation and backend have 111 passing Python tests with one warning |
| Python environment and packages | uv | Selected; project environment used for tests; uv CLI/version and sync state not verified |
| Version control | Git | Required |
| IDE | Visual Studio Code | Current workspace is open at `D:\code\nezai` |
| Windows build tools | Visual Studio Community, Desktop development with C++ | Earlier Windows Release build and Debug/Release backend lifecycle tests succeeded; staged UI updates need a fresh build |
| Orchestration | LangGraph | Initial recommendation |
| Data validation | Pydantic | Recommended |
| Local model runtime | Ollama on Windows | Configured with `qwen3.5:2b`; real local responses tested |
| Local database | SQLite + FTS5 | Recommended |
| Local vector retrieval | sqlite-vec | Optional; validate before adoption |
| Local API | FastAPI + Uvicorn | Implemented at `127.0.0.1:8765` with health and chat endpoints |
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
| Python 3.15 | Backend runtime | Project requires >=3.15; backend tests pass in the project environment |
| uv | Python environment and dependency management | `uv.lock` exists; uv CLI/version and sync state not verified |
| Git | Source control | `HEAD` matches `origin/main` at `75d57f619b39aea33d95060bdc55560b1bb1dd90`; staged UI/native changes are not in that checkpoint |
| Flutter SDK | Cross-platform client framework | Windows client implemented; prior checkpoint tests passed; current staged UI needs fresh validation |
| Dart SDK | Flutter language; included with Flutter | `dart format lib test` succeeds |
| Visual Studio C++ workload | Windows Flutter desktop build toolchain | Release build succeeds; Release executable runtime not verified |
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

Additional requirements: local wake-word detection for “Hey Nez” and “Nez”, manual click-to-activate and required push-to-talk, microphone permissions, audio capture/playback, speech recognition, speech synthesis and interruption handling. Wake-word listening is opt-in and must not continuously record, transcribe, save or retain conversation audio. Full speech capture/transcription begins only after activation or push-to-talk. The user can disable wake listening, with a clear microphone state. Piper requires its runtime and voice assets separately.

### Microphone lifecycle contract

Implement three distinct states:

1. <b>Active conversation:</b> capture and ASR are active, speech enters the shared central conversation/task pipeline and optional TTS can speak a response.
2. <b>Wake-word standby:</b> only a lightweight local wake-word detector listens for "Hey Nez" or "Nez"; full ASR stops and raw audio is not streamed to cloud services.
3. <b>Privacy sleep / microphone off:</b> capture stops, audio resources are released and wake-word detection is disabled.

The active-session inactivity timeout should stop full ASR and return to standby when wake listening remains enabled. The timeout can start around 30 seconds but must be measured rather than assumed optimal. A separate, configurable extended inactivity timeout must enter privacy sleep and completely turn off the microphone. Push-to-talk remains available when wake listening is disabled.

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

<b>Cross-device technology candidates</b>

These are proposed candidates and design directions only; they are not validated selections, installed dependencies or implemented functionality:

- <b>Local discovery:</b> mDNS/Bonjour for devices on the same Wi-Fi/LAN, followed by authenticated pairing.
- <b>Local connection:</b> encrypted direct communication over Wi-Fi/LAN when paired devices are reachable locally.
- <b>Remote connection:</b> registered devices use authenticated outbound connections to a relay/coordination service on different networks. Do not require router port forwarding or expose personal devices directly to the public internet.
- <b>Task events:</b> WebSockets or an equivalent secure event channel for availability, progress, status, cancellation, retry and results.
- <b>File transfer:</b> encrypted chunked transfer with integrity verification and explicit completion state; partial transfers must not be reported as successful.
- <b>Device identity:</b> per-device cryptographic identity for registration, pairing, authentication and revocation.
- <b>Bluetooth:</b> optional discovery or pairing assistance only, not the primary file-transfer mechanism.

Keep local tasks useful without internet or relay access. The Python core and typed, versioned task/result contracts remain platform independent. Flutter is the preferred shared client; use Kotlin Android adapters and Swift macOS/iOS adapters for platform-specific APIs and restrictions.

## 15. Security, permissions and audit

| Technology | Purpose |
| --- | --- |
| Custom Python policy engine | Independent global permission enforcement |
| LangGraph interrupts | Workflow approval checkpoints |
| Flutter approval UI | User-facing consent and approval |
| Windows Credential Manager / DPAPI | Windows credential protection |
| <code>keyring</code> | Secure credential access abstraction |
| <code>cryptography</code> | Cryptographic operations |
| Per-device cryptographic identity | Persistent UUID identity and Ed25519 signing; pairing foundation implemented in Python |
| Pydantic | Validate permission and tool contracts |
| SQLite audit events | Record actions and outcomes |

## 15A. Device identity, registry and pairing foundation

The implemented Python foundation uses standard-library JSON persistence, UUIDs, dataclasses and Pydantic-compatible typed validation patterns; cryptographic operations use <code>cryptography</code>, and Windows key persistence uses <code>keyring</code> against Windows Credential Manager. It includes:

- Persistent identity with UUID, hostname, platform and creation timestamp.
- Platform-specific application data storage and the <code>NEZ_DEVICE_DATA_DIR</code> override.
- Local device records, capabilities, paired timestamps and last-seen metadata.
- Typed capability, permission request, approval, grant and task contracts.
- Ed25519 offers, challenges, verification codes, approval responses and receipts.
- Bilateral trusted-device records, changed-key detection and revocation.
- Time-limited, in-memory pairing sessions.

The contracts validate identity relationships, capability IDs, permission scopes, timestamps, expiry and JSON-compatible task payloads. They are data and validation contracts, not runtime permission enforcement.

Pairing is not integrated with FastAPI, Flutter, LAN discovery or network transport. Windows Credential Manager is the only production key store currently supported. Android Keystore, native Android photo access and Android secure-storage integration are future platform requirements. Receipt retry/distributed recovery, cross-process locking and encrypted authenticated transport also remain to be implemented.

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

- FastAPI for Python APIs where a process boundary is required (implemented for the local API).
- REST for request/response operations.
- WebSockets or an equivalent event channel for streaming, task updates and real-time events (candidate).
- Versioned, typed contracts between clients, device agents, execution nodes and coordination services.
- Per-device cryptographic identity and authenticated pairing/registration (design requirement; implementation planned).
- Encrypted direct Wi-Fi/LAN communication when paired devices share a network (candidate).
- Authenticated outbound relay/coordination for different-network communication (candidate).
- Encrypted chunked file transfer with integrity verification (candidate).
- mDNS/Bonjour local discovery (candidate).
- Do not require router port forwarding or expose personal devices directly to the public internet.

Optional future infrastructure:

- An authenticated remote relay/coordination service for different-network access. Provider and deployment design are not selected.
- PostgreSQL for coordination-server data if needed.
- Caddy as a reverse proxy if needed.
- Docker Compose for local infrastructure testing.

No initial requirement for Redis, Kafka, Kubernetes, microservices or a separate vector database. The optional relay must not be required for useful local operation. Bluetooth is optional for discovery/pairing assistance, not primary transfer.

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

Use this finalized engineering sequence:

1. Repository/source audit and performance baseline.
2. Evaluate local ASR and wake-word technologies.
3. Windows push-to-talk and editable transcript.
4. Local wake-word support for both "Hey Nez" and "Nez".
5. Active-conversation inactivity timeout.
6. Wake-word standby and separate privacy sleep with the microphone fully off.
7. Automated tests and real Windows microphone validation.
8. Optional TTS, multi-turn voice conversation, interruption and spoken task updates.
9. Shared cross-platform contracts and task orchestration.
10. Windows Computer Use Engine and complete execution vertical slice.
11. Windows-Android LAN task routing and file workflow.
12. Expand integrations and platform agents incrementally.
13. Continuous performance, security and reliability validation.

Cross-platform architecture starts early, but native platform agents are added incrementally rather than simultaneously.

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

- mDNS/Bonjour discovery, secure local transport and authenticated outbound relay design.
- WebSockets versus an equivalent task-event transport.
- Cryptographic identity, key establishment, encrypted chunking and transfer-resumption design.
- Exact boundary between local device agents, optional coordination service and execution nodes.
- Flutter Android, Kotlin Android and Swift Apple adapter validation on their target platforms.
- Final local reasoning, vision and embedding models after benchmarking.
- Whether the existing local model is sufficient for Hindi, Roman Hindi and Hinglish task understanding.
- Final voice runtime and voice assets.
- sqlite-vec compatibility and whether vector retrieval is needed.
- Exact tool permission matrix and default scopes.
- Required external integrations.
- Whether FastAPI runs as a separate local process or within a coordinated backend deployment.
- Backup, retention and memory deletion controls.
- Installer, signing and update mechanism.
- Final local ASR and wake-word engine selections after independent Windows benchmarks.
- Active-session and extended inactivity timeout defaults after real usage measurements.

## 24. Current setup status

The status below distinguishes the prior verified checkpoint from staged changes that have not been freshly validated. File presence alone is not treated as proof that runtime behaviour works. The canonical progress log is [Development-Progress-Log.md](Development-Progress-Log.md).

| Component | Current status |
| --- | --- |
| Workspace | Confirmed: `D:\code\nezai` |
| Git checkpoint | `75d57f619b39aea33d95060bdc55560b1bb1dd90` is `HEAD` and matches `origin/main`; eight UI/native files have staged changes after that checkpoint |
| Python backend | Core configuration, logging, orchestration and provider abstraction implemented; the earlier checkpoint recorded 39 passing Python tests |
| Provider and model | Mock and Ollama providers implemented; Ollama configured with `qwen3.5:2b`; real local responses tested |
| Local API | FastAPI health and chat endpoints implemented and tested at `127.0.0.1:8765` |
| Flutter Windows client | Implemented; communicates with the API and starts the backend when needed |
| Backend process ownership | Windows Job Object manages the client-owned backend; startup and shutdown were tested in Debug and Release at the prior checkpoint |
| Orb and companion panel | Orb/panel expansion animation implemented and visually tested; dark burgundy/red palette applied and accepted |
| Latest UI updates | Staged after the prior checkpoint; need fresh visual/layout, formatting, analyzer, test and build verification |
| Flutter validation | Earlier checkpoint included formatting and 12 passing Flutter tests. Analyzer output had Material import deprecation notices; a follow-up import change has not been re-analyzed |
| Windows build | Earlier Release build succeeded; staged UI updates need a fresh build |
| Voice | Active listening, microphone input, speech recognition, voice commands and speech output are not implemented |
| Universal device access | Confirmed requirement; not implemented |
| Automatic multilingual text understanding | Confirmed requirement; Hindi/English/Hinglish capability and existing local-model suitability have not been validated |
| Android client/toolchain | Planned as the second platform milestone |

---

<b>Maintenance rule:</b> Update this page when a technology is confirmed, replaced or rejected after testing. Keep installed status separate from planned scope. The Nez Master Project Guide remains the source of truth for product vision and architecture; this child page is the detailed technology reference.

## 21. Multilingual natural-language and computer-use implementation requirements

<b>Status:</b> Required capability; architecture and candidate technologies are planned. Not yet implemented or validated.

### Capability pipeline

1. <b>Text language and script detection:</b> Automatically detect Hindi in Devanagari or Roman script, English, and Hinglish/mixed-language text. Preserve file names, device names, dates and technical terms.
2. <b>Intent and context:</b> Interpret conversational intent, resolve references using active task context, identify ambiguity and produce a validated, language-independent structured task representation.
3. <b>Voice:</b> Add speech recognition and speech output in the finalized Windows voice sequence. Do not claim multilingual voice support until recognition and output are implemented and tested. Voice must apply the same task and security contracts.
4. <b>Planning:</b> Convert the structured request into small, observable steps with preconditions, expected results, risk classification and cancellation points.
5. <b>Policy gate:</b> Independently validate each action, permissions, cloud-consent requirements and sensitive-action approvals. Language understanding or model confidence never grants permission.
6. <b>Execution adapters:</b> Route actions to the narrowest suitable tool/device capability. The AI model does not directly execute operating-system actions.
7. <b>Observation and verification:</b> Inspect permitted evidence; retry, replan, ask the user or stop when the expected result is not confirmed.
8. <b>Live collaboration:</b> Stream task status to clients, accept user interruption/redirection, and preserve active task context for follow-up instructions.

### Candidate technologies already represented in this stack

- Voice input / speech-to-text: faster-whisper is a candidate for the planned Windows voice milestone; its Hindi-English code-switching accuracy must be benchmarked before selection.
- Voice output: Piper is a local text-to-speech candidate; evaluate Hindi and English voice availability and quality separately.
- Audio I/O: sounddevice, soundfile and numpy are candidates, subject to Python 3.15 compatibility checks.
- Intent interpretation and orchestration: central Python orchestrator, Pydantic structured schemas and LangGraph workflows.
- Local model suitability: evaluate the existing configured Ollama model on Hindi Devanagari, Roman Hindi, English, Hinglish and code-switched task examples before deciding whether it is sufficient; no result is established yet.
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

- Evaluate the existing local model with a Hindi Devanagari, Roman Hindi, English and Hinglish text set, including code-switching and contextual follow-ups.
- Test equivalent text requests across languages/scripts and compare structured intents and compatible responses.
- Benchmark speech recognition separately before committing to a speech model in the planned Windows voice milestone.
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

These are evaluation candidates only; the architecture must remain vendor-neutral. Select one only after testing Windows compatibility, local/offline operation, custom phrase support, both “Hey Nez” and “Nez”, false activation and missed detection rates, detection latency, CPU/memory use, microphone compatibility, licensing/commercial terms, access-key/account requirements and packaging/distribution requirements. Benchmark the two phrases independently. “Nez” may produce more accidental activations.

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

## Speech recognition, language and routing requirements

Evaluate English, Hindi in Devanagari, Roman Hindi and Hinglish/code-switching. A selected ASR adapter must return:

- Transcribed text.
- Language metadata.
- Confidence or uncertainty information.

Audio capture, wake-word detection, ASR and TTS must remain replaceable behind interfaces. Confirmed speech input enters the same central conversation and task pipeline as typed chat. Use lightweight deterministic routing for obvious, low-risk actions and the central model/orchestrator for complex, ambiguous and multi-step work. A consequential action must trigger clarification when transcription uncertainty could change the result. Validate structured model output before execution. Models cannot authorize permissions or bypass security policy.

## Performance, security and platform requirements

Performance is a first-class product requirement. Measure p50 and p95 for:

- Microphone activation latency.
- Wake-word detection latency.
- False activation and missed detection rates.
- Active-session startup latency.
- Speech recognition completion latency.
- Time to first response token.
- TTS startup latency.
- Total response latency.
- Wake-word standby CPU and memory.
- Battery/power impact where applicable.
- Flutter UI responsiveness.

Test cold and warm operation separately, and local/offline operation separately from optional cloud services. Capture audio, ASR, inference, TTS and automation must run outside the Flutter UI thread. Use asynchronous operations, bounded concurrency, cancellation and reliable resource cleanup. Do not report performance targets as achieved until measurements exist.

Security and privacy requirements:

- Wake-word detection is local.
- No raw audio is streamed to cloud services before activation.
- Wake-word listening is opt-in.
- Microphone state is always visible.
- Immediate microphone-off and stop-listening controls are available.
- Raw audio is not retained unnecessarily.
- Microphone resources are released on stop, cancellation, error and shutdown.
- Sensitive actions require appropriate confirmation.
- Voice instructions cannot bypass permission checks.
- Every cloud model request requires explicit per-request consent.
- Device access requires pairing, permissions and capability validation.

Platform behavior:

- <b>Windows:</b> first deep voice/computer-use platform. Software wake-word detection while the application is running is in scope; waking a sleeping computer is not promised without verified hardware and OS support.
- <b>Android:</b> respect microphone permissions and foreground-service rules. Background listening is opt-in and visibly indicated where supported.
- <b>iOS:</b> do not promise unrestricted third-party custom wake-word listening equivalent to Siri. Prefer App Intents, Shortcuts, explicit activation and permitted integrations.
- <b>macOS:</b> evaluate microphone permissions and background execution separately from Windows.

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