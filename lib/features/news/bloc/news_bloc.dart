// lib/features/news/bloc/news_bloc.dart
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/article_model.dart';
import '../repositories/news_repository.dart'; // Utiliser l'interface

part 'news_event.dart';
part 'news_state.dart';

const int _newsPageSize = 20;

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final NewsRepository _newsRepository;

  NewsBloc({required NewsRepository newsRepository})
      : _newsRepository = newsRepository,
        super(const NewsState()) {
    on<FetchNewsRequested>(_onFetchNewsRequested);
    on<FetchMoreNewsRequested>(_onFetchMoreNewsRequested,);
  }

  Future<void> _onFetchNewsRequested(
      FetchNewsRequested event,
      Emitter<NewsState> emit,
      ) async {
    // Si c'est un refresh, on ne montre pas le loader global si des articles sont déjà là
    if (!event.isRefresh || state.articles.isEmpty) {
      emit(state.copyWith(
        status: NewsStatus.loading,
        articles: event.isRefresh ? state.articles : [], // Garde les articles si refresh en fond
        currentPage: 0, // Réinitialise la page
        hasReachedMax: false,
        currentCategory: event.category, // Met à jour les paramètres
        currentCountry: event.country,
      ));
    }


    try {
      final newArticles = await _newsRepository.getTopHeadlines(
        country: event.country,
        category: event.category,
        page: 1, // Toujours la première page pour un nouveau fetch/refresh
        pageSize: _newsPageSize,
      );
      emit(state.copyWith(
        status: NewsStatus.success,
        articles: newArticles,
        currentPage: 1,
        hasReachedMax: newArticles.length < _newsPageSize,
        // Les paramètres de catégorie/pays sont déjà mis à jour
      ));
    } catch (e) {
      emit(state.copyWith(status: NewsStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onFetchMoreNewsRequested(
      FetchMoreNewsRequested event,
      Emitter<NewsState> emit,
      ) async {
    if (state.hasReachedMax || state.status == NewsStatus.loadingMore || state.status == NewsStatus.loading) {
      return;
    }

    emit(state.copyWith(status: NewsStatus.loadingMore));
    final nextPage = state.currentPage + 1;

    try {
      final additionalArticles = await _newsRepository.getTopHeadlines(
        country: state.currentCountry, // Utilise les paramètres stockés
        category: state.currentCategory,
        page: nextPage,
        pageSize: _newsPageSize,
      );

      if (additionalArticles.isEmpty) {
        emit(state.copyWith(status: NewsStatus.success, hasReachedMax: true));
      } else {
        emit(state.copyWith(
          status: NewsStatus.success,
          articles: List.of(state.articles)..addAll(additionalArticles),
          currentPage: nextPage,
          hasReachedMax: additionalArticles.length < _newsPageSize,
        ));
      }
    } catch (e) {
      // Gérer l'erreur, peut-être ne pas changer l'état pour que l'utilisateur puisse réessayer
      // ou afficher un message d'erreur temporaire (via un autre état ou une snackbar)
      emit(state.copyWith(status: NewsStatus.success, errorMessage: 'Failed to load more: ${e.toString()}'));
      // TODO: Peut-être afficher une SnackBar ici pour l'erreur de "load more"
    }
  }
}
