import 'package:dio/dio.dart';
import '../../../../core/utils/app_exception.dart';
import '../../domain/repositories/feed_repository.dart';
import '../datasource/feed_remote_datasource.dart';
import '../models/feed_page_model.dart';

/// Concrete implementation of [FeedRepository].
///
/// Wraps [FeedRemoteDatasource] and converts [DioException] → [AppException]
/// so the BLoC layer only ever catches [AppException].
///
/// Fallback strategy lives in the BLoC layer (not here) to keep
/// this class testable and infrastructure-agnostic.
class FeedRepositoryImpl implements FeedRepository {
  FeedRepositoryImpl({FeedRemoteDatasource? datasource})
      : _datasource = datasource ?? FeedRemoteDatasource();

  final FeedRemoteDatasource _datasource;

  @override
  Future<FeedPageResult> getFeedVideos({
    required int page,
    int limit = 10,
    String sort = '-createdAt',
    String? search,
    String? skill,
    String? location,
  }) async {
    try {
      return await _datasource.getFeedVideos(
        page: page,
        limit: limit,
        sort: sort,
        search: search,
        skill: skill,
        location: location,
      );
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }
}
