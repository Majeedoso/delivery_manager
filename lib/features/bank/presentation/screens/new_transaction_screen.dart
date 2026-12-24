import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:sizer/sizer.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/period_date_selector.dart';
import 'package:delivery_manager/core/utils/period_calculator.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_bloc.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_event.dart';
import 'package:delivery_manager/features/bank/presentation/controller/bank_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

class NewTransactionScreen extends StatefulWidget {
  static const String route = '/bank-new-transaction';

  const NewTransactionScreen({super.key});

  @override
  State<NewTransactionScreen> createState() => _NewTransactionScreenState();
}

class _NewTransactionScreenState extends State<NewTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  /// 'restaurant', 'store' or 'driver': who pays the platform
  String _selectedPaymentType = 'restaurant';
  int? _selectedRestaurantId;
  int? _selectedDriverId;

  // Period selection state: what is owed now (with "This Week", the amount
  // left out older debts)
  String _selectedPeriod = 'all';
  DateTime? _dateFrom;
  DateTime? _dateTo;

  // Calculated amount (from API) - for restaurant payments
  double? _calculatedAmount;
  bool _isCalculating = false;

  // Calculated driver system amount (from API) - for driver payments
  double? _calculatedDriverAmount;
  bool _isCalculatingDriver = false;

  // The centimes of the amount due: cash is paid in whole dinars, they stay
  // owed for a later payment
  double _carriedForward = 0;

  // The restaurant or driver chosen sent a payment from its app that waits
  // for the manager's answer: the amount reads 0, and another is refused
  bool _paymentWaiting = false;

  // Cached restaurant list and system debt (persisted across state changes)
  List<Map<String, dynamic>> _restaurants = [];
  List<Map<String, dynamic>> _drivers = [];

  @override
  void initState() {
    super.initState();
    final range = PeriodCalculator.calculatePeriodRange(_selectedPeriod);
    _dateFrom = range.startDate;
    _dateTo = range.endDate;

    // Load balance to get restaurant list
    context.read<BankBloc>().add(const GetDriverBalanceEvent());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _selectRestaurantOrStore => _selectedPaymentType == 'store'
      ? AppLocalizations.of(context)!.selectStore
      : AppLocalizations.of(context)!.selectRestaurant;

  void _calculateAmount() {
    if (_selectedRestaurantId == null) return;

    context.read<BankBloc>().add(
      CalculateRestaurantPaymentAmountEvent(
        restaurantId: _selectedRestaurantId!,
        selectedPeriod: _selectedPeriod,
        startDate: _dateFrom?.toIso8601String().split('T')[0],
        endDate: _dateTo?.toIso8601String().split('T')[0],
      ),
    );
  }

  void _calculateDriverAmount() {
    if (_selectedDriverId == null) return;
    context.read<BankBloc>().add(
      CalculateSystemPaymentAmountEvent(
        driverId: _selectedDriverId!,
        selectedPeriod: _selectedPeriod,
        startDate: _dateFrom?.toIso8601String().split('T')[0],
        endDate: _dateTo?.toIso8601String().split('T')[0],
      ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final range = await pickRangeDay(
      context,
      first: isStartDate,
      from: _dateFrom,
      to: _dateTo,
    );

    if (range != null && mounted) {
      setState(() {
        _dateFrom = range.from;
        _dateTo = range.to;
      });
      // Recalculate amount when date changes
      if (_selectedPaymentType == 'driver') {
        _calculateDriverAmount();
      } else {
        _calculateAmount();
      }
    }
  }

  void _submitPayment() {
    if (!_formKey.currentState!.validate()) return;

    final amount = parseTypedAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      ErrorSnackBar.show(context, AppLocalizations.of(context)!.invalidAmount);
      return;
    }

    if (_selectedPaymentType != 'driver') {
      if (_selectedRestaurantId == null) {
        ErrorSnackBar.show(context, _selectRestaurantOrStore);
        return;
      }
      context.read<BankBloc>().add(
        RecordRestaurantPaymentEvent(
          restaurantId: _selectedRestaurantId!,
          amount: amount,
          selectedPeriod: _selectedPeriod,
          startDate: _dateFrom?.toIso8601String().split('T')[0],
          endDate: _dateTo?.toIso8601String().split('T')[0],
          notes: _notesController.text.isNotEmpty
              ? _notesController.text
              : null,
        ),
      );
    } else {
      if (_selectedDriverId == null) {
        ErrorSnackBar.show(
          context,
          AppLocalizations.of(context)!.selectDriver,
        );
        return;
      }
      context.read<BankBloc>().add(
        RecordSystemPaymentEvent(
          driverId: _selectedDriverId!,
          amount: amount,
          notes: _notesController.text.isNotEmpty
              ? _notesController.text
              : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.newTransaction)),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: MaterialTheme.getGradientBackground(context),
        child: BlocConsumer<BankBloc, BankState>(
          listener: (context, state) {
            if (state is PaymentError) {
              ErrorSnackBar.show(context, state.message);
            } else if (state is PaymentRecorded) {
              // The form only starts again: say the payment was recorded
              // (it read the bloc's English sentence)
              ErrorSnackBar.showConfirmation(
                context,
                AppLocalizations.of(context)!.paymentRecordedNotice,
              );
              // Clear form after successful payment (the driver chosen
              // stayed, with its old total)
              _formKey.currentState?.reset();
              _amountController.clear();
              _notesController.clear();
              setState(() {
                _selectedRestaurantId = null;
                _selectedDriverId = null;
                _calculatedAmount = null;
                _calculatedDriverAmount = null;
                _paymentWaiting = false;
              });
            } else if (state is BalanceLoaded) {
              // Cache counterparty lists from credits (who owe the system)
              setState(() {
                // Who still owes once what the platform owes them is set
                // off: a new transaction asks only for the difference
                final credits = state.balance.restaurantCredits.where(
                  (item) => (item.balanceAfterSetOff ?? item.amount) > 0,
                );
                _restaurants = credits
                    .where((item) => item.counterpartyType == 'restaurant')
                    .map(
                      (credit) => {
                        'id': credit.restaurantId,
                        'name': credit.restaurantName,
                        'isStore': credit.isStore,
                        'amount': credit.amount,
                      },
                    )
                    .toList();
                _drivers = credits
                    .where((item) => item.counterpartyType == 'driver')
                    .map(
                      (credit) => {
                        'id': credit.restaurantId,
                        'name': credit.restaurantName,
                        'amount': credit.amount,
                      },
                    )
                    .toList();
              });
            } else if (state is AmountCalculating) {
              setState(() {
                _isCalculating = true;
                _paymentWaiting = false;
              });
            } else if (state is AmountCalculated) {
              setState(() {
                _isCalculating = false;
                _calculatedAmount = state.amount;
                _carriedForward = state.carriedForward;
                _paymentWaiting = state.hasExistingTransaction;
              });
            } else if (state is AmountCalculationError) {
              setState(() {
                _isCalculating = false;
                _calculatedAmount = null;
              });
            } else if (state is SystemAmountCalculating) {
              setState(() {
                _isCalculatingDriver = true;
                _paymentWaiting = false;
              });
            } else if (state is SystemAmountCalculated) {
              setState(() {
                _isCalculatingDriver = false;
                _calculatedDriverAmount = state.amount;
                _carriedForward = state.carriedForward;
                _paymentWaiting = state.hasExistingTransaction;
              });
            } else if (state is SystemAmountCalculationError) {
              setState(() {
                _isCalculatingDriver = false;
                _calculatedDriverAmount = null;
              });
            }
          },
          builder: (context, state) {
            final isLoading = state is BankLoading || state is PaymentRecording;

            // Use cached restaurant list from widget state
            // (populated in listener when BalanceLoaded is received)
            final restaurants = _restaurants
                .where(
                  (item) =>
                      item['isStore'] == (_selectedPaymentType == 'store'),
                )
                .toList();
            final drivers = _drivers;

            return SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.recordPayment,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Payment Type Selection
                    Text(
                      AppLocalizations.of(context)!.paymentType,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 1.h),
                    // No icons: the three words need the width of a phone
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: 'restaurant',
                          label: Text(AppLocalizations.of(context)!.restaurant),
                        ),
                        ButtonSegment(
                          value: 'store',
                          label: Text(AppLocalizations.of(context)!.store),
                        ),
                        ButtonSegment(
                          value: 'driver',
                          label: Text(AppLocalizations.of(context)!.driver),
                        ),
                      ],
                      selected: {_selectedPaymentType},
                      onSelectionChanged: (Set<String> selection) {
                        setState(() {
                          _selectedPaymentType = selection.first;
                          _selectedRestaurantId = null;
                          _selectedDriverId = null;
                          _calculatedAmount = null;
                          _calculatedDriverAmount = null;
                          _paymentWaiting = false;
                        });
                        // If driver payment selected, calculate driver amount
                        if (selection.first == 'driver') {
                          _calculateDriverAmount();
                        }
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Period Selection (Day, Week, Month, Year, Date Range) - FIRST
                    Text(
                      AppLocalizations.of(context)!.paymentDate,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 1.h),
                    PeriodDateSelector(
                      selectedPeriod: _selectedPeriod,
                      dateFrom: _dateFrom,
                      dateTo: _dateTo,
                      onPeriodChanged: (String selectedValue) {
                        DateTime? newDateFrom;
                        DateTime? newDateTo;

                        if (selectedValue == 'dateRange') {
                          final range = PeriodCalculator.getDefaultDateRange();
                          newDateFrom = range.startDate;
                          newDateTo = range.endDate;
                        } else if (selectedValue == 'all') {
                          final range = PeriodCalculator.calculatePeriodRange(
                            'all',
                          );
                          newDateFrom = range.startDate;
                          newDateTo = range.endDate;
                        } else {
                          final range = PeriodCalculator.calculatePeriodRange(
                            selectedValue,
                          );
                          newDateFrom = range.startDate;
                          newDateTo = range.endDate;
                        }

                        setState(() {
                          _selectedPeriod = selectedValue;
                          _dateFrom = newDateFrom;
                          _dateTo = newDateTo;
                          _calculatedAmount = null;
                          _calculatedDriverAmount = null;
                        });
                        // Recalculate amount when period changes
                        if (_selectedPaymentType == 'driver') {
                          _calculateDriverAmount();
                        } else {
                          _calculateAmount();
                        }
                      },
                      onDateFromSelected: (DateTime? date) async {
                        await _selectDate(true);
                      },
                      onDateToSelected: (DateTime? date) async {
                        await _selectDate(false);
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Restaurant or store Selection (not for driver payments) - WITHOUT amounts
                    if (_selectedPaymentType != 'driver') ...[
                      Text(
                        _selectRestaurantOrStore,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 1.h),
                      if (restaurants.isEmpty)
                        Text(
                          AppLocalizations.of(context)!.noDebts,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        )
                      else
                        Builder(
                          builder: (context) {
                            final fillColor =
                                Theme.of(
                                  context,
                                ).inputDecorationTheme.fillColor ??
                                Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer;
                            final borderColor = Theme.of(
                              context,
                            ).colorScheme.inversePrimary;

                            return DropdownButton2<int>(
                              value: _selectedRestaurantId,
                              hint: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  _selectRestaurantOrStore,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                ),
                              ),
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              iconStyleData: IconStyleData(
                                icon: Icon(
                                  Icons.arrow_drop_down,
                                  color: borderColor,
                                  size: 28.sp,
                                ),
                              ),
                              style: Theme.of(context).textTheme.bodyMedium,
                              dropdownStyleData: DropdownStyleData(
                                maxHeight: 60.h,
                                decoration: BoxDecoration(
                                  color: fillColor,
                                  borderRadius:
                                      MaterialTheme.getBorderRadiusMedium(),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 0.2.w,
                                  ),
                                ),
                                scrollbarTheme: ScrollbarThemeData(
                                  radius: MaterialTheme.getBorderRadiusMedium()
                                      .topLeft,
                                  thickness: WidgetStateProperty.all(0.6.w),
                                  thumbVisibility: WidgetStateProperty.all(
                                    true,
                                  ),
                                ),
                              ),
                              menuItemStyleData: MenuItemStyleData(
                                height: 6.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 0,
                                ),
                              ),
                              buttonStyleData: ButtonStyleData(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.w,
                                  vertical: 1.5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: fillColor,
                                  borderRadius:
                                      MaterialTheme.getBorderRadiusMedium(),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 0.2.w,
                                  ),
                                ),
                              ),
                              items: restaurants.map((restaurant) {
                                return DropdownMenuItem<int>(
                                  value: restaurant['id'] as int,
                                  child: Text(
                                    restaurant['name'] as String,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                    overflow: TextOverflow.visible,
                                    softWrap: true,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedRestaurantId = value;
                                  _calculatedAmount = null;
                                });
                                // Trigger calculation when restaurant changes
                                _calculateAmount();
                              },
                            );
                          },
                        ),
                      SizedBox(height: 2.h),

                      // Calculated Total for selected restaurant
                      if (_selectedRestaurantId != null) ...[
                        Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.totalDebt,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    _isCalculating
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            '${(_calculatedAmount ?? 0.0).toStringAsFixed(2)} ${AppLocalizations.of(context)!.currency}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.onSurface,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 2.h),
                      ],
                    ],

                    // Driver Selection (only for driver payments)
                    if (_selectedPaymentType == 'driver') ...[
                      Text(
                        AppLocalizations.of(context)!.selectDriver,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 1.h),
                      if (drivers.isEmpty)
                        Text(
                          AppLocalizations.of(context)!.noDebts,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        )
                      else
                        Builder(
                          builder: (context) {
                            final fillColor =
                                Theme.of(
                                  context,
                                ).inputDecorationTheme.fillColor ??
                                Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer;
                            final borderColor = Theme.of(
                              context,
                            ).colorScheme.inversePrimary;

                            return DropdownButton2<int>(
                              value: _selectedDriverId,
                              hint: Text(
                                AppLocalizations.of(context)!.selectDriver,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                              ),
                              isExpanded: true,
                              underline: const SizedBox.shrink(),
                              iconStyleData: IconStyleData(
                                icon: Icon(
                                  Icons.arrow_drop_down,
                                  color: borderColor,
                                  size: 28.sp,
                                ),
                              ),
                              style: Theme.of(context).textTheme.bodyMedium,
                              dropdownStyleData: DropdownStyleData(
                                maxHeight: 60.h,
                                decoration: BoxDecoration(
                                  color: fillColor,
                                  borderRadius:
                                      MaterialTheme.getBorderRadiusMedium(),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 0.2.w,
                                  ),
                                ),
                                scrollbarTheme: ScrollbarThemeData(
                                  radius: MaterialTheme.getBorderRadiusMedium()
                                      .topLeft,
                                  thickness: WidgetStateProperty.all(0.6.w),
                                  thumbVisibility: WidgetStateProperty.all(
                                    true,
                                  ),
                                ),
                              ),
                              menuItemStyleData: MenuItemStyleData(
                                height: 6.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 0,
                                ),
                              ),
                              buttonStyleData: ButtonStyleData(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.w,
                                  vertical: 1.5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: fillColor,
                                  borderRadius:
                                      MaterialTheme.getBorderRadiusMedium(),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 0.2.w,
                                  ),
                                ),
                              ),
                              items: drivers.map((driver) {
                                return DropdownMenuItem<int>(
                                  value: driver['id'] as int,
                                  child: Text(
                                    driver['name'] as String,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                    overflow: TextOverflow.visible,
                                    softWrap: true,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedDriverId = value;
                                  _calculatedDriverAmount = null;
                                });
                                _calculateDriverAmount();
                              },
                            );
                          },
                        ),
                      SizedBox(height: 2.h),

                      // Calculated Total for selected driver
                      if (_selectedDriverId != null) ...[
                        Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.totalDebt,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    _isCalculatingDriver
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            '${(_calculatedDriverAmount ?? 0.0).toStringAsFixed(2)} ${AppLocalizations.of(context)!.currency}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.onSurface,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 2.h),
                      ],
                    ],

                    // A payment of theirs waits for the manager: said, or the
                    // amount read 0 with no reason
                    if (_paymentWaiting) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.hourglass_top, color: Theme.of(context).colorScheme.primary),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                context,
                              )!.paymentWaitingForAnswer,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                    ],

                    // Amount Input
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.amount,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        suffixText: AppLocalizations.of(context)!.currency,
                        helperText:
                            _carriedForward > 0 &&
                                (_selectedPaymentType == 'driver'
                                        ? _calculatedDriverAmount
                                        : _calculatedAmount) !=
                                    null
                            ? AppLocalizations.of(context)!.centimesKept(
                                '${_carriedForward.toStringAsFixed(2)} ${AppLocalizations.of(context)!.currency}',
                              )
                            : null,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.invalidAmount;
                        }
                        final amount = parseTypedAmount(value);
                        if (amount == null || amount <= 0) {
                          return AppLocalizations.of(context)!.invalidAmount;
                        }
                        if (amount != amount.roundToDouble()) {
                          return AppLocalizations.of(context)!.wholeDinarsOnly;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Notes Input
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.notes,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitPayment,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: 2.h,
                                width: 2.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Text(AppLocalizations.of(context)!.recordPayment),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
