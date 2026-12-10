class RefreshService {
  Stream<int> refreshStream({Duration interval = const Duration(minutes: 1)}) {
    return Stream<int>.periodic(interval, (count) => count);
  }
}
