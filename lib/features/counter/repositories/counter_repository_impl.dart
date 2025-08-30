import '../../../core/database/app_database.dart';
import 'counter_repository.dart';

class CounterRepositoryImpl implements CounterRepository {
  final AppDatabase _database;

  CounterRepositoryImpl({required AppDatabase database}) : _database = database;

  @override
  Future<int?> getLatestCounterValue() async {
    final latestEntry = await _database.getLatestCounterEntry();
    return latestEntry?.value;
  }

  @override
  Future<void> saveCounterValue(int value) async {
    // On insère une nouvelle entrée à chaque sauvegarde pour l'historique
    await _database.addCounterEntry(
      CounterEntriesCompanion.insert(
        value: value,
        timestamp: DateTime.now(),
      ),
    );
  }
}