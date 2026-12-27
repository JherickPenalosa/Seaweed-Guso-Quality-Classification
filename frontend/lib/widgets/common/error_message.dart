import 'package:flutter/material.dart';

import 'status_banner.dart';

class ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const ErrorMessage({super.key, required this.message, this.onDismiss});

  @override
  Widget build(BuildContext context) => StatusBanner(
    kind: StatusKind.error,
    message: message,
    onDismiss: onDismiss,
  );
}
