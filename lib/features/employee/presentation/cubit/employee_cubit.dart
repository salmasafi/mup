import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/employee_entity.dart';
import '../../domain/usecases/get_employees_usecase.dart';

part 'employee_state.dart';

@injectable
class EmployeeCubit extends Cubit<EmployeeState> {
  final GetEmployeesUseCase getEmployeesUseCase;

  EmployeeCubit(this.getEmployeesUseCase) : super(EmployeeInitial());

  Future<void> loadEmployees() async {
    emit(EmployeeLoading());
    final result = await getEmployeesUseCase(NoParams());
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employees) => emit(EmployeesLoaded(employees)),
    );
  }
}
