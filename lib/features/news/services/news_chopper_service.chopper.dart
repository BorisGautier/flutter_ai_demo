// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'news_chopper_service.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$NewsChopperService extends NewsChopperService {
  _$NewsChopperService([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = NewsChopperService;

  @override
  Future<Response<dynamic>> getTopHeadlinesAsDynamic({
    String apiKey = AppConfig.newsApiKey,
    String country = 'us',
    String category = 'technology',
    int page = 1,
    int pageSize = 20,
  }) {
    final Uri $url = Uri.parse('/v2/top-headlines');
    final Map<String, dynamic> $params = <String, dynamic>{
      'apiKey': apiKey,
      'country': country,
      'category': category,
      'page': page,
      'pageSize': pageSize,
    };
    final Map<String, String> $headers = {'Accept': 'application/json'};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
      headers: $headers,
    );
    return client.send<dynamic, dynamic>($request);
  }
}
