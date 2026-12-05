import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Centered prompt where only [linkText] is tappable via a [TapGestureRecognizer].
class InlineTextLink extends StatefulWidget {
  const InlineTextLink({
    super.key,
    required this.plainText,
    required this.linkText,
    required this.onTap,
    this.semanticsLabel,
  });

  final String plainText;
  final String linkText;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  State<InlineTextLink> createState() => _InlineTextLinkState();
}

class _InlineTextLinkState extends State<InlineTextLink> {
  late final TapGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = TapGestureRecognizer()..onTap = widget.onTap;
  }

  @override
  void didUpdateWidget(covariant InlineTextLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onTap != widget.onTap) {
      _recognizer.onTap = widget.onTap;
    }
  }

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Semantics(
          link: true,
          button: true,
          enabled: widget.onTap != null,
          label: widget.semanticsLabel ?? widget.linkText,
          child: Text.rich(
            TextSpan(
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.subtleText,
              ),
              children: [
                TextSpan(text: widget.plainText),
                TextSpan(
                  text: widget.linkText,
                  recognizer: widget.onTap == null ? null : _recognizer,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.brandBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
