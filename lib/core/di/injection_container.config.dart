// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/auth/data/datasources/auth_local_data_source.dart'
    as _i852;
import '../../features/auth/data/datasources/auth_remote_data_source.dart'
    as _i107;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/login_usecase.dart' as _i188;
import '../../features/auth/presentation/cubit/auth_cubit.dart' as _i117;
import '../../features/department/data/datasources/department_remote_data_source.dart'
    as _i279;
import '../../features/department/data/repositories/department_repository_impl.dart'
    as _i622;
import '../../features/department/domain/repositories/department_repository.dart'
    as _i696;
import '../../features/department/domain/usecases/get_departments_usecase.dart'
    as _i19;
import '../../features/department/presentation/cubit/department_cubit.dart'
    as _i97;
import '../../features/employee/data/datasources/employee_remote_data_source.dart'
    as _i188;
import '../../features/employee/data/repositories/employee_repository_impl.dart'
    as _i346;
import '../../features/employee/domain/repositories/employee_repository.dart'
    as _i219;
import '../../features/employee/domain/usecases/get_employees_usecase.dart'
    as _i179;
import '../../features/employee/presentation/cubit/employee_cubit.dart'
    as _i680;
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart'
    as _i951;
import '../../features/notifications/data/datasources/notifications_websocket_data_source.dart'
    as _i323;
import '../../features/notifications/data/repositories/notifications_repository_impl.dart'
    as _i201;
import '../../features/notifications/domain/repositories/notifications_repository.dart'
    as _i563;
import '../../features/notifications/domain/usecases/connect_websocket_usecase.dart'
    as _i621;
import '../../features/notifications/domain/usecases/get_notifications_usecase.dart'
    as _i587;
import '../../features/notifications/domain/usecases/get_unread_count_usecase.dart'
    as _i85;
import '../../features/notifications/domain/usecases/mark_all_as_read_usecase.dart'
    as _i1003;
import '../../features/notifications/domain/usecases/mark_as_read_usecase.dart'
    as _i756;
import '../../features/notifications/presentation/cubit/notifications_cubit.dart'
    as _i405;
import '../../features/ticket/data/datasources/ticket_remote_data_source.dart'
    as _i148;
import '../../features/ticket/data/repositories/ticket_repository_impl.dart'
    as _i650;
import '../../features/ticket/domain/repositories/ticket_repository.dart'
    as _i980;
import '../../features/ticket/domain/usecases/get_tickets_usecase.dart'
    as _i915;
import '../../features/ticket/domain/usecases/manage_ticket_usecase.dart'
    as _i544;
import '../../features/ticket/domain/usecases/misc_ticket_usecase.dart'
    as _i1049;
import '../../features/ticket/presentation/cubit/ticket_cubit.dart' as _i257;
import 'network_module.dart' as _i567;
import 'persistence_module.dart' as _i484;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final persistenceModule = _$PersistenceModule();
    final networkModule = _$NetworkModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => persistenceModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i361.Dio>(() => networkModule.dio);
    gh.lazySingleton<_i279.DepartmentRemoteDataSource>(
      () => _i279.DepartmentRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i107.AuthRemoteDataSource>(
      () => _i107.AuthRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i323.NotificationsWebSocketDataSource>(
      () => _i323.NotificationsWebSocketDataSourceImpl(),
    );
    gh.lazySingleton<_i951.NotificationsRemoteDataSource>(
      () => _i951.NotificationsRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i188.EmployeeRemoteDataSource>(
      () => _i188.EmployeeRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i148.TicketRemoteDataSource>(
      () => _i148.TicketRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i696.DepartmentRepository>(
      () => _i622.DepartmentRepositoryImpl(
        gh<_i279.DepartmentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i852.AuthLocalDataSource>(
      () => _i852.AuthLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i219.EmployeeRepository>(
      () => _i346.EmployeeRepositoryImpl(gh<_i188.EmployeeRemoteDataSource>()),
    );
    gh.lazySingleton<_i563.NotificationsRepository>(
      () => _i201.NotificationsRepositoryImpl(
        remoteDataSource: gh<_i951.NotificationsRemoteDataSource>(),
        webSocketDataSource: gh<_i323.NotificationsWebSocketDataSource>(),
      ),
    );
    gh.lazySingleton<_i980.TicketRepository>(
      () => _i650.TicketRepositoryImpl(gh<_i148.TicketRemoteDataSource>()),
    );
    gh.lazySingleton<_i915.GetTicketsUseCase>(
      () => _i915.GetTicketsUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i544.CreateTicketUseCase>(
      () => _i544.CreateTicketUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i544.UpdateTicketUseCase>(
      () => _i544.UpdateTicketUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i544.DeleteTicketUseCase>(
      () => _i544.DeleteTicketUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i1049.AddCommentUseCase>(
      () => _i1049.AddCommentUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i1049.DownloadAttachmentUseCase>(
      () => _i1049.DownloadAttachmentUseCase(gh<_i980.TicketRepository>()),
    );
    gh.lazySingleton<_i19.GetDepartmentsUseCase>(
      () => _i19.GetDepartmentsUseCase(gh<_i696.DepartmentRepository>()),
    );
    gh.lazySingleton<_i179.GetEmployeesUseCase>(
      () => _i179.GetEmployeesUseCase(gh<_i219.EmployeeRepository>()),
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        gh<_i107.AuthRemoteDataSource>(),
        gh<_i852.AuthLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i621.ConnectWebSocketUseCase>(
      () => _i621.ConnectWebSocketUseCase(gh<_i563.NotificationsRepository>()),
    );
    gh.lazySingleton<_i587.GetNotificationsUseCase>(
      () => _i587.GetNotificationsUseCase(gh<_i563.NotificationsRepository>()),
    );
    gh.lazySingleton<_i85.GetUnreadCountUseCase>(
      () => _i85.GetUnreadCountUseCase(gh<_i563.NotificationsRepository>()),
    );
    gh.lazySingleton<_i1003.MarkAllAsReadUseCase>(
      () => _i1003.MarkAllAsReadUseCase(gh<_i563.NotificationsRepository>()),
    );
    gh.lazySingleton<_i756.MarkAsReadUseCase>(
      () => _i756.MarkAsReadUseCase(gh<_i563.NotificationsRepository>()),
    );
    gh.factory<_i405.NotificationsCubit>(
      () => _i405.NotificationsCubit(
        getNotificationsUseCase: gh<_i587.GetNotificationsUseCase>(),
        getUnreadCountUseCase: gh<_i85.GetUnreadCountUseCase>(),
        markAsReadUseCase: gh<_i756.MarkAsReadUseCase>(),
        markAllAsReadUseCase: gh<_i1003.MarkAllAsReadUseCase>(),
        connectWebSocketUseCase: gh<_i621.ConnectWebSocketUseCase>(),
        repository: gh<_i563.NotificationsRepository>(),
      ),
    );
    gh.factory<_i97.DepartmentCubit>(
      () => _i97.DepartmentCubit(gh<_i19.GetDepartmentsUseCase>()),
    );
    gh.lazySingleton<_i188.LoginUseCase>(
      () => _i188.LoginUseCase(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i117.AuthCubit>(
      () => _i117.AuthCubit(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i257.TicketCubit>(
      () => _i257.TicketCubit(
        gh<_i915.GetTicketsUseCase>(),
        gh<_i544.CreateTicketUseCase>(),
        gh<_i544.UpdateTicketUseCase>(),
        gh<_i544.DeleteTicketUseCase>(),
        gh<_i1049.AddCommentUseCase>(),
        gh<_i1049.DownloadAttachmentUseCase>(),
      ),
    );
    gh.factory<_i680.EmployeeCubit>(
      () => _i680.EmployeeCubit(gh<_i179.GetEmployeesUseCase>()),
    );
    return this;
  }
}

class _$PersistenceModule extends _i484.PersistenceModule {}

class _$NetworkModule extends _i567.NetworkModule {}
