import 'package:dio/dio.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/networking/dio_client.dart';
import '../models/employee_profile_model.dart';

/// Handles all raw HTTP calls for the employee profile feature.
/// Throws [DioException] on network/HTTP errors — callers convert
/// these to [AppException] via [AppException.fromDioException].
class EmployeeProfileRemoteDatasource {
  EmployeeProfileRemoteDatasource({DioClient? client})
      : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  // ── GET /employees/me/profile ─────────────────────────────────────────

  /// Fetches (or creates if missing) the profile for the current user.
  Future<EmployeeProfileModel> getMyProfile() async {
    final response = await _dio.get(ApiConfig.employeeProfile);
    return EmployeeProfileModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // ── PUT /employees/me/profile ─────────────────────────────────────────

  /// Updates the profile for the current user.
  /// Only non-null fields are sent in the request body.
  ///
  /// Field mapping from Register Step 2:
  ///   jobTitle  → headline
  ///   skills[]  → skills
  ///   location  → location
  ///   phone     → phone
  ///   "N years of experience" → experience
  Future<EmployeeProfileModel> updateMyProfile({
    String? headline,
    List<String>? skills,
    String? location,
    String? phone,
    String? experience,
    String? bio,
    String? experienceLevel,
    String? education,
    String? portfolioUrl,
    String? linkedinUrl,
    String? githubUrl,
  }) async {
    final body = <String, dynamic>{};
    if (headline != null) body['headline'] = headline;
    if (skills != null) body['skills'] = skills;
    if (location != null) body['location'] = location;
    if (phone != null) body['phone'] = phone;
    if (experience != null) body['experience'] = experience;
    if (bio != null) body['bio'] = bio;
    if (experienceLevel != null) body['experienceLevel'] = experienceLevel;
    if (education != null) body['education'] = education;
    if (portfolioUrl != null) body['portfolioUrl'] = portfolioUrl;
    if (linkedinUrl != null) body['linkedinUrl'] = linkedinUrl;
    if (githubUrl != null) body['githubUrl'] = githubUrl;

    final response =
        await _dio.put(ApiConfig.employeeProfile, data: body);
    return EmployeeProfileModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
