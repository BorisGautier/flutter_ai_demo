// lib/features/news/repositories/news_repository_impl.dart
import 'package:chopper/chopper.dart';
import '../../../core/database/app_database.dart';
import '../models/article_model.dart'; // Importez vos modèles ici
import '../services/news_chopper_service.dart';
import 'news_repository.dart'; // L'interface ne change pas nécessairement

class NewsRepositoryImpl implements NewsRepository {
  final NewsChopperService _newsChopperService;
  final AppDatabase _database;

  NewsRepositoryImpl({
    required NewsChopperService newsChopperService,
    required AppDatabase database,
  })  : _newsChopperService = newsChopperService,
        _database = database;

  @override
  Future<List<Article>> getTopHeadlines({
    String country = 'us',
    String category = 'technology',
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      // MODIFIÉ: Appel de la nouvelle méthode du service
      final Response<dynamic> response =
      await _newsChopperService.getTopHeadlinesAsDynamic( // Appel de la méthode renommée
        country: country,
        category: category,
        page: page,
        pageSize: pageSize,
      );

      if (response.isSuccessful && response.body != null) {
        // MODIFIÉ: Désérialisation manuelle ici
        if (response.body is Map<String, dynamic>) {
          final Map<String, dynamic> responseBodyMap = response.body as Map<String, dynamic>;

          // Utiliser la factory NewsApiResponse.fromJson avec le helper pour Article
          final newsApiResponse = NewsApiResponse<Article>.fromJson(
              responseBodyMap,
                  (articleJson) => Article.fromJson(articleJson as Map<String, dynamic>)
          );

          final List<Article> articles = newsApiResponse.articles;

          if (articles.isNotEmpty) {
            await saveArticles(articles);
          }
          return articles;
        } else {
          throw Exception('Unexpected response body type: ${response.body.runtimeType}');
        }
      } else {
        final errorBody = response.error ?? response.body; // L'erreur peut être dans body si statusCode n'est pas 2xx
        String errorMessage = 'Unknown API error';
        if (errorBody is Map<String, dynamic> && errorBody.containsKey('message')) {
          errorMessage = errorBody['message'];
        } else if (errorBody != null) {
          errorMessage = errorBody.toString();
        }
        throw Exception(
            'Failed to load news from API: ${response.statusCode} - $errorMessage');
      }
    } catch (e) {
      throw Exception('Failed to fetch top headlines: ${e.toString()}');
    }
  }

  @override
  Future<void> saveArticles(List<Article> articles) async {
    await _database.insertArticles(articles);
  }

  @override
  Future<List<ArticleDbo>> getSavedArticles({int limit = 20, int offset = 0}) async {
    return _database.getSavedArticles(limit: limit, offset: offset);
  }
}
