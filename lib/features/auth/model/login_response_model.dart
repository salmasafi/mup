import 'package:equatable/equatable.dart';
import 'app_model.dart';
import 'user_model.dart';

class LoginResponseModel extends Equatable {
  final UserModel user;
  final List<AppModel> apps;
  final String token;
  final String jti;

  const LoginResponseModel({
    required this.user,
    required this.apps,
    required this.token,
    required this.jti,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      apps: (json['apps'] as List<dynamic>)
          .map((appJson) => AppModel.fromJson(appJson as Map<String, dynamic>))
          .toList(),
      token: json['token'] as String,
      jti: json['jti'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'apps': apps.map((app) => app.toJson()).toList(),
      'token': token,
      'jti': jti,
    };
  }

  @override
  List<Object> get props => [user, apps, token, jti];
}
