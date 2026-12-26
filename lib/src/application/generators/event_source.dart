import 'package:code_builder/code_builder.dart';
import 'package:mineral/events.dart' as events;
import 'package:mineral_cli/src/application/generators/source.dart';
import 'package:recase/recase.dart';

/// Handlers whose signature differs from `Event.parameters` in mineral 5.3.0.
const _signatures = <events.Event, List<(String, String)>>{
  events.Event.inviteDelete: [('String', 'code'), ('Channel?', 'channel')],
  events.Event.guildAuditLog: [('AuditLog', 'audit')],
  events.Event.guildUpdate: [('Guild?', 'before'), ('Guild', 'after')],
  events.Event.guildDelete: [('Guild?', 'guild')],
  events.Event.guildChannelUpdate: [
    ('GuildChannel?', 'before'),
    ('GuildChannel', 'after'),
  ],
  events.Event.guildChannelDelete: [('GuildChannel?', 'channel')],
  events.Event.guildChannelPinsUpdate: [
    ('Guild', 'guild'),
    ('GuildChannel', 'channel'),
  ],
  events.Event.guildWebhooksUpdate: [
    ('Guild', 'guild'),
    ('GuildChannel?', 'channel'),
  ],
  events.Event.guildMemberAdd: [('Member', 'member'), ('Guild', 'guild')],
  events.Event.guildMemberRemove: [('User?', 'user'), ('Guild', 'guild')],
  events.Event.guildBanAdd: [('User', 'user'), ('Guild', 'guild')],
  events.Event.guildBanRemove: [('User', 'user'), ('Guild', 'guild')],
  events.Event.guildPresenceUpdate: [
    ('Member', 'member'),
    ('Presence', 'presence'),
  ],
  events.Event.guildRoleUpdate: [
    ('Guild', 'guild'),
    ('Role?', 'before'),
    ('Role', 'after'),
  ],
  events.Event.guildRoleDelete: [('Guild', 'guild'), ('Role?', 'role')],
  events.Event.guildModalSubmit: [
    ('GuildModalContext', 'ctx'),
    ('Map<String, dynamic>', 'data'),
  ],
  events.Event.guildThreadUpdate: [
    ('Guild', 'guild'),
    ('ThreadChannel?', 'before'),
    ('ThreadChannel', 'after'),
  ],
  events.Event.guildThreadDelete: [
    ('ThreadChannel?', 'thread'),
    ('Guild', 'guild'),
  ],
  events.Event.guildMemberChunk: [
    ('Guild', 'guild'),
    ('List<Member>', 'members'),
  ],
  events.Event.guildPollVoteAdd: [
    ('PollAnswerVote<Message>', 'answer'),
    ('User', 'user'),
  ],
  events.Event.guildPollVoteRemove: [
    ('PollAnswerVote<Message>', 'answer'),
    ('User', 'user'),
  ],
  events.Event.privateChannelUpdate: [
    ('PrivateChannel?', 'before'),
    ('PrivateChannel', 'after'),
  ],
  events.Event.privatePollVoteAdd: [
    ('PollAnswerVote<Message>', 'answer'),
    ('User', 'user'),
  ],
  events.Event.privatePollVoteRemove: [
    ('PollAnswerVote<Message>', 'answer'),
    ('User', 'user'),
  ],
  events.Event.privateModalSubmit: [
    ('PrivateModalContext', 'ctx'),
    ('Map<String, dynamic>', 'data'),
  ],
  events.Event.voiceStateUpdate: [('VoiceState', 'state')],
  events.Event.voiceMove: [('VoiceState?', 'before'), ('VoiceState', 'after')],
};

/// The name of the class to extend, without type arguments.
String eventClassName(events.Event event) =>
    event.value.toString().split('<').first;

/// `on_guild_member_add` for `GuildMemberAddEvent`. The prefix keeps the class
/// from having the name of an entity, such as `Typing`.
String defaultEventFilename(events.Event event) =>
    'on_${eventClassName(event).replaceAll('Event', '').snakeCase}';

List<(String, String)> eventParameters(events.Event event) =>
    _signatures[event] ??
    [
      for (final parameter in event.parameters)
        (parameter.first, parameter.last),
    ];

String buildEventSource({
  required events.Event event,
  required String className,
}) {
  final typeArgument = switch (event) {
    events.Event.guildModalSubmit ||
    events.Event.privateModalSubmit => '<Map<String, dynamic>>',
    _ => '',
  };

  return renderSource([
    importOf('package:mineral/api.dart'),
    importOf('package:mineral/events.dart'),
    Class(
      (clazz) => clazz
        ..name = className
        ..modifier = ClassModifier.final$
        ..extend = refer('${eventClassName(event)}$typeArgument')
        ..methods.add(
          Method(
            (method) => method
              ..name = 'handle'
              ..modifier = MethodModifier.async
              ..annotations.add(refer('override'))
              ..returns = refer('Future<void>')
              ..requiredParameters.addAll([
                for (final (type, name) in eventParameters(event))
                  parameterOf(type, name),
              ])
              ..body = const Code('// Your code here\n'),
          ),
        ),
    ),
  ]);
}
