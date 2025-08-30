part of 'counter_bloc.dart'; // Assurez-vous que counter_bloc.dart existe et a 'part "counter_event.dart";'

abstract class CounterEvent extends Equatable {
  const CounterEvent();

  @override
  List<Object> get props => [];
}

// Événement pour demander le chargement de la valeur initiale du compteur (depuis le repository/Drift)
class CounterLoadRequested extends CounterEvent {}

// Événement lorsque le bouton d'incrémentation est pressé
class CounterIncremented extends CounterEvent {}

// Événement lorsque le bouton de décrémentation est pressé
class CounterDecremented extends CounterEvent {}

// Événement pour signaler que la navigation (vers la page News) est terminée
// et que le BLoC peut réinitialiser son état de navigation et le compteur.
class CounterNavigationDone extends CounterEvent {}
