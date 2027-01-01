import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:flutter/material.dart';

/// A row of a menu: its photo, its name, what is worth knowing of it, and a
/// switch. A tap opens it.
class MenuRowCard extends StatelessWidget {
  final int id;
  final String name;
  final String? photoUrl;

  /// Shown when it has no photo.
  final IconData icon;
  final String details;
  final bool isOn;

  /// What the switch says to a screen reader.
  final String switchLabel;

  /// Said on the card once it is off.
  final String offText;

  /// Why customers cannot have it, whatever its switch says; null when nothing
  /// else stops it.
  final String? stopText;

  /// Its place in a list put in order by hand; null in any other.
  final int? index;

  /// A change is on its way: nothing else changes until it is answered.
  final bool isSaving;
  final VoidCallback onTap;
  final ValueChanged<bool> onSwitched;

  const MenuRowCard({
    super.key,
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.icon,
    required this.details,
    required this.isOn,
    required this.switchLabel,
    required this.offText,
    this.stopText,
    this.index,
    required this.isSaving,
    required this.onTap,
    required this.onSwitched,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isSaving ? null : onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
          child: Row(
            children: [
              if (index case final index?)
                ReorderableDragStartListener(
                  index: index,
                  enabled: !isSaving,
                  child: const Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(4, 12, 8, 12),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ProductPhoto(url: photoUrl, size: 56, icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      details,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (stopText ?? (isOn ? null : offText) case final text?)
                      Text(
                        text,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                identifier: 'menu.on.$id',
                container: true,
                label: switchLabel,
                child: Switch(
                  value: isOn,
                  onChanged: isSaving ? null : onSwitched,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
