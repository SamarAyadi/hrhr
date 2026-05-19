import 'package:dio/dio.dart';
import '../../../../core/networking/dio_client.dart';
import '../../../../core/utils/app_exception.dart';
import '../../domain/repositories/employee_profile_repository.dart';
import '../datasource/employee_profile_remote_datasource.dart';
import '../models/employee_profile_model.dart';

/// Concrete implementation of [EmployeeProfileRepository].
/// Converts [DioException]s to [AppException] so callers only handle
/// [AppException].
class EmployeeProfileRepositoryImpl implements EmployeeProfileRepository {
  EmployeeProfileRepositoryImpl({
    EmployeeProfileRemoteDatasource? datasource,
    DioClient? client,
  }) : _datasource =
            datasource ?? EmployeeProfileRemoteDatasource(client: client);

  final EmployeeProfileRemoteDatasource _datasource;

  @override
  Future<EmployeeProfileModel> getMyProfile() async {
    try {
      return await _datasource.getMyProfile();
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  @override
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
    try {
      return await _datasource.updateMyProfile(
        headline: headline,
        skills: skills,
        location: location,
        phone: phone,
        experience: experience,
        bio: bio,
        experienceLevel: experienceLevel,
        education: education,
        portfolioUrl: portfolioUrl,
        linkedinUrl: linkedinUrl,
        githubUrl: githubUrl,
      );
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }
}
