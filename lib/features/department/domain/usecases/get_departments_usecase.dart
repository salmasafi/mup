import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/department_entity.dart';
import '../repositories/department_repository.dart';

@lazySingleton
class GetDepartmentsUseCase implements UseCase<List<Department>, NoParams> {
  final DepartmentRepository repository;

  GetDepartmentsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Department>>> call(NoParams params) {
    return repository.getDepartments();
  }
}
