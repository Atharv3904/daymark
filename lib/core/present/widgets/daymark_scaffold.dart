import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';

/// Theme-aware glassmorphic scaffold with ambient dark navy glows and
/// optional circular header back/action buttons.
class DayMarkScaffold extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? trailingAction;

  const DayMarkScaffold({
    super.key,
    required this.child,
    this.title,
    this.showBackButton = false,
    this.onBack,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          if (isDark) ...<Widget>[
            _buildAmbientGlow(
              alignment: Alignment.topRight,
              color: const Color(0x557B3FE4),
              size: 280,
            ),
            _buildAmbientGlow(
              alignment: Alignment.bottomLeft,
              color: const Color(0x444C8DFF),
              size: 320,
            ),
          ],
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (showBackButton || title != null || trailingAction != null)
                    _buildHeaderBar(context, isDark),
                  const SizedBox(height: 12),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBar(BuildContext context, bool isDark) {
    return SizedBox(
      height: 44,
      child: Row(
        children: <Widget>[
          if (showBackButton)
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? AppTheme.glassFill
                    : Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: isDark
                      ? AppTheme.glassBorder
                      : Theme.of(context).colorScheme.primary
                            .withValues(alpha: 0.2),
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.chevron_left_rounded, size: 24),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            )
          else if (title != null)
            Text(
              title!,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontSize: 22),
            ),
          if (showBackButton && title != null)
            Expanded(
              child: Text(
                title!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontSize: 20),
              ),
            )
          else
            const Spacer(),
          if (trailingAction != null)
            trailingAction!
          else if (showBackButton && title != null)
            const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildAmbientGlow({
    required Alignment alignment,
    required Color color,
    required double size,
  }) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: <Color>[color, Colors.transparent]),
        ),
      ),
    );
  }
}
