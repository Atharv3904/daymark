import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/profile_settings_form.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DayMarkScaffold(
      title: 'Profile Settings',
      showBackButton: true,
      child: ProfileSettingsForm(),
    );
  }
}
