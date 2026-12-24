Future<List<T>> runWithConcurrency<T>(List<Future<T> Function()> tasks, {int concurrency = 4}) async {
  final results = List<T?>.filled(tasks.length, null);
  var next = 0;
  Future<void> worker() async {
    while (true) {
      final i = next++;
      if (i >= tasks.length) break;
      results[i] = await tasks[i]();
    }
  }
  await Future.wait(List.generate(concurrency.clamp(1, tasks.length), (_) => worker()));
  return results.cast<T>();
}
