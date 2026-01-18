import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_local_data_source.dart';
import '../models/login_response_model.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<Either<Failure, LoginResponse>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await remoteDataSource.login(email, password);

      // Save for persistence
      if (response is LoginResponseModel) {
        await localDataSource.saveAuthData(response);
      }

      return Right(response);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoginResponse?>> getSavedSession() async {
    try {
      final savedData = await localDataSource.getAuthData();
      return Right(savedData);
    } catch (e) {
      return Left(CacheFailure('Failed to load saved session'));
    }
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearAuthData();
  }
}
