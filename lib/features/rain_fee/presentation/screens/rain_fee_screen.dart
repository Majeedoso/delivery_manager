import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The delivery fee in the rain (the owner's ask, 2026-12-17): while met.no
/// forecasts rain at the centre of the customer's delivery zone, the fee gets
/// the extra of the highest level the rain reaches. The page shows each zone
/// now, overrides the forecast for a few hours (at once), and edits the
/// levels, sent together with one Save. The switch is a Delivery setting,
/// whose page leads here.
class RainFeeScreen extends StatefulWidget {
  const RainFeeScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<RainFeeScreen> createState() => _RainFeeScreenState();
}

class _RainFeeScreenState extends State<RainFeeScreen> {
  /// The levels as the manager changed them, by amount of rain; null until a
  /// change, and again once they are saved.
  List<RainFeeLevel>? _levels;

  RainFeeBloc get _bloc => context.read<RainFeeBloc>();

  bool _unsaved(RainFeeState state) =>
      _levels != null && !listEquals(_levels, state.rainFee?.levels);

  void _change(List<RainFeeLevel> levels) =>
      setState(() => _levels = [...levels]..sort(RainFeeLevel.byRain));

  void _save() {
    final levels = _levels;
    if (levels == null) return;
    // Kept by rain: a heavier rain never costs less (the server refuses it
    // too). Checked here, so the levels can be changed in any order
    for (var i = 1; i < levels.length; i++) {
      if (levels[i].extraFee < levels[i - 1].extraFee) {
        ErrorSnackBar.show(
          context,
          AppLocalizations.of(context)!.rainLevelOutOfOrder,
        );
        return;
      }
    }
    _bloc.add(SaveRainFeeLevelsEvent(levels));
  }

  /// Whether the page may be left: changes not saved are asked about (Save
  /// sends them, and stays).
  Future<bool> _mayLeave() async {
    if (!_unsaved(_bloc.state)) return true;
    return await UnsavedChangesDialog.show(context, onSave: _save) == true;
  }

  /// The form of a new level, or of the level number [index].
  void _openLevelForm(List<RainFeeLevel> levels, [int? index]) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _LevelForm(
        level: index == null ? null : levels[index],
        others: [
          for (final (other, level) in levels.indexed)
            if (other != index) level,
        ],
        onSave: (level) => _change(
          index == null ? [...levels, level] : ([...levels]..[index] = level),
        ),
        onDelete: index == null
            ? null
            : () => _change([...levels]..removeAt(index)),
      ),
    );
  }

  /// What came of a change, said once.
  void _said(BuildContext context, RainFeeState state) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.actionFailure;
    final done = state.done;
    if (failure != null) {
      ErrorSnackBar.show(context, failure);
    } else if (done != null) {
      if (done == RainFeeAction.saveLevels) setState(() => _levels = null);
      ErrorSnackBar.showConfirmation(context, switch (done) {
        RainFeeAction.saveLevels => l10n.rainFeeSaved,
        RainFeeAction.force => l10n.rainOverrideTitle,
        RainFeeAction.stop => l10n.rainOverrideStopped,
      });
    }
    _bloc.add(const ClearRainFeeOutcomeEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<RainFeeBloc, RainFeeState>(
      listenWhen: (previous, current) =>
          previous.busy != null && current.busy == null,
      listener: _said,
      builder: (context, state) {
        final unsaved = _unsaved(state);
        return PopScope(
          canPop: !unsaved,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || !await _mayLeave() || !context.mounted) return;
            Navigator.of(context).pop();
          },
          child: Scaffold(
            appBar: AppBar(
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.rainFee),
              ),
              backgroundColor: isDark ? Colors.black : RainFeeScreen._orange,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: _body(context, state),
            bottomNavigationBar: state.rainFee != null
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: ElevatedButton(
                        onPressed: unsaved && state.busy == null ? _save : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RainFeeScreen._orange,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(l10n.save),
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, RainFeeState state) {
    final rainFee = state.rainFee;
    if (state.status == RainFeeStatus.error && rainFee == null) {
      return OrdersFailure(
        message: state.errorMessage ?? '',
        onRetry: () => _bloc.add(const LoadRainFeeEvent()),
      );
    }
    if (rainFee == null) {
      return const Center(
        child: CircularProgressIndicator(color: RainFeeScreen._orange),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dim = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
    );
    final levels = _levels ?? rainFee.levels;
    final forced = rainFee.forced;
    return IgnorePointer(
      // While a change is sent, another would be lost
      ignoring: state.busy != null,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!rainFee.enabled) ...[
            _OffBanner(text: l10n.rainFeeOff),
            const SizedBox(height: 16),
          ],
          _SectionTitle(l10n.rainFeeNow),
          // Switched off, the zones' extras are a preview: nothing is charged
          Text(
            rainFee.enabled ? l10n.rainFeeNowHelp : l10n.rainFeeNowHelpOff,
            style: dim,
          ),
          const SizedBox(height: 4),
          if (rainFee.now.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.rainFeeNoZones, style: dim),
            ),
          for (final zone in rainFee.now) _ZoneLine(zone: zone),
          if (forced != null) ...[
            const SizedBox(height: 8),
            _ForcedCard(
              forced: forced,
              onStop: () => _bloc.add(const StopRainEvent()),
            ),
          ],
          const SizedBox(height: 8),
          Semantics(
            identifier: 'rainFee.override',
            container: true,
            child: OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => _OverrideDialog(
                  levels: rainFee.levels,
                  onApply: (mm, hours) =>
                      _bloc.add(ForceRainEvent(mmPerHour: mm, hours: hours)),
                ),
              ),
              icon: const Icon(Icons.water_drop_outlined),
              label: Text(l10n.rainOverrideButton),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(l10n.rainLevels),
          Text(l10n.rainLevelsHelp, style: dim),
          const SizedBox(height: 4),
          if (levels.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.noRainLevels, style: dim),
            ),
          for (final (index, level) in levels.indexed)
            Semantics(
              identifier: 'rainFee.level.${level.mmText}',
              container: true,
              child: InkWell(
                onTap: () => _openLevelForm(levels, index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.rainLevelTitle(level.mmText),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _extraText(l10n, level.extraFee),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              identifier: 'rainFee.addLevel',
              container: true,
              child: TextButton.icon(
                onPressed: () => _openLevelForm(levels),
                icon: const Icon(Icons.add),
                label: Text(l10n.addRainLevel),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.rainDataCredit, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// "+60 DZD" ("زيادة 60 دج"), or "No extra".
String _extraText(AppLocalizations l10n, int extra) =>
    extra > 0 ? l10n.rainExtra('$extra', l10n.currency) : l10n.rainNoExtra;

/// "16:30" on the phone's clock, in the digits the hours of the Delivery
/// pages use.
String _clock(DateTime moment) {
  final local = moment.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
}

/// Said while rain prices are switched off: nothing is added, overridden or
/// not.
class _OffBanner extends StatelessWidget {
  final String text;

  const _OffBanner({required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: RainFeeScreen._orange.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: RainFeeScreen._orange),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

/// A zone now: its name, the forecast's rain this hour, what a delivery
/// there pays for it.
class _ZoneLine extends StatelessWidget {
  final RainZoneNow zone;

  const _ZoneLine({required this.zone});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dim = theme.colorScheme.onSurface.withValues(alpha: 0.7);
    final mm = zone.mmText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            zone.extra > 0 ? Icons.water_drop : Icons.water_drop_outlined,
            color: zone.extra > 0 ? RainFeeScreen._orange : dim,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  zone.zoneName,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  mm == null
                      ? l10n.rainZoneUnknown
                      : zone.mm == 0
                      ? l10n.rainZoneDry
                      : l10n.rainZoneMm(mm),
                  style: theme.textTheme.bodyMedium?.copyWith(color: dim),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _extraText(l10n, zone.extra),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The override in force: the rain forced, until when, who set it, and Stop.
class _ForcedCard extends StatelessWidget {
  final RainOverride forced;
  final VoidCallback onStop;

  const _ForcedCard({required this.forced, required this.onStop});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final until = _clock(forced.endsAt);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RainFeeScreen._orange),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.rainOverrideTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            forced.noRain
                ? l10n.rainOverrideNoRain(until)
                : l10n.rainOverrideRain(forced.mmText, until),
          ),
          if (forced.by != null)
            Text(
              l10n.rainOverrideBy(forced.by!),
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: 8),
          Semantics(
            identifier: 'rainFee.stop',
            container: true,
            child: OutlinedButton(
              onPressed: onStop,
              child: Text(l10n.rainOverrideStop),
            ),
          ),
        ],
      ),
    );
  }
}

/// A new level, or [level] changed: the rain it starts at (0.1 to 100 mm,
/// to the hundredth, as the server keeps it, and none of [others]') and its
/// extra (0 to 9999 DZD, whole).
class _LevelForm extends StatefulWidget {
  final RainFeeLevel? level;
  final List<RainFeeLevel> others;
  final ValueChanged<RainFeeLevel> onSave;

  /// Null for a new level. Nothing is sent before the page's Save, so it
  /// asks nothing.
  final VoidCallback? onDelete;

  const _LevelForm({
    this.level,
    required this.others,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_LevelForm> createState() => _LevelFormState();
}

class _LevelFormState extends State<_LevelForm> {
  late final _mm = TextEditingController(text: widget.level?.mmText);
  late final _extra = TextEditingController(
    text: widget.level == null ? null : '${widget.level!.extraFee}',
  );
  String? _problem;

  @override
  void dispose() {
    _mm.dispose();
    _extra.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final typed = parseTypedAmount(_mm.text);
    // "NaN" and "Infinity" parse, and cannot be rounded
    final mm = typed == null || !typed.isFinite
        ? null
        : (typed * 100).round() / 100;
    final extra = parseTypedAmount(_extra.text);
    // Written so, NaN is refused too
    final problem = mm == null || !(mm >= 0.1 && mm <= 100)
        ? l10n.rainLevelMmOutOfRange
        : widget.others.any((other) => other.minMmPerHour == mm)
        ? l10n.rainLevelTaken
        : extra == null ||
              extra != extra.truncateToDouble() ||
              !(extra >= 0 && extra <= 9999)
        ? l10n.rainLevelExtraOutOfRange
        : null;
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }

    widget.onSave(RainFeeLevel(minMmPerHour: mm!, extraFee: extra!.toInt()));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.level == null ? l10n.newRainLevel : l10n.rainLevelEdit,
            ),
          ),
          if (widget.onDelete != null)
            IconButton(
              tooltip: l10n.deleteRainLevel,
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              onPressed: () {
                widget.onDelete!();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _mm,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.rainLevelMm,
              hintText: '0.5',
              helperText: l10n.rainLevelMmHelp,
              helperMaxLines: 5,
              suffixText: 'mm',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _extra,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.rainLevelExtra,
              hintText: '50',
              suffixText: l10n.currency,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_problem != null) ...[
            const SizedBox(height: 8),
            Text(_problem!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: RainFeeScreen._orange,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.ok),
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

/// The forecast overridden: no rain, or one of the saved [levels], for 1, 2,
/// 3 or 6 hours, in every zone. Nothing is chosen at first, so a tap on Apply
/// is always the manager's choice.
class _OverrideDialog extends StatefulWidget {
  final List<RainFeeLevel> levels;
  final void Function(double mmPerHour, int hours) onApply;

  const _OverrideDialog({required this.levels, required this.onApply});

  @override
  State<_OverrideDialog> createState() => _OverrideDialogState();
}

class _OverrideDialogState extends State<_OverrideDialog> {
  static const _hourChoices = [1, 2, 3, 6];

  double? _mm;
  int _hours = 1;

  /// A choice of rain, [id] naming it for the E2E flows ("none", "2").
  Widget _rain(String id, String title, String? subtitle, double mm) =>
      Semantics(
        identifier: 'rainFee.choice.$id',
        container: true,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          selected: _mm == mm,
          selectedColor: RainFeeScreen._orange,
          trailing: _mm == mm ? const Icon(Icons.check) : null,
          onTap: () => setState(() => _mm = mm),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.rainOverrideButton),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.rainOverrideHelp, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          // Above the rains, which may be many: never under the buttons
          Text(l10n.rainOverrideFor, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final hours in _hourChoices)
                ChoiceChip(
                  label: Text(l10n.rainHours(hours)),
                  selected: _hours == hours,
                  onSelected: (_) => setState(() => _hours = hours),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _rain('none', l10n.rainOverrideNone, null, 0),
          for (final level in widget.levels)
            _rain(
              level.mmText,
              l10n.rainLevelTitle(level.mmText),
              _extraText(l10n, level.extraFee),
              level.minMmPerHour,
            ),
        ],
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(
              onPressed: _mm == null
                  ? null
                  : () {
                      widget.onApply(_mm!, _hours);
                      Navigator.of(context).pop();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: RainFeeScreen._orange,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.rainOverrideApply),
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
