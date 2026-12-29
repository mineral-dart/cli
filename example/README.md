# Example

Create a bot, then add a command and an event to it:

```bash
dart pub global activate mineral_cli

mineral create my_bot
cd my_bot

mineral make:command ping_command
mineral make:event on_guild_message
```

`create` asks for the token of the bot, the log level and the preset. Each `make` command writes one file in `lib`, then prints the line that registers it. For `ping_command`:

```dart
client.register(PingCommand.new);
```

Start the bot:

```bash
dart run bin/main.dart
```
