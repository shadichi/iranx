// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/widgets/debug_overlay_widget.dart';

// Project imports:
import 'controllers/routes/route_helper.dart';

// Project imports:

class DebugOverlayHost extends StatefulWidget {
  const DebugOverlayHost({super.key});

  @override
  State<DebugOverlayHost> createState() => _DebugOverlayHostState();
}

class _DebugOverlayHostState extends State<DebugOverlayHost> {
  OverlayEntry? _entry;
  bool _retryScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryInsertOverlay());
  }

  void _tryInsertOverlay() {
    if (!mounted || _entry != null) return;
    final overlay = RouteHelper.globalNavigatorKey.currentState?.overlay;
    if (overlay == null) {
      _scheduleRetry();
      return;
    }
    _entry = OverlayEntry(builder: (context) => const DebugOverlayWidget());
    overlay.insert(_entry!);
  }

  void _scheduleRetry() {
    if (_retryScheduled || !mounted) return;
    _retryScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retryScheduled = false;
      _tryInsertOverlay();
    });
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
