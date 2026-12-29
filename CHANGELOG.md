## 2.0.2

- Upgrade `commander_ui` to 3.0: the questions have a new look, and Ctrl+C leaves without an error
- Show a message instead of a stack trace when a question is asked without a terminal
- Add an example

## 2.0.1

- Show `Declaration` and `Definition` in `make:command` instead of the names of the enum values

## 2.0.0

First stable release for Mineral 5. It needs Dart 3.9 and generates code for `mineral` 5.3 and later 5.x versions.

- Support `mineral` 5.3: projects, commands, events, providers and states compile with it
- Exclude `.env` from Git in new projects. In a project created by a `2.0.0-dev` version, add `.env` to `.gitignore`: it holds the token of the bot
- Stop `create` when the directory is not empty, and the `make` commands when the file exists
- Use the non privileged intents by default in new projects
- Set up `hmr` 2 when HMR is enabled
- Load command definitions from JSON files, and from the `commands` directory
- Give each command group its name and its description
- Name the events `on_<event>` by default

## 2.0.0-dev.7
- Add `SubCommand` serialization
- Prevent errors when no command definition was found
- Modify environment variables names

## 2.0.0-dev.6
- Upgrade `core` dependency to `4.0.0-dev.9`

## 2.0.0-dev.5
- Upgrade `core` dependency to `4.0.0-dev.7`

## 2.0.0-dev.4
- Upgrade `commander_ui` dependency version
- Prevent non-existing directory when you should select one
- Migrate preset to new architecture folder structure
- Implement hexagonal architecture preset
- Implement `make:provider` command
- Implement `make:state` command

## 2.0.0-dev.3
- Change `mineral_cli` wording to `main` in presets
- Prevent fatal error when `mineral.commands` is empty in `pubspec.yaml`

## 2.0.0-dev.2
- Rework the whole library with newer [`commander_ui`](https://pub.dev/packages/commander_ui)

## 2.0.0-dev.1

- Rework `mineral_cli` to use the new Mineral API.

## 1.1.2
- Fix bad name parameter

## 1.1.1
- Remove console export

## 1.1.0
- Write readme

## 1.0.0
- Initial version.
