/// What an action gives back: [Progress] while it is underway, then one
/// [Outcome] (it ran, nothing ran, or it stopped partway), and the
/// [ProgramMessage] that carries both across a wire, with their JSON.
library;

import 'src/outcome.dart';
import 'src/program_message.dart';
import 'src/progress.dart';

export 'src/outcome.dart';
export 'src/program_message.dart';
export 'src/progress.dart';
export 'src/wire.dart';
