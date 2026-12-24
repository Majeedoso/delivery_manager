import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/utils/week.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;

/// The delivery fee by hour (the owner's ask, 2026-12-16): the week as the
/// driver's and the restaurant's Schedule pages draw it, each day with its
/// slots. At a slot's hours each metre of road costs the slot's price while it
/// is switched on; at other hours, the price per metre of the Delivery
/// settings, whose page leads here. Two slots switched on never overlap. The
/// week is saved whole, with one Save.
class DeliveryFeeSessionsScreen extends StatefulWidget {
  const DeliveryFeeSessionsScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<DeliveryFeeSessionsScreen> createState() =>
      _DeliveryFeeSessionsScreenState();
}

class _DeliveryFeeSessionsScreenState extends State<DeliveryFeeSessionsScreen> {
  /// The week as the manager changed it, in the week's order; null until a
  /// change, and again once it is saved.
  List<DeliveryFeeSession>? _week;

  DeliveryFeeSessionsBloc get _bloc => context.read<DeliveryFeeSessionsBloc>();

  bool _unsaved(DeliveryFeeSessionsState state) =>
      _week != null && !listEquals(_week, state.sessions);

  void _change(List<DeliveryFeeSession> week) =>
      setState(() => _week = [...week]..sort(DeliveryFeeSession.inWeekOrder));

  void _save() {
    final week = _week;
    if (week != null) _bloc.add(SaveDeliveryFeeSessionsEvent(week));
  }

  /// Whether the page may be left: changes not saved are asked about (Save
  /// sends them, and stays).
  Future<bool> _mayLeave() async {
    if (!_unsaved(_bloc.state)) return true;
    return await UnsavedChangesDialog.show(context, onSave: _save) == true;
  }

  /// A slot switched on, unless it would overlap one switched on: then the
  /// page says which.
  void _switch(List<DeliveryFeeSession> week, int index, bool on) {
    final slot = week[index].copyWith(isActive: on);
    final clash = on ? slot.firstOverlapIn(_othersThan(week, index)) : null;
    if (clash != null) {
      // The app's own words: ErrorSnackBar would read "(next day)" as a
      // server's technical message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _overlapText(context, clash),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }
    _change([...week]..[index] = slot);
  }

  /// The form of a new slot on [day], or of the week's slot number [index].
  void _openForm(List<DeliveryFeeSession> week, String day, [int? index]) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _SlotForm(
        day: day,
        slot: index == null ? null : week[index],
        others: _othersThan(week, index),
        onSave: (slot) => _change(
          index == null ? [...week, slot] : ([...week]..[index] = slot),
        ),
        onDelete: index == null
            ? null
            : () => _change([...week]..removeAt(index)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      listenWhen: (previous, current) => previous.saving && !current.saving,
      listener: (context, state) {
        if (state.actionFailure != null) {
          ErrorSnackBar.show(context, state.actionFailure);
          _bloc.add(const ClearDeliveryFeeSessionFailureEvent());
          return;
        }
        setState(() => _week = null);
        ErrorSnackBar.showConfirmation(context, l10n.deliveryFeeSessionsSaved);
      },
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
                child: Text(l10n.deliveryFeeSessions),
              ),
              backgroundColor: isDark
                  ? Colors.black
                  : DeliveryFeeSessionsScreen._orange,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: _body(context, state),
            bottomNavigationBar:
                state.status == DeliveryFeeSessionsStatus.loaded
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: ElevatedButton(
                        onPressed: unsaved && !state.saving ? _save : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DeliveryFeeSessionsScreen._orange,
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

  Widget _body(BuildContext context, DeliveryFeeSessionsState state) {
    if (state.status == DeliveryFeeSessionsStatus.loading &&
        state.sessions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: DeliveryFeeSessionsScreen._orange,
        ),
      );
    }
    if (state.status == DeliveryFeeSessionsStatus.error) {
      return OrdersFailure(
        message: state.errorMessage ?? '',
        onRetry: () => _bloc.add(const LoadDeliveryFeeSessionsEvent()),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final week = _week ?? state.sessions;
    return IgnorePointer(
      // While the week is sent, a change would be lost
      ignoring: state.saving,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.deliveryFeeSessionsHelp,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            for (final (number, day) in weekDayNames.indexed) ...[
              if (number > 0) const SizedBox(height: 12),
              _DayOfWeek(
                day: day,
                shaded: number.isOdd,
                slots: [
                  for (final (index, slot) in week.indexed)
                    if (slot.day == day) (index, slot),
                ],
                onAdd: () => _openForm(week, day),
                onEdit: (index) => _openForm(week, day, index),
                onSwitch: (index, on) => _switch(week, index, on),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The week without its slot number [index] (all of it for none).
List<DeliveryFeeSession> _othersThan(
  List<DeliveryFeeSession> week,
  int? index,
) => [
  for (final (other, slot) in week.indexed)
    if (other != index) slot,
];

/// A day the server names ("friday") as a line of the week starts with it:
/// "Friday", "Vendredi", "الجمعة".
String _dayName(String day, String language) {
  final index = weekDayNames.indexOf(day);
  if (index < 0) return day;
  // 4 October 2026 is a Sunday, the first day of the week
  final name = DateFormat.EEEE(language).format(DateTime(2026, 10, 4 + index));
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

/// "22:00 – 06:00 (next day)", "12:00 – 14:00" or "All day".
String _hours(DeliveryFeeSession slot, AppLocalizations l10n) => slot.allDay
    ? l10n.feeSessionAllDay
    : slot.runsPastMidnight
    ? l10n.feeSessionHoursNextDay(slot.startTime, slot.endTime)
    : '${slot.startTime} – ${slot.endTime}';

/// Why a slot cannot be switched on: the slot switched on it would overlap.
String _overlapText(BuildContext context, DeliveryFeeSession clash) {
  final l10n = AppLocalizations.of(context)!;
  return l10n.feeSlotOverlaps(
    _dayName(clash.day, Localizations.localeOf(context).languageCode),
    _hours(clash, l10n),
  );
}

/// A day of the week, as a unit of the Schedule pages: its name, its slots
/// (each with its number in the week) and a way to add one.
class _DayOfWeek extends StatelessWidget {
  final String day;
  final bool shaded;
  final List<(int, DeliveryFeeSession)> slots;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final void Function(int index, bool on) onSwitch;

  const _DayOfWeek({
    required this.day,
    required this.shaded,
    required this.slots,
    required this.onAdd,
    required this.onEdit,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill =
        theme.inputDecorationTheme.fillColor ?? scheme.surfaceContainerHighest;
    final dim = scheme.onSurface.withValues(alpha: 0.7);

    // A Material, not a coloured box: the rows' taps ripple on it
    return Material(
      // Every other day a shade darker, as the Schedule pages
      color: shaded
          ? Color.lerp(
              fill,
              Colors.black,
              theme.brightness == Brightness.dark ? 0.4 : 0.1,
            )
          : fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.dividerColor, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              _dayName(day, language),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
          if (slots.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                l10n.noFeeSlots,
                style: theme.textTheme.bodyMedium?.copyWith(color: dim),
              ),
            ),
          for (final (number, (index, slot)) in slots.indexed)
            InkWell(
              onTap: () => onEdit(index),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hours(slot, l10n),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: slot.isActive ? scheme.onSurface : dim,
                            ),
                          ),
                          Text(
                            l10n.feeSessionPriceText(
                              slot.priceText,
                              l10n.currency,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: dim,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      identifier: 'feeSlot.switch.$day.$number',
                      container: true,
                      child: Switch(
                        value: slot.isActive,
                        onChanged: (on) => onSwitch(index, on),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              identifier: 'feeSlot.add.$day',
              container: true,
              child: TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.addFeeSlot),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A new slot on [day], or [slot] changed: its two hours (24 of them, as the
/// server takes them), its price per metre (0 to 9999) and its switch.
/// Switched on, it may not overlap a slot of [others] switched on.
class _SlotForm extends StatefulWidget {
  final String day;
  final DeliveryFeeSession? slot;
  final List<DeliveryFeeSession> others;
  final ValueChanged<DeliveryFeeSession> onSave;

  /// Null for a new slot. Nothing is sent before the page's Save, so it asks
  /// nothing.
  final VoidCallback? onDelete;

  const _SlotForm({
    required this.day,
    this.slot,
    required this.others,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_SlotForm> createState() => _SlotFormState();
}

class _SlotFormState extends State<_SlotForm> {
  late String? _start = widget.slot?.startTime;
  late String? _end = widget.slot?.endTime;
  late bool _active = widget.slot?.isActive ?? true;
  late final _price = TextEditingController(text: widget.slot?.priceText);
  String? _problem;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool start}) async {
    final current = start ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 0, minute: 0)
          : TimeOfDay(
              hour: int.parse(current.substring(0, 2)),
              minute: int.parse(current.substring(3, 5)),
            ),
      // The week writes the server's hours, 00:00 to 23:59
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    final clock =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (start) {
        _start = clock;
      } else {
        _end = clock;
      }
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final price = parseTypedAmount(_price.text);
    String? problem;
    DeliveryFeeSession? slot;
    if (_start == null || _end == null) {
      problem = l10n.feeSessionChooseHours;
    } else if (price == null || !(price >= 0 && price <= 9999)) {
      // Written so, NaN is refused too
      problem = l10n.feeSessionPriceOutOfRange;
    } else {
      slot = DeliveryFeeSession(
        day: widget.day,
        startTime: _start!,
        endTime: _end!,
        pricePerMeter: price,
        isActive: _active,
      );
      final clash = _active ? slot.firstOverlapIn(widget.others) : null;
      if (clash != null) problem = _overlapText(context, clash);
    }
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }

    widget.onSave(slot!);
    Navigator.of(context).pop();
  }

  Widget _timeField(String label, String? time, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(4),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: Text(time ?? '--:--', textDirection: TextDirection.ltr),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dayName = _dayName(
      widget.day,
      Localizations.localeOf(context).languageCode,
    );
    final theme = Theme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.slot == null
                  ? l10n.newFeeSlotOn(dayName)
                  : l10n.feeSlotOn(dayName),
            ),
          ),
          if (widget.onDelete != null)
            IconButton(
              tooltip: l10n.deleteFeeSlot,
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
          Row(
            children: [
              Expanded(
                child: _timeField(
                  l10n.feeSessionStartsAt,
                  _start,
                  () => _pick(start: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timeField(
                  l10n.feeSessionEndsAt,
                  _end,
                  () => _pick(start: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.feeSessionHoursHelp,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.feeSessionPrice,
              hintText: '0.05',
              suffixText: l10n.currency,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_active ? l10n.settingOn : l10n.settingOff),
            value: _active,
            onChanged: (on) => setState(() => _active = on),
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
                backgroundColor: DeliveryFeeSessionsScreen._orange,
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
