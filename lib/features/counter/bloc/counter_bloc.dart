import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../repositories/counter_repository.dart'; // Assurez-vous que ce chemin est correct

part 'counter_event.dart'; // Fait référence à counter_event.dart
part 'counter_state.dart'; // Fait référence à counter_state.dart

// Le seuil auquel la navigation vers la page des actualités sera déclenchée.
const int newsNavigationThreshold = 10;

class CounterBloc extends HydratedBloc<CounterEvent, CounterState> {
  final CounterRepository _counterRepository;

  CounterBloc({required CounterRepository counterRepository})
      : _counterRepository = counterRepository,
        super(const CounterState()) { // L'état initial est défini par CounterState() par défaut

    // Enregistrement des gestionnaires d'événements
    on<CounterLoadRequested>(_onCounterLoadRequested);
    on<CounterIncremented>(_onCounterIncremented);
    on<CounterDecremented>(_onCounterDecremented);
    on<CounterNavigationDone>(_onCounterNavigationDone);

    // Logique initiale:
    // Si l'état actuel est 'initial' (ce qui signifie que HydratedBloc n'a rien restauré
    // ou que les données restaurées ont conduit à un état initial via fromJson),
    // alors on déclenche un chargement depuis le repository.
    if (state.status == CounterStatus.initial && state.count == 0) { // Précision sur state.count == 0
      add(CounterLoadRequested());
    }
  }

  // Gestionnaire pour l'événement de chargement initial du compteur
  Future<void> _onCounterLoadRequested(
      CounterLoadRequested event,
      Emitter<CounterState> emit,
      ) async {
    // Si l'état n'est plus 'initial' ou 'loading', cela pourrait signifier que HydratedBloc
    // a déjà restauré un état valide ou qu'un autre processus est en cours.
    // Cette vérification évite des chargements multiples inutiles.
    if (state.status != CounterStatus.initial && state.status != CounterStatus.loading) {
      // Si l'état est déjà 'success' mais que le count est 0 (ce qui peut arriver si
      // fromJson retourne un état 'success' avec count 0 et qu'aucune sauvegarde n'existait),
      // on permet quand même le chargement.
      if (!(state.status == CounterStatus.success && state.count == 0)) {
        return;
      }
    }

    emit(state.copyWith(status: CounterStatus.loading));
    try {
      final latestValue = await _counterRepository.getLatestCounterValue();
      // Si HydratedBloc a restauré une valeur (state.count != 0), nous la priorisons.
      // Sinon, nous utilisons la valeur du repository.
      emit(state.copyWith(
        count: state.count != 0 && state.status != CounterStatus.initial ? state.count : (latestValue ?? 0),
        status: CounterStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(status: CounterStatus.failure, errorMessage: e.toString()));
    }
  }

  // Gestionnaire pour l'événement d'incrémentation
  Future<void> _onCounterIncremented(
      CounterIncremented event,
      Emitter<CounterState> emit,
      ) async {
    final newCount = state.count + 1;

    // Sauvegarder immédiatement la nouvelle valeur via le repository
    try {
      await _counterRepository.saveCounterValue(newCount);
    } catch (e) {
      // Gérer l'échec de la sauvegarde, par exemple, logguer l'erreur.
      // Pour cet exemple, l'UI reflètera quand même le changement.
      print("Erreur de sauvegarde du compteur (incrément): $e");
      // On pourrait émettre un état d'erreur spécifique à la sauvegarde ici si nécessaire.
    }

    if (newCount == newsNavigationThreshold) {
      // Si le seuil est atteint, mettre à jour le compteur et mettre le flag de navigation à true.
      // L'état du compteur est aussi mis à jour pour refléter la valeur 10.
      emit(state.copyWith(
        count: newCount,
        status: CounterStatus.success,
        navigateToMarvelPage: true, // Le nom du flag est conservé, mais il mène à la page News
      ));
    } else {
      // Sinon, mettre simplement à jour le compteur.
      emit(state.copyWith(count: newCount, status: CounterStatus.success));
    }
  }

  // Gestionnaire pour l'événement de décrémentation
  Future<void> _onCounterDecremented(
      CounterDecremented event,
      Emitter<CounterState> emit,
      ) async {
    if (state.count > 0) {
      final newCount = state.count - 1;
      emit(state.copyWith(count: newCount, status: CounterStatus.success));
      try {
        await _counterRepository.saveCounterValue(newCount);
      } catch (e) {
        print("Erreur de sauvegarde du compteur (décrément): $e");
      }
    }
    // Si le compteur est déjà à 0, ne rien faire ou émettre un état indiquant cela.
  }

  // Gestionnaire pour l'événement signalant la fin de la navigation
  void _onCounterNavigationDone(
      CounterNavigationDone event,
      Emitter<CounterState> emit,
      ) {
    // Réinitialiser le flag de navigation à false.
    // Réinitialiser le compteur à 0.
    // Sauvegarder la valeur réinitialisée (0) dans le repository.
    final int resetCount = 0;
    emit(state.copyWith(
      navigateToMarvelPage: false,
      count: resetCount,
      status: CounterStatus.success, // Assurer que l'état reste valide
    ));
    _counterRepository.saveCounterValue(resetCount).catchError((e) {
      // Gérer l'erreur de sauvegarde si nécessaire
      print("Erreur de sauvegarde du compteur (après navigation): $e");
    });
  }

  // --- Méthodes pour HydratedBloc ---

  @override
  CounterState? fromJson(Map<String, dynamic> json) {
    // La logique de désérialisation est maintenant dans CounterState.fromJson
    return CounterState.fromJson(json);
  }

  @override
  Map<String, dynamic>? toJson(CounterState state) {
    // La logique de sérialisation est maintenant dans CounterState.toJson
    // On ne sauvegarde que si l'état est "success" pour éviter de sauvegarder
    // des états de chargement ou d'erreur qui pourraient causer des problèmes au redémarrage.
    // Et on s'assure que navigateToMarvelPage n'est pas sauvegardé.
    if (state.status == CounterStatus.success) {
      // Créer une copie de l'état sans le flag de navigation pour la sauvegarde.
      // La méthode toJson de CounterState gère déjà ce qu'il faut sauvegarder.
      return state.toJson();
    }
    // Ne rien sauvegarder si l'état n'est pas stable ou approprié pour la sauvegarde.
    return null;
  }
}

