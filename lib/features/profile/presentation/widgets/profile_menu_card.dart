import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/glass_card.dart';

/// Menu item descriptor for [ProfileMenuCard].
class ProfileMenuOption {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ProfileMenuOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

/// Rounded glassmorphic menu list card for Profile navigation items.
class ProfileMenuCard extends StatelessWidget {
  final List<ProfileMenuOption> items;

  const ProfileMenuCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < items.length; i++) ...<Widget>[
            ListTile(
              leading: Icon(items[i].icon, size: 22),
              title: Text(
                items[i].label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, size: 22),
              onTap: items[i].onTap,
            ),
            if (i < items.length - 1)
              Divider(
                height: 1,
                thickness: 0.6,
                indent: 16,
                endIndent: 16,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
              ),
          ],
        ],
      ),
    );
  }
}
