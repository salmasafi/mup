import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/employee_entity.dart';
import '../repositories/employee_repository.dart';

@lazySingleton
class GetEmployeesUseCase implements UseCase<List<Employee>, NoParams> {
  final EmployeeRepository repository;

  GetEmployeesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Employee>>> call(NoParams params) {
    return repository.getEmployees();
  }
}
