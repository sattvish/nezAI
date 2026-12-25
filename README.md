# Nez AI

**A Local-First Personal AI Operating Environment**

Nez is a personal AI operating environment designed to bring intelligent assistance, automation, and personalized workflows into one unified experience.

The goal is to build an assistant that understands user intent, adapts to different tasks, works across applications, and keeps the user in control of their data and actions.

Windows desktop is the initial development target, followed by Android. macOS and iOS are future platform targets.

## Vision

Build one intelligent environment that can assist with everyday tasks, research, productivity, design, coding, learning, and automation.

Nez is intended to work locally by default, with cloud AI capabilities available when explicitly authorized by the user.

## Core Capabilities

The planned capabilities include:

- **Central Orchestrator:** Understands requests and coordinates specialist workflows.
- **Assistant Modes:** General, Design, Coding, Research, Creator, Productivity, and Learning.
- **Memory:** Maintains useful context and user preferences.
- **Voice:** Supports natural voice interaction and local wake-word detection.
- **Vision:** Enables visual understanding and interaction.
- **Tools:** Connects assistant capabilities with applications and system workflows.
- **Security:** Controls permissions, sensitive actions, and user approvals.

These are product goals, not currently implemented features.

## Platforms

| Platform        | Priority | Status                             |
| --------------- | -------- | ---------------------------------- |
| Windows Desktop | First    | Development foundation initialized |
| Android         | Second   | Planned                            |
| macOS           | Future   | Planned                            |
| iOS             | Future   | Planned                            |

## Project Architecture

```text
nezai/
├── agents/          # Specialist agents and workflows
├── ai/              # AI model integrations
├── clients/
│   ├── flutter/     # Flutter desktop and mobile clients
│   └── native/      # Platform-specific native integrations
├── core/            # Core application logic
├── device_runtime/  # Device-specific runtime
├── docs/            # Product and technical documentation
├── infrastructure/  # Shared infrastructure
├── memory/          # Memory management
├── modes/           # Assistant modes
├── packaging/       # Application packaging
├── security/        # Security and permission controls
├── services/        # Application services
├── src/
│   └── nez_core/    # Python core package
├── tests/           # Automated tests
├── tools/           # Tool integrations
├── vision/          # Vision capabilities
└── voice/           # Voice interaction
```

## Technology Foundation

| Technology  | Purpose                                      |
| ----------- | -------------------------------------------- |
| Python      | Core application and orchestration           |
| UV          | Python environment and dependency management |
| Flutter     | Cross-platform user interface                |
| Dart        | Flutter application development              |
| C++ / Win32 | Windows-specific native integrations         |
| SQLite      | Planned local data storage                   |

Additional AI frameworks, models, and integrations will be introduced when required by specific development milestones.

## Development Principles

1. Local-first by default.
2. Cloud AI requires explicit user consent.
3. Sensitive actions require separate approval.
4. The model may propose actions but must not directly execute unrestricted system commands.
5. Keep the initial architecture modular and maintainable.
6. Avoid unnecessary dependencies and premature complexity.
7. Verify every development milestone before proceeding.

## Current Development Status

**Foundation initialized.**

Completed:

- Initial project directory structure.
- Python 3.15.3 environment.
- UV project initialization.
- Python package initialization.
- Basic command-line entry point.
- Git and GitHub repository setup.
- Initial project documentation.

Not yet implemented:

- Flutter desktop application.
- Python application orchestration.
- Flutter-to-Python communication.
- AI model integration.
- Conversation management.
- Memory, voice, vision, and automation capabilities.

## Getting Started

### Prerequisites

- Python 3.15.3
- UV
- Git

Flutter and Dart will be required when beginning desktop client development.

### Setup

Clone the repository:

```bash
git clone https://github.com/sattvish/nezAI.git
cd nezAI
```

Synchronize the Python environment:

```bash
uv sync
```

Run the current Python package:

```bash
uv run nez-core
```

Expected output:

```text
Hello from Nez Core!
```

## Development Workflow

Nez is being developed incrementally.

Each milestone must have:

- A clearly defined objective.
- A working implementation.
- Verification through appropriate tests.
- Updated documentation.
- A Git commit when the milestone is complete.

---

**Nez AI is under active development.** Its architecture and capabilities will evolve as each milestone is implemented and verified.
