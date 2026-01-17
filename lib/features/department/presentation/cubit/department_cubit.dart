import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/department_entity.dart';
import '../../domain/usecases/get_departments_usecase.dart';

part 'department_state.dart';

@injectable
class DepartmentCubit extends Cubit<DepartmentState> {
  final GetDepartmentsUseCase getDepartmentsUseCase;

  DepartmentCubit(this.getDepartmentsUseCase) : super(DepartmentInitial());

  Future<void> loadDepartments() async {
    emit(DepartmentLoading());
    final result = await getDepartmentsUseCase(NoParams());
    result.fold(
      (failure) => emit(DepartmentError(failure.message)),
      (departments) => emit(DepartmentsLoaded(departments)),
    );
  }
}
