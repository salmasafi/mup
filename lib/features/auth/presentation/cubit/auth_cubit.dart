import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/services/api_service.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit(this.authRepository) : super(AuthInitial());

  Future<void> checkSession() async {
    final result = await authRepository.getSavedSession();
    result.fold((failure) => emit(AuthInitial()), (response) {
      if (response != null) {
        _updateApiService(response);
        emit(AuthLoginSuccess(response));
      } else {
        emit(AuthInitial());
      }
    });
  }

  void _updateApiService(LoginResponse response) {
    ApiService.setToken(response.token);
    ApiService.setUserId(response.user.id);
    if (response.apps.isNotEmpty) {
      ApiService.setAppSubdomain(response.apps[0].subdomain);
      ApiService.setAppId(response.apps[0].id);
    }
  }

  Future<void> login(String email, String password) async {
    emit(AuthLoginLoading());
    final result = await authRepository.login(email, password);

    result.fold((failure) => emit(AuthLoginError(failure.message)), (response) {
      _updateApiService(response);
      emit(AuthLoginSuccess(response));
    });
  }

  Future<void> logout() async {
    await authRepository.logout();
    ApiService.clear();
    emit(AuthInitial());
  }
}
