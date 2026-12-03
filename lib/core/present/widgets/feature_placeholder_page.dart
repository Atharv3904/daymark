import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/core/present/widgets/glass_card.dart';

/// Minimal placeholder screen for unimplemented bottom-navigation tabs.
class FeaturePlaceholderPage extends StatelessWidget {
  final String title;
  final String subtitle;

  const FeaturePlaceholderPage({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return DayMarkScaffold(
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
