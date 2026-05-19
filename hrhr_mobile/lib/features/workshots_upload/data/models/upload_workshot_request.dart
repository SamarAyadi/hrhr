/// Data holder for a single WorkShot upload submission.
///
/// Passed from [ShareWorkshotScreen] → [UploadBloc] → [WorkshotsUploadDatasource].
class UploadWorkshotRequest {
  const UploadWorkshotRequest({
    required this.videoPath,
    required this.title,
    required this.description,
    required this.skills,
    required this.visibility,
    this.thumbnailPath,
  });

  /// Absolute path of the selected video file on disk.
  final String videoPath;

  /// WorkShot title shown in the feed (maps to backend `title`).
  final String title;

  /// Longer description / caption (maps to backend `description`).
  final String description;

  /// Comma-separated skill tags, split before sending (e.g. "Flutter, Dart").
  final List<String> skills;

  /// 'public' | 'private' (maps to backend `visibility`).
  final String visibility;

  /// Optional cover image path. If null the backend auto-generates a thumbnail.
  final String? thumbnailPath;
}
