# 📦 Command line interface

The official Mineral framework command line interface. It generates code for `mineral` 5.3 and later 5.x versions, and needs Dart 3.9.

## Installation

```bash
dart pub global activate mineral_cli
mineral help
```

## Commands

| Command | Result |
| --- | --- |
| `mineral create <name>` | A new project: slim, basic or hexagonal |
| `mineral make:command <name>` | A slash command, declared in code or loaded from a JSON or YAML file |
| `mineral make:event <name>` | An event class |
| `mineral make:provider <name>` | A provider |
| `mineral make:state <name>` | A global state and its contract |

Run the `make` commands from the root of the project.
