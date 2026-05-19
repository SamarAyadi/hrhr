import 'dart:convert';
import 'package:equatable/equatable.dart';

/// Represents the authenticated user returned by the backend.
/// Matches the `formatUser` shape from `auth.service.js`:
/// { id, fullName, email, role, avatar, isActive }
class AuthUserModel extends Equatable {
  const AuthUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.avatar,
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? avatar;
  final bool isActive;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      avatar: json['avatar'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role,
        'avatar': avatar,
        'isActive': isActive,
      };

  /// Serialize to a JSON string for [StorageService].
  String toJsonString() => jsonEncode(toJson());

  /// Deserialize from a JSON string stored in [StorageService].
  static AuthUserModel? fromJsonString(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      return AuthUserModel.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, fullName, email, role, avatar, isActive];
}
