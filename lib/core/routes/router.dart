import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/present/widgets/feature_placeholder_page.dart';
import 'package:daymark_tracking/core/present/widgets/main_navigation_shell.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/routes/routes_name.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_state.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/email_verification_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/forgot_password_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/login_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/registration_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/reset_password_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/splash_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/verification_pending_page.dart';
import 'package:daymark_tracking/features/authethication/presentation/pages/welcome_page.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/calender/presentation/pages/calendar_page.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/insight/presentation/pages/insights_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/change_password_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/profile_page.dart';
import 'package:daymark_tracking/features/profile/presentation/pages/profile_settings_page.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/pages/tasks_page.dart';

class AppRouter {
  final AuthSessionCubit _sessionCubit;
  late final _CubitRefreshNotifier _refreshNotifier;
  late final GoRouter router;
  String? _pendingDeepLinkRoute;

  AppRouter(this._sessionCubit) {
    _refreshNotifier = _CubitRefreshNotifier(_sessionCubit.stream);
    router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refreshNotifier,
      redirect: _handleRedirect,
      routes: <RouteBase>[
        GoRoute(
          name: RouteNames.splash,
          path: AppRoutes.splash,
          builder: (_, _) => const SplashPage(),
        ),
        GoRoute(
          name: RouteNames.welcome,
          path: AppRoutes.welcome,
          builder: (_, _) => const WelcomePage(),
        ),
        GoRoute(
          name: RouteNames.login,
          path: AppRoutes.login,
          builder: (_, _) => const LoginPage(),
        ),
        GoRoute(
          name: RouteNames.signup,
          path: AppRoutes.signup,
          builder: (_, _) => const RegistrationPage(),
        ),
        GoRoute(
          name: RouteNames.forgotPassword,
          path: AppRoutes.forgotPassword,
          builder: (_, _) => const ForgotPasswordPage(),
        ),
        GoRoute(
          name: RouteNames.resetPassword,
          path: AppRoutes.resetPassword,
          builder: (_, GoRouterState state) =>
              ResetPasswordPage(token: state.uri.queryParameters['token']),
        ),
        GoRoute(
          name: RouteNames.verifyEmail,
          path: AppRoutes.verifyEmail,
          builder: (_, GoRouterState state) =>
              EmailVerificationPage(token: state.uri.queryParameters['token']),
        ),
        GoRoute(
          name: RouteNames.verificationPending,
          path: AppRoutes.verificationPending,
          builder: (_, _) => const VerificationPendingPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) => MainNavigationShell(navigationShell: navigationShell),
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  name: RouteNames.home,
                  path: AppRoutes.home,
                  builder: (BuildContext context, _) {
                    final DashboardCubit? cubit = context
                        .read<DashboardCubit?>();
                    if (cubit != null) {
                      return const DashboardPage();
                    }
                    if (getIt.isRegistered<DashboardCubit>()) {
                      return BlocProvider<DashboardCubit>(
                        create: (_) => getIt<DashboardCubit>()..loadDashboard(),
                        child: const DashboardPage(),
                      );
                    }
                    return const Scaffold(
                      body: SafeArea(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(20),
                          child: DashboardLoadingSkeleton(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  name: RouteNames.calendar,
                  path: AppRoutes.calendar,
                  builder: (BuildContext context, _) {
                    final CalendarCubit? cubit = context.read<CalendarCubit?>();
                    if (cubit != null) {
                      return const CalendarPage();
                    }
                    if (getIt.isRegistered<CalendarCubit>()) {
                      return BlocProvider<CalendarCubit>(
                        create: (_) => getIt<CalendarCubit>()..loadInitial(),
                        child: const CalendarPage(),
                      );
                    }
                    return const FeaturePlaceholderPage(
                      title: 'Calendar',
                      subtitle: 'Calendar planning will live here.',
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  name: RouteNames.tasks,
                  path: AppRoutes.tasks,
                  builder: (BuildContext context, _) {
                    final TaskCubit? cubit = context.read<TaskCubit?>();
                    if (cubit != null) {
                      return const TasksPage();
                    }
                    if (getIt.isRegistered<TaskCubit>()) {
                      return BlocProvider<TaskCubit>(
                        create: (_) =>
                            getIt<TaskCubit>()..loadTasksAndCategories(),
                        child: const TasksPage(),
                      );
                    }
                    return const FeaturePlaceholderPage(
                      title: 'Tasks',
                      subtitle: 'Task management will live here.',
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  name: RouteNames.insights,
                  path: AppRoutes.insights,
                  builder: (BuildContext context, GoRouterState state) {
                    final InsightCubit? cubit = context.read<InsightCubit?>();
                    if (cubit != null) {
                      return const InsightsPage();
                    }
                    if (getIt.isRegistered<InsightCubit>()) {
                      return BlocProvider<InsightCubit>(
                        create: (_) => getIt<InsightCubit>()..loadInsights(),
                        child: const InsightsPage(),
                      );
                    }
                    return const FeaturePlaceholderPage(
                      title: 'Insights',
                      subtitle: 'Productivity insights will live here.',
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  name: RouteNames.profile,
                  path: AppRoutes.profile,
                  builder: (_, _) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          name: RouteNames.editProfile,
          path: AppRoutes.editProfile,
          builder: (_, _) => const EditProfilePage(),
        ),
        GoRoute(
          name: RouteNames.profileSettings,
          path: AppRoutes.profileSettings,
          builder: (_, _) => const ProfileSettingsPage(),
        ),
        GoRoute(
          name: RouteNames.changePassword,
          path: AppRoutes.changePassword,
          builder: (_, _) => const ChangePasswordPage(),
        ),
        GoRoute(
          name: RouteNames.settings,
          path: AppRoutes.settings,
          builder: (_, _) => const ProfileSettingsPage(),
        ),
      ],
    );
  }

  void handleDeepLinkRoute(String route) {
    final AuthSessionState session = _sessionCubit.state;
    if (session is AuthSessionInitial ||
        session is AuthSessionChecking ||
        session is AuthSessionSigningOut) {
      _pendingDeepLinkRoute = route;
      return;
    }
    router.go(route);
  }

  String? _handleRedirect(BuildContext context, GoRouterState state) {
    final AuthSessionState session = _sessionCubit.state;
    final String loc = state.matchedLocation;

    if (session is AuthSessionInitial || session is AuthSessionChecking) {
      return loc == AppRoutes.splash ? null : AppRoutes.splash;
    }

    if (session is AuthSessionSigningOut) {
      return null;
    }

    if (_pendingDeepLinkRoute != null) {
      final String target = _pendingDeepLinkRoute!;
      _pendingDeepLinkRoute = null;
      final String targetPath = Uri.parse(target).path;
      final String? guardedRedirect = _redirectForAuthState(
        session,
        targetPath,
      );
      if (guardedRedirect != null) {
        return guardedRedirect == loc ? null : guardedRedirect;
      }
      return target == state.uri.toString() ? null : target;
    }

    return _redirectForAuthState(session, loc);
  }

  String? _redirectForAuthState(AuthSessionState session, String loc) {
    if (session is AuthSessionAuthenticated) {
      if (loc == AppRoutes.splash ||
          loc == AppRoutes.welcome ||
          loc == AppRoutes.login ||
          loc == AppRoutes.signup ||
          loc == AppRoutes.forgotPassword ||
          loc == AppRoutes.verificationPending) {
        return AppRoutes.home;
      }
      return null;
    }

    const Set<String> protectedRoutes = <String>{
      AppRoutes.home,
      AppRoutes.calendar,
      AppRoutes.tasks,
      AppRoutes.insights,
      AppRoutes.profile,
      AppRoutes.editProfile,
      AppRoutes.profileSettings,
      AppRoutes.changePassword,
      AppRoutes.settings,
    };

    if (session is AuthSessionVerificationPending) {
      if (protectedRoutes.contains(loc) || loc == AppRoutes.splash) {
        return AppRoutes.verificationPending;
      }
      return null;
    }

    // Unauthenticated or failure
    if (loc == AppRoutes.splash || protectedRoutes.contains(loc)) {
      return AppRoutes.welcome;
    }
    return null;
  }

  void dispose() {
    _refreshNotifier.dispose();
  }
}

class _CubitRefreshNotifier extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _CubitRefreshNotifier(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
