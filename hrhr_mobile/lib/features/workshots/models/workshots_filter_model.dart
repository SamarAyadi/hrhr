/// Filter state for the WorkShots feed.
class WorkshotsFilter {
  const WorkshotsFilter({
    this.availability = 'Available only',
    this.jobType,
    this.experienceYears = 0,
    this.skills,
  });

  final String availability;
  final String? jobType;
  final int experienceYears;
  final String? skills;

  WorkshotsFilter copyWith({
    String? availability,
    String? jobType,
    int? experienceYears,
    String? skills,
  }) =>
      WorkshotsFilter(
        availability: availability ?? this.availability,
        jobType: jobType ?? this.jobType,
        experienceYears: experienceYears ?? this.experienceYears,
        skills: skills ?? this.skills,
      );
}
