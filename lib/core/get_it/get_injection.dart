import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:daymark_tracking/core/config/app_config.dart';
import 'package:daymark_tracking/core/network/dio_client.dart';
import 'package:daymark_tracking/core/notifications/notification_service.dart';
import 'package:daymark_tracking/core/storage/theme_storage.dart';
import 'package:daymark_tracking/core/storage/token_storage.dart';
import 'package:daymark_tracking/core/theme/theme_cubit.dart';
import 'package:daymark_tracking/features/authethication/data/datasource/auth_remote_datasource.dart';
import 'package:daymark_tracking/features/authethication/data/datasource/auth_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/authethication/data/repository/auth_repository_impl.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/change_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/check_session_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/delete_account_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/forgot_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/login_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/register_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/reset_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/sign_out_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/verify_email_usecase.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/calender/data/datasource/calendar_remote_datasource.dart';
import 'package:daymark_tracking/features/calender/data/datasource/calendar_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/calender/data/repository/calendar_repository_impl.dart';
import 'package:daymark_tracking/features/calender/domain/repository/calendar_repository.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_day_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_month_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/get_calendar_week_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/mark_day_completed_usecase.dart';
import 'package:daymark_tracking/features/calender/domain/usecases/undo_manual_completion_usecase.dart';
import 'package:daymark_tracking/features/calender/presentation/cubit/calendar_cubit.dart';
import 'package:daymark_tracking/features/dashboard/data/datasource/dashboard_remote_datasource.dart';
import 'package:daymark_tracking/features/dashboard/data/datasource/dashboard_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'package:daymark_tracking/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:daymark_tracking/features/dashboard/domain/usecases/get_dashboard_usecase.dart';
import 'package:daymark_tracking/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daymark_tracking/features/insight/data/datasource/insight_remote_datasource.dart';
import 'package:daymark_tracking/features/insight/data/datasource/insight_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/insight/data/repository/insight_repository_impl.dart';
import 'package:daymark_tracking/features/insight/domain/repository/insight_repository.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_heatmap_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_overview_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_productivity_streaks_usecase.dart';
import 'package:daymark_tracking/features/insight/domain/usecases/get_weekly_productivity_usecase.dart';
import 'package:daymark_tracking/features/insight/presentation/cubit/insight_cubit.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource.dart';
import 'package:daymark_tracking/features/profile/data/datasource/profile_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/profile/data/repository/profile_repository_impl.dart';
import 'package:daymark_tracking/features/profile/domain/repository/profile_repository.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/delete_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_settings_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:daymark_tracking/features/profile/domain/usecases/upload_profile_photo_usecase.dart';
import 'package:daymark_tracking/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:daymark_tracking/features/task/data/datasource/task_remote_datasource.dart';
import 'package:daymark_tracking/features/task/data/datasource/task_remote_datasource_impl.dart';
import 'package:daymark_tracking/features/task/data/repository/task_repository_impl.dart';
import 'package:daymark_tracking/features/task/domain/repository/task_repository.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/create_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/delete_task_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_categories_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_task_by_id_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/get_tasks_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_category_usecase.dart';
import 'package:daymark_tracking/features/task/domain/usecases/update_task_usecase.dart';
import 'package:daymark_tracking/features/task/presentation/cubit/task_cubit.dart';

final GetIt getIt = GetIt.instance;

void setupInjection() {
  // Core
  getIt.registerLazySingleton<AppConfig>(() => AppConfig.fromEnvironment());

  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  getIt.registerLazySingleton<TokenStorage>(
    () => SecureTokenStorageImpl(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<ThemeStorage>(
    () => SecureThemeStorageImpl(getIt<FlutterSecureStorage>()),
  );

  getIt.registerLazySingleton<DioClient>(
    () => DioClient(
      config: getIt<AppConfig>(),
      tokenStorage: getIt<TokenStorage>(),
      attachToken: true,
      onSessionExpired: () => getIt<AuthSessionCubit>().expireSession(),
    ),
  );

  getIt.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(getIt<ThemeStorage>()),
  );

  getIt.registerLazySingleton<NotificationService>(
    () => LocalNotificationServiceImpl(),
  );

  // Auth Data
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<TokenStorage>(),
    ),
  );

  // Auth Use Cases
  getIt.registerFactory<RegisterUseCase>(
    () => RegisterUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<ForgotPasswordUseCase>(
    () => ForgotPasswordUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<VerifyEmailUseCase>(
    () => VerifyEmailUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<CheckSessionUseCase>(
    () => CheckSessionUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<SignOutUseCase>(
    () => SignOutUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<DeleteAccountUseCase>(
    () => DeleteAccountUseCase(getIt<AuthRepository>()),
  );

  // Auth Cubits
  getIt.registerLazySingleton<AuthSessionCubit>(
    () =>
        AuthSessionCubit(getIt<CheckSessionUseCase>(), getIt<SignOutUseCase>()),
  );

  getIt.registerFactory<AuthFormCubit>(
    () => AuthFormCubit(
      getIt<RegisterUseCase>(),
      getIt<LoginUseCase>(),
      getIt<ForgotPasswordUseCase>(),
      getIt<ResetPasswordUseCase>(),
      getIt<VerifyEmailUseCase>(),
      getIt<ChangePasswordUseCase>(),
    ),
  );

  // Profile Data
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(getIt<ProfileRemoteDataSource>()),
  );

  // Profile Use Cases
  getIt.registerFactory<GetProfileUseCase>(
    () => GetProfileUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerFactory<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerFactory<UploadProfilePhotoUseCase>(
    () => UploadProfilePhotoUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerFactory<DeleteProfilePhotoUseCase>(
    () => DeleteProfilePhotoUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerFactory<GetProfileSettingsUseCase>(
    () => GetProfileSettingsUseCase(getIt<ProfileRepository>()),
  );
  getIt.registerFactory<UpdateProfileSettingsUseCase>(
    () => UpdateProfileSettingsUseCase(getIt<ProfileRepository>()),
  );

  // Profile Cubit
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      getIt<GetProfileUseCase>(),
      getIt<UpdateProfileUseCase>(),
      getIt<UploadProfilePhotoUseCase>(),
      getIt<DeleteProfilePhotoUseCase>(),
      getIt<GetProfileSettingsUseCase>(),
      getIt<UpdateProfileSettingsUseCase>(),
      getIt<ThemeCubit>(),
      getIt<DeleteAccountUseCase>(),
      getIt<NotificationService>(),
    ),
  );

  // Dashboard Data
  getIt.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(getIt<DashboardRemoteDataSource>()),
  );

  // Dashboard Use Cases
  getIt.registerFactory<GetDashboardUseCase>(
    () => GetDashboardUseCase(getIt<DashboardRepository>()),
  );

  // Dashboard Cubit
  getIt.registerFactory<DashboardCubit>(
    () => DashboardCubit(getIt<GetDashboardUseCase>()),
  );

  // Task Data
  getIt.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(getIt<TaskRemoteDataSource>()),
  );

  // Task Use Cases
  getIt.registerFactory<GetTasksUseCase>(
    () => GetTasksUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<GetTaskByIdUseCase>(
    () => GetTaskByIdUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<CreateTaskUseCase>(
    () => CreateTaskUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<UpdateTaskUseCase>(
    () => UpdateTaskUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<DeleteTaskUseCase>(
    () => DeleteTaskUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<CreateCategoryUseCase>(
    () => CreateCategoryUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<UpdateCategoryUseCase>(
    () => UpdateCategoryUseCase(getIt<TaskRepository>()),
  );
  getIt.registerFactory<DeleteCategoryUseCase>(
    () => DeleteCategoryUseCase(getIt<TaskRepository>()),
  );

  // Task Cubit
  getIt.registerFactory<TaskCubit>(
    () => TaskCubit(
      getIt<GetTasksUseCase>(),
      getIt<CreateTaskUseCase>(),
      getIt<UpdateTaskUseCase>(),
      getIt<DeleteTaskUseCase>(),
      getIt<GetCategoriesUseCase>(),
      getIt<CreateCategoryUseCase>(),
      getIt<UpdateCategoryUseCase>(),
      getIt<DeleteCategoryUseCase>(),
    ),
  );

  // Calendar Data
  getIt.registerLazySingleton<CalendarRemoteDataSource>(
    () => CalendarRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<CalendarRepository>(
    () => CalendarRepositoryImpl(getIt<CalendarRemoteDataSource>()),
  );

  // Calendar Use Cases
  getIt.registerFactory<GetCalendarMonthUseCase>(
    () => GetCalendarMonthUseCase(getIt<CalendarRepository>()),
  );
  getIt.registerFactory<GetCalendarWeekUseCase>(
    () => GetCalendarWeekUseCase(getIt<CalendarRepository>()),
  );
  getIt.registerFactory<GetCalendarDayUseCase>(
    () => GetCalendarDayUseCase(getIt<CalendarRepository>()),
  );
  getIt.registerFactory<MarkDayCompletedUseCase>(
    () => MarkDayCompletedUseCase(getIt<CalendarRepository>()),
  );
  getIt.registerFactory<UndoManualCompletionUseCase>(
    () => UndoManualCompletionUseCase(getIt<CalendarRepository>()),
  );

  // Calendar Cubit
  getIt.registerFactory<CalendarCubit>(
    () => CalendarCubit(
      getIt<GetCalendarMonthUseCase>(),
      getIt<GetCalendarWeekUseCase>(),
      getIt<GetCalendarDayUseCase>(),
      getIt<MarkDayCompletedUseCase>(),
      getIt<UndoManualCompletionUseCase>(),
    ),
  );

  // Insight Data
  getIt.registerLazySingleton<InsightRemoteDataSource>(
    () => InsightRemoteDataSourceImpl(getIt<DioClient>()),
  );

  getIt.registerLazySingleton<InsightRepository>(
    () => InsightRepositoryImpl(getIt<InsightRemoteDataSource>()),
  );

  // Insight Use Cases
  getIt.registerFactory<GetProductivityOverviewUseCase>(
    () => GetProductivityOverviewUseCase(getIt<InsightRepository>()),
  );
  getIt.registerFactory<GetWeeklyProductivityUseCase>(
    () => GetWeeklyProductivityUseCase(getIt<InsightRepository>()),
  );
  getIt.registerFactory<GetProductivityStreaksUseCase>(
    () => GetProductivityStreaksUseCase(getIt<InsightRepository>()),
  );
  getIt.registerFactory<GetProductivityHeatmapUseCase>(
    () => GetProductivityHeatmapUseCase(getIt<InsightRepository>()),
  );

  // Insight Cubit
  getIt.registerFactory<InsightCubit>(
    () => InsightCubit(
      getIt<GetProductivityOverviewUseCase>(),
      getIt<GetWeeklyProductivityUseCase>(),
      getIt<GetProductivityStreaksUseCase>(),
      getIt<GetProductivityHeatmapUseCase>(),
    ),
  );
}
