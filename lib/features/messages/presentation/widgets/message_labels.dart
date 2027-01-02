import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/users/presentation/widgets/user_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// How a manager signs: people read the brand, never which manager wrote.
const hanya = 'Hanya';

/// What someone is, by the app they use: "Driver", "Store".
String personKind(AppLocalizations l10n, ManagedApp app) =>
    roleLabel(l10n, UserRole.values.byName(app.name));

/// The accounts of an app, as a choice: "Drivers".
String accountsOf(AppLocalizations l10n, ManagedApp app) => switch (app) {
  ManagedApp.customer => l10n.customersLabel,
  ManagedApp.restaurant => l10n.restaurants,
  ManagedApp.store => l10n.stores,
  ManagedApp.driver => l10n.drivers,
  ManagedApp.operator => l10n.operators,
};

/// Everyone of an app: "All drivers".
String everyoneOf(AppLocalizations l10n, ManagedApp app) => switch (app) {
  ManagedApp.customer => l10n.allCustomers,
  ManagedApp.restaurant => l10n.allRestaurants,
  ManagedApp.store => l10n.allStores,
  ManagedApp.driver => l10n.allDrivers,
  ManagedApp.operator => l10n.allOperators,
};
