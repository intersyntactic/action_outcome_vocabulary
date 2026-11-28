import 'package:is_action_outcome_vocabulary/is_action_outcome_vocabulary.dart';
import 'package:test/test.dart';

Object? _encodeText(String output) => output;

String _decodeText(Object? json, String field) => switch (json) {
  final String s => s,
  _ => throw FormatException('$field: not a string'),
};

void main() {
  group('Outcome', () {
    test('round-trips Ran', () {
      final decoded = decodeOutcome<String>(
        encodeOutcome(const Ran('done'), _encodeText),
        _decodeText,
      );
      expect((decoded as Ran<String>).output, 'done');
    });

    test('round-trips NothingRan', () {
      final decoded = decodeOutcome<String>(
        encodeOutcome<String>(const NothingRan('denied'), _encodeText),
        _decodeText,
      );
      expect((decoded as NothingRan).why, 'denied');
    });

    test('round-trips StoppedPartway with what it had done, typed', () {
      final decoded = decodeOutcome<String>(
        encodeOutcome(
          const StoppedPartway<String>(why: 'connection reset', done: 'half'),
          _encodeText,
        ),
        _decodeText,
      );
      final stopped = decoded as StoppedPartway<String>;
      expect(stopped.why, 'connection reset');
      expect(stopped.done, 'half');
    });

    test('round-trips StoppedPartway with what it had done unknown', () {
      final decoded = decodeOutcome<String>(
        encodeOutcome(
          const StoppedPartway<String>(why: 'crashed', done: null),
          _encodeText,
        ),
        _decodeText,
      );
      expect((decoded as StoppedPartway<String>).done, isNull);
    });

    test('reads an old "refused" as StoppedPartway, never NothingRan', () {
      final decoded = decodeOutcome<String>({
        'kind': 'refused',
        'why': 'denied',
      }, _decodeText);
      final stopped = decoded as StoppedPartway<String>;
      expect(stopped.why, 'denied');
      expect(stopped.done, isNull);
    });

    test('refuses an unknown kind', () {
      expect(
        () => decodeOutcome<String>({'kind': 'skipped'}, _decodeText),
        throwsFormatException,
      );
    });
  });

  group('Progress', () {
    test('round-trips Printed', () {
      final decoded = decodeProgress(
        encodeProgress(const Printed(Channel.stderr, 'oops')),
      ) as Printed;
      expect(decoded.channel, Channel.stderr);
      expect(decoded.text, 'oops');
    });

    test('round-trips ReplyArriving', () {
      final decoded = decodeProgress(
        encodeProgress(const ReplyArriving('hi')),
      ) as ReplyArriving;
      expect(decoded.text, 'hi');
    });

    test('refuses an unknown channel', () {
      expect(
        () => decodeProgress({
          'kind': 'printed',
          'channel': 'stdlog',
          'text': '',
        }),
        throwsFormatException,
      );
    });

    test('refuses an unknown kind, naming it', () {
      expect(
        () => decodeProgress({'kind': 'spoken', 'text': ''}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('progress.kind'),
          ),
        ),
      );
    });
  });

  group('ProgramMessage', () {
    test('a printed line is this JSON', () {
      expect(
        encodeProgramMessage<String>(
          const Reported(Printed(Channel.stdout, 'hi\n')),
          _encodeText,
        ),
        {
          'kind': 'reported',
          'progress': {'kind': 'printed', 'channel': 'stdout', 'text': 'hi\n'},
        },
      );
    });

    test('round-trips Finished', () {
      final decoded = decodeProgramMessage<String>(
        encodeProgramMessage<String>(const Finished(Ran('ok')), _encodeText),
        _decodeText,
      );
      final finished = decoded as Finished<String>;
      expect((finished.outcome as Ran<String>).output, 'ok');
    });

    test('refuses an unknown kind', () {
      expect(
        () => decodeProgramMessage<String>({'kind': 'paused'}, _decodeText),
        throwsFormatException,
      );
    });
  });
}
