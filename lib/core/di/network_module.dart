import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../constants/endpoints.dart';
import '../services/api_service.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Dio get dio {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add interceptors for Auth and App Subdomain
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add authorization token if available
          if (ApiService.userToken != null) {
            options.headers['Authorization'] = 'Bearer ${ApiService.userToken}';
          }
          // Add app subdomain header if available (for multi-tenant)
          if (ApiService.appSubdomain != null) {
            options.headers['x-app'] = ApiService.appSubdomain!;
          }
          // Add app ID header if available
          if (ApiService.currentAppId != null) {
            options.headers['X-App-Id'] = ApiService.currentAppId!.toString();
          }
          return handler.next(options);
        },
      ),
    );

    // Add logging interceptor
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    );

    return dio;
  }
}
