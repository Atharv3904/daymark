import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';

class DashboardLoadingSkeleton extends StatelessWidget {
  const DashboardLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final Color shimmer = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SkeletonBox(height: 92, color: shimmer),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: shimmer,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: <Widget>[
                    _SkeletonBox(height: 16, color: shimmer),
                    const SizedBox(height: 10),
                    _SkeletonBox(height: 16, color: shimmer),
                    const SizedBox(height: 10),
                    _SkeletonBox(height: 16, color: shimmer),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(child: _SkeletonBox(height: 104, color: shimmer)),
            const SizedBox(width: 12),
            Expanded(child: _SkeletonBox(height: 104, color: shimmer)),
          ],
        ),
        const SizedBox(height: 14),
        _SkeletonBox(height: 170, color: shimmer),
      ],
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final Color color;

  const _SkeletonBox({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
