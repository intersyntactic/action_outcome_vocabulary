import 'outcome.dart';
import 'program_message.dart';
import 'progress.dart';

/// [json] as a `Map<String, Object?>`, or a [FormatException] naming
/// [field].
Map<String, Object?> _object(Object? json, String field) => switch (json) {
  final Map<String, Object?> map => map,
  _ => throw FormatException('$field: not an object'),
};

/// [json] as a [String], or a [FormatException] naming [field].
String _string(Object? json, String field) => switch (json) {
  final String s => s,
  _ => throw FormatException('$field: not a string'),
};

// Outcome<O>

Object? encodeOutcome<O>(
  Outcome<O> outcome,
  Object? Function(O output) encodeOutput,
) => switch (outcome) {
  Ran(:final output) => {'kind': 'ran', 'output': encodeOutput(output)},
  NothingRan(:final why) => {'kind': 'nothingRan', 'why': why},
  StoppedPartway(:final why, :final done) => {
    'kind': 'stoppedPartway',
    'why': why,
    'done': done == null ? null : encodeOutput(done),
  },
};

Outcome<O> decodeOutcome<O>(
  Object? json,
  O Function(Object? json, String field) decodeOutput, [
  String field = 'outcome',
]) {
  final map = _object(json, field);
  // wire-ok: this is the wire; decodeX pairs with encodeX above
  return switch (map['kind']) {
    'ran' => Ran(decodeOutput(map['output'], '$field.output')),
    'nothingRan' => NothingRan(_string(map['why'], '$field.why')),
    'stoppedPartway' => StoppedPartway(
      why: _string(map['why'], '$field.why'),
      done: switch (map['done']) {
        null => null,
        final done => decodeOutput(done, '$field.done'),
      },
    ),
    // Recorded before the split, so it may have been either: it reads as
    // the one never safe to retry, with what it had done unknown.
    'refused' => StoppedPartway(
      why: _string(map['why'], '$field.why'),
      done: null,
    ),
    final other => throw FormatException(
      '$field.kind: not "ran", "nothingRan" or "stoppedPartway" ($other)',
    ),
  };
}

// Progress

Object? encodeProgress(Progress progress) => switch (progress) {
  Printed(:final channel, :final text) => {
    'kind': 'printed',
    'channel': channel.name,
    'text': text,
  },
  ReplyArriving(:final text) => {'kind': 'replyArriving', 'text': text},
};

Progress decodeProgress(Object? json, [String field = 'progress']) {
  final map = _object(json, field);
  // wire-ok: this is the wire; decodeX pairs with encodeX above
  return switch (map['kind']) {
    // wire-ok: this is the wire; decodeX pairs with encodeX above
    'printed' => Printed(switch (map['channel']) {
      'stdout' => Channel.stdout,
      'stderr' => Channel.stderr,
      final other => throw FormatException(
        '$field.channel: not "stdout" or "stderr" ($other)',
      ),
    }, _string(map['text'], '$field.text')),
    'replyArriving' => ReplyArriving(_string(map['text'], '$field.text')),
    final other => throw FormatException(
      '$field.kind: not "printed" or "replyArriving" ($other)',
    ),
  };
}

// ProgramMessage<O>

Object? encodeProgramMessage<O>(
  ProgramMessage<O> message,
  Object? Function(O output) encodeOutput,
) => switch (message) {
  Reported(:final progress) => {
    'kind': 'reported',
    'progress': encodeProgress(progress),
  },
  Finished(:final outcome) => {
    'kind': 'finished',
    'outcome': encodeOutcome(outcome, encodeOutput),
  },
};

ProgramMessage<O> decodeProgramMessage<O>(
  Object? json,
  O Function(Object? json, String field) decodeOutput, [
  String field = 'programMessage',
]) {
  final map = _object(json, field);
  // wire-ok: this is the wire; decodeX pairs with encodeX above
  return switch (map['kind']) {
    'reported' => Reported(decodeProgress(map['progress'], '$field.progress')),
    'finished' => Finished(
      decodeOutcome(map['outcome'], decodeOutput, '$field.outcome'),
    ),
    final other => throw FormatException(
      '$field.kind: not "reported" or "finished" ($other)',
    ),
  };
}
