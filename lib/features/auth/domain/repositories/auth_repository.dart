import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../entities/app_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, LoginResponse>> login(String email, String password);
}

class LoginResponse {
  final UserEntity user;
  final List<AppEntity> apps;
  final String token;

  const LoginResponse({
    required this.user,
    required this.apps,
    required this.token,
  });
}
