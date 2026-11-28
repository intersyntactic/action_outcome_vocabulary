/// What a driver reports while an action is underway, before its outcome.
sealed class Progress {
  const Progress();
}

/// A started program printed [text] on [channel].
final class Printed extends Progress {
  const Printed(this.channel, this.text);

  final Channel channel;
  final String text;
}

enum Channel { stdout, stderr }

/// A piece of the model's reply as it arrives. Never recorded: only the
/// whole reply, once the call is over, is kept.
final class ReplyArriving extends Progress {
  const ReplyArriving(this.text);

  final String text;
}

/// Where a driver reports [Progress] for the action it is carrying out.
typedef Report = void Function(Progress progress);
