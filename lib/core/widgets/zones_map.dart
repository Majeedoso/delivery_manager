import 'dart:math' show Point;

import 'package:delivery_manager/core/services/public_settings_service.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A zone as the map draws it: the delivery zones and the coupon zones are
/// both a centre and a radius.
class ZoneCircle {
  final int id;
  final String name;
  final LatLng centre;
  final double radiusKm;
  final bool isActive;

  const ZoneCircle({
    required this.id,
    required this.name,
    required this.centre,
    required this.radiusKm,
    this.isActive = true,
  });
}

/// A page's zones drawn on a map, made and changed with the bar under it (the
/// owner's ask, 2026-11-21): a new circle, a zone chosen by its name, dragged
/// or the map tapped to move it, − and + or a typed radius to size it. Nothing
/// reaches the server before Save: the page sends a zone changed, and asks a
/// new one's name in its own form.
class ZonesMap extends StatefulWidget {
  final List<ZoneCircle> zones;

  /// This kind of zone's colour (a zone switched off is grey).
  final Color color;

  /// Saves a circle: [zone] is null for a new one.
  final void Function(ZoneCircle? zone, LatLng centre, double radiusKm) onSave;

  /// Deletes a saved zone (the page asks first).
  final ValueChanged<ZoneCircle> onDelete;

  const ZonesMap({
    super.key,
    required this.zones,
    required this.color,
    required this.onSave,
    required this.onDelete,
  });

  /// The radius after a tap on − or +: steps of 100 m under 1 km, of 500 m
  /// from 1 km, from 0.1 to 100 km as the server takes it.
  static double resized(double km, {required bool larger}) {
    final step = (larger ? km < 1 : km <= 1) ? 0.1 : 0.5;
    final next = ((km + (larger ? step : -step)) * 10).round() / 10;
    return next.clamp(0.1, 100).toDouble();
  }

  @override
  State<ZonesMap> createState() => _ZonesMapState();
}

typedef _Draft = ({int? id, LatLng centre, double radiusKm});

class _ZonesMapState extends State<ZonesMap> {
  final _map = MapController();
  final _settings = sl<PublicSettingsService>();
  late String _token = _settings.mapToken;

  /// The circle chosen: a zone (its id), or a new one (no id), where it is
  /// being drawn.
  _Draft? _draft;

  /// The map's first frame is at the default spot, the zones are fitted
  /// after it: tiles wait for that, or they are fetched there for nothing.
  bool _ready = false;

  /// The fingers on the map: a second one makes a pinch the map's, even on
  /// the chosen circle.
  final _fingers = <int>{};

  static const _inactive = Color(0xFF616161);

  @override
  void initState() {
    super.initState();
    // A token the manager just changed is used at once
    _settings.refresh().then((_) {
      if (mounted && _settings.mapToken != _token) {
        setState(() => _token = _settings.mapToken);
      }
    });
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ZonesMap old) {
    super.didUpdateWidget(old);
    final draft = _draft;
    if (draft == null) return;
    if (draft.id != null) {
      if (_saved == null) _draft = null; // deleted
      return;
    }
    // The new circle, once the page saved it, is that zone
    final before = {for (final zone in old.zones) zone.id};
    final added = widget.zones.where((zone) => !before.contains(zone.id));
    if (added.length == 1) _draft = _draftOf(added.single);
  }

  /// The chosen zone as the server has it (null for a new circle).
  ZoneCircle? get _saved {
    final id = _draft?.id;
    return id == null
        ? null
        : widget.zones.where((zone) => zone.id == id).firstOrNull;
  }

  bool get _unsaved {
    final draft = _draft;
    if (draft == null) return false;
    final saved = _saved;
    return saved == null || !_same(saved, draft);
  }

  /// The server keeps 7 decimals of a degree and 2 of a kilometre.
  static bool _same(ZoneCircle zone, _Draft draft) =>
      (zone.centre.latitude - draft.centre.latitude).abs() < 1e-6 &&
      (zone.centre.longitude - draft.centre.longitude).abs() < 1e-6 &&
      (zone.radiusKm - draft.radiusKm).abs() < 1e-3;

  static _Draft _draftOf(ZoneCircle zone) =>
      (id: zone.id, centre: zone.centre, radiusKm: zone.radiusKm);

  /// To 11 cm: what the form shows, and the server keeps the same.
  static LatLng _rounded(LatLng point) => LatLng(
    (point.latitude * 1e6).round() / 1e6,
    (point.longitude * 1e6).round() / 1e6,
  );

  /// Shows every zone whole: each circle's north, east, south and west.
  static LatLngBounds _bounds(List<ZoneCircle> zones) =>
      LatLngBounds.fromPoints([
        for (final zone in zones)
          for (final bearing in const [0, 90, 180, -90])
            const Distance().offset(zone.centre, zone.radiusKm * 1000, bearing),
      ]);

  static CameraFit _fit(List<ZoneCircle> zones) => CameraFit.bounds(
    bounds: _bounds(zones),
    // Clear of the hint over the map's top (three lines once a circle is
    // chosen), which hid a zone's name there
    padding: const EdgeInsets.fromLTRB(32, 140, 32, 32),
    maxZoom: 16,
  );

  void _change({LatLng? centre, double? radiusKm}) {
    final draft = _draft!;
    setState(
      () => _draft = (
        id: draft.id,
        centre: centre == null ? draft.centre : _rounded(centre),
        radiusKm: radiusKm ?? draft.radiusKm,
      ),
    );
  }

  /// The chosen circle follows the finger dragging it.
  void _dragBy(Offset delta) {
    final draft = _draft;
    if (draft == null) return;
    final camera = _map.camera;
    final at = camera.latLngToScreenPoint(draft.centre);
    _change(
      centre: camera.pointToLatLng(Point(at.x + delta.dx, at.y + delta.dy)),
    );
  }

  /// The dot that resizes the chosen circle: on its edge, below right of its
  /// name, once the circle is wide enough on the screen to keep the two
  /// apart (null before).
  static LatLng? _dotOf(MapCamera camera, _Draft draft) {
    final dot = const Distance().offset(
      draft.centre,
      draft.radiusKm * 1000,
      135,
    );
    final reach =
        camera.latLngToScreenPoint(dot) -
        camera.latLngToScreenPoint(draft.centre);
    return reach.magnitude >= 48 ? dot : null;
  }

  /// The chosen circle's radius follows its dot, where the finger took it.
  void _resizeTo(Offset dot) {
    final draft = _draft;
    if (draft == null) return;
    final metres = const Distance().as(
      LengthUnit.Meter,
      draft.centre,
      _map.camera.pointToLatLng(Point(dot.dx, dot.dy)),
    );
    // To 10 m as the server keeps it, from 0.1 to 100 km as it takes it
    _change(radiusKm: ((metres / 10).round() / 100).clamp(0.1, 100).toDouble());
  }

  /// Whether the chosen circle may be let go: one not saved is asked about
  /// (Save keeps it chosen, and saves it).
  Future<bool> _mayDrop() async {
    if (!_unsaved) return true;
    final discard = await UnsavedChangesDialog.show(context, onSave: _save);
    return discard == true;
  }

  Future<void> _choose(ZoneCircle zone) async {
    if (zone.id == _draft?.id || !await _mayDrop() || !mounted) return;
    setState(() => _draft = _draftOf(zone));
  }

  Future<void> _add() async {
    if (!await _mayDrop() || !mounted) return;
    setState(
      () => _draft = (
        id: null,
        centre: _rounded(_map.camera.center),
        radiusKm: 1,
      ),
    );
  }

  void _save() {
    final draft = _draft!;
    widget.onSave(_saved, draft.centre, draft.radiusKm);
  }

  void _delete() {
    final saved = _saved;
    if (saved == null) {
      setState(() => _draft = null);
    } else {
      widget.onDelete(saved);
    }
  }

  Future<void> _typeRadius() async {
    final km = await showDialog<double>(
      context: context,
      builder: (_) => _RadiusDialog(radiusKm: _draft!.radiusKm),
    );
    if (km != null && mounted && _draft != null) _change(radiusKm: km);
  }

  void _zoom(double by) => _map.move(_map.camera.center, _map.camera.zoom + by);

  CircleMarker _circle(
    LatLng centre,
    double radiusKm,
    Color color, {
    bool chosen = false,
  }) => CircleMarker(
    point: centre,
    radius: radiusKm * 1000,
    useRadiusInMeter: true,
    color: color.withValues(alpha: chosen ? 0.3 : 0.15),
    borderColor: color.withValues(alpha: 0.9),
    // Thick enough to stand out on the satellite tiles (the owner's ask)
    borderStrokeWidth: chosen ? 6 : 4,
  );

  Marker _tag(
    String name,
    LatLng centre,
    Color color, {
    VoidCallback? onTap,
    bool chosen = false,
  }) => Marker(
    point: centre,
    width: 150,
    height: 36,
    child: GestureDetector(
      onTap: onTap,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: chosen ? color : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chosen) ...[
                const Icon(Icons.open_with, size: 14, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: chosen ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _mapButton(IconData icon, String tooltip, VoidCallback onPressed) {
    final scheme = Theme.of(context).colorScheme;
    return FloatingActionButton.small(
      heroTag: null,
      tooltip: tooltip,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      onPressed: onPressed,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final draft = _draft;
    final saved = _saved;
    Color colorOf(ZoneCircle? zone) =>
        (zone?.isActive ?? true) ? widget.color : _inactive;

    return PopScope(
      canPop: !_unsaved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !await _mayDrop() || !context.mounted) return;
        Navigator.of(context).pop();
      },
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Counts the fingers on the map, for a pinch on the chosen
                // circle
                Listener(
                  onPointerDown: (event) => _fingers.add(event.pointer),
                  onPointerUp: (event) => _fingers.remove(event.pointer),
                  onPointerCancel: (event) => _fingers.remove(event.pointer),
                  child: FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: LatLng(
                        _settings.mapDefaultLatitude,
                        _settings.mapDefaultLongitude,
                      ),
                      initialZoom: 12,
                      onMapReady: () {
                        if (!mounted) return;
                        if (widget.zones.isNotEmpty) {
                          _map.fitCamera(_fit(widget.zones));
                        }
                        setState(() => _ready = true);
                      },
                      onTap: (_, point) {
                        if (_draft != null) _change(centre: point);
                      },
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      // No tile is asked for until the server gave the token
                      if (_ready && _token.isNotEmpty)
                        TileLayer(
                          urlTemplate:
                              'https://api.mapbox.com/styles/v1/mapbox/satellite-streets-v12/tiles/{z}/{x}/{y}?access_token=$_token',
                          userAgentPackageName: 'app.lihlih_manager',
                        ),
                      CircleLayer(
                        circles: [
                          for (final zone in widget.zones)
                            if (zone.id != draft?.id)
                              _circle(
                                zone.centre,
                                zone.radiusKm,
                                colorOf(zone),
                              ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          for (final zone in widget.zones)
                            if (zone.id != draft?.id)
                              _tag(
                                zone.name,
                                zone.centre,
                                colorOf(zone),
                                onTap: () => _choose(zone),
                              ),
                        ],
                      ),
                      // The chosen circle, its name and the dot that resizes
                      // it, above the other names: a finger on them is the
                      // circle's even over one of them (see _ChosenCircleFinger).
                      // Always there, so a finger lifted after the circle went
                      // is still seen.
                      Builder(
                        builder: (context) {
                          final camera = MapCamera.of(context);
                          final dot = draft == null
                              ? null
                              : _dotOf(camera, draft);
                          final dotAt = dot == null
                              ? null
                              : camera.latLngToScreenPoint(dot);
                          return RawGestureDetector(
                            gestures: {
                              _ChosenCircleFinger:
                                  GestureRecognizerFactoryWithHandlers<
                                    _ChosenCircleFinger
                                  >(
                                    () => _ChosenCircleFinger(
                                      fingersOnMap: () => _fingers.length,
                                    ),
                                    (finger) => finger
                                      ..dot = dotAt == null
                                          ? null
                                          : Offset(dotAt.x, dotAt.y)
                                      ..onMove = _dragBy
                                      ..onResize = _resizeTo,
                                  ),
                            },
                            child: Stack(
                              children: [
                                CircleLayer(
                                  circles: [
                                    if (draft != null)
                                      _circle(
                                        draft.centre,
                                        draft.radiusKm,
                                        colorOf(saved),
                                        chosen: true,
                                      ),
                                  ],
                                ),
                                MarkerLayer(
                                  markers: [
                                    if (draft != null)
                                      _tag(
                                        saved?.name ?? l10n.newCircle,
                                        draft.centre,
                                        colorOf(saved),
                                        chosen: true,
                                        // A tap on it moves nothing (the map
                                        // would put the centre there)
                                        onTap: () {},
                                      ),
                                    if (dot != null)
                                      Marker(
                                        point: dot,
                                        width: 28,
                                        height: 28,
                                        child: Container(
                                          key: const ValueKey(
                                            'zones_map.resize',
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: colorOf(saved),
                                              width: 3,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black38,
                                                blurRadius: 3,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  end: 8,
                  child: Material(
                    color: scheme.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (draft != null)
                            Text(
                              '${saved?.name ?? l10n.newCircle} · '
                              '${draft.radiusKm} ${l10n.km}',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                            ),
                          Text(
                            draft == null ? l10n.mapHintPick : l10n.mapHintMove,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 8,
                  bottom: 8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mapButton(Icons.zoom_in, l10n.zoomIn, () => _zoom(1)),
                      const SizedBox(height: 8),
                      _mapButton(Icons.zoom_out, l10n.zoomOut, () => _zoom(-1)),
                      if (widget.zones.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _mapButton(
                          Icons.zoom_out_map,
                          l10n.showAllZones,
                          () => _map.fitCamera(_fit(widget.zones)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: scheme.surface,
            elevation: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: l10n.newCircle,
                      onPressed: _add,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.delete,
                      onPressed: draft == null ? null : _delete,
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      tooltip: l10n.circleSmaller,
                      onPressed: draft == null
                          ? null
                          : () => _change(
                              radiusKm: ZonesMap.resized(
                                draft.radiusKm,
                                larger: false,
                              ),
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.straighten),
                      tooltip: l10n.radiusKm,
                      onPressed: draft == null ? null : _typeRadius,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      tooltip: l10n.circleLarger,
                      onPressed: draft == null
                          ? null
                          : () => _change(
                              radiusKm: ZonesMap.resized(
                                draft.radiusKm,
                                larger: true,
                              ),
                            ),
                    ),
                    IconButton.filled(
                      icon: const Icon(Icons.check),
                      tooltip: l10n.save,
                      style: IconButton.styleFrom(
                        backgroundColor: ThemeColors.brandOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _unsaved ? _save : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l10n.cancel,
                      onPressed: draft == null
                          ? null
                          : () => setState(() => _draft = null),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The radius typed exactly: "2,5" and Arabic digits read as 2.5.
class _RadiusDialog extends StatefulWidget {
  final double radiusKm;

  const _RadiusDialog({required this.radiusKm});

  @override
  State<_RadiusDialog> createState() => _RadiusDialogState();
}

class _RadiusDialogState extends State<_RadiusDialog> {
  late final _text = TextEditingController(text: widget.radiusKm.toString());
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done(AppLocalizations l10n) {
    final km = parseTypedAmount(_text.text);
    if (km == null || km < 0.1 || km > 100) {
      setState(() => _problem = l10n.radiusOutOfRange);
      return;
    }
    // Rounded as the server keeps it, or the zone would never look saved
    Navigator.of(context).pop((km * 100).round() / 100);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.radiusKm),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: l10n.radiusHint,
          suffixText: l10n.km,
          errorText: _problem,
          errorMaxLines: 2,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _done(l10n),
      ),
      actions: [
        EqualButtonRow(
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => _done(l10n),
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeColors.brandOrange,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.ok),
            ),
          ],
        ),
      ],
    );
  }
}

/// A finger on the chosen circle. Once it has moved alone it drags the
/// circle, or from the dot on its edge its radius; a second finger on the
/// map before that makes the gesture the map's, to zoom. It decides within
/// 8 px, before the map's own drags (18 px) would win it; a tap is left to
/// the map.
class _ChosenCircleFinger extends OneSequenceGestureRecognizer {
  _ChosenCircleFinger({required this.fingersOnMap});

  final int Function() fingersOnMap;

  /// Where the dot that resizes the circle is (null while it is hidden).
  Offset? dot;
  ValueChanged<Offset>? onMove;

  /// Gets where the dot is to be.
  ValueChanged<Offset>? onResize;

  bool _dragging = false;
  Offset _down = Offset.zero;
  Offset _last = Offset.zero;

  /// The dot's place when the finger took it (null: the finger moves the
  /// circle).
  Offset? _dotTaken;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      !_dragging && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _down = _last = event.localPosition;
    final dot = this.dot;
    _dotTaken = dot != null && (event.localPosition - dot).distance <= 24
        ? dot
        : null;
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _last = event.localPosition;
      if (_dragging) {
        _follow(event.delta);
      } else if (fingersOnMap() > 1) {
        resolve(GestureDisposition.rejected);
      } else if ((_last - _down).distance > 8) {
        resolve(GestureDisposition.accepted);
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_dragging) resolve(GestureDisposition.rejected);
      stopTrackingPointer(event.pointer);
    }
  }

  void _follow(Offset delta) {
    final dot = _dotTaken;
    if (dot == null) {
      onMove?.call(delta);
    } else {
      onResize?.call(dot + _last - _down);
    }
  }

  @override
  void acceptGesture(int pointer) {
    _dragging = true;
    _follow(_last - _down);
  }

  @override
  void rejectGesture(int pointer) => stopTrackingPointer(pointer);

  @override
  void didStopTrackingLastPointer(int pointer) => _dragging = false;

  @override
  String get debugDescription => 'chosen circle';
}
