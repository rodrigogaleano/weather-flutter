/// A success-or-failure outcome, carried across every layer boundary.
///
/// Repositories return one of these instead of throwing, so a Cubit can switch
/// exhaustively on the outcome and no backend exception ever reaches the UI.
///
/// Unlike the single-parameter shape used in the sibling `todo-flutter`, the
/// failure is typed as [F] rather than as an [Exception]. The layer's own
/// failure vocabulary lives in `domain/` as a plain enum, and a Cubit reads it
/// without a wrapper exception or a downcast.
sealed class Result<T, F> {
  const Result();

  /// The operation succeeded, carrying [value].
  const factory Result.ok(T value) = Ok._;

  /// The operation failed, carrying [failure].
  const factory Result.error(F failure) = Error._;
}

/// The successful branch of a [Result].
final class Ok<T, F> extends Result<T, F> {
  const Ok._(this.value);

  /// The produced value.
  final T value;

  @override
  String toString() => 'Result<$T, $F>.ok($value)';
}

/// The failed branch of a [Result].
final class Error<T, F> extends Result<T, F> {
  const Error._(this.failure);

  /// Why the operation failed.
  final F failure;

  @override
  String toString() => 'Result<$T, $F>.error($failure)';
}
