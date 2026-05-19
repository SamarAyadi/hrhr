import '../../domain/repositories/profile_repository.dart';
import '../models/profile_models.dart';

const _u = 'https://images.unsplash.com';

/// Mock implementation of [ProfileRepository].
/// Simulates async network calls with [Future.delayed].
class ProfileRepositoryImpl implements ProfileRepository {
  // ── Singleton mock database ──────────────────────────────────────────────

  static final _markMartinez = ProfileModel(
    id: 'user_mark',
    fullName: 'Mark Martinez',
    avatarUrl:
        '$_u/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&face=true',
    role: 'Senior Product Designer',
    location: 'Aleppo, Syria',
    about:
        'Senior Android Engineer with more than 5 years of experience. '
        'A defensive programmer, highly focused on reliable, maintainable '
        'code whilst having very high standards for UI work and an eye for design.',
    statusLabel: 'Available to hire',
    isAvailable: true,
    isFollowing: false,
    type: ProfileType.employee,
    stat1: const ProfileStat(value: '258', label: 'Followers'),
    stat2: const ProfileStat(value: '535', label: 'Following'),
    stat3: const ProfileStat(value: '754', label: 'View'),
    country: 'Syria',
    city: 'Aleppo',
    experiences: const [
      ExperienceModel(
        id: 'exp1',
        jobTitle: 'Senior Product Designer',
        company: 'TechCorp Inc.',
        location: 'San Francisco, CA',
        startDate: '2021',
        endDate: 'Present',
        isCurrentRole: true,
        description:
            'Leading design for flagship products, managing a team of 5 '
            'designers, and establishing design systems used across the '
            'organization.',
      ),
      ExperienceModel(
        id: 'exp2',
        jobTitle: 'Product Designer',
        company: 'StartupXYZ',
        location: 'Remote',
        startDate: '2019',
        endDate: '2021',
        isCurrentRole: false,
        description:
            'Designed and shipped multiple product features from 0 to 1, '
            'conducted user research, and collaborated with engineering teams.',
      ),
    ],
    educations: const [
      EducationModel(
        id: 'edu1',
        school: 'Rhode Island School of Design',
        degree: 'Master of Fine Arts',
        fieldOfStudy: 'Interaction Design',
        startDate: '2014',
        endDate: '2016',
        description:
            'Focused on human-computer interaction, design research methods, '
            'and advanced prototyping techniques.',
      ),
      EducationModel(
        id: 'edu2',
        school: 'University of California, Berkeley',
        degree: 'Product Designer',
        fieldOfStudy: 'Cognitive Science',
        startDate: '2010',
        endDate: '2014',
        description:
            'Minor in Cognitive Science. Completed coursework in HCI, '
            'information visualization, and software engineering.',
      ),
    ],
    skills: const [
      SkillModel(
        id: 'sk1',
        title: 'Design Tools Expert',
        level: 'Advanced',
        tools: 'Figma, Sketch, Adobe Creative Suite, Principle',
      ),
      SkillModel(
        id: 'sk2',
        title: 'Prototyping & Development',
        level: 'Proficient',
        tools: 'Framer, HTML/CSS, React basics, Design Systems',
      ),
      SkillModel(
        id: 'sk3',
        title: 'Google UX Design Professional Certificate',
        level: 'Certificate',
        year: '2020',
        issuer: 'Coursera × Google',
      ),
    ],
    workshots: const [
      WorkshotPreviewModel(
        id: 'wsp1',
        thumbnailUrl: '$_u/photo-1507003211169-0a1dd7228f2d?w=200&h=350&fit=crop',
        duration: '1:42',
        views: 12000,
        likes: 2400,
      ),
      WorkshotPreviewModel(
        id: 'wsp2',
        thumbnailUrl: '$_u/photo-1573496359142-b8d87734a5a2?w=200&h=350&fit=crop',
        duration: '0:58',
        views: 8500,
        likes: 1200,
      ),
      WorkshotPreviewModel(
        id: 'wsp3',
        thumbnailUrl: '$_u/photo-1519085360753-af0119f7cbe7?w=200&h=350&fit=crop',
        duration: '2:15',
        views: 6300,
        likes: 890,
      ),
      WorkshotPreviewModel(
        id: 'wsp4',
        thumbnailUrl: '$_u/photo-1580489944761-15a19d654956?w=200&h=350&fit=crop',
        duration: '1:20',
        views: 4100,
        likes: 560,
      ),
      WorkshotPreviewModel(
        id: 'wsp5',
        thumbnailUrl: '$_u/photo-1472099645785-5658abf4ff4e?w=200&h=350&fit=crop',
        duration: '3:01',
        views: 19800,
        likes: 3200,
      ),
      WorkshotPreviewModel(
        id: 'wsp6',
        thumbnailUrl: '$_u/photo-1438761681033-6461ffad8d80?w=200&h=350&fit=crop',
        duration: '1:05',
        views: 2700,
        likes: 380,
      ),
    ],
  );

  static final _luminaTech = ProfileModel(
    id: 'company_lumina',
    fullName: 'Lumina Tech',
    avatarUrl:
        '$_u/photo-1486325212027-8081e485255e?w=400&h=400&fit=crop',
    role: 'Saas & Cloud  Solutions',
    location: 'San Francisco, CA',
    about:
        'Lumina Tech is a leading provider of cloud-based solutions for the '
        'modern enterprise. We believe in building software that empowers '
        'teams to work smarter, not harder.',
    statusLabel: 'Actively Hiring',
    isAvailable: true,
    isFollowing: false,
    type: ProfileType.company,
    stat1: const ProfileStat(value: '12', label: 'Open Jobs'),
    stat2: const ProfileStat(value: '1.2k', label: 'Employees'),
    stat3: const ProfileStat(value: '8.5k', label: 'Followers'),
    experiences: const [],
    educations: const [],
    skills: const [],
    workshots: const [],
  );

  static final Map<String, ProfileModel> _db = {
    'user_mark': _markMartinez,
    'company_lumina': _luminaTech,
  };

  final String _myUserId = 'user_mark';

  // ── Interface ─────────────────────────────────────────────────────────────

  @override
  Future<ProfileModel> getProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _db[userId] ?? _markMartinez;
  }

  @override
  Future<ProfileModel> getMyProfile() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _db[_myUserId]!;
  }

  @override
  Future<ProfileModel> updateMyProfile(ProfileModel updated) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _db[_myUserId] = updated;
    return updated;
  }

  @override
  Future<ProfileModel> toggleFollow(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final profile = _db[userId];
    if (profile == null) throw Exception('Profile not found');
    final updated = profile.copyWith(isFollowing: !profile.isFollowing);
    _db[userId] = updated;
    return updated;
  }

  @override
  Future<ProfileModel> addExperience(String userId, ExperienceModel exp) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final profile = _db[userId];
    if (profile == null) throw Exception('Profile not found');
    final updated =
        profile.copyWith(experiences: [...profile.experiences, exp]);
    _db[userId] = updated;
    return updated;
  }

  @override
  Future<ProfileModel> addEducation(String userId, EducationModel edu) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final profile = _db[userId];
    if (profile == null) throw Exception('Profile not found');
    final updated =
        profile.copyWith(educations: [...profile.educations, edu]);
    _db[userId] = updated;
    return updated;
  }

  @override
  Future<ProfileModel> addSkill(String userId, SkillModel skill) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final profile = _db[userId];
    if (profile == null) throw Exception('Profile not found');
    final updated = profile.copyWith(skills: [...profile.skills, skill]);
    _db[userId] = updated;
    return updated;
  }
}
