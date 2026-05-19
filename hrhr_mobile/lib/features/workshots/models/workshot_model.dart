/// Represents a single WorkShot (short-video candidate post).
class WorkshotModel {
  const WorkshotModel({
    required this.id,
    required this.thumbnailUrl,
    required this.fullName,
    required this.headline,
    this.avatarUrl,
    required this.description,
    this.videoUrl,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.saves = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isFollowing = false,
    this.progress = 0.0,
    this.location,
    this.experienceYears,
    this.education,
    this.age,
    this.isOpenToWork = true,
    this.videoType = 'profile',
  });

  final String id;
  final String thumbnailUrl;

  /// Phase 7: real Cloudinary video URL for playback.
  /// Null for mock items that don't have a video yet.
  final String? videoUrl;

  final String fullName;
  final String headline;
  final String? avatarUrl;
  final String description;
  final int likes;
  final int comments;
  final int shares;
  final int saves;
  final bool isLiked;
  final bool isSaved;
  final bool isFollowing;

  /// Fallback progress value (0.0–1.0) used when no real video controller is
  /// available. Computed from `duration` in the feed mapper. The real progress
  /// bar is driven by the VideoPlayerController listener in Phase 7.
  final double progress;

  // ── Profile preview fields ────────────────────────────────────────────
  final String? location;
  final int? experienceYears;
  final String? education;
  final int? age;
  final bool isOpenToWork;

  /// Feed tab filter: 'profile' (candidate video) | 'job' (company posting).
  /// Used by the Profile / All / Jobs top tabs. Defaults to 'profile'.
  final String videoType;

  WorkshotModel copyWith({
    bool? isLiked,
    bool? isSaved,
    bool? isFollowing,
    int? likes,
    int? saves,
    String? videoType,
  }) =>
      WorkshotModel(
        id: id,
        thumbnailUrl: thumbnailUrl,
        videoUrl: videoUrl,
        fullName: fullName,
        headline: headline,
        avatarUrl: avatarUrl,
        description: description,
        likes: likes ?? this.likes,
        comments: comments,
        shares: shares,
        saves: saves ?? this.saves,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
        isFollowing: isFollowing ?? this.isFollowing,
        progress: progress,
        location: location,
        experienceYears: experienceYears,
        education: education,
        age: age,
        isOpenToWork: isOpenToWork,
        videoType: videoType ?? this.videoType,
      );

  String get firstInitial =>
      fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
}
