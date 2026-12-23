/// Outcome of an operation whose failures are expected and recoverable.
sealed class Result<T> {
  const new();

  /// The value, or null when this is a failure.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final failure) => Err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const new(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const new(this.failure);
  final Failure failure;
}

/// Every expected failure in the app. Presentation maps these to messages.
sealed class Failure {
  const new();
}

final class LocationPermissionDenied extends Failure {
  const new({required this.permanently});
  final bool permanently;
}

final class LocationServiceDisabled extends Failure {
  const new();
}

final class LocationUnavailable extends Failure {
  const new();
}

final class InvalidCoordinates extends Failure {
  const new();
}

final class PrayerTimesUnavailable extends Failure {
  const new();
}

final class HijriDateOutOfRange extends Failure {
  const new();
}

final class InvalidSettingsFile extends Failure {
  const new();
}
