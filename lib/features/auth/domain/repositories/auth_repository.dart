import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/register_params.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });

  Future<Either<Failure, User>> register(RegisterParams params);

  Future<Either<Failure, User?>> checkAuthStatus();

  Future<Either<Failure, Unit>> logout();
}
