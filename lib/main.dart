import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/notifications/notification_service.dart';
import 'package:daymark_tracking/core/present/widgets/global_snackbar.dart';
import 'package:daymark_tracking/core/routes/deep_link_handler.dart';
import 'package:daymark_tracking/core/routes/router.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_state.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    setupInjection();
    await getIt<ThemeCubit>().hydrate();
    await getIt<NotificationService>().initialize();

    runApp(const DayMarkApp());
  } catch (error, stackTrace) {
    developer.log(
      'Application startup failed',
      name: 'DayMark.main',
      error: error,
      stackTrace: stackTrace,
    );
    runApp(const StartupErrorApp());
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DayMark',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const <Widget>[
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: AppTheme.errorColor,
                ),
                SizedBox(height: 16),
                Text(
                  'Unable to start DayMark',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'An unexpected error occurred during startup. Please restart the app.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
  late final CalendarCubit _calendarCubit;
  late final InsightCubit _insightCubit;
  late final TaskCubit _taskCubit;
  late final AppRouter _appRouter;
  late final DeepLinkService _deepLinkService;

  @override
  void initState() {
    super.initState();
    _sessionCubit = getIt<AuthSessionCubit>();
    _themeCubit = getIt<ThemeCubit>();
    _profileCubit = getIt<ProfileCubit>();
    _dashboardCubit = getIt<DashboardCubit>();
    _calendarCubit = getIt<CalendarCubit>();
    _insightCubit = getIt<InsightCubit>();
    _taskCubit = getIt<TaskCubit>();
    _appRouter = AppRouter(_sessionCubit);
    _deepLinkService = DeepLinkService(onRoute: _appRouter.handleDeepLinkRoute)
      ..init();
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    _taskCubit.close();
    _insightCubit.close();
    _calendarCubit.close();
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
        BlocProvider<CalendarCubit>.value(value: _calendarCubit),
        BlocProvider<InsightCubit>.value(value: _insightCubit),
        BlocProvider<TaskCubit>.value(value: _taskCubit),
      ],
      child: MultiBlocListener(
        listeners: <BlocListener<dynamic, dynamic>>[
          BlocListener<AuthSessionCubit, AuthSessionState>(
            listener: (BuildContext context, AuthSessionState state) {
              if (state is AuthSessionAuthenticated) {
                _profileCubit.loadProfile();
                _dashboardCubit.loadDashboard();
                _calendarCubit.loadInitial();
                _insightCubit.loadInsights();
                _taskCubit.loadTasksAndCategories();
              } else if (state is AuthSessionUnauthenticated) {
                if (getIt.isRegistered<NotificationService>()) {
                  getIt<NotificationService>().cancelAll();
                }
                _themeCubit.resetToDefault();
                _profileCubit.reset();
                _dashboardCubit.reset();
                _calendarCubit.reset();
                _insightCubit.reset();
                _taskCubit.reset();
              }
            },
          ),
          BlocListener<TaskCubit, TaskState>(
            listenWhen: (TaskState previous, TaskState current) =>
                current is TaskActionSuccess && previous != current,
            listener: (BuildContext context, TaskState state) {
              _dashboardCubit.refresh();
              _calendarCubit.refresh();
              _insightCubit.refresh();
            },
          ),
        ],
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
