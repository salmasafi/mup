import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/department_entity.dart';
import '../../domain/repositories/department_repository.dart';
import '../datasources/department_remote_data_source.dart';

@LazySingleton(as: DepartmentRepository)
class DepartmentRepositoryImpl implements DepartmentRepository {
  final DepartmentRemoteDataSource remoteDataSource;

  DepartmentRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Department>>> getDepartments() async {
    try {
      final result = await remoteDataSource.getDepartments();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
