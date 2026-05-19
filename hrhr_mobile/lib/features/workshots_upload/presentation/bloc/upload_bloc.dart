import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_exception.dart';
import '../../data/models/upload_workshot_request.dart';
import '../../data/repositories/workshots_upload_repository_impl.dart';
import '../../domain/repositories/workshots_upload_repository.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class UploadEvent extends Equatable {
  const UploadEvent();
  @override
  List<Object?> get props => [];
}

/// Begin multipart upload for the given [request].
class UploadStarted extends UploadEvent {
  const UploadStarted({required this.request});
  final UploadWorkshotRequest request;
  @override
  List<Object?> get props => [request.videoPath];
}

/// Cancel an in-flight upload or reset an error/success state.
class UploadReset extends UploadEvent {
  const UploadReset();
}

// ── States ────────────────────────────────────────────────────────────────────

abstract class UploadState extends Equatable {
  const UploadState();
  @override
  List<Object?> get props => [];
}

/// Before any upload has been attempted.
class UploadInitial extends UploadState {
  const UploadInitial();
}

/// Upload is in progress. [progress] is 0.0–1.0.
class UploadInProgress extends UploadState {
  const UploadInProgress({this.progress = 0.0});
  final double progress;
  @override
  List<Object?> get props => [progress];
}

/// Upload completed successfully.
class UploadSuccess extends UploadState {
  const UploadSuccess();
}

/// Upload failed with a user-readable [message].
class UploadError extends UploadState {
  const UploadError({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class UploadBloc extends Bloc<UploadEvent, UploadState> {
  UploadBloc({WorkshotsUploadRepository? repository})
      : _repository = repository ?? WorkshotsUploadRepositoryImpl(),
        super(const UploadInitial()) {
    on<UploadStarted>(_onUploadStarted);
    on<UploadReset>(_onUploadReset);
  }

  final WorkshotsUploadRepository _repository;

  Future<void> _onUploadStarted(
    UploadStarted event,
    Emitter<UploadState> emit,
  ) async {
    emit(const UploadInProgress(progress: 0.0));
    try {
      await _repository.uploadWorkshot(
        request: event.request,
        // BLoC Emitter supports multiple emits inside a single async handler.
        onProgress: (p) => emit(UploadInProgress(progress: p)),
      );
      emit(const UploadSuccess());
    } on AppException catch (e) {
      emit(UploadError(message: e.message));
    } catch (e) {
      emit(UploadError(message: 'Upload failed. Please try again.'));
    }
  }

  void _onUploadReset(UploadReset event, Emitter<UploadState> emit) {
    emit(const UploadInitial());
  }
}
