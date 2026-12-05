class RefreshService {
  Stream<int> refreshStream({
    Duration interval = const Duration(minutes: 5),
  }) {
    return Stream<int>.periodic(
      interval,
      (count) => count,
    );
  }
}