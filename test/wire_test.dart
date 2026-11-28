import 'package:is_outcome_vocabulary/is_outcome_vocabulary.dart';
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

  group('ProgramMessage', () {
    test('a report is this JSON, its progress as the caller encodes it', () {
      expect(
        encodeProgramMessage<String, String>(
          const Reported('hi\n'),
          _encodeText,
          _encodeText,
        ),
        {'kind': 'reported', 'progress': 'hi\n'},
      );
    });

    test('round-trips Reported', () {
      final decoded = decodeProgramMessage<String, String>(
        encodeProgramMessage<String, String>(
          const Reported('hi\n'),
          _encodeText,
          _encodeText,
        ),
        _decodeText,
        _decodeText,
      );
      expect((decoded as Reported<String, String>).progress, 'hi\n');
    });

    test('round-trips Finished', () {
      final decoded = decodeProgramMessage<String, String>(
        encodeProgramMessage<String, String>(
          const Finished(Ran('ok')),
          _encodeText,
          _encodeText,
        ),
        _decodeText,
        _decodeText,
      );
      final finished = decoded as Finished<String, String>;
      expect((finished.outcome as Ran<String>).output, 'ok');
    });

    test('names the field when the progress is bad', () {
      expect(
        () => decodeProgramMessage<String, String>(
          {'kind': 'reported', 'progress': 3},
          _decodeText,
          _decodeText,
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('programMessage.progress'),
          ),
        ),
      );
    });

    test('refuses an unknown kind', () {
      expect(
        () => decodeProgramMessage<String, String>(
          {'kind': 'paused'},
          _decodeText,
          _decodeText,
        ),
        throwsFormatException,
      );
    });
  });
}
