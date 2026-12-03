import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';

/// Ambient dark Liquid Glass background with optional back button.
class AuthBackground extends StatelessWidget {
  final Widget child;
  final bool showBackButton;
  final VoidCallback? onBack;

  const AuthBackground({
    super.key,
    required this.child,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.darkTheme,
      child: Scaffold(
        backgroundColor: AppTheme.bgObsidian,
        body: Stack(
          children: <Widget>[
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
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showBackButton)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _buildBackCircle(context),
                      )
                    else
                      const SizedBox(height: 44),
                    const SizedBox(height: 12),
                    child,
                  ],
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildBackCircle(BuildContext context) {
    return InkWell(
      onTap:
          onBack ??
          () {
            if (context.canPop()) context.pop();
          },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.glassFill,
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: const Icon(
          Icons.chevron_left_rounded,
          color: AppTheme.textPrimary,
          size: 24,
        ),
      ),
    );
  }
}
