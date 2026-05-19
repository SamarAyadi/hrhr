/// Data models for the Search feature.

// ── Talent ────────────────────────────────────────────────────────────────────

/// A talent / employee result returned by the search.
class SearchTalentModel {
  const SearchTalentModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    required this.role,
    required this.experienceYears,
    required this.location,
    this.isFollowing = false,
    this.isAvailableToHire = true,
  });

  final String id;
  final String fullName;
  final String avatarUrl;
  final String role;
  final int experienceYears;
  final String location;
  final bool isFollowing;
  final bool isAvailableToHire;

  SearchTalentModel copyWith({bool? isFollowing}) => SearchTalentModel(
        id: id,
        fullName: fullName,
        avatarUrl: avatarUrl,
        role: role,
        experienceYears: experienceYears,
        location: location,
        isFollowing: isFollowing ?? this.isFollowing,
        isAvailableToHire: isAvailableToHire,
      );
}

// ── WorkShot result ───────────────────────────────────────────────────────────

/// A WorkShot video result (popular or matching a query).
class SearchWorkshotModel {
  const SearchWorkshotModel({
    required this.id,
    required this.thumbnailUrl,
    this.duration = '1:40',
    this.views = 500,
    this.likes = 120,
  });

  final String id;
  final String thumbnailUrl;
  final String duration;
  final int views;
  final int likes;
}

// ── Filters ───────────────────────────────────────────────────────────────────

/// Active filter selections for a talent search.
class SearchFilters {
  const SearchFilters({
    this.availableOnly = false,
    this.experienceLevel,
    this.workType,
    this.skills = const [],
    this.industry,
    this.location,
  });

  final bool availableOnly;

  /// 'Junior' | 'Mid' | 'Senior'
  final String? experienceLevel;

  /// 'Remote' | 'On-site' | 'Hybrid'
  final String? workType;

  final List<String> skills;
  final String? industry;
  final String? location;

  bool get hasActiveFilters =>
      availableOnly ||
      experienceLevel != null ||
      workType != null ||
      skills.isNotEmpty ||
      industry != null ||
      location != null;

  /// Human-readable labels for active-filter chips.
  List<String> get activeChipLabels {
    return [
      if (availableOnly) 'Available Only',
      if (experienceLevel != null) experienceLevel!,
      if (workType != null) workType!,
      ...skills,
      if (industry != null) industry!,
      if (location != null) location!,
    ];
  }

  SearchFilters copyWith({
    bool? availableOnly,
    String? experienceLevel,
    String? workType,
    List<String>? skills,
    String? industry,
    String? location,
    bool clearExperienceLevel = false,
    bool clearWorkType = false,
    bool clearIndustry = false,
    bool clearLocation = false,
  }) =>
      SearchFilters(
        availableOnly: availableOnly ?? this.availableOnly,
        experienceLevel:
            clearExperienceLevel ? null : (experienceLevel ?? this.experienceLevel),
        workType: clearWorkType ? null : (workType ?? this.workType),
        skills: skills ?? this.skills,
        industry: clearIndustry ? null : (industry ?? this.industry),
        location: clearLocation ? null : (location ?? this.location),
      );

  /// Remove a specific chip label from the active filters.
  SearchFilters removeChip(String label) {
    if (label == 'Available Only') return copyWith(availableOnly: false);
    if (label == experienceLevel) return copyWith(clearExperienceLevel: true);
    if (label == workType) return copyWith(clearWorkType: true);
    if (label == industry) return copyWith(clearIndustry: true);
    if (label == location) return copyWith(clearLocation: true);
    if (skills.contains(label)) {
      return copyWith(skills: skills.where((s) => s != label).toList());
    }
    return this;
  }
}
