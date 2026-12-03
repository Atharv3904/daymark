import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:daymark_tracking/core/errors/exceptions/app_exception.dart';
import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/routes/routes.dart';
import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:daymark_tracking/features/dashboard/data/model/dashboard_model.dart';
import 'package:daymark_tracking/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/usecases/get_dashboard_usecase.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:daymark_tracking/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:daymark_tracking/features/dashboard/presentation/widgets/dashboard_loading_skeleton.dart';

class _FakeDashboardRemoteDataSource implements DashboardRemoteDataSource {
  DashboardModel? nextModel;
  AppException? error;
  int callCount = 0;

  @override
  Future<DashboardModel> getDashboard(GetDashboardParams params) async {
    callCount += 1;
    if (error != null) {
      throw error!;
    }
    return nextModel ?? _sampleModel();
  }
}

DashboardModel _sampleModel({
  int totalTasks = 8,
  int completedTasks = 6,
  int pendingTasks = 2,
  int overdueTasks = 0,
  int completionPercentage = 75,
  bool includeUpcoming = true,
}) {
  return DashboardModel.fromJson(<String, dynamic>{
    'selected_date': '2026-11-28',
    'current_local_date': '2026-11-28',
    'timezone': 'Asia/Kolkata',
    'user': <String, dynamic>{
      'full_name': 'Atharv',
      'profile_photo_url': null,
      'timezone': 'Asia/Kolkata',
    },
    'daily_summary': <String, dynamic>{
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'pending_tasks': pendingTasks,
      'overdue_tasks': overdueTasks,
      'completion_percentage': completionPercentage,
    },
    'weekly_summary': <String, dynamic>{
      'week_start': '2026-11-24',
      'week_end': '2026-11-30',
      'eligible_tasks': 14,
      'completed_tasks': 12,
      'completion_percentage': 86,
      'previous_week_percentage': 74,
      'delta_percentage': 12,
      'days': <Map<String, dynamic>>[
        <String, dynamic>{
          'date': '2026-11-24',
          'day_label': 'Mon',
          'eligible_tasks': 5,
          'completed_tasks': 4,
          'completion_percentage': 80,
          'is_productive': true,
        },
        <String, dynamic>{
          'date': '2026-11-25',
          'day_label': 'Tue',
          'eligible_tasks': 5,
          'completed_tasks': 3,
          'completion_percentage': 60,
          'is_productive': false,
        },
        <String, dynamic>{
          'date': '2026-11-26',
          'day_label': 'Wed',
          'eligible_tasks': 4,
          'completed_tasks': 4,
          'completion_percentage': 100,
          'is_productive': true,
        },
        <String, dynamic>{
          'date': '2026-11-27',
          'day_label': 'Thu',
          'eligible_tasks': 4,
          'completed_tasks': 3,
          'completion_percentage': 75,
          'is_productive': false,
        },
        <String, dynamic>{
          'date': '2026-11-28',
          'day_label': 'Fri',
          'eligible_tasks': 4,
          'completed_tasks': 3,
          'completion_percentage': 75,
          'is_productive': false,
        },
        <String, dynamic>{
          'date': '2026-11-29',
          'day_label': 'Sat',
          'eligible_tasks': 0,
          'completed_tasks': 0,
          'completion_percentage': null,
          'is_productive': false,
        },
        <String, dynamic>{
          'date': '2026-11-30',
          'day_label': 'Sun',
          'eligible_tasks': 0,
          'completed_tasks': 0,
          'completion_percentage': null,
          'is_productive': false,
        },
      ],
    },
    'streaks': <String, dynamic>{
      'current_streak': 7,
      'longest_streak': 10,
      'total_productive_days': 18,
    },
    'upcoming_tasks': includeUpcoming
        ? <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 't-1',
              'title': 'Complete DayMark Dashboard UI',
              'due_date': '2026-11-28',
              'start_time': '14:00:00',
              'end_time': null,
              'priority': 'urgent',
              'status': 'pending',
              'category_name': 'Work',
            },
          ]
        : <Map<String, dynamic>>[],
  });
}

void main() {
  late _FakeDashboardRemoteDataSource dataSource;
  late DashboardRepositoryImpl repository;
  late DashboardCubit cubit;

  setUp(() {
    dataSource = _FakeDashboardRemoteDataSource();
    repository = DashboardRepositoryImpl(dataSource);
    cubit = DashboardCubit(GetDashboardUseCase(repository));
  });

  tearDown(() async {
    await cubit.close();
  });

  test('DashboardModel parses JSON safely and maps to DashboardEntity', () {
    final DashboardEntity entity = _sampleModel().toEntity();
    expect(entity.user.displayName, 'Atharv');
    expect(entity.dailySummary.completionPercentage, 75);
    expect(entity.weeklySummary.days.length, 7);
    expect(entity.weeklySummary.days[5].completionPercentage, isNull);
    expect(entity.streaks.currentStreak, 7);
    expect(entity.upcomingTasks.single.title, 'Complete DayMark Dashboard UI');
  });

  test(
    'DashboardRepositoryImpl maps NetworkException to NetworkFailure',
    () async {
      dataSource.error = const NetworkException();
      final result = await repository.getDashboard(const GetDashboardParams());
      expect(result, const Left<AppFailure, DashboardEntity>(NetworkFailure()));
    },
  );

  test('DashboardCubit loads, refreshes preserving data, and preserves data on error', () async {
    expect(cubit.state, const DashboardInitial());

    final Future<void> loadExpectation = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[isA<DashboardLoading>(), isA<DashboardLoaded>()]),
    );
    await cubit.loadDashboard();
    await loadExpectation;
    expect(cubit.state.currentDashboard?.dailySummary.totalTasks, 8);

    // Refresh preserves existing data while refreshing
    final Future<void> refreshExpectation = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        isA<DashboardRefreshing>(),
        isA<DashboardLoaded>(),
      ]),
    );
    await cubit.refresh();
    await refreshExpectation;

    // Error on refresh keeps previous dashboard data intact
    dataSource.error = const NetworkException();
    await cubit.refresh();
    expect(cubit.state, isA<DashboardError>());
    expect(cubit.state.currentDashboard?.dailySummary.totalTasks, 8);

    final DashboardEntity sample = _sampleModel().toEntity();
    expect(
      DashboardLoaded(dashboard: sample),
      equals(DashboardLoaded(dashboard: sample)),
    );
  });

  testWidgets(
    'DashboardPage renders Light/Dark/System themes, empty, error, and navigation',
    (WidgetTester tester) async {
      final ThemeCubit themeCubit = ThemeCubit();
      addTearDown(themeCubit.close);

      final GoRouter router = GoRouter(
        initialLocation: AppRoutes.home,
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            builder: (_, _) => const Scaffold(body: Text('Tasks Screen')),
          ),
          GoRoute(
            path: AppRoutes.insights,
            builder: (_, _) => const Scaffold(body: Text('Insights Screen')),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const Scaffold(body: Text('Profile Screen')),
          ),
        ],
      );
      addTearDown(router.dispose);

      Widget buildApp() {
        return MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<DashboardCubit>.value(value: cubit),
            BlocProvider<ThemeCubit>.value(value: themeCubit),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (_, ThemeMode mode) => MaterialApp.router(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              routerConfig: router,
            ),
          ),
        );
      }

      // Initial state shows loading skeleton
      await tester.pumpWidget(buildApp());
      expect(find.byType(DashboardLoadingSkeleton), findsOneWidget);

      // Error state shows Retry and reloads on tap
      dataSource.error = const NetworkException();
      await cubit.loadDashboard();
      await tester.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      dataSource.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Light theme shows sunrise illustration and loaded metrics
      themeCubit.setThemePreference('light');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('dashboard_sunrise_illustration')),
        findsOneWidget,
      );
      expect(find.text("Today's Progress"), findsOneWidget);
      expect(find.text('75%'), findsWidgets);
      expect(find.text('7 Days'), findsOneWidget);
      expect(find.text('86%'), findsOneWidget);

      // Dark theme immediately switches to night illustration
      themeCubit.setThemePreference('dark');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('dashboard_night_illustration')),
        findsOneWidget,
      );

      // System theme follows platform brightness
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      themeCubit.setThemePreference('system');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('dashboard_sunrise_illustration')),
        findsOneWidget,
      );
      tester.platformDispatcher.clearPlatformBrightnessTestValue();

      await tester.scrollUntilVisible(
        find.text('Complete DayMark Dashboard UI'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Complete DayMark Dashboard UI'), findsOneWidget);

      // Navigation taps work
      await tester.ensureVisible(find.text("Today's Progress"));
      await tester.tap(find.text("Today's Progress"));
      await tester.pumpAndSettle();
      expect(find.text('Tasks Screen'), findsOneWidget);

      router.go(AppRoutes.home);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Weekly Summary'));
      await tester.tap(find.text('Weekly Summary'));
      await tester.pumpAndSettle();
      expect(find.text('Insights Screen'), findsOneWidget);

      // Empty state
      router.go(AppRoutes.home);
      dataSource.nextModel = _sampleModel(
        totalTasks: 0,
        completedTasks: 0,
        pendingTasks: 0,
        overdueTasks: 0,
        completionPercentage: 0,
        includeUpcoming: false,
      );
      await cubit.refresh();
      await tester.pumpAndSettle();
      expect(find.text('No tasks for today'), findsOneWidget);
      expect(find.text('View All Tasks'), findsOneWidget);
    },
  );
}
