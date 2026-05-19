import '../../data/models/employee_profile_model.dart';

/// Abstract contract for the employee profile repository.
/// Implementations live in `data/repositories/`.
abstract class EmployeeProfileRepository {
  /// Fetches (or lazily creates) the profile for the current user.
  Future<EmployeeProfileModel> getMyProfile();

  /// Partially updates the profile.
  /// Only the fields provided (non-null) are sent to the server.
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
  });
}
