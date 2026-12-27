import 'package:flutter/material.dart';

import 'status_banner.dart';

class WarningMessage extends StatelessWidget {
  const WarningMessage({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.warning_amber_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => StatusBanner(
    kind: StatusKind.warning,
    message: message,
    title: title,
    icon: icon,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}
