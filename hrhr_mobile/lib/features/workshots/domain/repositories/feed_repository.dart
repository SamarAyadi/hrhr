import '../../data/models/feed_page_model.dart';

/// Domain contract for the WorkShots feed data layer.
abstract class FeedRepository {
  /// Fetches one page of public feed videos.
  Future<FeedPageResult> getFeedVideos({
    required int page,
    int limit = 10,
    String sort = '-createdAt',
    String? search,
    String? skill,
    String? location,
  });
}
