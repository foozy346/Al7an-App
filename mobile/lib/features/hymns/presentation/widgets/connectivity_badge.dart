import 'dart:async';

import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Small live badge that reflects the device network state.
class ConnectivityBadge extends StatefulWidget {
  const ConnectivityBadge({
    super.key,
    required this.service,
    this.onDark = false,
    this.compact = false,
  });

  final ConnectivityService service;
  final bool onDark;
  final bool compact;

  @override
  State<ConnectivityBadge> createState() => _ConnectivityBadgeState();
}

class _ConnectivityBadgeState extends State<ConnectivityBadge> {
  StreamSubscription<bool>? _subscription;
  bool _online = true;

  @override
  void initState() {
    super.initState();
    _refresh();
    _subscription = widget.service.onlineChanges.listen((online) {
      if (!mounted) {
        return;
      }
      setState(() => _online = online);
    });
  }

  Future<void> _refresh() async {
    final online = await widget.service.isOnline();
    if (mounted) {
      setState(() => _online = online);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final foreground = widget.onDark
        ? Colors.white
        : theme.colorScheme.onSurface;
    final background = widget.onDark
        ? Colors.white.withValues(alpha: 0.12)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7);
    final border = widget.onDark
        ? Colors.white.withValues(alpha: 0.16)
        : theme.colorScheme.outlineVariant;
    final dotColor = _online
        ? const Color(0xFF3BC17E)
        : theme.colorScheme.error;

    return Container(
      key: const Key('connectivityBadge'),
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 9 : 12,
        vertical: widget.compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            _online ? l10n.statusOnline : l10n.statusOffline,
            style: TextStyle(
              color: foreground,
              fontSize: widget.compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
