// lib/features/news/services/news_chopper_service.dart
import 'package:chopper/chopper.dart';
import '../../../core/config/app_config.dart';
// Pas besoin d'importer les modèles ici si le service ne les connaît pas directement

part 'news_chopper_service.chopper.dart';

@ChopperApi(baseUrl: '/v2')
abstract class NewsChopperService extends ChopperService {
  static NewsChopperService create([ChopperClient? client]) {
    return _$NewsChopperService(client);
  }

  @Get(
    path: '/top-headlines',
    headers: {'Accept': 'application/json'},
  )
  // MODIFIÉ: Le type de retour est maintenant plus générique
  Future<Response<dynamic>> getTopHeadlinesAsDynamic({ // Nom changé pour refléter le type de retour
    @Query('apiKey') String apiKey = AppConfig.newsApiKey,
    @Query('country') String country = 'us',
    @Query('category') String category = 'technology',
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
  });
}

