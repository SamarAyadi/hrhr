import 'package:equatable/equatable.dart';

/// Mirrors the `formatProfile` shape from `employee.service.js`:
/// { id, user, headline, bio, skills, location, experienceLevel,
///   education, experience, portfolioUrl, linkedinUrl, githubUrl,
///   phone, isProfileCompleted }
class EmployeeProfileModel extends Equatable {
  const EmployeeProfileModel({
    required this.id,
    this.headline,
    this.bio,
    this.skills = const [],
    this.location,
    this.experienceLevel,
    this.experience,
    this.education,
    this.portfolioUrl,
    this.linkedinUrl,
    this.githubUrl,
    this.phone,
    this.isProfileCompleted = false,
  });

  final String id;
  final String? headline;
  final String? bio;
  final List<String> skills;
  final String? location;

  /// 'student' | 'junior' | 'mid' | 'senior'
  final String? experienceLevel;

  /// Free-form experience string, e.g. "3 years of experience"
  final String? experience;
  final String? education;
  final String? portfolioUrl;
  final String? linkedinUrl;
  final String? githubUrl;
  final String? phone;
  final bool isProfileCompleted;

  factory EmployeeProfileModel.fromJson(Map<String, dynamic> json) {
    return EmployeeProfileModel(
      id: json['id'] as String? ?? '',
      headline: json['headline'] as String?,
      bio: json['bio'] as String?,
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      location: json['location'] as String?,
      experienceLevel: json['experienceLevel'] as String?,
      experience: json['experience'] as String?,
      education: json['education'] as String?,
      portfolioUrl: json['portfolioUrl'] as String?,
      linkedinUrl: json['linkedinUrl'] as String?,
      githubUrl: json['githubUrl'] as String?,
      phone: json['phone'] as String?,
      isProfileCompleted: json['isProfileCompleted'] as bool? ?? false,
    );
  }

  bool get hasAnyProfile =>
      (headline != null && headline!.isNotEmpty) ||
      (location != null && location!.isNotEmpty) ||
      skills.isNotEmpty;

  @override
  List<Object?> get props => [
        id, headline, bio, skills, location, experienceLevel,
        experience, education, portfolioUrl, linkedinUrl,
        githubUrl, phone, isProfileCompleted,
      ];
}
