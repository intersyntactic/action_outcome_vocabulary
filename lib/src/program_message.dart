import 'outcome.dart';

/// What a driver sends back about one action it was asked to start: any
/// number of [Reported] while the action is underway, each a [P] such as a
/// line a program printed, then one [Finished] with an [Outcome] of [O],
/// such as a started program's result or a model call's reply.
///
/// The driver's report function carries each [P] and its return value
/// carries the [Outcome]; across a wire both travel as these, in order.
sealed class ProgramMessage<P, O> {
  const ProgramMessage();
}

/// The driver reported [progress] while the action was underway.
final class Reported<P, O> extends ProgramMessage<P, O> {
  const Reported(this.progress);

  final P progress;
}

/// The action is over, with [outcome]; nothing follows it.
final class Finished<P, O> extends ProgramMessage<P, O> {
  const Finished(this.outcome);

  final Outcome<O> outcome;
}
