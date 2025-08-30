// lib/features/news/repositories/news_repository.dart
import '../models/article_model.dart';
import '../../../core/database/app_database.dart'; // Pour ArticleDbo

abstract class NewsRepository {
  Future<List<Article>> getTopHeadlines({
    String country = 'us',
    String category = 'technology',
    int page = 1,
    int pageSize = 20,
  });
  Future<List<ArticleDbo>> getSavedArticles({int limit = 20, int offset = 0}); // Pour le chargement hors ligne (non utilisé dans la logique de fetch actuelle)
  Future<void> saveArticles(List<Article> articles);
}
