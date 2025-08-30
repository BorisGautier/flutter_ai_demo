import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:chopper/chopper.dart';

// Internationalization (Généré par flutter_intl)
import 'l10n/app_localizations.dart';

// Core Application Components
import 'core/database/app_database.dart'; // Votre classe de base de données Drift
// import 'core/config/app_config.dart'; // AppConfig est utilisé indirectement via les services/repositories

// Feature: Counter
import 'features/counter/repositories/counter_repository.dart';       // Interface du Repository
import 'features/counter/repositories/counter_repository_impl.dart';  // Implémentation du Repository
import 'features/counter/bloc/counter_bloc.dart';                     // BLoC du compteur
import 'features/counter/ui/counter_page.dart';                       // Page UI du compteur

// Feature: News
import 'features/news/services/news_chopper_service.dart';            // Service Chopper pour NewsAPI
import 'features/news/repositories/news_repository.dart';             // Interface du Repository News
import 'features/news/repositories/news_repository_impl.dart';        // Implémentation du Repository News
import 'features/news/bloc/news_bloc.dart';                           // BLoC pour les actualités
// La NewsPage est naviguée depuis CounterPage, donc pas d'import direct ici nécessaire pour `home`.


// Instance globale de GetIt pour l'injection de dépendances (Service Locator)
final GetIt sl = GetIt.instance;

// Fonction asynchrone pour initialiser toutes les dépendances de l'application
Future<void> initializeDependencies() async {
  // --- DATABASE (Drift) ---
  // Enregistre l'instance de la base de données comme un singleton.
  // Elle sera créée une fois et réutilisée.
  sl.registerSingleton<AppDatabase>(AppDatabase());

  // --- CHOPPER CLIENT & NETWORK SERVICES ---
  // Configuration et enregistrement du client Chopper principal.
  // Ce client est configuré avec l'URL de base pour NewsAPI et le convertisseur.
  sl.registerLazySingleton<ChopperClient>(() {
    return ChopperClient(
      baseUrl: Uri.parse('https://newsapi.org'), // URL de base principale pour NewsAPI
      services: [
        // Le service NewsChopperService est "créé" et lié au client ici.
        // GetIt le rendra ensuite disponible via sl<NewsChopperService>().
        NewsChopperService.create(),
      ],
      converter: const JsonConverter(), // Notre convertisseur JSON personnalisé
      errorConverter: const JsonConverter(),   // Convertisseur pour les erreurs JSON de l'API
      // Optionnel: Intercepteurs globaux pour le logging, l'authentification, etc.
      // interceptors: [HttpLoggingInterceptor()],
    );
  });

  // Enregistrement du NewsChopperService spécifique.
  // Il est récupéré depuis le ChopperClient déjà configuré.
  sl.registerLazySingleton<NewsChopperService>(
          () => sl<ChopperClient>().getService<NewsChopperService>());

  // --- REPOSITORIES ---
  // Les repositories abstraient les sources de données (API, base de données locale).

  // Counter Repository: dépend de la base de données locale.
  sl.registerLazySingleton<CounterRepository>(
          () => CounterRepositoryImpl(database: sl<AppDatabase>()));

  // News Repository: dépend du NewsChopperService (pour les données API)
  // et de la base de données (pour la sauvegarde locale).
  sl.registerLazySingleton<NewsRepository>(() => NewsRepositoryImpl(
    newsChopperService: sl<NewsChopperService>(),
    database: sl<AppDatabase>(),
  ));

  // --- BLOCS / CUBITS (Logique métier et gestion d'état) ---
  // Enregistrés comme 'factory' signifie qu'une nouvelle instance est créée
  // chaque fois qu'ils sont demandés via sl<NomDuBloc>().

  // CounterBloc: dépend du CounterRepository.
  sl.registerFactory(() => CounterBloc(counterRepository: sl<CounterRepository>()));

  // NewsBloc: dépend du NewsRepository.
  sl.registerFactory(() => NewsBloc(newsRepository: sl<NewsRepository>()));
}

// Fonction principale de l'application
void main() async {
  // Assurer l'initialisation correcte des bindings Flutter avant toute autre opération.
  // Nécessaire pour path_provider, HydratedBloc, etc.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation du stockage pour HydratedBloc.
  // HydratedBloc a besoin de savoir où sauvegarder/restaurer l'état.
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );

  // Initialiser toutes les dépendances enregistrées avec GetIt.
  await initializeDependencies();

  // Lancer l'application Flutter.
  runApp(const MyApp());
}

// Widget racine de l'application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Fournir le CounterBloc globalement à l'arbre des widgets.
    // Les widgets enfants pourront y accéder via context.read<CounterBloc>() ou BlocBuilder, etc.
    // Le NewsBloc est fourni à la NewsPage spécifiquement lors de la navigation.
    return BlocProvider<CounterBloc>(
      create: (context) => sl<CounterBloc>(), // Récupère une instance de CounterBloc depuis GetIt
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // Optionnel: pour cacher la bannière de debug

        // --- Configuration de la Localisation (Internationalisation) ---
        localizationsDelegates: const [
          AppLocalizations.delegate, // Délégué pour vos chaînes d'application personnalisées
          GlobalMaterialLocalizations.delegate, // Localisations pour les widgets Material
          GlobalWidgetsLocalizations.delegate,  // Localisations pour la direction du texte, etc.
          GlobalCupertinoLocalizations.delegate,// Localisations pour les widgets Cupertino
        ],
        supportedLocales: const [
          Locale('en', ''), // Anglais (sans code de pays spécifié)
          Locale('fr', ''), // Français (sans code de pays spécifié)
          // Ajoutez d'autres langues supportées ici
        ],
        // Optionnel: Définir une langue par défaut si la locale de l'appareil n'est pas dans supportedLocales.
        // locale: Locale('en'),

        // Utiliser la localisation pour le titre de l'application (visible dans la barre des tâches de l'OS).
        // AppLocalizations.of(context) peut être null avant l'initialisation complète,
        // donc on vérifie et on fournit un titre par défaut si nécessaire.
        onGenerateTitle: (BuildContext context) {
          final l10n = AppLocalizations.of(context);
          return l10n?.appTitle ?? 'Flutter News App'; // Le titre localisé ou un fallback
        },

        // --- Thème de l'application ---
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true, // Active le thème Material 3
          // Vous pouvez personnaliser d'autres aspects du thème ici:
          // appBarTheme: AppBarTheme( ... ),
          // textTheme: TextTheme( ... ),
        ),

        // La page d'accueil de l'application.
        home: const CounterPage(),
      ),
    );
  }
}
