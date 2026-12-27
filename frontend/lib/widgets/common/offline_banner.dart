import 'package:flutter/material.dart';

import 'status_banner.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    this.message = 'No internet connection. Some features may be unavailable.',
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => StatusBanner(
    kind: StatusKind.offline,
    message: message,
    title: 'You are offline',
    actionLabel: 'Retry',
    onAction: onRetry,
  );
}
