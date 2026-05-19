import 'auth_user_model.dart';

/// Wraps the login / register backend response:
/// { "token": "...", "user": { id, fullName, email, role, avatar, isActive } }
///
/// Note: the backend returns no refresh token — JWT-only strategy.
class AuthResponseModel {
  const AuthResponseModel({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUserModel user;

  /// Parses from the `data` object inside the API envelope:
  /// response.data['data'] → { token, user }
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] as String,
      user: AuthUserModel.fromJson(
        json['user'] as Map<String, dynamic>,
      ),
    );
  }
}
