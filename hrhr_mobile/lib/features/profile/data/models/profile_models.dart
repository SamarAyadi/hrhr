import 'package:equatable/equatable.dart';

// ── Enums ─────────────────────────────────────────────────────────────────────

enum ProfileType { employee, company }

// ── Supporting models ─────────────────────────────────────────────────────────

class ProfileStat extends Equatable {
  const ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}

class ExperienceModel extends Equatable {
  const ExperienceModel({
    required this.id,
    required this.jobTitle,
    required this.company,
    required this.location,
    required this.startDate,
    this.endDate,
    this.isCurrentRole = false,
    this.description,
  });

  final String id;
  final String jobTitle;
  final String company;
  final String location;
  final String startDate;
  final String? endDate;
  final bool isCurrentRole;
  final String? description;

  @override
  List<Object?> get props => [id, jobTitle, company, startDate, endDate, isCurrentRole];
}

class EducationModel extends Equatable {
  const EducationModel({
    required this.id,
    required this.school,
    required this.degree,
    required this.fieldOfStudy,
    required this.startDate,
    this.endDate,
    this.isCurrentlyStudying = false,
    this.description,
  });

  final String id;
  final String school;
  final String degree;
  final String fieldOfStudy;
  final String startDate;
  final String? endDate;
  final bool isCurrentlyStudying;
  final String? description;

  @override
  List<Object?> get props => [id, school, degree, startDate, endDate];
}

class SkillModel extends Equatable {
  const SkillModel({
    required this.id,
    required this.title,
    required this.level,
    this.tools,
    this.year,
    this.issuer,
  });

  final String id;
  final String title;

  /// 'Advanced' | 'Proficient' | 'Beginner' | 'Certificate'
  final String level;
  final String? tools;
  final String? year;
  final String? issuer;

  @override
  List<Object?> get props => [id, title, level];
}

class WorkshotPreviewModel extends Equatable {
  const WorkshotPreviewModel({
    required this.id,
    required this.thumbnailUrl,
    this.duration = '1:30',
    this.views = 500,
    this.likes = 120,
  });

  final String id;
  final String thumbnailUrl;
  final String duration;
  final int views;
  final int likes;

  @override
  List<Object?> get props => [id, thumbnailUrl];
}

// ── Primary model ─────────────────────────────────────────────────────────────

class ProfileModel extends Equatable {
  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    required this.role,
    required this.location,
    required this.stat1,
    required this.stat2,
    required this.stat3,
    this.about,
    this.statusLabel = 'Available to hire',
    this.isAvailable = true,
    this.isFollowing = false,
    this.type = ProfileType.employee,
    this.experiences = const [],
    this.educations = const [],
    this.skills = const [],
    this.workshots = const [],
    this.country,
    this.city,
  });

  final String id;
  final String fullName;
  final String avatarUrl;
  final String role;
  final String location;
  final String? about;
  final String statusLabel;
  final bool isAvailable;
  final bool isFollowing;
  final ProfileType type;

  /// Three stats shown in the header row.
  final ProfileStat stat1;
  final ProfileStat stat2;
  final ProfileStat stat3;

  final List<ExperienceModel> experiences;
  final List<EducationModel> educations;
  final List<SkillModel> skills;
  final List<WorkshotPreviewModel> workshots;

  final String? country;
  final String? city;

  ProfileModel copyWith({
    bool? isFollowing,
    List<ExperienceModel>? experiences,
    List<EducationModel>? educations,
    List<SkillModel>? skills,
    String? fullName,
    String? avatarUrl,
    String? role,
    String? location,
    String? about,
    String? statusLabel,
    bool? isAvailable,
    String? country,
    String? city,
  }) =>
      ProfileModel(
        id: id,
        fullName: fullName ?? this.fullName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        role: role ?? this.role,
        location: location ?? this.location,
        stat1: stat1,
        stat2: stat2,
        stat3: stat3,
        about: about ?? this.about,
        statusLabel: statusLabel ?? this.statusLabel,
        isAvailable: isAvailable ?? this.isAvailable,
        isFollowing: isFollowing ?? this.isFollowing,
        type: type,
        experiences: experiences ?? this.experiences,
        educations: educations ?? this.educations,
        skills: skills ?? this.skills,
        workshots: workshots,
        country: country ?? this.country,
        city: city ?? this.city,
      );

  @override
  List<Object?> get props => [
        id,
        fullName,
        avatarUrl,
        role,
        isFollowing,
        experiences,
        educations,
        skills,
      ];
}
