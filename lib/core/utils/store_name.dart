import 'package:delivery_manager/l10n/app_localizations.dart';

/// A restaurant's name in a list that holds the shops too: a shop's reads
/// "Store · Superette Nour" (the owner's word, 2026-12-24). The word comes
/// first, so that a name too long for its line is what gets cut.
String restaurantLabel(AppLocalizations l10n, String name, bool isStore) =>
    isStore ? l10n.storeNamed(name) : name;
