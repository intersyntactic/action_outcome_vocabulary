/// What became of an action: [Outcome] (it ran, nothing ran, or it stopped
/// partway), and the [ProgramMessage] that carries a driver's reports and
/// then its outcome across a wire, with their JSON.
library;

import 'src/outcome.dart';
import 'src/program_message.dart';

export 'src/outcome.dart';
export 'src/program_message.dart';
export 'src/wire.dart';
