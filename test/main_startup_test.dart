import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/storage/theme_storage.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/check_session_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/sign_out_usecase.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/insight/domain/entity/heatmap_day_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/productivity_overview_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/streak_summary_entity.dart';
import 'package:daymark_tracking/features/insight/domain/entity/weekly_productivity_entity.dart';
import 'package:daymark_tracking/features/insight/domain/params/insight_params.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_heatmap_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_overview_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_streaks_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_weekly_productivity_usecase.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_detail_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_day_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_month_entity.dart';
import 'package:daymark_tracking/features/calender/domain/entity/calendar_week_entity.dart';
import 'package:daymark_tracking/features/calender/domain/params/calendar_params.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_day_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_month_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_week_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/mark_day_completed_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/undo_manual_completion_usecase.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_state.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';
import 'package:daymark_tracking/features/dashboard/domain/params/dashboard_params.dart';
import 'package:daymark_tracking/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:daymark_tracking/features/dashboard/domain/usecases/get_dashboard_usecase.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:daymark_tracking/features/profile/domain/entity/profile_entity.dart';
import 'package:daymark_tracking/features/profile/domain/params/profile_params.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/delete_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/upload_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_state.dart';
import 'package:daymark_tracking/features/task/domain/entity/category_entity.dart';
import 'package:daymark_tracking/features/task/domain/entity/task_entity.dart';
import 'package:daymark_tracking/features/task/domain/params/category_params.dart';
import 'package:daymark_tracking/features/task/domain/params/task_params.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_categories_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_tasks_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_task_usecase.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_state.dart';
import 'package:daymark_tracking/main.dart';

class _StubDashboardRepository implements DashboardRepository {
  @override
  Future<Either<AppFailure, DashboardEntity>> getDashboard(
    GetDashboardParams params,
  ) async {
    final DateTime d = DateTime(2026, 12, 4);
    return Right<AppFailure, DashboardEntity>(
      DashboardEntity(
        selectedDate: d,
        currentLocalDate: d,
        timezone: 'Asia/Kolkata',
        user: const DashboardUserSummaryEntity(
          fullName: 'Atharv',
          timezone: 'Asia/Kolkata',
        ),
        dailySummary: const DashboardDailySummaryEntity(
          totalTasks: 1,
          completedTasks: 0,
          pendingTasks: 1,
          overdueTasks: 0,
          completionPercentage: 0,
        ),
        weeklySummary: DashboardWeeklySummaryEntity(
          weekStart: d,
          weekEnd: d,
          eligibleTasks: 1,
          completedTasks: 0,
          completionPercentage: 0,
          days: const <DashboardWeeklyDayEntity>[],
        ),
        streaks: const DashboardStreakEntity(
          currentStreak: 0,
          longestStreak: 0,
          totalProductiveDays: 0,
        ),
        upcomingTasks: const <DashboardUpcomingTaskEntity>[],
      ),
    );
  }
}

class _StubProfileRepository implements ProfileRepository {
  @override
  Future<Either<AppFailure, ProfileEntity>> deleteProfilePhoto() =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileEntity>> getProfile() async =>
      const Right<AppFailure, ProfileEntity>(
        ProfileEntity(userId: 'u-1', email: 'a@b.com', fullName: 'Atharv'),
      );

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>>
  getProfileSettings() async =>
      const Right<AppFailure, ProfileSettingsEntity>(ProfileSettingsEntity());

  @override
  Future<Either<AppFailure, ProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileSettingsEntity>> updateProfileSettings(
    UpdateProfileSettingsParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, ProfileEntity>> uploadProfilePhoto(
    UploadProfilePhotoParams params,
  ) => throw UnimplementedError();
}

class _StubTaskRepository implements TaskRepository {
  @override
  Future<Either<AppFailure, CategoryEntity>> createCategory(
    CreateCategoryParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, TaskEntity>> createTask(CreateTaskParams params) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> deleteCategory(String categoryId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> deleteTask(String taskId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, List<CategoryEntity>>> getCategories() async =>
      Right<AppFailure, List<CategoryEntity>>(<CategoryEntity>[
        CategoryEntity(
          id: 'c-1',
          name: 'Work',
          isBuiltIn: true,
          createdAt: DateTime.utc(2026, 12, 4),
          updatedAt: DateTime.utc(2026, 12, 4),
        ),
      ]);

  @override
  Future<Either<AppFailure, TaskEntity>> getTaskById(String taskId) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, List<TaskEntity>>> getTasks(
    GetTasksParams params,
  ) async => const Right<AppFailure, List<TaskEntity>>(<TaskEntity>[]);

  @override
  Future<Either<AppFailure, CategoryEntity>> updateCategory(
    UpdateCategoryParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, TaskEntity>> updateTask(UpdateTaskParams params) =>
      throw UnimplementedError();
}

class _StubCalendarRepository implements CalendarRepository {
  @override
  Future<Either<AppFailure, CalendarMonthEntity>> getMonth(
    GetCalendarMonthParams params,
  ) async {
    final DateTime d = DateTime(params.year, params.month, 1);
    return Right<AppFailure, CalendarMonthEntity>(
      CalendarMonthEntity(
        year: params.year,
        month: params.month,
        timezone: 'Asia/Kolkata',
        currentLocalDate: d,
        days: const <CalendarDaySummaryEntity>[],
      ),
    );
  }

  @override
  Future<Either<AppFailure, CalendarWeekEntity>> getWeek(
    GetCalendarWeekParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, CalendarDayDetailEntity>> getDay(
    GetCalendarDayParams params,
  ) async {
    final CalendarDaySummaryEntity summary = CalendarDaySummaryEntity(
      date: params.date,
      status: CalendarDayState.noScheduledTasks,
      completionPercentage: null,
      totalTasks: 0,
      completedTasks: 0,
      pendingTasks: 0,
      overdueTasks: 0,
      isManuallyCompleted: false,
      completionSource: CalendarCompletionSource.none,
      isCurrentDay: true,
    );
    return Right<AppFailure, CalendarDayDetailEntity>(
      CalendarDayDetailEntity(
        summary: summary,
        timezone: 'Asia/Kolkata',
        currentLocalDate: params.date,
        tasks: const <TaskEntity>[],
      ),
    );
  }

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> markDayCompleted(
    ManualDayCompletionParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, CalendarDaySummaryEntity>> undoManualCompletion(
    ManualDayCompletionParams params,
  ) => throw UnimplementedError();
}

void main() {
  testWidgets('StartupErrorApp renders fallback error screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());
    expect(find.text('Unable to start DayMark'), findsOneWidget);
    expect(
      find.text(
        'An unexpected error occurred during startup. Please restart the app.',
      ),
      findsOneWidget,
    );
  });

  test(
    'ProfileCubit, DashboardCubit, and TaskCubit reset() clear user state',
    () async {
      final ThemeCubit themeCubit = ThemeCubit();
      final ProfileRepository profileRepo = _StubProfileRepository();
      final ProfileCubit profileCubit = ProfileCubit(
        GetProfileUseCase(profileRepo),
        UpdateProfileUseCase(profileRepo),
        UploadProfilePhotoUseCase(profileRepo),
        DeleteProfilePhotoUseCase(profileRepo),
        GetProfileSettingsUseCase(profileRepo),
        UpdateProfileSettingsUseCase(profileRepo),
        themeCubit,
      );
      final DashboardCubit dashboardCubit = DashboardCubit(
        GetDashboardUseCase(_StubDashboardRepository()),
      );
      final TaskRepository taskRepo = _StubTaskRepository();
      final TaskCubit taskCubit = TaskCubit(
        GetTasksUseCase(taskRepo),
        CreateTaskUseCase(taskRepo),
        UpdateTaskUseCase(taskRepo),
        DeleteTaskUseCase(taskRepo),
        GetCategoriesUseCase(taskRepo),
        CreateCategoryUseCase(taskRepo),
        UpdateCategoryUseCase(taskRepo),
        DeleteCategoryUseCase(taskRepo),
      );
      final CalendarRepository calendarRepo = _StubCalendarRepository();
      final CalendarCubit calendarCubit = CalendarCubit(
        GetCalendarMonthUseCase(calendarRepo),
        GetCalendarWeekUseCase(calendarRepo),
        GetCalendarDayUseCase(calendarRepo),
        MarkDayCompletedUseCase(calendarRepo),
        UndoManualCompletionUseCase(calendarRepo),
      );
      addTearDown(() async {
        await calendarCubit.close();
        await taskCubit.close();
        await dashboardCubit.close();
        await profileCubit.close();
        await themeCubit.close();
      });

      await profileCubit.loadProfile();
      await dashboardCubit.loadDashboard();
      await calendarCubit.loadInitial();
      await taskCubit.loadTasksAndCategories();

      expect(profileCubit.state, isA<ProfileLoaded>());
      expect(dashboardCubit.state, isA<DashboardLoaded>());
      expect(calendarCubit.state, isA<CalendarLoaded>());
      expect(taskCubit.state, isA<TaskLoaded>());

      profileCubit.reset();
      dashboardCubit.reset();
      calendarCubit.reset();
      taskCubit.reset();

      expect(profileCubit.state, const ProfileInitial());
      expect(dashboardCubit.state, const DashboardInitial());
      expect(calendarCubit.state, isA<CalendarInitial>());
      expect(taskCubit.state, const TaskInitial());
    },
  );

  testWidgets(
    'DayMarkApp renders hydrated dark theme on first frame before auth/profile load',
    (WidgetTester tester) async {
      await getIt.reset();
      addTearDown(getIt.reset);

      final _InMemoryThemeStorage themeStorage = _InMemoryThemeStorage('dark');
      final ThemeCubit themeCubit = ThemeCubit(themeStorage);
      final _StubAuthRepository authRepo = _StubAuthRepository();
      final AuthSessionCubit sessionCubit = AuthSessionCubit(
        CheckSessionUseCase(authRepo),
        SignOutUseCase(authRepo),
      );
      final ProfileRepository profileRepo = _StubProfileRepository();
      final ProfileCubit profileCubit = ProfileCubit(
        GetProfileUseCase(profileRepo),
        UpdateProfileUseCase(profileRepo),
        UploadProfilePhotoUseCase(profileRepo),
        DeleteProfilePhotoUseCase(profileRepo),
        GetProfileSettingsUseCase(profileRepo),
        UpdateProfileSettingsUseCase(profileRepo),
        themeCubit,
      );
      final DashboardCubit dashboardCubit = DashboardCubit(
        GetDashboardUseCase(_StubDashboardRepository()),
      );
      final CalendarRepository calendarRepo = _StubCalendarRepository();
      final CalendarCubit calendarCubit = CalendarCubit(
        GetCalendarMonthUseCase(calendarRepo),
        GetCalendarWeekUseCase(calendarRepo),
        GetCalendarDayUseCase(calendarRepo),
        MarkDayCompletedUseCase(calendarRepo),
        UndoManualCompletionUseCase(calendarRepo),
      );
      final InsightRepository insightRepo = _StubInsightRepository();
      final InsightCubit insightCubit = InsightCubit(
        GetProductivityOverviewUseCase(insightRepo),
        GetWeeklyProductivityUseCase(insightRepo),
        GetProductivityStreaksUseCase(insightRepo),
        GetProductivityHeatmapUseCase(insightRepo),
      );
      final TaskRepository taskRepo = _StubTaskRepository();
      final TaskCubit taskCubit = TaskCubit(
        GetTasksUseCase(taskRepo),
        CreateTaskUseCase(taskRepo),
        UpdateTaskUseCase(taskRepo),
        DeleteTaskUseCase(taskRepo),
        GetCategoriesUseCase(taskRepo),
        CreateCategoryUseCase(taskRepo),
        UpdateCategoryUseCase(taskRepo),
        DeleteCategoryUseCase(taskRepo),
      );

      getIt.registerSingleton<ThemeCubit>(themeCubit);
      getIt.registerSingleton<AuthSessionCubit>(sessionCubit);
      getIt.registerSingleton<ProfileCubit>(profileCubit);
      getIt.registerSingleton<DashboardCubit>(dashboardCubit);
      getIt.registerSingleton<CalendarCubit>(calendarCubit);
      getIt.registerSingleton<InsightCubit>(insightCubit);
      getIt.registerSingleton<TaskCubit>(taskCubit);

      await getIt<ThemeCubit>().hydrate();
      await tester.pumpWidget(const DayMarkApp());

      final MaterialApp firstFrameApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(firstFrameApp.themeMode, ThemeMode.dark);
    },
  );
}

class _InMemoryThemeStorage implements ThemeStorage {
  String? _value;
  _InMemoryThemeStorage(this._value);

  @override
  Future<void> clearThemePreference() async => _value = null;

  @override
  Future<String?> getThemePreference() async => _value;

  @override
  Future<void> saveThemePreference(String preference) async =>
      _value = preference;
}

class _StubAuthRepository implements AuthRepository {
  @override
  Future<Either<AppFailure, AuthSessionEntity>> checkSession() async =>
      const Right<AppFailure, AuthSessionEntity>(
        AuthSessionEntity(isAuthenticated: true, isEmailVerified: true),
      );

  @override
  Future<Either<AppFailure, void>> sendPasswordResetEmail(
    ForgotPasswordParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login(LoginParams params) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> register(
    RegisterParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> resetPassword(ResetPasswordParams params) =>
      throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> changePassword(
    ChangePasswordParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> deleteAccount(
    DeleteAccountParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, void>> signOut({bool global = false}) async =>
      const Right<AppFailure, void>(null);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> verifyEmail(
    VerifyEmailParams params,
  ) => throw UnimplementedError();
}

class _StubInsightRepository implements InsightRepository {
  @override
  Future<Either<AppFailure, List<HeatmapDayEntity>>> getHeatmap(
    GetProductivityHeatmapParams params,
  ) async => const Left<AppFailure, List<HeatmapDayEntity>>(NetworkFailure());

  @override
  Future<Either<AppFailure, ProductivityOverviewEntity>> getOverview(
    GetProductivityOverviewParams params,
  ) async =>
      const Left<AppFailure, ProductivityOverviewEntity>(NetworkFailure());

  @override
  Future<Either<AppFailure, StreakSummaryEntity>> getStreaks() async =>
      const Left<AppFailure, StreakSummaryEntity>(NetworkFailure());

  @override
  Future<Either<AppFailure, WeeklyProductivityEntity>> getWeekly(
    GetWeeklyProductivityParams params,
  ) async => const Left<AppFailure, WeeklyProductivityEntity>(NetworkFailure());
}
