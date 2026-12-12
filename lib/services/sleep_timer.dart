/// Minutes left before a sleep deadline, rounded up, or null when the
/// deadline is unset or already passed.
int? remainingSleepMinutes(DateTime? deadline, DateTime now) {
  if (deadline == null) {
    return null;
  }
  final left = deadline.difference(now);
  if (left <= Duration.zero) {
    return null;
  }
  return (left.inSeconds / 60).ceil();
}

/// True when the gentle fade should already be running, meaning the deadline
/// is closer than the fade length.
bool shouldStartFade(
  DateTime? deadline,
  DateTime now, {
  Duration fade = const Duration(seconds: 10),
}) {
  if (deadline == null) {
    return false;
  }
  final left = deadline.difference(now);
  return left > Duration.zero && left <= fade;
}
