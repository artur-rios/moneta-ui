/// What became of a cancellation, or of undoing one (UC-29).
sealed class CancellationOutcome {
  const CancellationOutcome();
}

/// Step 2: the subscription gives access until [endsAt], then ends.
class CancelScheduled extends CancellationOutcome {
  const CancelScheduled(this.endsAt);

  final DateTime endsAt;
}

/// Step 3: the subscription is canceled now.
class CanceledNow extends CancellationOutcome {
  const CanceledNow();
}

/// Step 5: the subscription renews as before.
class CancellationUndone extends CancellationOutcome {
  const CancellationUndone();
}

/// The API refused, and nothing changed.
class CancellationRefused extends CancellationOutcome {
  const CancellationRefused(this.problem);

  final CancellationProblem problem;
}

/// The API could not be reached, or answered something unexpected.
class CancellationUnavailable extends CancellationOutcome {
  const CancellationUnavailable();
}

enum CancellationProblem {
  /// AF-01: the subscription is already canceled.
  alreadyCanceled,

  /// AF-02: there is no cancellation to undo, or its period ended.
  nothingToUndo,

  /// A payment of the subscription is being confirmed.
  settling,
}
