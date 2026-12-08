part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// App start: restore + validate the saved session.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// App resumed: silently re-validate the session while signed in.
class AuthSessionValidationRequested extends AuthEvent {
  const AuthSessionValidationRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  const AuthLoginRequested({
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [username, password];
}

class AuthRegisterRequested extends AuthEvent {
  final RegisterParams params;

  const AuthRegisterRequested(this.params);

  @override
  List<Object?> get props => [params];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
