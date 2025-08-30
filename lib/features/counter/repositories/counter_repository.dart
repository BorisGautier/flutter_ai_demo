abstract class CounterRepository {
  Future<int?> getLatestCounterValue();
  Future<void> saveCounterValue(int value);
}