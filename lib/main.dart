import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/routes/deep_link_handler.dart';
import 'package:daymark_tracking/core/routes/router.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_state.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupInjection();

  runApp(const DayMarkApp());
}

class DayMarkApp extends StatefulWidget {
  const DayMarkApp({super.key});

  @override
  State<DayMarkApp> createState() => _DayMarkAppState();
}

class _DayMarkAppState extends State<DayMarkApp> {
  late final AuthSessionCubit _sessionCubit;
  late final ThemeCubit _themeCubit;
  late final ProfileCubit _profileCubit;
  late final DashboardCubit _dashboardCubit;
  late final AppRouter _appRouter;
  late final DeepLinkService _deepLinkService;

  @override
  void initState() {
    super.initState();
    _sessionCubit = getIt<AuthSessionCubit>();
    _themeCubit = getIt<ThemeCubit>();
    _profileCubit = getIt<ProfileCubit>();
    _dashboardCubit = getIt<DashboardCubit>();
    _appRouter = AppRouter(_sessionCubit);
    _deepLinkService = DeepLinkService(onRoute: _appRouter.handleDeepLinkRoute)
      ..init();
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    _dashboardCubit.close();
    _profileCubit.close();
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthSessionCubit>.value(value: _sessionCubit),
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<ProfileCubit>.value(value: _profileCubit),
        BlocProvider<DashboardCubit>.value(value: _dashboardCubit),
      ],
      child: BlocListener<AuthSessionCubit, AuthSessionState>(
        listener: (BuildContext context, AuthSessionState state) {
          if (state is AuthSessionAuthenticated) {
            _profileCubit.loadProfile();
            _dashboardCubit.loadDashboard();
          } else if (state is AuthSessionUnauthenticated) {
            _themeCubit.resetToDefault();
          }
        },
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (BuildContext context, ThemeMode themeMode) {
            return MaterialApp.router(
              title: 'DayMark',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              scaffoldMessengerKey: GlobalSnackbar.messengerKey,
              debugShowCheckedModeBanner: false,
              routerConfig: _appRouter.router,
            );
          },
        ),
      ),
    );
  }
}
