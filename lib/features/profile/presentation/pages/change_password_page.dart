import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/present/widgets/daymark_scaffold.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/widgets/change_password_form.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthFormCubit? existingCubit = context.read<AuthFormCubit?>();
    const Widget scaffold = DayMarkScaffold(
      title: 'Change Password',
      showBackButton: true,
      child: ChangePasswordForm(),
    );

    if (existingCubit != null) {
      return scaffold;
    }

    return BlocProvider<AuthFormCubit>(
      create: (_) => getIt<AuthFormCubit>(),
      child: scaffold,
    );
  }
}
