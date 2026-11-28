# is_action_outcome_vocabulary

What an action gives back, whichever action it is: reading a file, running
a program, a web request, a model call.

- `Outcome<O>` answers one question, did the world change? `Ran` gave an
  output. `NothingRan` means the world is as it was, with the reason why.
  `StoppedPartway` started and stopped before the end, and is never safe to
  retry as if nothing ran.
- `Progress` is what a driver reports while the action is underway: a
  program's `Printed` line, or a piece of a model reply as it arrives
  (`ReplyArriving`). A driver is handed a `Report` to send it to.
- `ProgramMessage<O>` carries both across a wire, in order: any number of
  `Reported`, then one `Finished`.

`encodeX` / `decodeX` carry each as JSON. A decode throws a
`FormatException` naming the field.

It holds types and does nothing, and depends on nothing but `dart:core`.
