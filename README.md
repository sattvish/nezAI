# Nez

**A local-first Personal AI Operating Environment**

Nez is a general-purpose, local-first, cross-platform personal AI operator. It is intended to help users perform everyday and complex tasks through natural language and voice, including operating supported applications, working with files and documents, browsing and using web applications, managing integrations and coordinating approved actions across paired devices.

The architecture is a modular monolith with one central intelligence and orchestration system, one shared typed conversation/task pipeline, reusable specialist workflows and native platform-specific execution agents. Flutter is the preferred cross-platform UI, and Python is the preferred intelligence/core language, managed with `uv`. Windows is the first deep implementation platform; Android follows, with macOS and iOS developed incrementally.

## Product direction

- One shared Nez assistant with General, Design, Coding, Research, Creator, Productivity and Learning working modes, not separate assistants or separate voice/text reasoning engines.
- Automatic mode selection by default, with a user-controlled manual override.
- Local AI by default; every individual cloud AI request requires explicit user approval.
- Sensitive actions require separate approval.
- The model must not receive unrestricted operating-system control. An independent security and permission layer authorizes actions.
- Universal access across connected Windows, Android, iOS and macOS devices is a confirmed requirement, not implemented. Windows remains the initial host; Android is the next client platform and must be enabled before physical Windows-to-Android testing.
- Automatic Hindi (Devanagari and Roman), English and Hinglish text understanding and compatible responses are confirmed requirements, not implemented or evaluated.
- Push-to-talk and hands-free wake-word activation with "Hey Nez" and "Nez" are required future voice capabilities. They share the same central conversation and task pipeline. Voice, persistent memory and vision remain planned.

## Platform rollout

| Platform | Priority | Status |
| --- | --- | --- |
| Windows desktop | First | Flutter client and backend lifecycle implemented; staged UI/native changes need fresh validation |
| Android | Second | Not implemented yet; enable Android support in the existing Flutter project, then build the first usable client |
| macOS | Later | Planned |
| iOS | Later | Planned |

## Voice and implementation direction

Nez voice interaction uses push-to-talk and hands-free wake-word activation. “Hey Nez” and “Nez” both activate the same voice session and share typed chat’s central intelligence and task pipeline.

The microphone has three distinct UI/system states:

1. **Active conversation** — capture, ASR and optional TTS are active for a multi-turn voice session.
2. **Wake-word standby** — only a lightweight local wake-word detector listens for both phrases; full recognition is stopped.
3. **Privacy sleep / microphone off** — capture is stopped and audio resources are released; wake listening is disabled.

A configurable active-session inactivity timeout returns from conversation to wake-word standby. A separate extended timeout enters privacy sleep. An around-30-second active timeout is only a proposed starting value. Push-to-talk remains available when wake listening is disabled.

Wake-word detection, ASR, TTS and voice features are planned, not implemented. The first voice milestones are Windows push-to-talk/editable transcript and local wake-word support for both phrases, followed by inactivity lifecycle controls and real microphone testing.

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
| Python | Local application, API and AI provider core | Implemented; device foundation and current backend are covered by automated Python tests |
| FastAPI + Uvicorn | Local API boundary | Health and chat API available at `127.0.0.1:8765` |
| Ollama | Local model runtime | Configured with `qwen3.5:2b`; real local responses tested |
| Flutter + Dart | Shared client | Windows desktop client implemented; Android support and application have not been implemented |
| `uv` | Python environment and dependency management | Project configuration and lock file are present; CLI/sync status is not part of the latest verification |

See [Technology Stack and Dependencies](docs/Technology-Stack-and-Dependencies.md) for proposed technologies and validation gates.

## Current implementation status

**Implemented:** Python core configuration, logging, orchestration, mock and Ollama providers, FastAPI health/chat endpoints, the Flutter Windows chat client, and the Python device identity, registry, contract and secure-pairing foundation. The client starts its backend when needed and manages its owned process with a Windows Job Object. Real Ollama chat responses have been verified in Debug runtime.

**Device foundation status:** Automated verification is current: `tests/devices/test_pairing.py` has 15 passing tests; `tests/devices` has 54 passing tests; the full Python suite has 111 passing tests with one Starlette/httpx `TestClient` deprecation warning and a pytest-asyncio fixture loop-scope warning. These are automated Python tests, not physical-device integration tests.

**Recently verified:** Flutter-managed backend startup/shutdown was tested in Debug and Release; native Windows orb/panel expansion animation was visually tested; the dark burgundy/red palette was applied and accepted. These results predate the staged UI/native changes currently in the worktree.

**Needs fresh verification:** Eight staged Flutter/C++ files have changed since the prior checkpoint. The earlier verification included 39 Python tests, 12 Flutter tests, formatting/compile checks and a Windows Release build. The last shared Flutter analyzer output had Material import deprecation notices; a follow-up import change has not been re-analyzed. Do not treat the analyzer as clean or earlier checks as validation of the staged changes. The prior checkpoint's 72-pixel horizontal and 102-pixel vertical layout overflows also need fresh visual review.

**Confirmed but planned:** Universal Device Access (hybrid local Wi-Fi/LAN plus authenticated remote relay) and Automatic Multilingual Intelligence are not implemented. First device milestone is Windows-to-Android pairing, accessible image search, selectable previews and verified transfer. The existing local model must be evaluated for Hindi and Hinglish before a sufficiency decision.

**Known limitations:** The orb is not an active-listening interface. Microphone input, speech recognition, voice commands and speech output are not implemented. Push-to-talk and wake-word listening are not yet implemented. Conversation persistence and permission/approval workflows remain planned. Do not claim multilingual voice support before speech recognition and speech output are implemented and tested.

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
