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
- The floating companion/orb, voice activation, memory, vision and computer-use capabilities are requirements, not implemented features.

## Platform rollout

| Platform | Priority | Status |
| --- | --- | --- |
| Windows desktop | First | Project scaffold exists; Flutter app and Windows build are not started |
| Android | Second | Planned |
| macOS | Later | Planned |
| iOS | Later | Planned |

## Repository structure

The folders below are present in the checkout. Most feature folders are placeholders; their presence does not mean the corresponding application modules exist.

```text
nezai/
├── agents/             # Placeholder for specialist workflows
├── ai/                 # Placeholder for model integrations
├── clients/
│   ├── flutter/        # Placeholder; no Flutter project yet
│   └── native/         # Platform adapter placeholder
├── core/               # Placeholder for shared application core
├── device_runtime/     # Placeholder
├── docs/               # Project, architecture and progress documentation
├── infrastructure/     # Placeholder
├── memory/             # Placeholder
├── modes/              # Placeholder
├── packaging/          # Placeholder
├── security/           # Placeholder
├── services/           # Placeholder
├── src/
│   └── nez_core/       # Minimal Python package scaffold
├── tests/              # Placeholder; no test files yet
├── tools/              # Placeholder
├── vision/             # Placeholder
└── voice/              # Placeholder
```

## Technology direction

| Technology | Intended role | Current evidence |
| --- | --- | --- |
| Python 3.15 | Intelligence/core | `.python-version` specifies 3.15.3; runtime not verified |
| `uv` | Python environment and dependency management | `uv.lock` and local environment artifacts exist; CLI/sync not verified |
| Flutter + Dart | Preferred cross-platform UI | No Flutter application is present; SDK/toolchain not verified |
| Git | Version control | Branch `main` tracks `origin/main`; remote URL/history not verified |

See [Technology Stack and Dependencies](docs/Technology-Stack-and-Dependencies.md) for proposed technologies and validation gates.

## Current implementation status

The repository is an early scaffold. No completion percentage is asserted.

**Confirmed present:** Git checkout and scaffold; Python project metadata; a minimal `nez_core` package/CLI declaration; local virtual-environment and CLI artifacts; project documentation.

**Needs verification:** Python/uv versions and whether the existing CLI artifact runs; Git remote configuration/history; Flutter, Dart and Windows build-tool availability.

**Not started:** Flutter application, tests, orchestrator, model integration, modes, memory, security enforcement, voice, vision, orb and computer-use capabilities.

The canonical status, evidence, pending checks and next action are in [Development Progress Log](docs/Development-Progress-Log.md). Product architecture and requirements are in [Nez](docs/Nez.md).

## Getting started

The following are the intended Python scaffold commands; their execution has not been verified in the current audit. Run them from the repository root after confirming the local `uv` installation:

```powershell
uv sync
uv run nez-core
```

The declared entry point calls `nez_core.main()`, which prints `Hello from Nez Core!`; the command output has not yet been verified. No Flutter build command is currently applicable because no Flutter app exists.

## Development principles

1. Keep local processing the default.
2. Require explicit approval for every cloud AI request and separate approval for sensitive actions.
3. Keep security and permission enforcement independent of model instructions.
4. Use scoped tools; never give a model unrestricted operating-system control.
5. Verify each milestone before marking it complete.
6. Keep the initial architecture modular and avoid unnecessary dependencies.
