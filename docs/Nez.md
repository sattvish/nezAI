> <b>Document status:</b> Living master guide. It consolidates the Nez product vision, confirmed decisions, architecture, hardware constraints, technology choices, security principles, and proposed implementation plan discussed so far. Confirmed decisions and proposals are labelled separately so that ideas are not mistaken for approvals.

## 1. Project overview

<b>Project name:</b> Nez<br /><b>Recommended page / product name:</b> Nez<br /><b>Product type:</b> Cross-platform, local-first Personal AI Operating Environment<br /><b>Platform rollout priority:</b> Windows first, Android second; macOS and iOS are later platform targets<br /><b>Architecture:</b> Modular monolith with one central orchestrator and reusable specialist agent workflows<br /><b>Primary interaction:</b> Windows-first floating desktop companion with an abstract, voice-reactive AI orb, compact interaction panel and full application; text and voice interaction, optional screen/image understanding and controlled computer interaction<br /><b>Privacy model:</b> Local by default. Every individual cloud AI request requires explicit user approval.

The Android application does not exist yet. The existing Flutter project is currently a Windows desktop application. Physical Windows-to-Android integration starts only after Android support is enabled without breaking Windows and a usable Android Nez client exists.

Nez is intended to be a capable personal AI workspace inspired by the useful interaction patterns of modern AI assistants and computer-use systems, including ChatGPT Skydive, Maya AI and the JARVIS concept. These are inspirations, not a commitment to reproduce every advertised capability.

The goal is to build a practical, extensible personal AI operator that can understand requests, reason over relevant context, use approved tools, work across selected files and applications, and verify the outcome. It should perform approved everyday and complex tasks through a shared natural-language, voice and chat pipeline while remaining a controlled, permission-bound operator rather than an uncontrolled autonomous computer process.

### Product vision

A single cross-platform assistant that uses one consistent intelligence and security architecture across Windows, Android, macOS and iOS. It can switch working modes, use specialist workflows, remember useful context with clear scope, and execute approved tasks through the capabilities of the device or execution node that is available. Windows is the first implementation target; Android follows. macOS and iOS remain later platform targets.

### What Nez is not

- Not a foundation model trained from scratch.
- Not seven independent assistants or seven always-running LLMs.
- Not unrestricted computer control.
- Not a cloud-first service that uploads user data by default.
- Not a collection of disconnected demos.
- Not a microservices platform for its first version.

The plan is to assemble existing local models, optional cloud providers, orchestration frameworks, tools and purpose-built application code into one integrated product.

## 2. Goals and intended capabilities

### Core V1 goals

1. Deliver a polished Windows desktop application first, then an Android application as the second platform milestone. Keep the architecture ready for later macOS and iOS clients.
2. Offer a reliable conversational assistant with a central orchestrator.
3. Support switchable working modes.
4. Delegate suitable subtasks to specialist agent workflows.
5. Use local AI models for supported tasks.
6. Offer optional cloud models only after one-request-at-a-time consent.
7. Maintain useful local conversation, project and preference memory.
8. Support voice input and spoken output.
9. Analyse user-provided images and explicitly captured screenshots.
10. Perform controlled browser, file and supported desktop workflows.
11. Ask before sensitive or consequential actions.
12. Verify whether tools actually completed an action before reporting success.
13. Keep modules testable and replaceable without splitting the product into unnecessary services.

### Capability areas

- Chat and task assistance
- Research and source synthesis
- UX / product design support
- Coding and debugging support
- Creator workflows, scripts and storyboards
- Productivity and document workflows
- Learning and practice
- Browser research and controlled browser automation
- Local file reading and document generation
- Voice interaction
- On-demand image and screen understanding
- Project-aware memory and retrieval

These are capability targets, not a claim that every feature is already implemented.

## 3. Confirmed product and architecture decisions

The following decisions were explicitly confirmed by the user.

### Architecture principle

| Area | Confirmed decision |
| --- | --- |
| Client architecture | Cross-platform clients with a platform-independent intelligence core; Windows first, Android second |
| Agent architecture | One central brain / orchestrator delegates to specialist agents |
| Cloud AI | Ask permission for every individual cloud request |
| Privacy | Local-first; cloud only with explicit approval |
| Sensitive actions | Ask before sensitive actions |
| Development approach | Build a complete integrated V1, integrating and testing modules as development proceeds |
| Offline behaviour | Mobile must retain useful local functionality when computers are switched off; on-device AI is supported where device capability permits |
| Mobile experience | Full assistant experience adapted to mobile, not only a remote-control companion |
| Platform priority | Windows first, Android second; macOS and iOS later |
| Universal device access | One assistant can retrieve data from or perform permitted operations on another connected device, subject to that device's supported capabilities and permissions |
| Voice activation | Push-to-talk and hands-free wake-word activation are both required; "Hey Nez" and "Nez" activate the same voice session |
| Microphone lifecycle | Active conversation, local wake-word standby and fully off/privacy sleep are distinct states |
| Device connectivity | Hybrid: prefer direct encrypted Wi-Fi/LAN communication; use an authenticated outbound relay for devices on different networks; Bluetooth is optional for discovery or pairing, not primary file transfer |
| Public network exposure | Do not require router port forwarding or expose personal devices directly to the public internet |
| Language behaviour | Automatically detect Hindi (Devanagari or Roman), English, and Hinglish/mixed-language instructions; respond compatibly in language and script |
| Modes | Include switchable working modes such as Design, Coding, Research and Creator |
| Hosting model | Hybrid: local device runtimes and execution nodes, plus an optional private coordination server |

The AI model must not directly control the computer. The model proposes or helps plan an action; the orchestrator coordinates it; the security gateway validates permissions; a narrowly scoped tool executes it; and the system checks the result.

Agents and modes cannot grant themselves permissions. The global security layer remains authoritative.

Language does not change security policy: Hindi and Hinglish requests require the same permissions, approvals, consent and verification as equivalent English requests.

## 4. Current Windows development device (reference only)

The following specifications describe the currently reported development PC. They are useful for benchmarking the first Windows build, but they do not define Nez's long-term architecture or limit the target capabilities of the product.

The user's currently reported PC specifications are:

- Operating system: Windows 11 Home
- CPU: Intel Core 7; exact SKU and generation not yet confirmed
- RAM: 16 GB
- GPU: NVIDIA RTX 4050
- Dedicated GPU memory: 6 GB
- Available storage: approximately 100–250 GB

### Hardware benchmarking notes

- Use this hardware as the first Windows development and benchmarking target only.
- Local model size, context length and concurrency must be benchmarked against this device; these constraints do not define the product's long-term model strategy.
- Benchmark several model sizes and quantisation levels rather than fixing the architecture around one model class.
- Larger models may require different runtime strategies or stronger hardware; keep model routing hardware-aware.
- Manage concurrent model residency according to measured resource availability on each device.
- Measure total runtime memory, including context/KV cache, runtime overhead and concurrent system workloads.
- Do not promise exact inference performance until it has been measured on the target device.
- Hardware upgrades may improve local inference, but they are separate purchasing decisions and not architectural prerequisites.
- Manage model downloads and project assets deliberately, while allowing storage requirements to grow with the product.

### Device details to confirm for Windows benchmarking

- Exact Intel Core 5 model / generation
- Whether the PC is a laptop or desktop
- RTX 4050 power limit (TGP), if it is a laptop
- Available RAM and storage upgrade options, if performance testing indicates a need

## 5. Working modes

Modes are configurable working profiles, not separate assistants. One Nez assistant uses one central orchestrator and changes its approach, context, workflows and preferred tools according to the active mode.

### Proposed built-in modes

1. <b>General Mode</b> — everyday assistance and mixed tasks.
2. <b>Design Mode</b> — UX, UI, product design, research synthesis, information architecture, design systems, accessibility and design critique.
3. <b>Coding Mode</b> — codebase exploration, implementation, debugging, tests, Git workflows and restricted development commands.
4. <b>Research Mode</b> — research planning, web search, source collection, evidence comparison, citations and reports.
5. <b>Creator Mode</b> — content ideas, hooks, scripts, storyboards, kinetic typography planning and platform-specific content.
6. <b>Productivity Mode</b> — documents, email, tasks, planning and supported integrations.
7. <b>Learning Mode</b> — explanations, exercises, active recall, spaced repetition and skill development.

These seven modes are the proposed V1 set from the architecture discussion. Their exact instructions and enabled workflows will be refined during implementation.

### Core feature: Intelligent automatic mode switching

<b>Priority:</b> Core product behavior; required in the V1 architecture, not a later convenience feature.

Nez must automatically select and activate the most appropriate working mode from the user's task and intent. Automatic mode selection is enabled by default so users can speak or type naturally without choosing a mode before every task.

<b>Built-in modes</b>

1. General — everyday assistance and mixed or unclear tasks.
2. Design — UX/UI, product design, design systems, accessibility and design critique.
3. Creator — content ideation, hooks, scripts, storyboards, video and social content workflows.
4. Coding — codebase understanding, implementation, debugging, tests and development workflows.
5. Research — investigation, source gathering, evidence comparison, synthesis and reports.
6. Productivity — planning, task management, documents, email and supported integrations.
7. Learning — explanations, guided practice, exercises, active recall and spaced repetition.

<b>Required behavior</b>

- Classify the user's request using intent, task type, conversation context and required capabilities.
- Select the best-fit mode before planning and execution, then load that mode's instructions, context scopes, preferred workflows and tool preferences.
- Switch seamlessly when the task changes, including during an ongoing conversation. Preserve conversation history, task state and applicable memory.
- Make the active mode visible in the UI and reflect mode changes with subtle feedback. Do not require confirmation for clear, routine mode switches.
- If the request spans multiple disciplines, keep one primary mode and invoke other specialist workflows as needed. Do not rapidly switch modes for every subtask.
- If intent is ambiguous or confidence is low, remain in General Mode or ask one concise clarifying question when the choice materially changes the result.
- Users can manually select any of the seven modes at any time.
- Manual selection acts as an override and remains in effect until the user changes the selected mode or returns to Automatic Mode. Do not silently override a manual selection.
- Provide a clear Automatic Mode option so the user can return control of mode selection to Nez.
- Mode selection changes the working profile only. It does not change permissions, security policy, cloud-consent requirements or tool access.

<b>Orchestrator responsibilities</b>

1. Receive the request and assemble relevant conversation/project context.
2. Detect whether the user is in Automatic Mode or has manually selected a mode.
3. In Automatic Mode, classify intent and choose the best-fit mode.
4. Resolve the primary mode and any supporting specialist workflows.
5. Build the task plan and apply the normal risk, permission and cloud-consent checks.
6. Execute through approved tools, verify outcomes and report results.
7. Re-evaluate mode when the user meaningfully changes task or intent.

<b>Architecture boundary:</b> Mode selection belongs to the central orchestrator / mode-resolution layer. Modes remain configurable profiles of one assistant, not separate assistants or independent always-running LLMs. The security gateway remains authoritative and modes cannot grant themselves permissions.

<b>Acceptance criteria</b>

- A clear design request automatically activates Design Mode from Automatic Mode.
- A coding request automatically activates Coding Mode.
- A content/script request automatically activates Creator Mode.
- A research request automatically activates Research Mode.
- A planning/organization request automatically activates Productivity Mode.
- A learning/explanation request automatically activates Learning Mode.
- A general or ambiguous request uses General Mode unless clarification is necessary.
- A new task can trigger a seamless mode change without losing prior conversation context.
- A manual mode selection is respected until the user changes it or selects Automatic Mode.
- A multi-discipline task can use supporting specialist workflows without unnecessary mode flapping.
- Mode switching never bypasses approval, least-privilege, privacy or verification rules.

This is a product requirement and architecture constraint. Implementation details such as classifier strategy, confidence thresholds, persistence and evaluation tests must be designed and validated during development; do not hard-code arbitrary thresholds before testing.

### Mode profile responsibilities

A mode profile can define:

- Mode ID, name and description
- Behavioural instructions
- Relevant knowledge scopes
- Preferred agent workflows
- Tools it may request
- Workflow templates
- Model capability preferences
- Output and formatting preferences

### Mode behaviour rules

- Manual switching must be available.
- <b>Automatic mode switching is a core V1 requirement and the default behavior.</b> The orchestrator must infer the task and user intent, select the best-fit mode, and activate it without requiring the user to switch manually. Make the active mode visible through subtle UI feedback; do not interrupt the task merely to announce a routine switch.
- Custom modes can be added later, for example Motorcycle, Business or Interview Preparation.
- Memory can be global, project-scoped or mode-scoped.
- Modes can request tools but cannot grant access or override global security policies.

## 6. Central orchestrator and agent architecture

### Central orchestrator responsibilities

The central brain is responsible for:

- Interpreting user intent
- Identifying the active mode and relevant project context
- Retrieving the appropriate memory and knowledge
- Deciding whether a task needs a direct answer, a workflow or specialist delegation
- Planning and sequencing subtasks
- Selecting a suitable model/provider
- Requesting cloud consent when cloud processing is proposed
- Requesting tool permissions when required
- Coordinating agents
- Handling errors, retries and cancellation
- Verifying tool outcomes
- Updating task history and eligible memory
- Presenting a coherent response in the desktop application

### Proposed specialist workflows

- Research Specialist
- Design Specialist
- Coding Specialist
- Browser Specialist
- File Management Specialist
- Productivity Specialist
- Creator Specialist
- Learning Specialist
- Vision Specialist
- Voice Specialist

These should initially be reusable LangGraph workflows or Python modules, not independent always-running AI processes. Agents share the central tool registry and security controls.

### Standard task lifecycle

1. Receive user request.
2. Resolve mode and relevant context.
3. Classify the request and identify risk.
4. Plan steps and determine required capabilities.
5. Choose local model or propose a cloud request.
6. Obtain cloud consent if cloud processing is needed.
7. Delegate to specialist workflows if useful.
8. Validate each proposed tool action against global policy.
9. Obtain user approval for sensitive actions.
10. Execute with least privilege.
11. Verify actual results.
12. Record task outcome and permitted memory updates.
13. Return the result and any limitations.

## 7. Proposed system architecture

Nez uses a <b>platform-independent modular core with distributed device runtimes</b>. A single assistant can orchestrate permitted work across connected Windows, Android, macOS and iOS devices. Windows is the first implementation target, followed by Android; macOS and iOS are later milestones. Each device agent exposes only capabilities supported by that platform and explicitly permitted by its user. Keep the backend modular rather than splitting everything into microservices.

Connectivity is hybrid. Prefer direct encrypted Wi-Fi/LAN communication when paired devices share a local network. When they do not, use an authenticated outbound connection to a remote relay/coordination service; do not require router port forwarding or expose personal devices directly to the public internet. Bluetooth may assist discovery or pairing but is not the primary file-transfer path. Local functionality must remain useful when internet or relay connectivity is unavailable.

### Main layers

1. <b>Cross-platform Client Layer</b> — shared Flutter clients, initially Windows then Android, with later macOS/iOS clients and platform-specific adapters.
2. <b>Device Identity and Registration</b> — per-device cryptographic identity, registration, trust, revocation and device descriptors.
3. <b>Discovery and Pairing</b> — permission-aware discovery and authenticated pairing, preferring local network discovery when available.
4. <b>Device Runtime and Local Agent Layer</b> — local state, offline queues and narrowly scoped, platform-supported capabilities.
5. <b>Capability Registry</b> — reports each paired device's available, permitted and currently reachable operations; never assumes that a capability exists on every platform.
6. <b>Universal Task Orchestrator</b> — interprets a language-independent structured task, selects eligible devices, coordinates multi-step work, and manages status, cancellation, retry and verification.
7. <b>Memory and Knowledge Layer</b> — profile, conversation, project, knowledge, procedural and task memory with explicit scopes and retention controls.
8. <b>Model Gateway</b> — provider-independent interface to local models on each device and optional external cloud providers.
9. <b>Execution and Transfer Layer</b> — scoped file, gallery, document and supported application/system operations; encrypted file transfer with integrity verification.
10. <b>Connectivity Layer</b> — encrypted direct Wi-Fi/LAN sessions when possible and authenticated outbound relay/coordination when devices are on different networks.
11. <b>Security and Policy Gateway</b> — independent device trust, least-privilege permissions, per-request cloud consent, action approvals, credential protection and audit history.
12. <b>Versioned Task and Result Contracts</b> — typed, versioned requests, progress events, results, errors and cancellation shared across clients, agents and the orchestrator.

### Implemented device foundation and boundaries

The Python core currently implements persistent per-installation device identity, local registry storage, typed device/capability and permission/task contracts, Ed25519-backed identity signing and a secure pairing foundation. Device identity is the stable UUID, hostname/platform and creation metadata for an installation. Pairing trust is separate: it proves a relationship between signing identities and records paired devices, fingerprints and revocation state. Capabilities and permissions are distinct typed contracts that describe what a device can do and what a user has allowed; they are not yet runtime enforcement.

Pairing currently provides signed offers, challenges, verification-code exchange, approval responses and receipts, bilateral trusted-device records and in-memory time-limited sessions. Production key storage is implemented through Windows Credential Manager only. Android Keystore support, API/UI/LAN integration, automatic operational-registry synchronization, network encryption, receipt retry/distributed recovery hardening and cross-process file locking remain unfinished.

### Universal device task flow

User request → automatic language/script understanding → language-independent structured task → capability and device availability resolution → user permission/approval checks → task routing over the available secure connection → device-local agent execution → progress and result events → integrity and outcome verification → response on the initiating client. The model may interpret and propose a task; it must never directly execute operating-system actions.

The capability scope is not limited to opening a camera or controlling an application. Subject to platform support and permission, tasks may search and retrieve files, documents, gallery images and videos; preview media; select and transfer multiple images or other files; perform supported application operations; inspect system information or change explicitly supported settings; and coordinate multi-step workflows across devices. Each platform agent must account for OS sandboxing, runtime permissions, background-execution limits and platform-specific automation restrictions.

### First cross-device implementation milestone: Windows to Android

1. Pair the devices and exchange authenticated device identity and capability information.
2. Search Android images that the user has made accessible.
3. Return image thumbnails and metadata to the Windows client.
4. Display a selectable gallery, including multi-selection and previews.
5. Transfer selected images to a user-chosen Windows folder.
6. Verify transfer integrity and completion, and report errors or partial results explicitly.

This is the first implementation milestone, not an implemented feature. Remote relay, macOS and iOS support follow later.

## 8. Recommended technology stack

This is the recommended stack, not a claim that packages have already been installed. The repository now exists; package versions and compatibility must be validated as dependencies are introduced.

### 8.1 Core development

- Python 3.15 — project requirement is >=3.15; `.python-version` specifies 3.15.3. Runtime and dependency compatibility still need verification.
- uv — Python project and dependency management
- Git — version control
- Visual Studio Code — current editor workspace; not a runtime dependency
- Ruff — linting and formatting
- Pyright — static type checking
- pytest — testing
- Flutter widget and integration tests (managed through the Flutter/Dart toolchain)
- pytest-asyncio — asynchronous tests

### 8.2 Cross-platform client applications

- Flutter + Dart — preferred shared client framework for Windows, Android, macOS and iOS.
- Platform channels / FFI — bridge shared UI and application logic to native operating-system capabilities.
- Swift — iOS and macOS-specific integrations when those clients are implemented.
- Kotlin — Android-specific integrations.
- C# / .NET and Windows APIs — Windows-specific integrations where they provide better access to native desktop capabilities.

Implementation priority is Windows first, then Android. macOS and iOS are later targets. Flutter is the preferred shared client; keep shared UI separate from native execution adapters. Use Kotlin for Android-specific adapters and Swift for macOS/iOS adapters. Validate native platform constraints, permissions, background behaviour, performance and packaging on each target before claiming support.

### 8.3 Orchestration and workflows

- LangGraph — central orchestration, workflow state, delegation and human approval checkpoints
- LangChain Core — only where useful for model and tool abstractions
- Pydantic — structured inputs and outputs
- Python asyncio — asynchronous application operations

Do not introduce a second orchestrator without a clear technical reason.

### 8.4 Local model runtime and model candidates

- Ollama for Windows — initial local model runtime
- Qwen3 4B — initial general reasoning candidate
- Gemma 3 4B — initial vision candidate
- nomic-embed-text — initial embedding candidate

Model candidates must be benchmarked on the actual machine for quality, latency, VRAM/RAM use, context behaviour and licensing suitability. Model choice is replaceable through the provider layer.

### 8.5 Cloud AI adapters

Potential providers:

- OpenAI API
- Anthropic API (optional)
- Other compatible API providers only when deliberately added

Python packages:

- openai
- anthropic (optional)
- httpx

Cloud access is disabled by default. Every individual request must trigger a consent step showing the provider/model, the data or files to be sent, and why cloud processing is being requested. Consent is for one request only, not the session.

### 8.6 Memory and local data

- SQLite — primary local database
- SQLite FTS5 — full-text search
- sqlite-vec — candidate local vector extension, subject to compatibility and maintenance checks
- aiosqlite — asynchronous SQLite access
- SQLAlchemy — optional, only if it simplifies data access
- Alembic — optional/versioned database migrations
- Local filesystem — source files and larger artifacts

Avoid a separate vector database server for V1.

### 8.7 Voice

- faster-whisper — speech-to-text candidate
- Piper — local text-to-speech candidate
- sounddevice
- soundfile
- numpy
- scipy (optional)

Local processing is the default. While Nez is running, a lightweight local wake-word detector listens for the configured wake phrases using a short in-memory audio buffer. This is not continuous conversation recording, transcription or storage. Full speech capture and transcription begin only after activation. Raw wake-detection audio must not be retained.

### 8.8 Vision and screen understanding

- Ollama vision-capable model candidate (Gemma 3 4B)
- Pillow
- mss — explicit screenshot capture
- opencv-python — optional image processing

Screen capture must be on demand or explicitly enabled for a task. No continuous screen surveillance. Cloud screenshot analysis requires the same one-request consent as other cloud data.

### 8.9 Browser automation and research

- Playwright
- beautifulsoup4 (optional)
- lxml (optional)
- httpx

Use a dedicated Nez browser profile and isolated browser contexts. Do not use the user's everyday personal browser profile by default. Prefer official APIs where possible. Sensitive submissions, purchases and consequential actions require approval.

### 8.10 Windows desktop automation

- Windows UI Automation
- pywinauto
- pywin32
- comtypes
- psutil

Execution preference:

1. Official application API.
2. Windows accessibility / UI Automation.
3. Mouse and keyboard coordinate automation only as a fallback.

### 8.11 File and document processing

Python built-ins:

- pathlib
- shutil
- os
- json
- subprocess (only through controlled wrappers)

Packages:

- watchdog
- python-docx
- openpyxl
- python-pptx
- pypdf
- Pillow

File access should be scoped. Ask before deletion, overwriting, moving sensitive files or performing other consequential changes.

### 8.12 External integrations

Integration patterns:

- REST APIs
- OAuth 2.0
- Webhooks
- MCP-compatible integrations when useful

Potential Python packages:

- httpx
- authlib (OAuth support, if needed)
- mcp (only if implementing MCP client/server functionality)

Potential integrations to evaluate when required:

- Gmail
- Google Calendar
- Notion
- GitHub
- Figma
- Microsoft applications

Only build integrations with a clear use case. Use official APIs where possible, protect credentials and request approval for sensitive operations.

### 8.13 Security and permissions

- Custom Python policy / permission engine
- LangGraph interrupts for approval checkpoints
- Client-native approval dialogs in Flutter, with platform-specific presentation and secure confirmation where appropriate
- Windows Credential Manager / DPAPI
- keyring
- cryptography
- Pydantic
- append-oriented audit event logging in SQLite

Required controls:

- Per-action permissions
- One-request cloud consent
- Least-privilege tool scopes
- Restricted filesystem access
- Secure credential storage
- Audit history
- Cancellation and emergency stop
- Independent approval for sensitive computer actions

Do not allow unrestricted PowerShell/CMD execution, arbitrary filesystem access, administrator privileges or direct model-issued system commands. Use a carefully restricted subprocess or WSL2 environment for development/code execution when appropriate. Windows Sandbox is not available on Windows Home, so do not make it a required V1 dependency.

### 8.14 Backend communication and cross-device protocols

The following are proposed candidates, not validated technology selections or installed dependencies:

- FastAPI for the Python core/service API where a process boundary is needed.
- mDNS/Bonjour for local device discovery, followed by authenticated pairing.
- Encrypted direct Wi-Fi/LAN communication for paired devices on the same network.
- An authenticated outbound remote relay/coordination service for different-network communication; no router port forwarding or direct public exposure of personal devices.
- REST for request/response operations and WebSockets or an equivalent event channel for task progress, status, cancellation and results.
- Versioned, typed contracts between Flutter clients, device agents, execution nodes and coordination services.
- Per-device cryptographic identity and authenticated key establishment.
- Encrypted, chunked file transfer with integrity verification and resumable/retry-aware transfer state.
- Bluetooth only as optional discovery or pairing assistance, not as the primary file-transfer mechanism.
- Keep the core modular; introduce separate deployable services only where availability, security or scaling requirements justify them.

Not required at the outset: Redis, Kafka, Kubernetes, premature microservices, multiple competing orchestrators or a separate vector database server.

### 8.15 Logging, resilience and monitoring

- Python logging
- structlog (optional)
- psutil
- tenacity

Use logs for application errors, agent execution, tool outcomes, resource use and audit events. Avoid logging secrets or unnecessary private content.

### 8.16 Packaging and installation

- Flutter Windows build and packaging toolchain, validated during the Windows proof of concept
- Windows installer and code-signing approach, selected after packaging tests
- SQLite migrations / versioned schema
- Git — source history

Plan backup, recovery, diagnostics and upgrade handling before calling V1 complete.

## 9. Consolidated Python dependency inventory

The following is a planning inventory, not a command to install all packages at once. Some are optional, some are platform-sensitive, and some may be replaced after compatibility tests.

<b>Core and client</b>

- pydantic
- Flutter SDK and Dart toolchain (managed separately from Python dependencies)
- Native platform toolchains as each target is implemented

<b>Orchestration and providers</b>

- langgraph
- langchain-core
- ollama
- openai
- anthropic
- httpx

<b>Memory</b>

- aiosqlite
- sqlite-vec
- sqlalchemy (optional)
- alembic (optional)

<b>Voice</b>

- faster-whisper
- sounddevice
- soundfile
- numpy
- scipy (optional)

<b>Vision</b>

- pillow
- mss
- opencv-python (optional)

<b>Browser</b>

- playwright
- beautifulsoup4 (optional)
- lxml (optional)

<b>Windows automation</b>

- pywinauto
- pywin32
- comtypes
- psutil

<b>Files and documents</b>

- watchdog
- python-docx
- openpyxl
- python-pptx
- pypdf

<b>Security and integrations</b>

- keyring
- cryptography
- authlib (optional)
- mcp (optional)

<b>Resilience and development</b>

- tenacity
- structlog (optional)
- ruff
- pyright
- pytest
- Flutter widget and integration test tooling (managed separately from Python dependencies)
- pytest-asyncio
- Python backend packaging tool, if a separately packaged Python runtime is required

Python built-ins such as asyncio, pathlib, shutil, os, json, logging, subprocess and sqlite3 do not need to be installed through pip.

Playwright browser binaries and local AI models are separate installations/downloads, not ordinary Python package dependencies. Piper also needs its runtime and voice assets configured separately.

## 10. Proposed source-code structure

```txt
nez/
├── clients/
│   ├── flutter/         # Shared Windows-first, Android-second client
│   └── native/          # Swift, Kotlin, C# and OS-specific adapters
├── device_runtime/      # Local state, offline queues and device identity
├── core/                # Platform-independent intelligence and orchestration
├── modes/               # Built-in and custom mode profiles
├── agents/              # Reusable specialist workflows
├── ai/                  # Local and cloud model provider adapters
├── memory/               # SQLite, retrieval and scoped memory
├── voice/                # Speech input and output
├── vision/               # Images and on-demand screenshot analysis
├── tools/
│   ├── browser/
│   ├── desktop/
│   ├── files/
│   └── integrations/
├── security/             # Permissions, approvals, credentials and audit
├── services/             # API, identity, sync and task coordination
├── infrastructure/       # Database, deployment and observability
├── data/                 # Local configuration and device database
├── tests/
└── packaging/            # Windows installer first; Android distribution next
```

This is a proposed logical layout. It can be adjusted as interfaces become concrete, while preserving clear module boundaries.

## 11. Example mode profile

A mode profile can be stored as JSON and validated through Pydantic. This is an illustrative starting point, not a final schema.

```json
{
  "id": "design",
  "name": "Design Mode",
  "description": "UX and product design assistant",
  "instructions": "Think critically like a senior product designer.",
  "knowledge_scopes": ["global", "projects", "design_knowledge"],
  "agents": ["design_specialist", "research_specialist", "browser_agent"],
  "tools": ["screen_analyser", "browser_search", "document_reader"],
  "workflow_templates": ["ux_audit", "design_review", "design_research"],
  "model_preferences": {
    "reasoning": "local",
    "vision": "local",
    "cloud_allowed": true
  },
  "approval_policy": "global_security_policy"
}
```

The security engine remains authoritative. A profile can request tools; it cannot grant itself access. The cloud\_allowed field indicates that a mode may offer a cloud workflow, not that it can bypass per-request user consent.

## 12. Security and privacy rules

These are product-level requirements, not optional implementation details.

1. Local-first processing.
2. Cloud AI disabled by default.
3. Ask permission before every individual cloud request.
4. Show which provider/model will receive data and what data will be sent.
5. Consent does not carry over to later requests.
6. Sensitive desktop actions require separate approval, even if the AI processing itself is local.
7. Modes and agents cannot override global permissions.
8. Never let a model directly execute unrestricted system commands.
9. Prefer official APIs and accessibility interfaces over fragile coordinate automation.
10. Use least privilege and scoped tool access.
11. Store API keys and tokens in Windows Credential Manager / DPAPI-backed storage, not plain text configuration.
12. Do not continuously record, transcribe or store microphone conversations or screen content. Wake-word listening is opt-in and uses only a local lightweight detector while Nez is running; it must not retain raw audio or stream it to the cloud. Screen capture remains on demand or explicitly enabled for a task.
13. Maintain an audit trail without exposing secrets.
14. Provide cancellation and a central emergency stop.
15. Verify tool outcomes before telling the user an action succeeded.

## 13. Proposed development sequence

Platform rollout is deliberately staged: Windows first, Android second, then macOS and iOS. The current finalized implementation sequence is:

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

Cross-platform architecture must be designed early, but native platform agents must not be built simultaneously. This is a planned engineering sequence, not a claim that any listed milestone is complete.

## 14. V1 acceptance criteria

V1 should not be called complete merely because the chat window works. At minimum, it should demonstrate:

- The Windows-first application launches reliably on the target Windows setup.
- The user can switch modes manually.
- The central orchestrator routes tasks consistently.
- At least the initial core specialist workflows can be invoked and tested.
- Local model requests work without sending data to cloud services.
- Cloud requests cannot proceed without explicit one-request consent.
- Tool actions pass through the permission gateway.
- Sensitive actions require approval.
- The assistant can cancel a running task.
- Tool results are verified before success is reported.
- Conversation and project memory persist locally and respect their scopes.
- The Windows client can operate without a mandatory always-on server.
- Device identity, local state and task contracts are designed for later Android connectivity.
- Full voice capture, transcription, response and vision processing operate only when invoked. A lightweight local wake-word detector is active by default while Nez is running, unless the user disables microphone listening.
- Browser automation uses an isolated profile.
- Logs and diagnostics are useful without leaking credentials.
- Test clean installation, upgrades, backup and recovery.

## 15. Open decisions and items to validate

These points are not yet fully settled. Keep them visible rather than silently treating assumptions as decisions.

- Windows and Android proof-of-concept results for the proposed shared client framework.
- Final local reasoning and vision models after benchmarks.
- Final embedding model and vector extension after compatibility checks.
- Final voice model/runtime and supported voices.
- Exact V1 tool permission matrix and default scopes.
- Which external integrations are genuinely required for V1.
- Exact API/process boundaries and whether FastAPI should run as a separate local service or within a coordinated backend deployment.
- Backup, retention and memory deletion controls.
- Update mechanism and installer signing/distribution approach.
- Detailed UI wireframes and interaction specifications.
- Final database schema and agent input/output contracts.

## 15A. Finalized voice, language and capability requirements

The following capabilities are planned targets. They are not implemented merely because they appear in this guide.

### Voice assistant capabilities

- <b>Conversation controls:</b> start/stop voice interaction, multi-turn conversation, interrupt speech, pause/resume, repeat, clarify misunderstood instructions, stop tasks, spoken progress and preserved relevant context.
- <b>Device and application control:</b> launch supported applications, search the device, open selected files, navigate supported applications, control supported settings and execute approved workflows.
- <b>Productivity:</b> timers, reminders, notes, calendar events, tasks, email/message drafts and selected notification reading.
- <b>Information and research:</b> answer questions, search the web, summarize selected documents and screen content, and present sourced research.
- <b>File and content workflows:</b> find documents/images/media, summarize and organize files, rename/move/copy with safeguards, and save outputs to selected locations.
- <b>Communication:</b> draft email/messages and summarize communications; sending requires confirmation and permission.
- <b>Accessibility and personalization:</b> live captions, spoken responses, adjustable voice/speech rate, language selection and automatic detection, quiet hours, headphone-friendly interaction and hands-free navigation where supported.
- <b>Cross-device interaction:</b> route requests to paired devices, use the device with the required capability and permission, show listening/execution devices and report results accurately.

Platform support must be capability-specific. No capability is guaranteed on every platform.

### Speech recognition and language behavior

Evaluate English, Hindi in Devanagari, Roman Hindi and Hinglish/code-switching. ASR must return transcribed text, language metadata and confidence or uncertainty information. Audio capture, wake-word detection, ASR and TTS are replaceable interfaces.

Confirmed speech input enters the same central pipeline as typed chat. Lightweight deterministic routing may handle obvious, low-risk tasks. Complex, ambiguous or multi-step requests use the central model and orchestrator. Trivial actions must not invoke a large LLM. Consequential uncertain transcriptions require clarification. Structured model output is validated before execution, and neither models nor voice instructions can bypass permissions.

### Performance requirements

Measure and report p50/p95 for microphone activation latency, wake-word detection latency, active-session startup, ASR completion, time to first response token, TTS startup, total response latency, standby CPU/memory and battery/power impact where applicable. Measure Flutter UI responsiveness. Test cold and warm operation separately and local/offline operation separately from optional cloud services.

Audio capture, ASR, inference, TTS and automation must not run on the Flutter UI thread. Use asynchronous operations, bounded concurrency, cancellation and reliable resource cleanup.

### Platform limitations

- <b>Windows:</b> first deep voice and computer-use platform. Wake-word support is software wake-word listening while the application runs; sleeping-computer wake is not promised without verified hardware/OS support.
- <b>Android:</b> respect microphone permissions and foreground-service rules. Background listening is opt-in and visibly indicated where supported; unrestricted background access is not assumed.
- <b>iOS:</b> do not promise unrestricted third-party wake-word listening equivalent to Siri. Prefer App Intents, Shortcuts, explicit activation and permitted integrations.
- <b>macOS:</b> evaluate microphone permission and background execution separately; do not assume Windows behavior transfers.

### Voice security and privacy

Wake-word listening is local and opt-in. Raw audio must not be streamed to cloud services before activation. The microphone state is always visible, raw audio is not retained unnecessarily, and the user has immediate stop/mute controls. Resources must release on stop, cancellation, error and shutdown. Voice instructions do not alter permission checks. Cloud model use requires consent for every request, and device access requires pairing, permissions and capability validation.

## 16. Ideas for later versions, not V1 commitments

- Custom user-created modes.
- Additional specialist agents and domain packs.
- Deeper Figma and creative-tool integrations.
- More advanced multi-step computer-use workflows.
- More sophisticated local model routing and hardware-aware scheduling.
- macOS and iOS clients after the Windows and Android milestones.
- Advanced proactive workflows, only with explicit schedules, scopes and user controls.

## 17. Guiding principles

- Build useful capability before adding complexity.
- Local-first does not mean pretending small local models match the strongest cloud models on every task.
- Use tools, deterministic workflows and verification to make smaller models more useful.
- Keep one central orchestrator and a shared security boundary.
- Modes shape behaviour; agents perform specialist work.
- Prefer a reliable modular monolith over premature microservices.
- Benchmark on representative hardware for each platform; do not let the first development PC define the product ceiling.
- Treat privacy and permissions as core product features.
- Keep confirmed decisions separate from proposals.
- Never claim an action succeeded until the system has verified it.

---

## Related implementation pages

<page url="https://app.notion.com/p/438e73b9a6bc817fa4f0dba8a25ec144">
Nez \| Development Progress Log
</page>

<page url="https://app.notion.com/p/438e73b9a6bc817b9405fa6330b2173f">
Nez \| Technology Stack & Dependencies
</page>

## 18. Security and Permissions Center

<b>Status:</b> Reconstructed section based on the earlier UI screen inventory (P0) and the security, privacy and approval decisions already recorded in this guide. The exact original Section 18 text was not recoverable. These requirements consolidate existing decisions; they do not introduce permission to bypass them.

The Security and Permissions Center is the user's control point for understanding and managing what Nez can access, which devices and services it trusts, and which actions require approval. Security controls must be enforced by the orchestrator and execution layer, not merely represented in the interface.

### Required capabilities

- Show a clear overview of local and cloud processing, active permissions, connected devices and enabled integrations.
- Present tool permissions by capability and scope, such as file access, browser access, desktop control, microphone access and external service access.
- Explain why a permission is needed, what data or actions it covers, and whether the permission is temporary, session-scoped or persistent.
- Allow users to grant, deny, review and revoke permissions. Revocation must take effect in the execution layer, not only change a UI label.
- Require explicit approval for every individual cloud AI request, consistent with the confirmed product decision. A general cloud-provider connection must not silently authorize cloud inference.
- Require approval before sensitive or consequential actions. Agents and modes cannot grant themselves permission or override global policy.
- Keep microphone and wake-listening controls explicit and visible. Disabling microphone listening must stop local wake detection.
- Provide a way to review trusted devices and disconnect or revoke a device's access.
- Protect credentials and tokens. Never expose secrets in ordinary logs, task history or UI summaries.
- Record permission changes and approval decisions in the audit history, without recording secret values.

### Acceptance criteria

- A user can identify which capabilities are currently enabled and why.
- A denied or revoked permission prevents the corresponding tool action from executing.
- A cloud request cannot proceed without its own explicit approval.
- Sensitive actions pause for approval and resume only after an authorized decision.
- Permission checks are enforced even when a request originates from an agent, mode, workflow or natural-language computer-use instruction.
- Microphone disablement visibly changes the listening state and stops wake-word monitoring.

## 19. Activity and Audit History

<b>Status:</b> Reconstructed section based on the earlier UI screen inventory (P1) and the task lifecycle, verification and security requirements already recorded in this guide. The exact original Section 19 text was not recoverable.

Activity and Audit History gives the user a readable record of what Nez was asked to do, what it attempted, which tools and permissions were involved, and what outcome was actually verified. It must distinguish an assistant's explanation from evidence that an external action succeeded.

### Required capabilities

- Provide a chronological history of conversations, tasks and significant system events.
- Show task states such as queued, running, waiting for approval, completed, failed and cancelled.
- For multi-step tasks, show meaningful steps, tool activity, approval checkpoints, errors, retries and verification outcomes.
- Identify whether work ran locally or used an approved cloud request, without exposing credentials or sensitive payloads.
- Make it possible to inspect the relevant task details, including the request, selected mode, execution scope and final outcome.
- Support practical filtering by date, task status, mode and activity type.
- Clearly distinguish verified completion, partial completion, failure and an unverified result.
- Record permission grants, denials, revocations and sensitive-action approvals.
- Respect retention and deletion controls. Do not silently turn audit history into permanent memory.
- Keep logs useful for troubleshooting while minimising personal data and excluding secrets.

### Acceptance criteria

- A user can find a previous task and understand what happened without reading raw developer logs.
- Failed, cancelled and partially completed tasks are not presented as successful.
- Tool actions have traceable outcomes and verification status.
- Approval and permission events can be reviewed.
- Logs do not expose API keys, passwords, access tokens or other secrets.
- Retention and deletion behaviour follows the user's configured privacy controls.

## 20. Integrations Manager

<b>Status:</b> Reconstructed section based on the earlier UI screen inventory (P2) and the integration, credential and least-privilege principles already recorded in this guide. The exact original Section 20 text was not recoverable.

The Integrations Manager is the place where users discover, connect, configure, inspect and disconnect external services that Nez is allowed to use. An integration connection grants only its explicitly approved scopes; it does not bypass per-request cloud AI consent or sensitive-action approval.

### Required capabilities

- Show available integrations separately from connected integrations.
- For each integration, explain its purpose, required account, requested data access, action scopes and whether processing is local or external.
- Support connect, configure, test connection, reconnect and disconnect flows where the provider supports them.
- Show connection health and useful error states without exposing credentials.
- Request only the minimum scopes required for the selected capability.
- Allow users to review and revoke an integration's access.
- Store credentials in an appropriate secure credential store, never in plain-text configuration, prompts or logs.
- Expose integrations to the orchestrator through narrow, typed tool contracts with independent policy checks.
- Keep provider-specific code behind replaceable adapters so one integration can be changed without restructuring the central orchestrator.
- Make it clear when an action will send data to an external service or make a change outside the local device.
- Treat integration availability and permissions as separate from model-provider selection and cloud inference consent.

### Acceptance criteria

- Users can see which services are connected and what each connection permits.
- Disconnecting or revoking an integration prevents further use of its tools.
- An integration cannot expand its own scopes or bypass the global permission gateway.
- External actions are subject to the normal approval and verification rules.
- Credentials are stored and handled securely.
- An unavailable or expired integration produces a clear error and does not cause Nez to claim that an action succeeded.

## 21. Automatic multilingual interaction and computer-use requirement

<b>Status:</b> Confirmed product requirement; implementation is planned, not yet built or verified.

For text interaction, Nez must automatically detect whether a request is in Hindi written in Devanagari, Hindi written in Roman script, English, or Hinglish/mixed language, and respond in a compatible language and script. Voice-language support is a separate future milestone; do not claim multilingual voice support until speech recognition and speech output are implemented and tested. The interaction model must be extensible to additional languages.

Examples of equivalent cross-device requests include:

- "Show me images from my Android phone."
- "Mere Android phone ki photos dikhao."
- "Android phone se photos show karo."
- "कल के screenshots Windows पर save कर दो।"

### User-facing requirements

- Accept conversational requests that describe an outcome rather than a sequence of technical commands.
- Automatically detect Hindi (Devanagari and Roman script), English and Hinglish/code-switching in typed instructions.
- Respond in a compatible language and script; a manual response-language override may be added in future settings.
- Handle natural follow-ups that rely on the active task context, such as "नहीं, दूसरी वाली खोलो", "go back", or "make that full screen".
- Allow users to interrupt, correct, redirect, pause or cancel an active task using ordinary language.
- Ask a concise clarification when the target or desired outcome is genuinely ambiguous; do not silently guess consequential choices.
- Preserve file names, device names, dates and technical terms during interpretation and response.
- Communicate task progress, blockers, required approvals and verified outcomes in a language the user can understand.

### Intent-to-execution requirements

Nez must separate language understanding from computer execution. Language and script detection feed natural-language understanding that produces a validated, language-independent structured task representation. The orchestrator plans and routes that task to device capabilities; the policy layer independently authorizes each action; narrowly scoped execution tools perform the work; and observation/verification checks the result.

For computer-use tasks, Nez must be able to decompose a natural-language outcome into granular steps, for example: open a browser, navigate to a website, search for a specified item, identify the intended result, open it and activate fullscreen. It must track task context across steps and adapt when the user redirects it.

Hindi and Hinglish requests must follow exactly the same security, permission, cloud-consent, sensitive-action approval, least-privilege, audit, cancellation and verification rules as English requests. The model must never directly receive unrestricted control of the operating system.

### Acceptance criteria

- Equivalent text requests in English, Devanagari Hindi, Roman Hindi and Hinglish produce equivalent structured task intent.
- Automatic detection selects a compatible response language and script while preserving names, file names, device names, dates and technical terms.
- Language-independent task contracts can be routed consistently across supported platforms.
- Follow-up instructions resolve against the active task context where possible.
- The user can interrupt or redirect an in-progress task, and the system stops or replans safely.
- Multi-step computer actions expose meaningful progress and verify observable outcomes before reporting completion.
- Ambiguous targets and consequential actions trigger clarification or the appropriate approval rather than an unsafe guess.

These are product requirements and acceptance targets, not claims that multilingual understanding, multilingual voice or reliable computer-use execution is already implemented.

## 22. Floating desktop companion, interaction model and wake-word requirements

<b>Status:</b> Confirmed product and UX requirements. A basic Windows orb/panel and native expansion animation are implemented and visually tested. The full interaction experience, wake-word engine and broader native integration remain planned or need validation.

### Product experience and presentation

The Windows desktop experience must have three connected levels:

1. <b>Floating companion:</b> A small, always-accessible abstract AI orb that can remain above ordinary desktop work without demanding attention.
2. <b>Compact interaction panel:</b> A lightweight surface for voice/text interaction, quick actions, active task status and approvals.
3. <b>Full Nez application:</b> The complete workspace for conversations, projects, task history, settings and deeper workflows.

The orb is the primary desktop entry point, not a replacement for the full application. The compact panel and full application must use the same conversation, task and orchestrator state. Opening the full application must not interrupt or discard an active task.

The orb's visual identity is an original Nez abstract AI orb, using fluid, organic particle motion. It should feel responsive and alive without copying another product's visual design. Animation must communicate real system state rather than imply that Nez is listening, thinking or acting when it is not.

### Pointer and window interactions

- Single-click the orb: open or close the compact interaction panel.
- Double-click the orb: open or bring the full Nez application to the foreground.
- Right-click the orb: open a native-feeling context menu.
- Drag the orb: reposition it; remember the last valid position across sessions.
- Avoid interpreting a drag as a click or double-click by using a movement threshold and deliberate click handling.
- The orb and compact panel should avoid obstructing important content and should behave sensibly around fullscreen applications.
- Support multiple monitors. Remember position per display where practical and move the companion to a safe visible location if a monitor is disconnected.
- Hiding the companion must not quit Nez or terminate an active task. Quit Nez must explicitly close the application and its background runtime.

The context menu should include Open Nez, New conversation, Start voice, Computer control, Mute voice, Keep on top, Move to edge, Settings, Hide companion and Quit Nez. Pause or stop task actions should appear only when a relevant task is active. Menu items must reflect current state and permissions.

### Wake-word and activation behaviour

The two supported wake phrases are:

- “Hey Nez”
- “Nez”

Both phrases are first-class activation phrases. The detector must support natural differences in speaking tone, pitch, speed, volume, accent and pronunciation. Test both phrases independently across English, Hindi-influenced speech and Hinglish. "Nez" may have a higher false-activation risk than "Hey Nez"; do not assume equivalent accuracy.

Push-to-talk is required and must remain available even when wake-word listening is disabled. Wake-word activation and push-to-talk feed the same central Nez conversation and task pipeline used by typed chat.

### Three microphone lifecycle states

1. <b>Active conversation:</b> Microphone capture and ASR are active, Nez processes speech through the shared pipeline, optional TTS speaks responses and multi-turn conversation is supported.
2. <b>Wake-word standby:</b> A lightweight local wake-word detector listens for "Hey Nez" or "Nez". Full ASR and unnecessary processing stop. Raw audio must not be streamed to cloud services or retained unnecessarily. Standby is low CPU/memory/power and its active state is visibly indicated.
3. <b>Privacy sleep / microphone off:</b> Microphone capture stops completely, audio resources are released and wake-word detection is disabled. Re-enable wake listening or use explicit push-to-talk/manual activation.

Two inactivity behaviors are required:

- <b>Active-session inactivity timeout:</b> after no user interaction for the configured duration, stop full speech recognition and return to wake-word standby if enabled. Around 30 seconds is a proposed starting value, not a measured optimum.
- <b>Extended inactivity timeout:</b> after a separately configured period, enter privacy sleep and turn the microphone completely off.

The UI must show Recording, Processing speech, Speaking response, Wake-word standby, Microphone muted/off, Privacy sleep, Permission denied, Microphone unavailable and Recognition error. Provide immediate stop-listening and microphone-mute controls. A sleeping microphone cannot detect wake words.

### Captions, voice and task status

- Assistant speech and user speech should have temporary live captions while that person is speaking.
- Captions appear only during speech; they are not a permanent overlay or a replacement for conversation history.
- Assistant responses use voice and captions together.
- A silent task must show a separate task-status indicator, such as “Searching YouTube…”, rather than pretending that speech captions are active.
- Caption visibility and voice output should be independently configurable.
- Users must be able to interrupt, correct or redirect an active interaction. Future actions must stop or re-plan safely; already completed external actions cannot be assumed reversible.

### Orb and system states

The visual system should represent at least these states: Idle, Wake detected/Activated, Listening, Processing, Responding, Executing, Waiting for approval, Completed, Failed and Cancelled. Listening, speaking and task execution can overlap internally, so the UI must expose the actual microphone and task states rather than compressing them into a misleading single animation.

The orb should react to state and audio activity with restrained motion. It must not show a listening animation when the microphone is unavailable or disabled, nor imply successful completion before an action is verified.

### Windows implementation boundary

Flutter remains the preferred shared UI technology for the orb, compact panel and full application. Validate a Windows-specific native platform adapter for transparent/frameless floating windows, always-on-top behaviour, window positioning, monitor changes, tray/context-menu integration, startup behaviour and reliable hide/show/quit lifecycle. Use Flutter platform channels or another narrow typed bridge to the native layer. Do not introduce a second full UI framework unless the proof of concept demonstrates that Flutter cannot meet a required behaviour.

Keep wake-word detection in the local device runtime, separate from speech-to-text, text-to-speech and the central reasoning orchestrator. The audio capture service should pass activation events and explicitly activated speech sessions through typed contracts. The wake detector must be independently stoppable by the user's microphone privacy control.

### Privacy, reliability and acceptance tests

- Show an unmistakable microphone/listening indicator and provide a direct way to disable wake listening.
- Do not continuously record, transcribe or store conversations. Do not send wake-detection audio to cloud services.
- Do not activate voice interaction while the device is locked unless a separate, explicit and secure design decision is made.
- Test both wake phrases across accents, pronunciation variants, distances, speaking volumes, background noise and common false-trigger phrases.
- Measure false-accept and false-reject rates, activation latency, CPU and memory use on the target Windows device.
- Test click, double-click, right-click, drag, hide, reopen and quit behaviour, including accidental drag/click edge cases.
- Test multi-monitor movement, monitor disconnection, fullscreen behaviour, startup and recovery after a crash.
- Test captions during user and assistant speech, task status during silent execution, interruption, correction, cancellation and approval flows.
- Verify that opening the full application preserves the active conversation and task.
- Build a UI prototype that simulates the states before integrating the real wake-word, speech and orchestration backends.

These requirements describe intended product behaviour. They do not claim that the wake-word engine, floating window or voice experience has been selected, installed, implemented or validated.

<page url="https://app.notion.com/p/439e73b9a6bc81c5a9e9e857ada8c2ee">
Nez \| UI/UX Design Specification
</page>

## Document maintenance

Update this guide when a decision is explicitly confirmed, a technical choice is changed after testing, or a new requirement materially changes the product. When changing a decision, record the new decision and what it supersedes. Keep implementation status separate from planned scope.

<b>Current status:</b> The Python backend, local FastAPI API, Ollama chat flow and Flutter Windows client are implemented. Device identity, registry storage, typed capability/permission/task contracts and a secure Python pairing foundation are also implemented as automated foundations. The pairing implementation has 15 focused passing tests; the devices test suite has 54 passing tests. Android does not exist as an application yet; the existing Flutter project is Windows-only. Universal device access, secure LAN discovery and communication, runtime permission enforcement, Android photo access and image transfer are not implemented. Multilingual voice is not implemented. See [Development-Progress-Log.md](Development-Progress-Log.md) for current evidence and the ordered roadmap.