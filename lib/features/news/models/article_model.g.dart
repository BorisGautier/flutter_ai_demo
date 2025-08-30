// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArticleSource _$ArticleSourceFromJson(Map<String, dynamic> json) =>
    ArticleSource(id: json['id'] as String?, name: json['name'] as String);

Map<String, dynamic> _$ArticleSourceToJson(ArticleSource instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

Article _$ArticleFromJson(Map<String, dynamic> json) => Article(
  source: json['source'] == null
      ? null
      : ArticleSource.fromJson(json['source'] as Map<String, dynamic>),
  author: json['author'] as String?,
  title: json['title'] as String,
  description: json['description'] as String?,
  url: json['url'] as String,
  imageUrl: json['urlToImage'] as String?,
  publishedAt: Article._dateTimeFromString(json['publishedAt'] as String?),
  content: json['content'] as String?,
);

Map<String, dynamic> _$ArticleToJson(Article instance) => <String, dynamic>{
  'source': instance.source?.toJson(),
  'author': instance.author,
  'title': instance.title,
  'description': instance.description,
  'url': instance.url,
  'urlToImage': instance.imageUrl,
  'publishedAt': Article._dateTimeToString(instance.publishedAt),
  'content': instance.content,
};

NewsApiResponse<T> _$NewsApiResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => NewsApiResponse<T>(
  status: json['status'] as String,
  totalResults: (json['totalResults'] as num).toInt(),
  articles: (json['articles'] as List<dynamic>).map(fromJsonT).toList(),
);

Map<String, dynamic> _$NewsApiResponseToJson<T>(
  NewsApiResponse<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'status': instance.status,
  'totalResults': instance.totalResults,
  'articles': instance.articles.map(toJsonT).toList(),
};
