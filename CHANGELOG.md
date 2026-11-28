# Changelog

## 0.1.0

- `Outcome` (`Ran`, `NothingRan`, `StoppedPartway`), `Progress` (`Printed`,
  `ReplyArriving`, `Channel`), `Report` and `ProgramMessage` (`Reported`,
  `Finished`), with their encode / decode functions, moved unchanged from
  `is_effects` 0.20.0. Their JSON is the same, so anything recorded still
  reads back.
