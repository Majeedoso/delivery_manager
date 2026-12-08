import 'package:flutter/material.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/zones_map.dart';
import 'package:delivery_manager/features/coupons/domain/entities/delivery_zone.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:latlong2/latlong.dart';

/// Screen for managing coupon zones.
class DeliveryZonesScreen extends StatefulWidget {
  const DeliveryZonesScreen({super.key});

  @override
  State<DeliveryZonesScreen> createState() => _DeliveryZonesScreenState();
}

class _DeliveryZonesScreenState extends State<DeliveryZonesScreen> {
  @override
  void initState() {
    super.initState();
    // Load zones when screen opens
    context.read<CouponsBloc>().add(const LoadDeliveryZonesEvent());
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.couponZones),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: _openMap,
            tooltip: localizations.drawZonesOnMap,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showZoneDialog(),
            tooltip: localizations.addZone,
          ),
        ],
      ),
      body: BlocConsumer<CouponsBloc, CouponsState>(
        listenWhen: (previous, current) =>
            previous.zoneOperationStatus != current.zoneOperationStatus,
        listener: (context, state) {
          // A saved zone shows in the list (the success was said in English);
          // a failure is said in the manager's language
          if (state.zoneOperationStatus == ZoneOperationStatus.failure) {
            ErrorSnackBar.show(
              context,
              state.zoneOperationMessage ??
                  AppLocalizations.of(context)!.errorOccurred,
            );
          }
        },
        builder: (context, state) {
          if (state.isLoadingZones) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFFFF8A32),
              ),
            );
          }

          if (state.zonesErrorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red.shade400,
                    size: 48,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    ErrorMessageMapper.getUserFriendlyMessage(
                      state.zonesErrorMessage!,
                      localizations,
                    ),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 14.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 2.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CouponsBloc>().add(
                        const LoadDeliveryZonesEvent(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeColors.brandOrange,
                    ),
                    child: Text(localizations.retry),
                  ),
                ],
              ),
            );
          }

          if (state.deliveryZones.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 64,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    localizations.noCouponZonesYet,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    localizations.createZonesToRestrict,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 3.h),
                  ElevatedButton.icon(
                    onPressed: () => _showZoneDialog(),
                    icon: const Icon(Icons.add),
                    label: Text(localizations.createZone),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeColors.brandOrange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 1.5.h,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<CouponsBloc>().add(const LoadDeliveryZonesEvent());
            },
            color: const Color(0xFFFF781F),
            child: ListView.separated(
              padding: EdgeInsets.all(4.w),
              itemCount: state.deliveryZones.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final zone = state.deliveryZones[index];
                return _buildZoneCard(zone);
              },
            ),
          );
        },
      ),
      floatingActionButton: Semantics(
        identifier: 'coupon_zones.add',
        container: true,
        child: FloatingActionButton(
          onPressed: () => _showZoneDialog(),
          backgroundColor: ThemeColors.brandOrange,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildZoneCard(DeliveryZone zone) {
    final localizations = AppLocalizations.of(context)!;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _showZoneDialog(zone: zone),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF781F).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.location_on,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.name,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showZoneDialog(zone: zone);
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(zone);
                      }
                    },
                    itemBuilder: (context) {
                      final localizations = AppLocalizations.of(context)!;
                      return [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              const Icon(Icons.edit, size: 20),
                              const SizedBox(width: 8),
                              Text(localizations.edit),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete,
                                size: 20,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                localizations.delete,
                                style: TextStyle(color: Theme.of(context).colorScheme.error),
                              ),
                            ],
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              if (zone.description != null && zone.description!.isNotEmpty) ...[
                SizedBox(height: 1.5.h),
                Text(
                  zone.description!,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (zone.hasLocation) ...[
                SizedBox(height: 1.5.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.gps_fixed,
                        size: 14.sp,
                        color: Colors.grey.shade600,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '${zone.latitude!.toStringAsFixed(4)}, ${zone.longitude!.toStringAsFixed(4)}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey.shade700,
                          fontFamily: 'monospace',
                        ),
                      ),
                      if (zone.radiusKm != null) ...[
                        SizedBox(width: 3.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.w,
                            vertical: 0.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF781F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${zone.radiusKm!.toStringAsFixed(1)} ${localizations.km}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: ThemeColors.brandOrangeOnLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The zones on a map, where they are drawn (the owner's ask, 2026-11-21):
  /// a zone moved or resized there is sent as it is, a new circle is named in
  /// the form, its centre and radius filled in.
  void _openMap() {
    final bloc = context.read<CouponsBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          final localizations = AppLocalizations.of(context)!;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Scaffold(
            appBar: AppBar(
              title: Text(localizations.couponZones),
              backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: BlocBuilder<CouponsBloc, CouponsState>(
              bloc: bloc,
              builder: (context, state) {
                DeliveryZone zoneOf(ZoneCircle circle) => state.deliveryZones
                    .firstWhere((zone) => zone.id == circle.id);
                return ZonesMap(
                  zones: [
                    // A zone with no centre can't be drawn: the list shows it
                    for (final zone in state.deliveryZones)
                      if (zone.hasLocation && zone.radiusKm != null)
                        ZoneCircle(
                          id: zone.id,
                          name: zone.name,
                          centre: LatLng(zone.latitude!, zone.longitude!),
                          radiusKm: zone.radiusKm!,
                          isActive: zone.isActive,
                        ),
                  ],
                  color: ThemeColors.brandOrange,
                  onSave: (circle, centre, radiusKm) {
                    if (circle == null) {
                      _showZoneDialog(centre: centre, radiusKm: radiusKm);
                      return;
                    }
                    final zone = zoneOf(circle);
                    bloc.add(
                      UpdateDeliveryZoneEvent(
                        id: zone.id,
                        name: zone.name,
                        description: zone.description,
                        latitude: centre.latitude,
                        longitude: centre.longitude,
                        radiusKm: radiusKm,
                      ),
                    );
                  },
                  onDelete: (circle) =>
                      _showDeleteConfirmation(zoneOf(circle)),
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// The form for a new zone, or for [zone]; a circle drawn on the map brings
  /// its [centre] and [radiusKm].
  void _showZoneDialog({
    DeliveryZone? zone,
    LatLng? centre,
    double? radiusKm,
  }) {
    final isEditing = zone != null;
    final nameController = TextEditingController(text: zone?.name ?? '');
    final descController = TextEditingController(text: zone?.description ?? '');
    final latController = TextEditingController(
      text: (centre?.latitude ?? zone?.latitude)?.toString() ?? '',
    );
    final lngController = TextEditingController(
      text: (centre?.longitude ?? zone?.longitude)?.toString() ?? '',
    );
    final radiusController = TextEditingController(
      text: (radiusKm ?? zone?.radiusKm)?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        final localizations = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(
            isEditing ? localizations.editZone : localizations.createZone,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: localizations.zoneNameRequired,
                    hintText: localizations.zoneNameHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 2.h),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: localizations.description,
                    hintText: localizations.optionalDescription,
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: latController,
                        decoration: InputDecoration(
                          labelText: localizations.latitude,
                          hintText: localizations.latitudeHint,
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^-?\d*\.?\d*$'),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: TextField(
                        controller: lngController,
                        decoration: InputDecoration(
                          labelText: localizations.longitude,
                          hintText: localizations.longitudeHint,
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^-?\d*\.?\d*$'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                TextField(
                  controller: radiusController,
                  decoration: InputDecoration(
                    labelText: localizations.radiusKm,
                    hintText: localizations.radiusHint,
                    border: const OutlineInputBorder(),
                    suffixText: localizations.km,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            EqualButtonRow(
              children: [
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(localizations.zoneNameIsRequired),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final lat = double.tryParse(latController.text.trim());
                    final lng = double.tryParse(lngController.text.trim());
                    final radius = double.tryParse(radiusController.text.trim());

                    if (isEditing) {
                      this.context.read<CouponsBloc>().add(
                        UpdateDeliveryZoneEvent(
                          id: zone.id,
                          name: name,
                          description: descController.text.trim().isEmpty
                              ? null
                              : descController.text.trim(),
                          latitude: lat,
                          longitude: lng,
                          radiusKm: radius,
                        ),
                      );
                    } else {
                      this.context.read<CouponsBloc>().add(
                        CreateDeliveryZoneEvent(
                          name: name,
                          description: descController.text.trim().isEmpty
                              ? null
                              : descController.text.trim(),
                          latitude: lat,
                          longitude: lng,
                          radiusKm: radius,
                        ),
                      );
                    }

                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeColors.brandOrange,
                  ),
                  child: Text(
                    isEditing ? localizations.update : localizations.create,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(localizations.cancel),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(DeliveryZone zone) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final localizations = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(localizations.deleteZone),
          content: Text(localizations.deleteZoneConfirmation(zone.name)),
          actions: [
            EqualButtonRow(
              children: [
                ElevatedButton(
                  onPressed: () {
                    context.read<CouponsBloc>().add(
                      DeleteDeliveryZoneEvent(id: zone.id),
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: Text(localizations.delete),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(localizations.cancel),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
