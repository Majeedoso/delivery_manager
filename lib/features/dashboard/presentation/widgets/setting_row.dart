import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/dashboard/domain/entities/app_dashboard.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/setting_texts.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show Bidi;

/// A yes-or-no setting is switched on or off, never typed; null for any
/// other kind.
bool? _switchedOn(AppDashboard setting) => switch (setting.type) {
  'boolean' || 'bool' => const [
    '1',
    'true',
    'yes',
    'on',
  ].contains(setting.value.trim().toLowerCase()),
  _ => null,
};

/// A link, a phone number or "-0.63" keeps its order in an Arabic page.
TextDirection _directionOf(String text) => Bidi.detectRtlDirectionality(text)
    ? TextDirection.rtl
    : TextDirection.ltr;

/// A platform setting: its name, what it is for, and its value, with its
/// unit. A tap changes it, its explanation in the same window. A yes-or-no
/// setting has its switch instead, one with a few values its radio buttons,
/// and a tap explains it.
class SettingRow extends StatelessWidget {
  final AppDashboard setting;

  /// While its new value is sent, it waits.
  final bool saving;

  const SettingRow({super.key, required this.setting, required this.saving});

  /// A value longer than this is written under the name.
  static const _besideName = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final texts = settingTexts(l10n, setting.key);
    final switchedOn = _switchedOn(setting);
    final choices = settingChoices(l10n, setting.key);
    final value = switchedOn == null && choices == null
        ? settingValue(l10n, setting.key, setting.value)
        : null;
    final isLong = value != null && value.length > _besideName;

    return Semantics(
      identifier: 'setting.row.${setting.key}',
      container: true,
      child: InkWell(
        onTap: saving ? null : () => _open(context, typed: value != null),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settingName(l10n, setting.key),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (texts != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            texts.role,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (isLong) ...[
                          const SizedBox(height: 6),
                          Text(
                            value,
                            textDirection: _directionOf(value),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (saving)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ThemeColors.brandOrange,
                      ),
                    )
                  else if (switchedOn != null)
                    Semantics(
                      identifier: 'setting.switch.${setting.key}',
                      container: true,
                      child: Switch(
                        value: switchedOn,
                        onChanged: (on) => _send(context, on ? '1' : '0'),
                      ),
                    )
                  else if (isLong)
                    Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    )
                  else if (value != null)
                    _ValuePill(value),
                ],
              ),
              if (choices != null)
                RadioGroup<String>(
                  groupValue: setting.value,
                  onChanged: (value) {
                    if (value != null) _send(context, value);
                  },
                  child: Column(
                    children: [
                      for (final MapEntry(:key, :value) in choices.entries)
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: key,
                          title: Text(value),
                          enabled: !saving,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _send(BuildContext context, String value) => context
      .read<DashboardBloc>()
      .add(UpdateSettingEvent(id: setting.id, value: value));

  void _open(BuildContext context, {required bool typed}) {
    // The search would get the focus back once the window closes, and its
    // keyboard
    FocusManager.instance.primaryFocus?.unfocus();
    showDialog<void>(
      context: context,
      builder: (_) => typed
          ? _EditDialog(
              setting: setting,
              onConfirm: (value) => _send(context, value),
            )
          : _HelpDialog(setting: setting),
    );
  }
}

/// A short value at the end of its row.
class _ValuePill extends StatelessWidget {
  final String value;

  const _ValuePill(this.value);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: ThemeColors.brandOrange.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      value,
      textDirection: _directionOf(value),
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

/// How the setting works; one the app has no text for says the server's.
String _help(AppLocalizations l10n, AppDashboard setting) =>
    settingTexts(l10n, setting.key)?.help ?? setting.description;

class _HelpDialog extends StatelessWidget {
  final AppDashboard setting;

  const _HelpDialog({required this.setting});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(settingName(l10n, setting.key)),
      content: SingleChildScrollView(child: Text(_help(l10n, setting))),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

class _EditDialog extends StatefulWidget {
  final AppDashboard setting;
  final void Function(String value) onConfirm;

  const _EditDialog({required this.setting, required this.onConfirm});

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final _typed = TextEditingController(
    text: _isTiers ? tiersText(_setting.value) : _setting.value,
  );
  bool _refused = false;

  AppDashboard get _setting => widget.setting;

  bool get _isTiers => _setting.key == 'loyalty_tiers';

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _confirm(bool isNumber) {
    final typed = _typed.text.trim();
    final String? value;
    if (_isTiers) {
      value = tiersValue(typed);
    } else if (isNumber) {
      final number = parseTypedAmount(typed);
      value = number == null || !number.isFinite
          ? null
          : number % 1 == 0
          ? '${number.toInt()}'
          : '$number';
    } else {
      // A text may be emptied (the address, to hide it)
      value = typed;
    }
    if (value == null) {
      setState(() => _refused = true);
      return;
    }
    Navigator.of(context).pop();
    widget.onConfirm(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unit = settingUnit(
      l10n,
      _setting.key,
      num.tryParse(_setting.value) ?? 0,
    );
    // The two search radiuses are texts to the server
    final isNumber =
        unit != null || !const ['string', 'json', 'array'].contains(_setting.type);

    return AlertDialog(
      title: Text(settingName(l10n, _setting.key)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Semantics(
              identifier: 'setting.value',
              container: true,
              child: TextField(
                controller: _typed,
                autofocus: true,
                textDirection: _directionOf(_setting.value),
                // Away from its unit in an Arabic page too
                textAlign: Directionality.of(context) == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                keyboardType: isNumber
                    ? TextInputType.numberWithOptions(
                        decimal: !const [
                          'integer',
                          'int',
                        ].contains(_setting.type),
                        signed: _setting.key.startsWith('map_default_'),
                      )
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: l10n.newValue,
                  border: const OutlineInputBorder(),
                  suffixText: unit,
                  errorText: !_refused
                      ? null
                      : _isTiers
                      ? l10n.enterPointAmounts
                      : l10n.enterNumber,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _help(l10n, _setting),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(
              onPressed: () => _confirm(isNumber),
              child: Text(l10n.confirm),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
