import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:equatable/equatable.dart';

abstract class KindsEvent extends Equatable {
  const KindsEvent();

  @override
  List<Object?> get props => [];
}

/// Reads every kind: on opening, a pull, a retry.
class LoadKindsEvent extends KindsEvent {
  const LoadKindsEvent();
}

/// Adds a kind or changes one: the form's Save, a switch of the list.
class SaveKindEvent extends KindsEvent {
  final KindDraft draft;

  const SaveKindEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// A kind dragged from one place of the list to another.
class MoveKindEvent extends KindsEvent {
  final int from;
  final int to;

  const MoveKindEvent(this.from, this.to);

  @override
  List<Object?> get props => [from, to];
}

/// The form saved a kind, and closed with the server's list.
class KindsSavedEvent extends KindsEvent {
  final List<Kind> kinds;

  const KindsSavedEvent(this.kinds);

  @override
  List<Object?> get props => [kinds];
}
