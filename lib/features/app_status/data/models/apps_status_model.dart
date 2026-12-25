import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';

/// The page as every answer of `/manager/app-status` carries it
/// (AppStatusController::page). A status the app does not know reads Online,
/// as the server treats it.
AppsStatus appsStatusFromJson(Map<String, dynamic> json) {
  final apps = json['apps'] as Map<String, dynamic>? ?? {};
  return AppsStatus(
    apps: {
      for (final app in ManagedApp.values)
        app: AppStatus.values.firstWhere(
          (status) => status.name == apps[app.name],
          orElse: () => AppStatus.online,
        ),
    },
    note: json['note'] as String?,
    ordersInProgress: (json['orders_in_progress'] as num?)?.toInt() ?? 0,
  );
}

/// What the server is sent: the five apps, whole, and the note (null: none).
Map<String, dynamic> appsStatusBody(
  Map<ManagedApp, AppStatus> apps,
  String? note,
) => {
  'apps': {
    for (final app in ManagedApp.values)
      app.name: (apps[app] ?? AppStatus.online).name,
  },
  'note': note,
};
