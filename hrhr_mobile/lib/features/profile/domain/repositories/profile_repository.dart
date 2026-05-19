import '../../data/models/profile_models.dart';

/// Abstract contract for the profile repository.
abstract class ProfileRepository {
  Future<ProfileModel> getProfile(String userId);
  Future<ProfileModel> getMyProfile();
  Future<ProfileModel> updateMyProfile(ProfileModel updated);
  Future<ProfileModel> toggleFollow(String userId);
  Future<ProfileModel> addExperience(String userId, ExperienceModel exp);
  Future<ProfileModel> addEducation(String userId, EducationModel edu);
  Future<ProfileModel> addSkill(String userId, SkillModel skill);
}
