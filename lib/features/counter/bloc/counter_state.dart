part of 'counter_bloc.dart'; // Assurez-vous que counter_bloc.dart existe et a 'part "counter_state.dart";'

// Énumération pour suivre l'état actuel du chargement/traitement des données du compteur
enum CounterStatus { initial, loading, success, failure }

class CounterState extends Equatable {
  final int count; // La valeur actuelle du compteur
  final CounterStatus status; // L'état actuel du BLoC (chargement, succès, etc.)
  final String? errorMessage; // Un message d'erreur optionnel en cas d'échec
  final bool navigateToMarvelPage; // Flag pour indiquer si la navigation doit se produire
  // Le nom "MarvelPage" est un vestige, mais la logique est pour NewsPage

  const CounterState({
    this.count = 0, // Valeur par défaut du compteur
    this.status = CounterStatus.initial, // État initial par défaut
    this.errorMessage,
    this.navigateToMarvelPage = false, // Par défaut, pas de navigation
  });

  // Méthode copyWith pour créer facilement une nouvelle instance de l'état
  // avec certaines valeurs modifiées, tout en gardant les autres inchangées.
  CounterState copyWith({
    int? count,
    CounterStatus? status,
    String? errorMessage, // Permet de définir ou de supprimer le message d'erreur
    bool? navigateToMarvelPage,
  }) {
    return CounterState(
      count: count ?? this.count,
      status: status ?? this.status,
      // Si errorMessage est explicitement passé comme null, il sera null.
      // Sinon, s'il n'est pas passé, il garde sa valeur actuelle.
      // Si vous voulez une logique où "ne pas passer" signifie "effacer",
      // vous devrez ajuster cela (par exemple, avec un objet sentinel).
      errorMessage: errorMessage ?? this.errorMessage,
      navigateToMarvelPage: navigateToMarvelPage ?? this.navigateToMarvelPage,
    );
  }

  @override
  List<Object?> get props => [count, status, errorMessage, navigateToMarvelPage];

  // --- Méthodes pour HydratedBloc (sérialisation/désérialisation JSON) ---

  // Convertit l'état actuel en une map JSON pour la sauvegarde par HydratedBloc.
  Map<String, dynamic> toJson() {
    // On ne sauvegarde que le 'count'.
    // 'status', 'errorMessage', et 'navigateToMarvelPage' sont considérés comme transitoires
    // et ne devraient pas persister entre les sessions de l'application de cette manière.
    // Le status sera réévalué au prochain chargement, et navigateToMarvelPage est un événement unique.
    return {
      'count': count,
    };
  }

  // Crée une instance de CounterState à partir d'une map JSON récupérée par HydratedBloc.
  // Le paramètre est Map<String, dynamic> (non nullable) car fromJson
  // ne sera appelé par HydratedBloc que si des données sauvegardées existent.
  static CounterState? fromJson(Map<String, dynamic> json) {
    try {
      return CounterState(
        count: json['count'] as int? ?? 0, // Fournir une valeur par défaut si 'count' est null ou absent
        status: CounterStatus.success, // On assume que si on charge depuis la sauvegarde, c'est un "succès" initial
        // Le BLoC peut ensuite déclencher un CounterLoadRequested pour vérifier avec le repo.
        navigateToMarvelPage: false, // Ne jamais restaurer cet état depuis JSON.
      );
    } catch (e) {
      // Si la désérialisation échoue (par exemple, la structure du JSON a changé entre les versions de l'app),
      // retourner null. HydratedBloc utilisera alors l'état initial fourni dans le constructeur du BLoC.
      print('Error deserializing CounterState: $e');
      return null;
    }
  }
}

