import '../../models/workshot_model.dart';
import 'feed_video_model.dart';

/// Pagination metadata returned by `GET /feed/videos`.
///
/// Mirrors the `pagination` block from the backend's `parsePagination` helper:
///   { page, limit, totalItems, totalPages, hasNextPage, hasPrevPage }
class FeedPaginationMeta {
  const FeedPaginationMeta({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory FeedPaginationMeta.fromJson(Map<String, dynamic> json) {
    return FeedPaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }

  @override
  String toString() =>
      'FeedPaginationMeta(page=$page, totalItems=$totalItems, hasNext=$hasNextPage)';
}

// ─────────────────────────────────────────────────────────────────────────────

/// The full parsed result of one `GET /feed/videos` call.
///
/// `items` are already converted to [WorkshotModel] via [FeedVideoModel].
class FeedPageResult {
  const FeedPageResult({
    required this.items,
    required this.pagination,
  });

  final List<WorkshotModel> items;
  final FeedPaginationMeta pagination;

  factory FeedPageResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return FeedPageResult(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(FeedVideoModel.fromJson)
          .toList(),
      pagination: FeedPaginationMeta.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
