// lib/core/database/app_database.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import '../../features/news/models/article_model.dart' as news_model;

part 'app_database.g.dart';

// --- Table Counter (peut exister dans votre projet) ---
@DataClassName('CounterEntry')
class CounterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get value => integer()();
  DateTimeColumn get timestamp => dateTime()();
}

// --- NOUVELLE Table pour les Articles News ---
@DataClassName('ArticleDbo')
class ArticleEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get url => text().unique()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get sourceName => text()();
  TextColumn get author => text().nullable()();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  TextColumn get content => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();
}

@DriftDatabase(tables: [CounterEntries, ArticleEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.test(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 2; // Incrémentez si votre version précédente était 1

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(articleEntries);
        }
        // Ajoutez d'autres logiques de migration si nécessaire pour des versions futures
      },
    );
  }

  // --- Opérations Counter ---
  Future<List<CounterEntry>> getAllCounterEntries() => select(counterEntries).get();
  Future<CounterEntry?> getLatestCounterEntry() {
    return (select(counterEntries)
      ..orderBy([(t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)])
      ..limit(1))
        .getSingleOrNull();
  }
  Future<int> addCounterEntry(CounterEntriesCompanion entry) =>
      into(counterEntries).insert(entry);

  // --- Opérations pour Articles News ---
  Future<List<ArticleDbo>> getSavedArticles({int limit = 20, int offset = 0}) {
    return (select(articleEntries)
      ..orderBy([
            (t) => OrderingTerm(expression: t.publishedAt, mode: OrderingMode.desc)
      ])
      ..limit(limit, offset: offset))
        .get();
  }

  Future<void> insertArticles(List<news_model.Article> articles) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
          articleEntries,
          articles.map((article) => articleToCompanion(article)).toList());
    });
  }

  Future<void> clearAllArticles() => delete(articleEntries).go();

  ArticleEntriesCompanion articleToCompanion(news_model.Article article) {
    return ArticleEntriesCompanion.insert(
      title: article.title,
      description: Value(article.description),
      url: article.url,
      imageUrl: Value(article.imageUrl),
      sourceName: article.source?.name ?? 'Unknown',
      author: Value(article.author),
      publishedAt: Value(article.publishedAt),
      content: Value(article.content),
      fetchedAt: DateTime.now(),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_news_db.sqlite')); // Nom de BD mis à jour ou gardez le vôtre
    // Configuration pour sqlite3_flutter_libs (généralement ok par défaut)
    // if (Platform.isAndroid || Platform.isIOS) { }
    return NativeDatabase.createInBackground(file);
  });
}
