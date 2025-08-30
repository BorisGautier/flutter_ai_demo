// lib/features/counter/ui/counter_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../l10n/app_localizations.dart';
import '../../news/ui/news_page.dart';
import '../../news/bloc/news_bloc.dart';
import '../../../main.dart'; // Pour `sl` (GetIt)
import '../bloc/counter_bloc.dart';

const int marvelNavigationThreshold = 10; // Gardez le nom si vous le souhaitez

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<CounterBloc, CounterState>(
      listener: (context, state) {
        // Le nom du flag dans CounterState est 'navigateToMarvelPage', mais il mène à la page News
        if (state.navigateToMarvelPage) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: sl<NewsBloc>()..add(const FetchNewsRequested()), // Récupère NewsBloc de GetIt et lance le fetch initial
                child: const NewsPage(),
              ),
            ),
          ).then((_) {
            // Une fois revenu de la page News, on informe le CounterBloc
            context.read<CounterBloc>().add(CounterNavigationDone());
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle), // Ce titre vient des localisations globales
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: Center(
          child: BlocBuilder<CounterBloc, CounterState>(
            builder: (context, state) {
              if (state.status == CounterStatus.initial || state.status == CounterStatus.loading) {
                return const CircularProgressIndicator(); // Simplifié pour l'exemple
              }
              if (state.status == CounterStatus.failure) {
                return Text('Error: ${state.errorMessage ?? 'Unknown error'}');
              }
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(l10n.counterText), // Texte localisé
                  Text(
                    '${state.count}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: state.count >= marvelNavigationThreshold - 2 && state.count < marvelNavigationThreshold
                          ? Colors.orangeAccent
                          : (state.count >= marvelNavigationThreshold ? Theme.of(context).primaryColor : null),
                      fontSize: state.count == marvelNavigationThreshold -1 ? 40 : null,
                    ),
                  ),
                  if (state.count >= marvelNavigationThreshold)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Navigating to News Page soon!", // Mettez à jour ce message si nécessaire
                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                      ),
                    )
                ],
              );
            },
          ),
        ),
        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton(
              onPressed: () {
                context.read<CounterBloc>().add(CounterIncremented());
              },
              tooltip: l10n.increment, // Tooltip localisé
              heroTag: 'increment_fab', // Assurez des heroTags uniques
              child: const Icon(Icons.add),
            ),
            const SizedBox(height: 10),
            FloatingActionButton(
              onPressed: () {
                context.read<CounterBloc>().add(CounterDecremented());
              },
              tooltip: l10n.decrement, // Tooltip localisé
              heroTag: 'decrement_fab',
              backgroundColor: Colors.redAccent,
              child: const Icon(Icons.remove),
            ),
          ],
        ),
      ),
    );
  }
}
