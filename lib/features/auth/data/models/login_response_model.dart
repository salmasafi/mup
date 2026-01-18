import '../../domain/repositories/auth_repository.dart';
import 'app_model.dart';
import 'user_model.dart';

class LoginResponseModel extends LoginResponse {
  final String jti;

  const LoginResponseModel({
    required UserModel user,
    required List<AppModel> apps,
    required String token,
    required this.jti,
  }) : super(user: user, apps: apps, token: token);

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
      'user': (user as UserModel).toJson(),
      'apps': apps.map((app) => (app as AppModel).toJson()).toList(),
      'token': token,
      'jti': jti,
    };
  }

  @override
  List<Object?> get props => [...super.props, jti];
}
