import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import '../../../../core/constants/api_config.dart';
import '../../../../core/networking/dio_client.dart';
import '../models/upload_workshot_request.dart';

/// Sends a WorkShot to `POST /api/v1/videos` using Dio multipart streaming.
///
/// The file is streamed directly from disk — it is never fully loaded into
/// memory, which is critical for large videos on low-RAM Android devices.
class WorkshotsUploadRemoteDatasource {
  WorkshotsUploadRemoteDatasource({DioClient? client})
      : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  Future<void> upload({
    required UploadWorkshotRequest request,
    required void Function(double) onProgress,
  }) async {
    final file = File(request.videoPath);
    final ext = p.extension(request.videoPath).replaceFirst('.', '');
    final mimeType = _mimeType(ext);

    // Build a multipart form without loading the video into memory.
    final fields = <String, dynamic>{
      'video': await MultipartFile.fromFile(
        file.path,
        filename: p.basename(file.path),
        contentType: DioMediaType.parse(mimeType),
      ),
      'title': request.title,
      'description': request.description,
      'visibility': request.visibility,
    };

    // skills — pass as a List so Dio sends each element as a repeated field
    // (e.g. skills=Flutter&skills=Dart), which Express/multer parses as an array.
    if (request.skills.isNotEmpty) {
      fields['skills'] = request.skills;
    }

    // Cover image thumbnail (optional).
    if (request.thumbnailPath != null) {
      final thumb = File(request.thumbnailPath!);
      fields['thumbnail'] = await MultipartFile.fromFile(
        thumb.path,
        filename: p.basename(thumb.path),
        contentType: DioMediaType.parse('image/jpeg'),
      );
    }

    final formData = FormData.fromMap(fields);

    await _dio.post(
      ApiConfig.uploadVideo,
      data: formData,
      options: Options(
        sendTimeout: ApiConfig.uploadSendTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        // Override Content-Type so Dio sets the boundary automatically.
        contentType: 'multipart/form-data',
      ),
      onSendProgress: (sent, total) {
        if (total > 0) onProgress(sent / total);
      },
    );
  }

  static String _mimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'avi':
        return 'video/x-msvideo';
      default:
        return 'video/mp4';
    }
  }
}
