import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// Full-width pill-shaped outlined secondary button using OutlinedButtonTheme.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticsLabel ?? label,
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.buttonHeight,
        child: OutlinedButton(onPressed: onPressed, child: Text(label)),
      ),
    );
  }
}
