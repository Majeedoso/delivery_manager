import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:equatable/equatable.dart';

abstract class AppsStatusEvent extends Equatable {
  const AppsStatusEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the page (again).
class LoadAppsStatusEvent extends AppsStatusEvent {
  const LoadAppsStatusEvent();
}

/// The five apps and the note the manager chose, sent together.
class SaveAppsStatusEvent extends AppsStatusEvent {
  final Map<ManagedApp, AppStatus> apps;
  final String? note;

  const SaveAppsStatusEvent({required this.apps, this.note});

  @override
  List<Object?> get props => [apps, note];
}

/// The page said what came of the save.
class ClearAppsStatusOutcomeEvent extends AppsStatusEvent {
  const ClearAppsStatusOutcomeEvent();
}
