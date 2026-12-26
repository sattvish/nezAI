# Nez

**A local-first Personal AI Operating Environment**

Nez is intended to bring intelligent assistance, specialist workflows and user-controlled automation into one integrated environment. Product direction is Windows desktop first, Android second, with macOS and iOS as later targets.

The architecture is a modular monolith with one central orchestrator coordinating reusable specialist workflows. Flutter is the preferred cross-platform UI, and Python is the preferred intelligence/core language, managed with `uv`.

## Product direction

- One assistant with General, Design, Coding, Research, Creator, Productivity and Learning modes.
- Automatic mode selection by default, with a user-controlled manual override.
- Local AI by default; every individual cloud AI request requires explicit user approval.
- Sensitive actions require separate approval.
- The model must not receive unrestricted operating-system control. An independent security and permission layer authorizes actions.
- The orb and companion panel have a basic Windows implementation; active listening, voice interaction, persistent memory, vision and computer-use remain planned.

## Platform rollout

| Platform | Priority | Status |
| --- | --- | --- |
| Windows desktop | First | Flutter client implemented; Release build and Debug runtime verified. Release-mode runtime remains unverified |
| Android | Second | Planned |
| macOS | Later | Planned |
| iOS | Later | Planned |

## Repository structure

The implemented Python backend and Flutter Windows client are in the following locations. Other top-level capability folders remain planned or are placeholders.

```text
nezai/
├── clients/
│   └── flutter/        # Windows desktop client, native runner and tests
├── src/
│   └── nez_core/       # Python application, API, orchestration and providers
├── tests/              # Python backend tests
└── docs/               # Product, architecture, technology and progress documentation
```

## Technology direction

| Technology | Intended role | Current evidence |
| --- | --- | --- |
| Python | Local application, API and AI provider core | Implemented; backend test suite passes |
| FastAPI + Uvicorn | Local API boundary | Health and chat API available at `127.0.0.1:8765` |
| Ollama | Local model runtime | Configured with `qwen3.5:2b`; real local responses tested |
| Flutter + Dart | Windows desktop client | Implemented; formatting, analysis, tests and Release build verified |
| `uv` | Python environment and dependency management | Project configuration and lock file are present; CLI/sync status is not part of the latest verification |

See [Technology Stack and Dependencies](docs/Technology-Stack-and-Dependencies.md) for proposed technologies and validation gates.

## Current implementation status

**Implemented:** Python core configuration, logging, orchestration, mock and Ollama providers, FastAPI health/chat endpoints, and the Flutter Windows chat client. The client starts its backend when needed and manages its owned process with a Windows Job Object. Real Ollama chat responses have been verified in Debug runtime.

**Known limitations:** The Flutter panel currently overflows by 72 pixels horizontally and 102 pixels vertically; temporary visible clipping is accepted and the layout issue is not resolved. The orb is not an active-listening interface. Microphone input, speech recognition, voice commands and speech output are not implemented. Release-mode runtime shutdown has not been verified.

See the [Development Progress Log](docs/Development-Progress-Log.md) for verified results, limitations and the ordered roadmap. Product architecture and requirements are in [Nez](docs/Nez.md).

## Getting started

From `clients/flutter`, launch the Windows desktop client:

```shell
flutter run -d windows
```

The client starts the local Python API when needed. See [the Flutter client README](clients/flutter/README.md) for the focused test and analysis commands.

## Development principles

1. Keep local processing the default.
2. Require explicit approval for every cloud AI request and separate approval for sensitive actions.
3. Keep security and permission enforcement independent of model instructions.
4. Use scoped tools; never give a model unrestricted operating-system control.
5. Verify each milestone before marking it complete.
6. Keep the initial architecture modular and avoid unnecessary dependencies.
