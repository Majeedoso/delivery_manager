import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:flutter/material.dart';

/// [child] (a door) with the number of what waits behind it, read again on an
/// alert's message and on every return; not read, the last number stays.
class CountBadge extends StatefulWidget {
  const CountBadge({
    super.key,
    required this.count,
    required this.says,
    required this.child,
  });

  /// Null when it could not be read.
  final Future<int?> Function() count;

  /// The number for a screen reader: "3 unread messages".
  final String Function(int count) says;
  final Widget child;

  @override
  State<CountBadge> createState() => _CountBadgeState();
}

class _CountBadgeState extends State<CountBadge> with ReadAgain<CountBadge> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void whenBack() => _read();

  @override
  void whenAnnounced() => _read();

  Future<void> _read() async {
    final count = await widget.count();
    if (mounted && count != null) setState(() => _count = count);
  }

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: _count > 0,
    label: Text(
      _count > 99 ? '99+' : '$_count',
      semanticsLabel: widget.says(_count),
    ),
    child: widget.child,
  );
}
