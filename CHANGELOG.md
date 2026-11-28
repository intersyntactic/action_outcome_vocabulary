# Changelog

## 0.1.0

- `Outcome` (`Ran`, `NothingRan`, `StoppedPartway`), with
  `encodeOutcome` / `decodeOutcome`, moved unchanged from `is_effects`
  0.20.0. Its JSON is the same, so anything recorded still reads back.
- `ProgramMessage` (`Reported`, `Finished`), moved from `is_effects` and
  now generic over what is reported as well as the outcome:
  `ProgramMessage<P, O>`. Each action's own vocabulary names its report,
  such as a program's `Printed` line or a model's `ReplyArriving` piece, so
  a driver can only report the kind its action has. `encodeProgramMessage`
  / `decodeProgramMessage` take the report's codec too. The JSON is the
  same as long as each report keeps its own `kind`.
