import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/edit_profile_form.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DayMarkScaffold(
      title: 'Edit Profile',
      showBackButton: true,
      child: EditProfileForm(),
    );
  }
}
