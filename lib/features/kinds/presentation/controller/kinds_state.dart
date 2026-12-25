import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:equatable/equatable.dart';

enum KindsStatus { loading, loaded, error }

class KindsState extends Equatable {
  final KindsStatus status;

  /// In the home's order, the hidden ones too.
  final List<Kind> kinds;

  /// Why the list could not be read.
  final String? errorMessage;

  /// A change is on its way: nothing else changes until it is answered.
  final bool isSaving;

  /// A kind was just saved: the form closes.
  final bool saved;

  /// Why a change was refused: the page stays, and says it once.
  final String? actionFailure;

  const KindsState({
    this.status = KindsStatus.loading,
    this.kinds = const [],
    this.errorMessage,
    this.isSaving = false,
    this.saved = false,
    this.actionFailure,
  });

  @override
  List<Object?> get props => [
    status,
    kinds,
    errorMessage,
    isSaving,
    saved,
    actionFailure,
  ];
}
