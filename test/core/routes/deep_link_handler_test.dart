import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/core/get_it/get_injection.dart';
import 'package:daymark_tracking/core/routes/deep_link_handler.dart';
import 'package:daymark_tracking/core/routes/router.dart';
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/check_session_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/forgot_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/login_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/register_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/reset_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/sign_out_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/verify_email_usecase.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';

class _FakeAuthRepository implements AuthRepository {
  Completer<void>? signOutCompleter;
  bool authenticated = false;

  @override
  Future<Either<AppFailure, AuthSessionEntity>> checkSession() async {
    return Right(
      AuthSessionEntity(
        isAuthenticated: authenticated,
        isEmailVerified: authenticated,
      ),
    );
  }

  @override
  Future<Either<AppFailure, void>> signOut({bool global = false}) async {
    if (signOutCompleter != null) {
      await signOutCompleter!.future;
    }
    authenticated = false;
    return const Right(null);
  }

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
  Future<Either<AppFailure, void>> sendPasswordResetEmail(
    ForgotPasswordParams params,
  ) => throw UnimplementedError();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> verifyEmail(
    VerifyEmailParams params,
  ) => throw UnimplementedError();
}

void main() {
  test(
    'resolveAuthDeepLinkRoute parses custom scheme and https reset URLs',
    () {
      expect(
        resolveAuthDeepLinkRoute(
          Uri.parse('daymark://app/reset-password?token=abc123'),
        ),
        '/reset-password?token=abc123',
      );
      expect(
        resolveAuthDeepLinkRoute(
          Uri.parse('daymark://reset-password?token=xyz789'),
        ),
        '/reset-password?token=xyz789',
      );
      expect(
        resolveAuthDeepLinkRoute(
          Uri.parse('https://daymark.app/reset-password?token=web123'),
        ),
        '/reset-password?token=web123',
      );
      expect(
        resolveAuthDeepLinkRoute(Uri.parse('daymark://app/unknown')),
        isNull,
      );
    },
  );

  testWidgets('AppRouter preserves cold-start reset-password deep link', (
    WidgetTester tester,
  ) async {
    await getIt.reset();
    final AuthRepository repo = _FakeAuthRepository();
    getIt.registerFactory<AuthFormCubit>(
      () => AuthFormCubit(
        RegisterUseCase(repo),
        LoginUseCase(repo),
        ForgotPasswordUseCase(repo),
        ResetPasswordUseCase(repo),
        VerifyEmailUseCase(repo),
      ),
    );
    final AuthSessionCubit sessionCubit = AuthSessionCubit(
      CheckSessionUseCase(repo),
      SignOutUseCase(repo),
    );
    final AppRouter appRouter = AppRouter(sessionCubit);

    appRouter.handleDeepLinkRoute('/reset-password?token=cold_token');

    await tester.pumpWidget(
      BlocProvider<AuthSessionCubit>.value(
        value: sessionCubit,
        child: MaterialApp.router(routerConfig: appRouter.router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      appRouter.router.routeInformationProvider.value.uri.toString(),
      '/reset-password?token=cold_token',
    );
    expect(find.text('Reset Password'), findsOneWidget);

    appRouter.dispose();
    await sessionCubit.close();
    await getIt.reset();
  });

  testWidgets(
    'AppRouter does not redirect to /splash or flash /home on signOut',
    (WidgetTester tester) async {
      final _FakeAuthRepository repo = _FakeAuthRepository()
        ..authenticated = true
        ..signOutCompleter = Completer<void>();
      final AuthSessionCubit sessionCubit = AuthSessionCubit(
        CheckSessionUseCase(repo),
        SignOutUseCase(repo),
      );
      final AppRouter appRouter = AppRouter(sessionCubit);

      await tester.pumpWidget(
        BlocProvider<AuthSessionCubit>.value(
          value: sessionCubit,
          child: MaterialApp.router(routerConfig: appRouter.router),
        ),
      );
      await tester.pumpAndSettle();
      expect(appRouter.router.routeInformationProvider.value.uri.path, '/home');

      final List<String> visitedPaths = <String>[];
      void listener() {
        visitedPaths.add(
          appRouter.router.routeInformationProvider.value.uri.path,
        );
      }

      appRouter.router.routeInformationProvider.addListener(listener);

      final Future<void> signOutFuture = sessionCubit.signOut();
      await tester.pump();
      expect(appRouter.router.routeInformationProvider.value.uri.path, '/home');

      repo.signOutCompleter!.complete();
      await signOutFuture;
      await tester.pumpAndSettle();

      expect(
        appRouter.router.routeInformationProvider.value.uri.path,
        '/welcome',
      );
      expect(visitedPaths, isNot(contains('/splash')));

      appRouter.router.routeInformationProvider.removeListener(listener);
      appRouter.dispose();
      await sessionCubit.close();
    },
  );

  testWidgets(
    'AppRouter does not redirect to /splash or flash /home on signOut',
    (WidgetTester tester) async {
      final _FakeAuthRepository repo = _FakeAuthRepository()
        ..authenticated = true
        ..signOutCompleter = Completer<void>();
      final AuthSessionCubit sessionCubit = AuthSessionCubit(
        CheckSessionUseCase(repo),
        SignOutUseCase(repo),
      );
      final AppRouter appRouter = AppRouter(sessionCubit);

      await tester.pumpWidget(
        BlocProvider<AuthSessionCubit>.value(
          value: sessionCubit,
          child: MaterialApp.router(routerConfig: appRouter.router),
        ),
      );
      await tester.pumpAndSettle();
      expect(appRouter.router.routeInformationProvider.value.uri.path, '/home');

      final List<String> visitedPaths = <String>[];
      void listener() {
        visitedPaths.add(
          appRouter.router.routeInformationProvider.value.uri.path,
        );
      }

      appRouter.router.routeInformationProvider.addListener(listener);

      final Future<void> signOutFuture = sessionCubit.signOut();
      await tester.pump();
      expect(appRouter.router.routeInformationProvider.value.uri.path, '/home');

      repo.signOutCompleter!.complete();
      await signOutFuture;
      await tester.pumpAndSettle();

      expect(
        appRouter.router.routeInformationProvider.value.uri.path,
        '/welcome',
      );
      expect(visitedPaths, isNot(contains('/splash')));

      appRouter.router.routeInformationProvider.removeListener(listener);
      appRouter.dispose();
      await sessionCubit.close();
    },
  );
}
