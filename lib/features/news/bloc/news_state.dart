// lib/features/news/bloc/news_state.dart
part of 'news_bloc.dart';

enum NewsStatus { initial, loading, loadingMore, success, failure }

class NewsState extends Equatable {
  final NewsStatus status;
  final List<Article> articles;
  final String? errorMessage;
  final bool hasReachedMax;
  final int currentPage;
  // Pour stocker les paramètres de la dernière requête réussie (utile pour FetchMore)
  final String currentCategory;
  final String currentCountry;


  const NewsState({
    this.status = NewsStatus.initial,
    this.articles = const <Article>[],
    this.errorMessage,
    this.hasReachedMax = false,
    this.currentPage = 0, // Commence à 0, la première page sera 1
    this.currentCategory = 'technology',
    this.currentCountry = 'us',
  });

  NewsState copyWith({
    NewsStatus? status,
    List<Article>? articles,
    String? errorMessage,
    bool? hasReachedMax,
    int? currentPage,
    String? currentCategory,
    String? currentCountry,
  }) {
    return NewsState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      errorMessage: errorMessage ?? this.errorMessage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      currentCategory: currentCategory ?? this.currentCategory,
      currentCountry: currentCountry ?? this.currentCountry,
    );
  }

  @override
  List<Object?> get props => [
    status,
    articles,
    errorMessage,
    hasReachedMax,
    currentPage,
    currentCategory,
    currentCountry,
  ];
}