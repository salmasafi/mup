import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(String email, String password);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio client;

  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<LoginResponse> login(String email, String password) async {
    try {
      // Using relative path '/auth/login' since baseUrl is configured in Dio module
      // Full URL: {baseUrl}/auth/login
      final response = await client.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      // Check for successful response
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        // Validate response structure
        if (data['user'] == null || data['token'] == null) {
          throw ServerFailure('Invalid response format: missing user or token');
        }

        // Parse response data
        final user = UserModel.fromJson(data['user']);
        final apps =
            (data['apps'] as List?)
                ?.map((e) => AppModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        final token = data['token'] as String;

        return LoginResponse(user: user, apps: apps, token: token);
      } else {
        throw ServerFailure(
          'Login failed: ${response.statusMessage ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      // Handle different types of Dio errors
      if (e.response != null) {
        final message =
            e.response?.data?['message'] ??
            e.response?.statusMessage ??
            'Server error occurred';
        throw ServerFailure('Login failed: $message');
      } else {
        throw ServerFailure(
          e.message ?? 'Network error: Unable to connect to server',
        );
      }
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
}
