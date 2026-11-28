import 'outcome.dart';
import 'progress.dart';

/// What a driver sends back about one action it was asked to start: any
/// number of [Reported] while the action is underway, then one [Finished]
/// with an [Outcome] of [O], such as a started program's result or a model
/// call's reply.
///
/// The driver's [Report] carries [Progress] and its return value carries the
/// [Outcome]; across a wire both travel as these, in order.
sealed class ProgramMessage<O> {
  const ProgramMessage();
}

/// The driver reported [progress] while the action was underway.
final class Reported<O> extends ProgramMessage<O> {
  const Reported(this.progress);

  final Progress progress;
}

/// The action is over, with [outcome]; nothing follows it.
final class Finished<O> extends ProgramMessage<O> {
  const Finished(this.outcome);

  final Outcome<O> outcome;
}
