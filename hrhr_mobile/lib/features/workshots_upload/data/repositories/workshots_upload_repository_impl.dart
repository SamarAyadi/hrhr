import 'package:dio/dio.dart';
import '../../../../core/utils/app_exception.dart';
import '../../domain/repositories/workshots_upload_repository.dart';
import '../datasource/workshots_upload_remote_datasource.dart';
import '../models/upload_workshot_request.dart';

class WorkshotsUploadRepositoryImpl implements WorkshotsUploadRepository {
  WorkshotsUploadRepositoryImpl({
    WorkshotsUploadRemoteDatasource? datasource,
  }) : _datasource =
            datasource ?? WorkshotsUploadRemoteDatasource();

  final WorkshotsUploadRemoteDatasource _datasource;

  @override
  Future<void> uploadWorkshot({
    required UploadWorkshotRequest request,
    required void Function(double progress) onProgress,
  }) async {
    try {
      await _datasource.upload(request: request, onProgress: onProgress);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}
