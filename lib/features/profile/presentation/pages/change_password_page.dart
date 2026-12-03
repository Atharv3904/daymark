import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/change_password_form.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DayMarkScaffold(
      title: 'Change Password',
      showBackButton: true,
      child: ChangePasswordForm(),
    );
  }
}
