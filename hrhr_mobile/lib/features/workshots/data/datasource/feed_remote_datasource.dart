import 'package:dio/dio.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/networking/dio_client.dart';
import '../models/feed_page_model.dart';

/// Handles the raw HTTP call for `GET /feed/videos`.
///
/// Returns a parsed [FeedPageResult] on success.
/// Throws [DioException] on network / HTTP errors — callers convert
/// these to [AppException] via [AppException.fromDioException].
class FeedRemoteDatasource {
  FeedRemoteDatasource({DioClient? client})
      : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  /// GET /feed/videos
  ///
  /// Query params accepted by the backend:
  ///   page     — 1-indexed page number (default: 1)
  ///   limit    — items per page (default: 10, max: 100)
  ///   sort     — MongoDB sort string (default: '-createdAt')
  ///   search   — full-text search in title, description, skills
  ///   skill    — case-insensitive skill filter
  ///   location — resolved via EmployeeProfile.location
  Future<FeedPageResult> getFeedVideos({
    required int page,
    int limit = 10,
    String sort = '-createdAt',
    String? search,
    String? skill,
    String? location,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sort': sort,
      if (search != null && search.isNotEmpty) 'search': search,
      if (skill != null && skill.isNotEmpty) 'skill': skill,
      if (location != null && location.isNotEmpty) 'location': location,
    };

    final response = await _dio.get(
      ApiConfig.feedVideos,
      queryParameters: params,
    );

    return FeedPageResult.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
