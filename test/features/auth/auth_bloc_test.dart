import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/usecase/usecase.dart';
import 'package:weather_app/features/auth/domain/entities/register_params.dart';
import 'package:weather_app/features/auth/domain/entities/user.dart';
import 'package:weather_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:weather_app/features/auth/presentation/bloc/auth_bloc.dart';

class MockLogin extends Mock implements LoginUseCase {}

class MockRegister extends Mock implements RegisterUseCase {}

class MockCheck extends Mock implements CheckAuthStatusUseCase {}

class MockLogout extends Mock implements LogoutUseCase {}

const tUser = User(
  id: 1,
  username: 'emilys',
  email: 'emily@x.dev',
  firstName: 'Emily',
  lastName: 'Johnson',
);

const tParams = RegisterParams(
  firstName: 'Adi',
  lastName: 'Jain',
  username: 'adij',
  email: 'adi@x.dev',
  password: 'secret1',
);

void main() {
  late MockLogin login;
  late MockRegister register;
  late MockCheck check;
  late MockLogout logout;

  setUpAll(() {
    registerFallbackValue(const LoginParams(username: '', password: ''));
    registerFallbackValue(tParams);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    login = MockLogin();
    register = MockRegister();
    check = MockCheck();
    logout = MockLogout();
  });

  AuthBloc build() => AuthBloc(
        loginUseCase: login,
        registerUseCase: register,
        checkAuthStatusUseCase: check,
        logoutUseCase: logout,
      );

  blocTest<AuthBloc, AuthState>(
    'login success -> loading, authenticated',
    build: () {
      when(() => login(any()))
          .thenAnswer((_) async => const Right<Failure, User>(tUser));
      return build();
    },
    act: (b) => b.add(
      const AuthLoginRequested(username: 'emilys', password: 'emilyspass'),
    ),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.authenticated, user: tUser),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'login failure -> loading, failure with message',
    build: () {
      when(() => login(any())).thenAnswer(
        (_) async =>
            const Left<Failure, User>(BadRequestFailure('Invalid credentials')),
      );
      return build();
    },
    act: (b) => b.add(
      const AuthLoginRequested(username: 'bad', password: 'bad123'),
    ),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(
        status: AuthStatus.failure,
        errorMessage: 'Invalid credentials',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'register success -> registered notice, NOT authenticated',
    build: () {
      when(() => register(any()))
          .thenAnswer((_) async => const Right<Failure, User>(tUser));
      return build();
    },
    act: (b) => b.add(const AuthRegisterRequested(tParams)),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(
        status: AuthStatus.registered,
        infoMessage: AuthBloc.registrationNotice,
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'logout -> unauthenticated and user cleared',
    build: () {
      when(() => logout(any()))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));
      return build();
    },
    seed: () => const AuthState(status: AuthStatus.authenticated, user: tUser),
    act: (b) => b.add(const AuthLogoutRequested()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
    verify: (_) => verify(() => logout(any())).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'app start with a valid saved session -> authenticated',
    build: () {
      when(() => check(any()))
          .thenAnswer((_) async => const Right<Failure, User?>(tUser));
      return build();
    },
    act: (b) => b.add(const AuthCheckRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.authenticated, user: tUser),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'app start without a session -> unauthenticated',
    build: () {
      when(() => check(any()))
          .thenAnswer((_) async => const Right<Failure, User?>(null));
      return build();
    },
    act: (b) => b.add(const AuthCheckRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.unauthenticated),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'expired session found on resume -> unauthenticated with message',
    build: () {
      when(() => check(any()))
          .thenAnswer((_) async => const Right<Failure, User?>(null));
      return build();
    },
    seed: () => const AuthState(status: AuthStatus.authenticated, user: tUser),
    act: (b) => b.add(const AuthSessionValidationRequested()),
    expect: () => [
      const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Your session has expired. Please sign in again.',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'still-valid session on resume -> no state change',
    build: () {
      when(() => check(any()))
          .thenAnswer((_) async => const Right<Failure, User?>(tUser));
      return build();
    },
    seed: () => const AuthState(status: AuthStatus.authenticated, user: tUser),
    act: (b) => b.add(const AuthSessionValidationRequested()),
    expect: () => <AuthState>[],
  );
}
