import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// Standard SafeArea + scrollable page wrapper with consistent horizontal padding.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.backgroundColor,
    this.padding,
    this.scrollable = true,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final effectivePadding =
        padding ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.md,
        );

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: appBar,
      body: SafeArea(
        child: scrollable
            ? LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: effectivePadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            constraints.maxHeight - effectivePadding.vertical,
                      ),
                      child: child,
                    ),
                  );
                },
              )
            : Padding(padding: effectivePadding, child: child),
      ),
    );
  }
}
