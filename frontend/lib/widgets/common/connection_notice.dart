import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../providers/connectivity_provider.dart';

/// Browser network hints never gate requests to a potentially local API.
class ConnectionNotice extends StatefulWidget {
  const ConnectionNotice({super.key, required this.child});
  final Widget child;

  @override
  State<ConnectionNotice> createState() => _ConnectionNoticeState();
}

class _ConnectionNoticeState extends State<ConnectionNotice> {
  bool _offline = false;
  Timer? _restored;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final offline = context.watch<ConnectivityProvider>().isOffline;
    if (offline == _offline) return;
    _offline = offline;
    _restored?.cancel();
    _restored = offline
        ? null
        : Timer(const Duration(seconds: 3), () {
            if (mounted) setState(() => _restored = null);
          });
  }

  @override
  void dispose() {
    _restored?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = _offline ? colors.caution : colors.primary;
    return Column(
      children: [
        if (_offline || _restored != null)
          Material(
            color: colors.inset,
            child: SafeArea(
              bottom: false,
              child: Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _offline
                            ? Icons.wifi_off_rounded
                            : Icons.check_circle_outline,
                        color: accent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _offline
                              ? 'Your browser is offline. Some features may be unavailable.'
                              : 'Network connection restored.',
                          style: TextStyle(color: colors.heading),
                        ),
                      ),
                      if (_offline)
                        IconButton(
                          color: accent,
                          icon: const Icon(
                            Icons.refresh_rounded,
                            semanticLabel: 'Check connection again',
                          ),
                          onPressed: context
                              .read<ConnectivityProvider>()
                              .refreshConnection,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
