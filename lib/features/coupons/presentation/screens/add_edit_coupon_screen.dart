import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/utils/store_name.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/coupons/domain/entities/coupon.dart';
import 'package:delivery_manager/features/coupons/domain/entities/delivery_zone.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/customer_picker_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaigns_screen.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_labels.dart';
import 'package:delivery_manager/features/coupons/presentation/widgets/coupon_rules_fields.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// Screen for creating or editing a coupon.
class AddEditCouponScreen extends StatefulWidget {
  final Coupon? coupon;
  final String discountTarget;

  /// A new code made from a campaign's page starts in that campaign
  final int? campaignId;
  final String? campaignName;

  /// Several codes at once for that campaign (the owner's ask, 2026-12-30),
  /// alike but for their code, and active from their first day
  final bool several;

  const AddEditCouponScreen({
    super.key,
    this.coupon,
    this.discountTarget = 'subtotal',
    this.campaignId,
    this.campaignName,
    this.several = false,
  });

  bool get isEditing => coupon != null;

  @override
  State<AddEditCouponScreen> createState() => _AddEditCouponScreenState();
}

class _AddEditCouponScreenState extends State<AddEditCouponScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeController;
  late final TextEditingController _valueController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _maxUsesTotalController;
  late final TextEditingController _maxUsesPerCustomerController;
  late final TextEditingController _minOrderValueController;
  late final TextEditingController _maxDiscountAmountController;
  late final TextEditingController _maxOrderValueController;
  late final TextEditingController _maxDishesController;

  // Several codes: how many the server makes up and their start, or those
  // typed here
  static const _mostCodes = 500;
  final _countController = TextEditingController();
  final _prefixController = TextEditingController();
  final _typedCodesController = TextEditingController();
  bool _typesCodes = false;

  String _selectedType = 'percentage';
  String _selectedStatus = 'draft';
  DateTime _startDate = clock.now();
  DateTime _endDate = clock.now().add(const Duration(days: 30));
  late String _discountTarget;
  bool _isStackable = false;
  bool _isFirstOrderOnly = false;
  PickedCustomer? _customer;
  PickedCampaign? _campaign;

  int? _selectedRestaurantId;

  // Selected delivery zone IDs
  Set<int> _selectedDeliveryZoneIds = {};

  bool _hasChanges = false;

  /// The colour of the form's boxes: white in light mode, dark mode's own
  /// in dark mode (white boxes showed its light text white on white).
  Color get _boxColour => Theme.of(context).colorScheme.surfaceContainerLowest;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.coupon?.code ?? '');
    _valueController = TextEditingController(
      text: widget.coupon?.value.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.coupon?.description ?? '',
    );
    _maxUsesTotalController = TextEditingController(
      // A made-up code is for one person
      text: widget.several
          ? '1'
          : widget.coupon?.maxUsesTotal?.toString() ?? '',
    );
    _maxUsesPerCustomerController = TextEditingController(
      text: widget.coupon?.maxUsesPerCustomer?.toString() ?? '',
    );
    _minOrderValueController = TextEditingController(
      text: widget.coupon?.minOrderValue?.toString() ?? '',
    );
    _maxDiscountAmountController = TextEditingController(
      text: widget.coupon?.maxDiscountAmount?.toString() ?? '',
    );
    _maxOrderValueController = TextEditingController(
      text: widget.coupon?.maxOrderValue?.toString() ?? '',
    );
    // A coupon for one dish only, made before the maximum, opens with 1
    final coupon = widget.coupon;
    final maxDishes =
        coupon?.maxDishes ?? (coupon?.isSingleDish == true ? 1 : null);
    _maxDishesController = TextEditingController(
      text: maxDishes?.toString() ?? '',
    );
    if (coupon?.campaignId ?? widget.campaignId case final campaignId?) {
      _campaign = (
        id: campaignId,
        name: coupon?.campaignName ?? widget.campaignName ?? '#$campaignId',
      );
    }
    final customerId = coupon?.customerId;
    if (customerId != null) {
      _customer = (
        id: customerId,
        name: coupon!.customerName ?? '#$customerId',
        phone: coupon.customerPhone ?? '',
      );
    }

    if (widget.coupon != null) {
      _selectedType = widget.coupon!.type;
      _selectedStatus = widget.coupon!.status;
      _startDate = widget.coupon!.startDate;
      _endDate = widget.coupon!.endDate;
      _discountTarget = widget.coupon!.discountTarget;
      // Load selected zone IDs from existing coupon
      _selectedDeliveryZoneIds = widget.coupon!.deliveryZoneIds.toSet();
      _selectedRestaurantId = widget.coupon!.restaurantId;
      _isStackable = widget.coupon!.isStackable;
      _isFirstOrderOnly = widget.coupon!.isFirstOrderOnly;
    } else {
      _discountTarget = widget.discountTarget;
      if (widget.several) _selectedStatus = 'active';
    }

    // Add listeners to track changes
    _codeController.addListener(_onFieldChanged);
    _valueController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
    _maxUsesTotalController.addListener(_onFieldChanged);
    _maxUsesPerCustomerController.addListener(_onFieldChanged);
    _minOrderValueController.addListener(_onFieldChanged);
    _maxDiscountAmountController.addListener(_onFieldChanged);
    _maxOrderValueController.addListener(_onFieldChanged);
    _maxDishesController.addListener(_onFieldChanged);
    _countController.addListener(_onFieldChanged);
    _prefixController.addListener(_onFieldChanged);
    _typedCodesController.addListener(_onFieldChanged);

    // Load coupon zones and restaurants
    context.read<CouponsBloc>().add(const LoadDeliveryZonesEvent());
    context.read<CouponsBloc>().add(const LoadRestaurantsEvent());
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _descriptionController.dispose();
    _maxUsesTotalController.dispose();
    _maxUsesPerCustomerController.dispose();
    _minOrderValueController.dispose();
    _maxDiscountAmountController.dispose();
    _maxOrderValueController.dispose();
    _maxDishesController.dispose();
    _countController.dispose();
    _prefixController.dispose();
    _typedCodesController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final localizations = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.discardChanges),
        content: Text(localizations.unsavedChangesMessage),
        actions: [
          EqualButtonRow(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                child: Text(localizations.discard),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(localizations.cancel),
              ),
            ],
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final initialDate = isStartDate ? _startDate : _endDate;
    // A coupon that has started keeps its day: the calendar refused a
    // start before today
    final today = clock.now();
    final firstDate = !isStartDate
        ? _startDate
        : initialDate.isBefore(today)
        ? initialDate
        : today;
    final latest = today.add(const Duration(days: 365 * 2));
    final lastDate = initialDate.isAfter(latest) ? initialDate : latest;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF781F),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ensure end date is after start date
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
        _hasChanges = true;
      });
    }
  }

  /// The codes typed, one per line (or between spaces or commas).
  List<String> get _typedCodes => _typedCodesController.text
      .toUpperCase()
      .split(RegExp(r'[\s,;،]+'))
      .where((code) => code.isNotEmpty)
      .toList();

  /// What is wrong with the codes typed, naming them.
  String? _typedCodesError(AppLocalizations localizations) {
    final codes = _typedCodes;
    if (codes.isEmpty) return localizations.pleaseEnterCouponCode;
    final allowed = RegExp(r'^[A-Z0-9]{3,50}$');
    final wrong = codes.where((code) => !allowed.hasMatch(code));
    if (wrong.isNotEmpty) return localizations.codesWrong(wrong.join(', '));
    final seen = <String>{};
    final repeated = codes.where((code) => !seen.add(code)).toSet();
    if (repeated.isNotEmpty) {
      return localizations.codesRepeated(repeated.join(', '));
    }
    return codes.length > _mostCodes
        ? localizations.codesAtMost(_mostCodes)
        : null;
  }

  /// Asks once before several codes are made: there is no way to undo it but
  /// one by one.
  Future<bool> _confirmCodes(int count, int value, int? uses) async {
    final localizations = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.createCodesQuestion(count)),
        content: Text(
          [
            '${codeDiscount(localizations, _selectedType, value)} · '
                '${codeKind(localizations, _discountTarget)}',
            localizations.usesOfEachCodeAre('${uses ?? localizations.noLimit}'),
            campaignDays(context, _startDate, _endDate),
          ].join('\n'),
        ),
        actions: [
          EqualButtonRow(
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(localizations.create),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(localizations.cancel),
              ),
            ],
          ),
        ],
      ),
    );
    return sure ?? false;
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final code = _codeController.text.trim().toUpperCase();
    final value = int.parse(_valueController.text.trim());
    final description = _descriptionController.text.trim();
    final maxUsesTotal = _maxUsesTotalController.text.isNotEmpty
        ? int.parse(_maxUsesTotalController.text.trim())
        : null;
    final maxUsesPerCustomer = _maxUsesPerCustomerController.text.isNotEmpty
        ? int.parse(_maxUsesPerCustomerController.text.trim())
        : null;
    final minOrderValue = _minOrderValueController.text.isNotEmpty
        ? int.parse(_minOrderValueController.text.trim())
        : null;
    final maxDiscountAmount = _maxDiscountAmountController.text.isNotEmpty
        ? int.parse(_maxDiscountAmountController.text.trim())
        : null;
    final maxOrderValue = int.tryParse(_maxOrderValueController.text.trim());
    final maxDishes = int.tryParse(_maxDishesController.text.trim());

    // Get zone IDs list (empty list if none selected)
    final deliveryZoneIds = _selectedDeliveryZoneIds.isNotEmpty
        ? _selectedDeliveryZoneIds.toList()
        : <int>[];

    final codes = widget.several && _typesCodes ? _typedCodes : null;
    final count = widget.several && !_typesCodes
        ? int.parse(_countController.text)
        : null;
    if (widget.several) {
      final sure = await _confirmCodes(
        codes?.length ?? count!,
        value,
        maxUsesTotal,
      );
      if (!sure || !mounted) return;
    }

    if (widget.isEditing) {
      context.read<CouponsBloc>().add(
        UpdateCouponEvent(
          id: widget.coupon!.id,
          code: code,
          type: _selectedType,
          value: value,
          status: _selectedStatus,
          startDate: _startDate,
          endDate: _endDate,
          restaurantId: _selectedRestaurantId,
          discountTarget: _discountTarget,
          maxUsesTotal: maxUsesTotal,
          maxUsesPerCustomer: maxUsesPerCustomer,
          minOrderValue: minOrderValue,
          maxDiscountAmount: maxDiscountAmount,
          description: description.isNotEmpty ? description : null,
          deliveryZoneIds: deliveryZoneIds,
          maxDishes: maxDishes,
          maxOrderValue: maxOrderValue,
          isStackable: _isStackable,
          isFirstOrderOnly: _isFirstOrderOnly,
          customerId: _customer?.id,
          campaignId: _campaign?.id,
        ),
      );
    } else {
      context.read<CouponsBloc>().add(
        CreateCouponEvent(
          code: widget.several ? null : code,
          codes: codes,
          count: count,
          prefix: count == null || _prefixController.text.isEmpty
              ? null
              : _prefixController.text.toUpperCase(),
          type: _selectedType,
          value: value,
          status: _selectedStatus,
          startDate: _startDate,
          endDate: _endDate,
          restaurantId: _selectedRestaurantId,
          discountTarget: _discountTarget,
          maxUsesTotal: maxUsesTotal,
          maxUsesPerCustomer: maxUsesPerCustomer,
          minOrderValue: minOrderValue,
          maxDiscountAmount: maxDiscountAmount,
          description: description.isNotEmpty ? description : null,
          deliveryZoneIds: deliveryZoneIds,
          maxDishes: maxDishes,
          maxOrderValue: maxOrderValue,
          isStackable: _isStackable,
          isFirstOrderOnly: _isFirstOrderOnly,
          customerId: _customer?.id,
          campaignId: _campaign?.id,
        ),
      );
    }
  }

  /// The zones page has its own bloc: back from it, the zones are asked for
  /// again. It looked for this page's bloc and found none (an error page).
  Future<void> _manageZones() async {
    final bloc = context.read<CouponsBloc>();
    await Navigator.of(context).pushNamed(AppRoutes.deliveryZones);
    if (mounted) bloc.add(const LoadDeliveryZonesEvent());
  }

  void _toggleZone(int zoneId) {
    setState(() {
      if (_selectedDeliveryZoneIds.contains(zoneId)) {
        _selectedDeliveryZoneIds.remove(zoneId);
      } else {
        _selectedDeliveryZoneIds.add(zoneId);
      }
      _hasChanges = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) {
            Navigator.pop(context);
          }
        }
      },
      child: BlocListener<CouponsBloc, CouponsState>(
        // Only on the status change itself: after a save the list reloads, and
        // its first state still carries success. Without this the closed form's
        // listener fired again and popped the list too (back to the home page).
        listenWhen: (previous, current) =>
            previous.operationStatus != current.operationStatus,
        listener: (context, state) {
          if (state.operationStatus == CouponOperationStatus.success) {
            Navigator.pop(context, true);
          } else if (state.operationStatus == CouponOperationStatus.failure &&
              state.operationMessage != null) {
            // In the manager's language (the network's failures were English)
            ErrorSnackBar.show(context, state.operationMessage!);
          }
        },
        child: Scaffold(
          backgroundColor: isDark ? null : Colors.grey.shade50,
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.several
                    ? localizations.severalCodes
                    : widget.isEditing
                    ? localizations.editCoupon
                    : localizations.newCoupon,
              ),
            ),
            backgroundColor: isDark ? Colors.black : Colors.white,
            foregroundColor: isDark ? Colors.white : Colors.black,
            elevation: 0,
            actions: [
              BlocBuilder<CouponsBloc, CouponsState>(
                builder: (context, state) {
                  final isLoading =
                      state.operationStatus == CouponOperationStatus.loading;
                  return TextButton(
                    onPressed: isLoading ? null : _onSave,
                    child: isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white
                                  : const Color(0xFFFF8A32),
                            ),
                          )
                        : Text(
                            widget.isEditing
                                ? localizations.update
                                : localizations.create,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.primary,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  );
                },
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Code field, or how several are made
                  if (widget.several)
                    ..._buildSeveralCodes()
                  else ...[
                    _buildSectionTitle(localizations.couponCode),
                    TextFormField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: _inputDecoration(
                        hint: localizations.couponCodeHint,
                        prefixIcon: Icons.local_offer,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[A-Za-z0-9]'),
                        ),
                        LengthLimitingTextInputFormatter(50),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localizations.pleaseEnterCouponCode;
                        }
                        if (value.trim().length < 3) {
                          return localizations.codeMinLength;
                        }
                        return null;
                      },
                    ),
                  ],
                  SizedBox(height: 3.h),

                  // Discount type and value
                  _buildSectionTitle(localizations.discount),
                  Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: _inputDecoration(
                          hint: localizations.type,
                          prefixIcon: Icons.discount,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'percentage',
                            child: Text(localizations.percentage),
                          ),
                          DropdownMenuItem(
                            value: 'fixed_amount',
                            child: Text(localizations.fixedAmount),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedType = value;
                              _hasChanges = true;
                            });
                          }
                        },
                      ),
                      SizedBox(height: 2.h),
                      TextFormField(
                        controller: _valueController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.value,
                          suffix: _selectedType == 'percentage'
                              ? '%'
                              : localizations.dzd,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return localizations.required;
                          }
                          final intValue = int.tryParse(value.trim());
                          if (intValue == null || intValue < 1) {
                            return localizations.min1;
                          }
                          if (_selectedType == 'percentage' &&
                              intValue > 100) {
                            return localizations.max100Percent;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Discount target (read-only)
                  _buildSectionTitle(localizations.discountAppliesTo),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: _discountTarget == 'final_total'
                          ? Colors.amber.shade50
                          : _boxColour,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _discountTarget == 'final_total'
                            ? Colors.amber.shade400
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _discountTarget == 'delivery_fee'
                              ? Icons.local_shipping
                              : _discountTarget == 'final_total'
                              ? Icons.stars_rounded
                              : Icons.receipt_long,
                          color: _discountTarget == 'final_total'
                              ? Colors.amber[700]
                              : Colors.grey.shade600,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            _discountTarget == 'delivery_fee'
                                ? localizations.deliveryFee
                                : _discountTarget == 'final_total'
                                ? localizations.finalTotalGlobal
                                : localizations.orderSubtotal,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: _discountTarget == 'final_total'
                                  ? Colors.amber[800]
                                  : Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),

                  // Status
                  if (!widget.several) ...[
                    _buildSectionTitle(localizations.status),
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: _inputDecoration(
                        hint: localizations.status,
                        prefixIcon: Icons.flag,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'draft',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_note,
                                color: Theme.of(context).colorScheme.primary,
                                size: 18.sp,
                              ),
                              SizedBox(width: 2.w),
                              Text(localizations.draft),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'active',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: ThemeColors.success(context),
                                size: 18.sp,
                              ),
                              SizedBox(width: 2.w),
                              Text(localizations.active),
                            ],
                          ),
                        ),
                        if (widget.isEditing)
                          DropdownMenuItem(
                            value: 'disabled',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.pause_circle,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(localizations.disabled),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedStatus = value;
                            _hasChanges = true;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 3.h),
                  ],

                  // Validity dates
                  _buildSectionTitle(localizations.validityPeriod),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateField(
                          label: localizations.startDate,
                          date: _startDate,
                          onTap: () => _selectDate(context, true),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: _buildDateField(
                          label: localizations.endDate,
                          date: _endDate,
                          onTap: () => _selectDate(context, false),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Restaurant targeting
                  _buildSectionTitle(localizations.restaurantOptional),
                  _buildRestaurantSelector(),
                  SizedBox(height: 3.h),

                  // Coupon Zones
                  _buildSectionTitle(
                    localizations.couponZonesOptional,
                    action: IconButton(
                      icon: Icon(
                        Icons.add_circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onPressed: _manageZones,
                      tooltip: localizations.manageZones,
                    ),
                  ),
                  _buildZonesSection(),
                  SizedBox(height: 3.h),

                  // Usage limits
                  _buildSectionTitle(localizations.usageLimitsOptional),
                  Column(
                    children: [
                      TextFormField(
                        controller: _maxUsesTotalController,
                        keyboardType: TextInputType.number,
                        decoration:
                            _inputDecoration(
                              hint: widget.several
                                  ? null
                                  : localizations.totalUses,
                              prefixIcon: Icons.all_inclusive,
                            ).copyWith(
                              // Filled in already, so a hint would not show
                              labelText: widget.several
                                  ? localizations.usesOfEachCode
                                  : null,
                              helperText: widget.several
                                  ? localizations.emptyNoLimit
                                  : null,
                            ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final intValue = int.tryParse(value);
                            if (intValue == null || intValue < 1) {
                              return localizations.min1;
                            }
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.h),
                      TextFormField(
                        controller: _maxUsesPerCustomerController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.perCustomer,
                          prefixIcon: Icons.person,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final intValue = int.tryParse(value);
                            if (intValue == null || intValue < 1) {
                              return localizations.min1;
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Order constraints
                  _buildSectionTitle(localizations.orderConstraintsOptional),
                  Column(
                    children: [
                      TextFormField(
                        controller: _minOrderValueController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.minOrderDzd,
                          prefixIcon: Icons.shopping_cart,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      SizedBox(height: 2.h),
                      TextFormField(
                        controller: _maxDiscountAmountController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.maxDiscountDzd,
                          prefixIcon: Icons.money,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      SizedBox(height: 2.h),
                      // Measured as the minimum is (the whole order's total
                      // so far for a whole-order coupon, the dishes otherwise)
                      TextFormField(
                        controller: _maxOrderValueController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.maxOrderDzd,
                          prefixIcon: Icons.remove_shopping_cart_outlined,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          final maximum = int.tryParse(value ?? '');
                          if (maximum == null) return null;
                          if (maximum < 1) return localizations.min1;
                          final minimum = int.tryParse(
                            _minOrderValueController.text.trim(),
                          );
                          return minimum != null && maximum < minimum
                              ? localizations.maxOrderBelowMin
                              : null;
                        },
                      ),
                      SizedBox(height: 2.h),
                      // Quantities counted; 1 is "one dish only"
                      TextFormField(
                        controller: _maxDishesController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          hint: localizations.maxDishesInOrder,
                          prefixIcon: Icons.restaurant_menu,
                        ).copyWith(helperText: localizations.maxDishesHelp),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        validator: (value) {
                          final maximum = int.tryParse(value ?? '');
                          return maximum != null && maximum < 1
                              ? localizations.min1
                              : null;
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Who may use it (the owner's ask, 2026-12-09)
                  _buildSectionTitle(localizations.whoCanUseIt),
                  if (!widget.several) ...[
                    CouponCustomerChoice(
                      customer: _customer,
                      boxColour: _boxColour,
                      onChanged: (customer) => setState(() {
                        _customer = customer;
                        _hasChanges = true;
                      }),
                    ),
                    SizedBox(height: 2.h),
                  ],
                  _buildRuleSwitch(
                    id: 'coupon.first_order_only',
                    title: localizations.firstOrderOnly,
                    hint: localizations.firstOrderOnlyHint,
                    value: _isFirstOrderOnly,
                    onChanged: (value) => _isFirstOrderOnly = value,
                  ),
                  SizedBox(height: 2.h),
                  _buildRuleSwitch(
                    id: 'coupon.stackable',
                    title: localizations.canBeCombined,
                    hint: localizations.canBeCombinedHint,
                    value: _isStackable,
                    onChanged: (value) => _isStackable = value,
                  ),
                  SizedBox(height: 3.h),

                  // The campaign whose results count it
                  if (!widget.several) ...[
                    _buildSectionTitle(localizations.campaignOptional),
                    CouponCampaignChoice(
                      campaign: _campaign,
                      boxColour: _boxColour,
                      onChanged: (campaign) => setState(() {
                        _campaign = campaign;
                        _hasChanges = true;
                      }),
                    ),
                    SizedBox(height: 3.h),
                  ],

                  // Description
                  _buildSectionTitle(localizations.descriptionOptional),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: _inputDecoration(
                      hint: localizations.internalNoteHint,
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How several codes are made: made up by the server, or typed here.
  List<Widget> _buildSeveralCodes() {
    final localizations = AppLocalizations.of(context)!;
    return [
      if (_typesCodes) ...[
        _buildSectionTitle(localizations.campaignCodes),
        TextFormField(
          key: const ValueKey('coupon.codes'),
          controller: _typedCodesController,
          minLines: 4,
          maxLines: 8,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          decoration: _inputDecoration(
            hint: 'FB10\nINSTA10',
          ).copyWith(helperText: localizations.oneCodePerLine),
          validator: (_) => _typedCodesError(localizations),
        ),
      ] else ...[
        _buildSectionTitle(localizations.howManyCodes),
        TextFormField(
          key: const ValueKey('coupon.count'),
          controller: _countController,
          keyboardType: TextInputType.number,
          decoration: _inputDecoration(
            hint: localizations.fromOneTo(_mostCodes),
            prefixIcon: Icons.tag,
          ),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            final count = int.tryParse(value ?? '') ?? 0;
            return count < 1 || count > _mostCodes
                ? localizations.fromOneTo(_mostCodes)
                : null;
          },
        ),
        SizedBox(height: 2.h),
        _buildSectionTitle(localizations.codesStart),
        Semantics(
          identifier: 'coupon.prefix',
          container: true,
          child: TextFormField(
            key: const ValueKey('coupon.prefix'),
            controller: _prefixController,
            textCapitalization: TextCapitalization.characters,
            decoration: _inputDecoration(
              prefixIcon: Icons.local_offer,
            ).copyWith(helperText: localizations.codesStartHelp),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(10),
            ],
          ),
        ),
      ],
      SizedBox(height: 2.h),
      _buildRuleSwitch(
        id: 'coupon.type_codes',
        title: localizations.typeCodesMyself,
        hint: localizations.typeCodesMyselfHint,
        value: _typesCodes,
        onChanged: (value) {
          _typesCodes = value;
          // A typed code is for many people: those of a channel, of a flyer
          _maxUsesTotalController.text = value ? '' : '1';
        },
      ),
    ];
  }

  Widget _buildZonesSection() {
    return BlocBuilder<CouponsBloc, CouponsState>(
      builder: (context, state) {
        final localizations = AppLocalizations.of(context)!;
        if (state.isLoadingZones) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: _boxColour,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : const Color(0xFFFF8A32),
                ),
              ),
            ),
          );
        }

        if (state.zonesErrorMessage != null) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: _boxColour,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade400),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    ErrorMessageMapper.getUserFriendlyMessage(
                      state.zonesErrorMessage!,
                      localizations,
                    ),
                    style: TextStyle(color: Colors.red.shade600),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CouponsBloc>().add(
                      const LoadDeliveryZonesEvent(),
                    );
                  },
                  child: Text(localizations.retry),
                ),
              ],
            ),
          );
        }

        if (state.deliveryZones.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey.shade700),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        localizations.noCouponZonesAvailable,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                TextButton.icon(
                  onPressed: _manageZones,
                  icon: Icon(Icons.add_location_alt),
                  label: Text(localizations.manageZones),
                  style: TextButton.styleFrom(
                    foregroundColor: ThemeColors.brandOrangeOnLight,
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: _boxColour,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(3.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Colors.grey.shade500,
                      size: 18.sp,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      _selectedDeliveryZoneIds.isEmpty
                          ? localizations.selectZonesInfo
                          : localizations.zonesSelected(
                              _selectedDeliveryZoneIds.length,
                            ),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...state.deliveryZones.map((zone) => _buildZoneItem(zone)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRestaurantSelector() {
    return BlocBuilder<CouponsBloc, CouponsState>(
      builder: (context, state) {
        final localizations = AppLocalizations.of(context)!;
        if (state.isLoadingRestaurants && state.restaurants.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: _boxColour,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : const Color(0xFFFF8A32),
                ),
              ),
            ),
          );
        }

        if (state.restaurantsErrorMessage != null &&
            state.restaurants.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: _boxColour,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade400),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    ErrorMessageMapper.getUserFriendlyMessage(
                      state.restaurantsErrorMessage!,
                      localizations,
                    ),
                    style: TextStyle(color: Colors.red.shade600),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<CouponsBloc>().add(
                      const LoadRestaurantsEvent(refresh: true),
                    );
                  },
                  child: Text(localizations.retry),
                ),
              ],
            ),
          );
        }

        if (state.restaurants.isEmpty) {
          return Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey.shade700),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    localizations.noRestaurantsAvailable,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final restaurantItems = state.restaurants
            .map((restaurant) {
              final idRaw = restaurant['id'];
              final id = idRaw is int
                  ? idRaw
                  : int.tryParse(idRaw?.toString() ?? '');
              if (id == null) return null;
              final name = restaurantLabel(
                localizations,
                restaurant['name']?.toString() ?? '#$id',
                restaurant['store_type'] == 'store',
              );
              return DropdownMenuItem<int?>(
                value: id,
                child: Text(name, overflow: TextOverflow.ellipsis),
              );
            })
            .whereType<DropdownMenuItem<int?>>()
            .toList();

        final selectedId = _selectedRestaurantId;
        final hasSelected =
            selectedId != null &&
            restaurantItems.any((item) => item.value == selectedId);
        if (selectedId != null && !hasSelected) {
          restaurantItems.insert(
            0,
            DropdownMenuItem<int?>(
              value: selectedId,
              child: Text(
                restaurantLabel(
                  localizations,
                  widget.coupon?.restaurantName ??
                      localizations.selectedRestaurant,
                  widget.coupon?.isStore ?? false,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }

        return DropdownButtonFormField<int?>(
          value: _selectedRestaurantId,
          isExpanded: true,
          decoration: _inputDecoration(
            hint: localizations.allRestaurantsGlobal,
            prefixIcon: Icons.restaurant,
          ),
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(localizations.allRestaurantsGlobal),
              ),
            ),
            ...restaurantItems,
          ],
          onChanged: (value) {
            setState(() {
              _selectedRestaurantId = value;
              _hasChanges = true;
            });
          },
        );
      },
    );
  }

  Widget _buildZoneItem(DeliveryZone zone) {
    final localizations = AppLocalizations.of(context)!;
    final isSelected = _selectedDeliveryZoneIds.contains(zone.id);
    return InkWell(
      onTap: () => _toggleZone(zone.id),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (_) => _toggleZone(zone.id),
              activeColor: const Color(0xFFFF781F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          zone.name,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFFFF781F)
                                : Theme.of(context).brightness ==
                                      Brightness.dark
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (zone.description != null && zone.description!.isNotEmpty)
                    Text(
                      zone.description!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (zone.radiusKm != null)
                    Padding(
                      padding: EdgeInsets.only(top: 0.5.h),
                      child: Text(
                        '${zone.radiusKm!.toStringAsFixed(1)} ${localizations.kmRadius}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A yes-or-no rule of the coupon, with what it means under it.
  Widget _buildRuleSwitch({
    required String id,
    required String title,
    required String hint,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Semantics(
      identifier: id,
      container: true,
      child: SwitchListTile(
        value: value,
        onChanged: (value) => setState(() {
          onChanged(value);
          _hasChanges = true;
        }),
        title: Text(title),
        subtitle: Text(hint),
        tileColor: _boxColour,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {Widget? action}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? hint,
    IconData? prefixIcon,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: Colors.grey.shade500)
          : null,
      suffixText: suffix,
      filled: true,
      fillColor: _boxColour,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFF781F), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    // In the manager's language ("12 sept. 2026", not "Sep 12, 2026")
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: _boxColour,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: Colors.grey.shade500,
              size: 18.sp,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    dateFormat.format(date),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
