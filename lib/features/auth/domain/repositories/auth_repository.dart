import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../entities/app_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, LoginResponse>> login(String email, String password);
  Future<Either<Failure, LoginResponse?>> getSavedSession();
  Future<void> logout();
}

class LoginResponse extends Equatable {
  final UserEntity user;
  final List<AppEntity> apps;
  final String token;

  const LoginResponse({
    required this.user,
    required this.apps,
    required this.token,
  });

  @override
  List<Object?> get props => [user, apps, token];
}
