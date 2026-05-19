import '../../data/models/upload_workshot_request.dart';

/// Contract for the WorkShot upload repository.
///
/// The [onProgress] callback fires with values 0.0–1.0 as bytes are sent
/// so the UI can display a real-time progress indicator.
abstract class WorkshotsUploadRepository {
  Future<void> uploadWorkshot({
    required UploadWorkshotRequest request,
    required void Function(double progress) onProgress,
  });
}
