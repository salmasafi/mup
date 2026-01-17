part of 'department_cubit.dart';

abstract class DepartmentState extends Equatable {
  const DepartmentState();
  @override
  List<Object> get props => [];
}

class DepartmentInitial extends DepartmentState {}

class DepartmentLoading extends DepartmentState {}

class DepartmentsLoaded extends DepartmentState {
  final List<Department> departments;
  const DepartmentsLoaded(this.departments);
  @override
  List<Object> get props => [departments];
}

class DepartmentError extends DepartmentState {
  final String message;
  const DepartmentError(this.message);
  @override
  List<Object> get props => [message];
}
