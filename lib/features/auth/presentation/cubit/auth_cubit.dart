import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/services/api_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart'; // for LoginResponse

part 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;

  AuthCubit(this.loginUseCase) : super(AuthInitial());

  Future<void> login(String email, String password) async {
    emit(AuthLoginLoading());
    final result = await loginUseCase(
      LoginParams(email: email, password: password),
    );

    result.fold((failure) => emit(AuthLoginError(failure.message)), (response) {
      // Maintain side-effects for now until further refactoring
      ApiService.setToken(response.token);
      ApiService.setUserId(response.user.id);
      if (response.apps.isNotEmpty) {
        ApiService.setAppSubdomain(response.apps[0].subdomain);
        ApiService.setAppId(response.apps[0].id);
      }

      // Use the Domain Entity/Response in the state.
      // Note: The previous state expected LoginResponseModel.
      // I need to ensure AuthLoginSuccess uses the new LoginResponse or adapt it.
      // To be safe, I will update AuthState to accept LoginResponse (Domain).
      emit(AuthLoginSuccess(response));
    });
  }
}
