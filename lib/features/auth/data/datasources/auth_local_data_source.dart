import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/login_response_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveAuthData(LoginResponseModel authData);
  Future<LoginResponseModel?> getAuthData();
  Future<void> clearAuthData();
}

@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _authKey = 'CACHED_AUTH_DATA';

  AuthLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> saveAuthData(LoginResponseModel authData) async {
    final String jsonString = jsonEncode(authData.toJson());
    await sharedPreferences.setString(_authKey, jsonString);
  }

  @override
  Future<LoginResponseModel?> getAuthData() async {
    final String? jsonString = sharedPreferences.getString(_authKey);
    if (jsonString != null) {
      return LoginResponseModel.fromJson(jsonDecode(jsonString));
    }
    return null;
  }

  @override
  Future<void> clearAuthData() async {
    await sharedPreferences.remove(_authKey);
  }
}
