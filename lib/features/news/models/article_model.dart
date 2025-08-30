// lib/features/news/models/article_model.dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'article_model.g.dart';

@JsonSerializable()
class ArticleSource extends Equatable {
  final String? id;
  final String name;

  const ArticleSource({this.id, required this.name});

  factory ArticleSource.fromJson(Map<String, dynamic> json) =>
      _$ArticleSourceFromJson(json);

  Map<String, dynamic> toJson() => _$ArticleSourceToJson(this);

  @override
  List<Object?> get props => [id, name];
}

@JsonSerializable(explicitToJson: true)
class Article extends Equatable {
  final ArticleSource? source;
  final String? author;
  final String title;
  final String? description;
  final String url;
  @JsonKey(name: 'urlToImage')
  final String? imageUrl;
  @JsonKey(fromJson: _dateTimeFromString, toJson: _dateTimeToString)
  final DateTime? publishedAt;
  final String? content;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final int? localId;

  const Article({
    this.source,
    this.author,
    required this.title,
    this.description,
    required this.url,
    this.imageUrl,
    this.publishedAt,
    this.content,
    this.localId,
  });

  factory Article.fromJson(Map<String, dynamic> json) =>
      _$ArticleFromJson(json);

  Map<String, dynamic> toJson() => _$ArticleToJson(this);

  static DateTime? _dateTimeFromString(String? dateString) =>
      dateString == null ? null : DateTime.tryParse(dateString);

  static String? _dateTimeToString(DateTime? dateTime) =>
      dateTime?.toIso8601String();

  Article copyWith({
    ArticleSource? source,
    String? author,
    String? title,
    String? description,
    String? url,
    String? imageUrl,
    DateTime? publishedAt,
    String? content,
    int? localId,
  }) {
    return Article(
      source: source ?? this.source,
      author: author ?? this.author,
      title: title ?? this.title,
      description: description ?? this.description,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      content: content ?? this.content,
      localId: localId ?? this.localId,
    );
  }

  @override
  List<Object?> get props => [
    source,
    author,
    title,
    description,
    url,
    imageUrl,
    publishedAt,
    content,
    localId,
  ];
}

@JsonSerializable(genericArgumentFactories: true)
class NewsApiResponse<T> {
  final String status;
  final int totalResults;
  final List<T> articles;

  NewsApiResponse({
    required this.status,
    required this.totalResults,
    required this.articles,
  });

  factory NewsApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) =>
      _$NewsApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$NewsApiResponseToJson(this, toJsonT);
}
