# is_outcome_vocabulary

What became of an action, whichever action it is: reading a file, running
a program, a web request, a model call.

- `Outcome<O>` answers one question: did the world change? `Ran` gave an
  output. `NothingRan` means the world is as it was, and says why.
  `StoppedPartway` started and stopped before the end, and is never safe
  to retry as if nothing ran.
- `ProgramMessage<P, O>` carries a driver's answer across a wire, in
  order: any number of `Reported`, each a `P`, while the action is
  underway, then one `Finished` with its `Outcome<O>`. What a report is
  belongs to the action, so each action's own vocabulary defines it.

`encodeX` / `decodeX` carry each as JSON. A decode throws a
`FormatException` naming the field.

It holds types and does nothing, and depends on nothing but `dart:core`.
