import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/department_entity.dart';

abstract class DepartmentRepository {
  Future<Either<Failure, List<Department>>> getDepartments();
}
