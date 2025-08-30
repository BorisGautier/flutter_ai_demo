// lib/features/news/bloc/news_event.dart
part of 'news_bloc.dart';

abstract class NewsEvent extends Equatable {
  const NewsEvent();

  @override
  List<Object> get props => [];
}

class FetchNewsRequested extends NewsEvent {
  final String country;
  final String category;
  final bool isRefresh; // Pour le pull-to-refresh

  const FetchNewsRequested({
    this.country = 'us',
    this.category = 'technology',
    this.isRefresh = false,
  });

  @override
  List<Object> get props => [country, category, isRefresh];
}

class FetchMoreNewsRequested extends NewsEvent {}
