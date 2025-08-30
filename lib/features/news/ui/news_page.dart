// lib/features/news/ui/news_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart'; // Pour ouvrir les liens
import '../../../l10n/app_localizations.dart';
import '../bloc/news_bloc.dart';
import '../models/article_model.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Le chargement initial est déclenché par le BlocProvider dans CounterPage
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    if (currentScroll >= (maxScroll * 0.9) && // Seuil pour charger avant la fin
        context.read<NewsBloc>().state.status != NewsStatus.loadingMore &&
        !context.read<NewsBloc>().state.hasReachedMax) {
      context.read<NewsBloc>().add(FetchMoreNewsRequested());
    }
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    context.read<NewsBloc>().add(const FetchNewsRequested(isRefresh: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle), // Pourrait être "Tech News" ou contextuel
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocConsumer<NewsBloc, NewsState>( // BlocConsumer pour gérer les erreurs de "load more"
        listener: (context, state) {
          if (state.status == NewsStatus.success && state.errorMessage != null && state.articles.isNotEmpty) {
            // Gère les erreurs survenues pendant "loadingMore" sans perturber la liste
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!), backgroundColor: Colors.amber[700]),
            );
          }
        },
        builder: (context, state) {
          if (state.status == NewsStatus.loading && state.articles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == NewsStatus.failure && state.articles.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 50),
                    const SizedBox(height: 10),
                    Text('Failed to load news: ${state.errorMessage ?? "Unknown error"}',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<NewsBloc>().add(const FetchNewsRequested()),
                      child: const Text('Try Again'),
                    )
                  ],
                ),
              ),
            );
          }
          if (state.articles.isEmpty && state.status != NewsStatus.loading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No news articles found.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => context.read<NewsBloc>().add(const FetchNewsRequested()),
                    child: const Text('Reload News'),
                  )
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: state.hasReachedMax
                  ? state.articles.length
                  : state.articles.length + 1,
              itemBuilder: (context, index) {
                if (index >= state.articles.length) {
                  return state.status == NewsStatus.loadingMore
                      ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ))
                      : const SizedBox.shrink();
                }

                final Article article = state.articles[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: InkWell( // Pour l'effet de ripple sur onTap
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      if (article.url.isNotEmpty) {
                        _launchUrl(article.url);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (article.imageUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6.0),
                              child: Image.network(
                                article.imageUrl!,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 180,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                ),
                              ),
                            ),
                          if (article.imageUrl != null) const SizedBox(height: 10),
                          Text(
                            article.title,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          if (article.description != null && article.description!.isNotEmpty) ...[
                            Text(
                              article.description!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  article.source?.name ?? 'Unknown Source',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).primaryColor),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (article.publishedAt != null)
                                Text(
                                  // Format date (e.g., using intl package)
                                  '${article.publishedAt!.day}/${article.publishedAt!.month}/${article.publishedAt!.year}',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey[600]),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
