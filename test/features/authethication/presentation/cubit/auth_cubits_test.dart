import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daymark_tracking/core/errors/failures/app_failure.dart';
import 'package:daymark_tracking/features/authethication/domain/entity/auth_session_entity.dart';
import 'package:daymark_tracking/features/authethication/domain/params/auth_params.dart';
import 'package:daymark_tracking/features/authethication/domain/repository/auth_repository.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/change_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/check_session_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/forgot_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/login_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/register_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/reset_password_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/sign_out_usecase.dart';
import 'package:daymark_tracking/features/authethication/domain/usecases/verify_email_usecase.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_form_state.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_cubit.dart';
import 'package:daymark_tracking/features/authethication/presentation/cubit/auth_session_state.dart';

class _FakeAuthRepository implements AuthRepository {
  AppFailure? failure;
  AuthSessionEntity session = const AuthSessionEntity(
    isAuthenticated: true,
    isEmailVerified: true,
  );

  @override
  Future<Either<AppFailure, AuthSessionEntity>> register(
    RegisterParams params,
  ) async => failure != null ? Left(failure!) : Right(session);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login(
    LoginParams params,
  ) async => failure != null ? Left(failure!) : Right(session);

  @override
  Future<Either<AppFailure, void>> sendPasswordResetEmail(
    ForgotPasswordParams params,
  ) async => failure != null ? Left(failure!) : const Right(null);

  @override
  Future<Either<AppFailure, void>> resetPassword(
    ResetPasswordParams params,
  ) async => failure != null ? Left(failure!) : const Right(null);

  @override
  Future<Either<AppFailure, void>> changePassword(
    ChangePasswordParams params,
  ) async => failure != null ? Left(failure!) : const Right(null);

  @override
  Future<Either<AppFailure, void>> deleteAccount(
    DeleteAccountParams params,
  ) async => failure != null ? Left(failure!) : const Right(null);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> verifyEmail(
    VerifyEmailParams params,
  ) async => failure != null ? Left(failure!) : Right(session);

  @override
  Future<Either<AppFailure, AuthSessionEntity>> checkSession() async =>
      failure != null ? Left(failure!) : Right(session);

  Completer<void>? signOutCompleter;
  @override
  Future<Either<AppFailure, void>> signOut({bool global = false}) async {
    if (signOutCompleter != null) {
      await signOutCompleter!.future;
    }
    return failure != null ? Left(failure!) : const Right(null);
  }
}

void main() {
  late _FakeAuthRepository repository;
  late AuthSessionCubit sessionCubit;
  late AuthFormCubit formCubit;

  setUp(() {
    repository = _FakeAuthRepository();
    sessionCubit = AuthSessionCubit(
      CheckSessionUseCase(repository),
      SignOutUseCase(repository),
    );
    formCubit = AuthFormCubit(
      RegisterUseCase(repository),
      LoginUseCase(repository),
      ForgotPasswordUseCase(repository),
      ResetPasswordUseCase(repository),
      VerifyEmailUseCase(repository),
      ChangePasswordUseCase(repository),
    );
  });

  tearDown(() async {
    await sessionCubit.close();
    await formCubit.close();
  });

  test('AuthSessionCubit emits Authenticated when session exists', () async {
    await sessionCubit.checkSession();
    expect(sessionCubit.state, const AuthSessionAuthenticated());
  });

  test('AuthSessionCubit emits Unauthenticated after signOut', () async {
    await sessionCubit.signOut();
    expect(sessionCubit.state, const AuthSessionUnauthenticated());
  });

  test(
    'AuthSessionCubit emits SigningOut then Unauthenticated even on failure',
    () async {
      repository.failure = const NetworkFailure();
      final List<AuthSessionState> emitted = <AuthSessionState>[];
      final sub = sessionCubit.stream.listen(emitted.add);

      await sessionCubit.signOut();
      await pumpEventQueue();
      await sub.cancel();

      expect(emitted, <AuthSessionState>[
        const AuthSessionSigningOut(),
        const AuthSessionUnauthenticated(),
      ]);
    },
  );

  test('checkSession cannot override AuthSessionSigningOut', () async {
    repository.signOutCompleter = Completer<void>();
    final List<AuthSessionState> emitted = <AuthSessionState>[];
    final sub = sessionCubit.stream.listen(emitted.add);

    final Future<void> signOutFuture = sessionCubit.signOut();
    expect(sessionCubit.state, const AuthSessionSigningOut());

    await sessionCubit.checkSession();
    expect(sessionCubit.state, const AuthSessionSigningOut());

    repository.signOutCompleter!.complete();
    await signOutFuture;
    await pumpEventQueue();
    await sub.cancel();

    expect(emitted, <AuthSessionState>[
      const AuthSessionSigningOut(),
      const AuthSessionUnauthenticated(),
    ]);
  });

  test('AuthFormCubit emits LoginSuccess and Error cleanly', () async {
    await formCubit.login(
      const LoginParams(email: 'a@b.com', password: 'password123'),
    );
    expect(formCubit.state, isA<AuthFormLoginSuccess>());

    repository.failure = const InvalidCredentialsFailure();
    await formCubit.login(
      const LoginParams(email: 'a@b.com', password: 'wrongpassword'),
    );
    expect(formCubit.state, const AuthFormError(InvalidCredentialsFailure()));
  });

  test('AuthSessionCubit.expireSession transitions Authenticated to Unauthenticated once', () async {
    await sessionCubit.checkSession();
    expect(sessionCubit.state, const AuthSessionAuthenticated());

    final List<AuthSessionState> emitted = <AuthSessionState>[];
    final sub = sessionCubit.stream.listen(emitted.add);

    sessionCubit.expireSession();
    sessionCubit.expireSession();
    await pumpEventQueue();
    await sub.cancel();

    expect(emitted, <AuthSessionState>[const AuthSessionUnauthenticated()]);
  });

  test('AuthSessionCubit.expireSession transitions Authenticated to Unauthenticated once', () async {
    await sessionCubit.checkSession();
    expect(sessionCubit.state, const AuthSessionAuthenticated());

    final List<AuthSessionState> emitted = <AuthSessionState>[];
    final sub = sessionCubit.stream.listen(emitted.add);

    sessionCubit.expireSession();
    sessionCubit.expireSession();
    await pumpEventQueue();
    await sub.cancel();

    expect(emitted, <AuthSessionState>[const AuthSessionUnauthenticated()]);
  });

  test('AuthFormCubit emits ChangePasswordSuccess and Error cleanly', () async {
    await formCubit.changePassword(
      const ChangePasswordParams(
        currentPassword: 'oldpassword123',
        newPassword: 'newpassword123',
      ),
    );
    expect(formCubit.state, const AuthFormChangePasswordSuccess());

    repository.failure = const InvalidCredentialsFailure(
      'Incorrect current password.',
    );
    await formCubit.changePassword(
      const ChangePasswordParams(
        currentPassword: 'wrongpassword',
        newPassword: 'newpassword123',
      ),
    );
    expect(
      formCubit.state,
      const AuthFormError(
        InvalidCredentialsFailure('Incorrect current password.'),
      ),
    );
  });
}
