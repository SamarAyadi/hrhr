import '../../models/workshot_model.dart';

/// Maps one backend Video JSON object (from `GET /feed/videos`)
/// to the app-layer [WorkshotModel].
///
/// Backend Video fields available in the feed endpoint:
///   _id, owner { _id, fullName, avatar, role },
///   title, description, videoUrl, thumbnailUrl, duration,
///   skills, likesCount, viewsCount, createdAt
///
/// Fields NOT available (in EmployeeProfile, not Video):
///   location, experienceYears, education, age — set to null.
///
/// Fields not yet in the API:
///   isLiked, isSaved, isFollowing, commentsCount, sharesCount
///   — all default to false / 0 until Phase 8.
abstract class FeedVideoModel {
  static WorkshotModel fromJson(Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>? ?? {};

    final rawThumb = json['thumbnailUrl'] as String?;
    final rawVideo = json['videoUrl'] as String?;

    // Thumbnail: prefer explicit thumbnailUrl, fall back to nothing
    // (card shows a dark placeholder until it loads).
    final thumbnailUrl =
        (rawThumb != null && rawThumb.isNotEmpty) ? rawThumb : '';

    // videoUrl: keep raw Cloudinary URL; null / empty → no video layer.
    final videoUrl =
        (rawVideo != null && rawVideo.isNotEmpty) ? rawVideo : null;

    final duration = (json['duration'] as num?)?.toDouble() ?? 0;

    return WorkshotModel(
      id: json['_id'] as String? ?? '',
      thumbnailUrl: thumbnailUrl,
      videoUrl: videoUrl,
      fullName: owner['fullName'] as String? ?? 'Unknown',

      // `title` is the closest proxy for a headline/role descriptor.
      headline: json['title'] as String? ?? '',

      avatarUrl: _nullIfEmpty(owner['avatar'] as String?),
      description: json['description'] as String? ?? '',

      // Engagement counts from the server.
      likes: (json['likesCount'] as num?)?.toInt() ?? 0,
      comments: 0, // Phase 8: commentsCount not yet in feed API
      shares: (json['viewsCount'] as num?)?.toInt() ?? 0, // views as proxy
      saves: 0, // Phase 8: savesCount not yet in feed API

      // Interaction state: server-side flags not yet implemented.
      isLiked: false,
      isSaved: false,
      isFollowing: false,

      // Fallback progress (used only when controller is null/unready).
      // Videos > 60s show a full bar; 0-duration shows a default 0.4 fill.
      progress: duration > 0 ? (duration / 60).clamp(0.0, 1.0) : 0.4,

      // Profile fields — require EmployeeProfile join (Phase 8).
      location: null,
      experienceYears: null,
      education: null,
      age: null,
      isOpenToWork: false,
    );
  }

  static String? _nullIfEmpty(String? s) =>
      (s != null && s.isNotEmpty) ? s : null;
}
