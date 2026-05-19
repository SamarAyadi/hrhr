import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/interview_model.dart';
import '../../data/repositories/interview_repository_impl.dart';
import 'interviews_state.dart';

class InterviewsCubit extends Cubit<InterviewsState> {
  InterviewsCubit() : super(InterviewsInitial());

  final _repo = InterviewRepositoryImpl();

  Future<void> load() async {
    emit(InterviewsLoading());
    try {
      final interviews = await _repo.getAllInterviews();
      emit(InterviewsLoaded(interviews: List.from(interviews)));
    } catch (e) {
      emit(InterviewsError(e.toString()));
    }
  }

  void switchTab(int tab) {
    final s = state;
    if (s is InterviewsLoaded) emit(s.copyWith(activeTab: tab));
  }

  Future<void> accept(String id) async {
    final s = state;
    if (s is! InterviewsLoaded) return;
    try {
      final updated = await _repo.updateStatus(id, InterviewStatus.upcoming);
      final list = s.interviews
          .map((i) => i.id == id ? updated : i)
          .toList();
      emit(s.copyWith(interviews: list));
    } catch (_) {}
  }

  Future<void> decline(String id, String reason) async {
    final s = state;
    if (s is! InterviewsLoaded) return;
    try {
      final updated = await _repo.updateStatus(
        id,
        InterviewStatus.rejected,
        reason: reason,
      );
      final list = s.interviews
          .map((i) => i.id == id ? updated : i)
          .toList();
      emit(s.copyWith(interviews: list));
    } catch (_) {}
  }

  Future<void> cancel(String id, String reason) async {
    final s = state;
    if (s is! InterviewsLoaded) return;
    try {
      final updated = await _repo.updateStatus(
        id,
        InterviewStatus.canceled,
        reason: reason,
      );
      final list = s.interviews
          .map((i) => i.id == id ? updated : i)
          .toList();
      emit(s.copyWith(interviews: list));
    } catch (_) {}
  }

  Future<void> reschedule(String id, DateTime newDate, String newTime) async {
    final s = state;
    if (s is! InterviewsLoaded) return;
    try {
      final updated = await _repo.reschedule(id, newDate, newTime);
      final list = s.interviews
          .map((i) => i.id == id ? updated : i)
          .toList();
      emit(s.copyWith(interviews: list));
    } catch (_) {}
  }

  Future<InterviewModel?> requestInterview({
    required String candidateId,
    required String candidateName,
    String? candidateAvatarUrl,
    required String position,
    required DateTime interviewDate,
    required String timeDisplay,
    String? optionalNote,
  }) async {
    try {
      final interview = await _repo.requestInterview(
        candidateId: candidateId,
        candidateName: candidateName,
        candidateAvatarUrl: candidateAvatarUrl,
        position: position,
        interviewDate: interviewDate,
        timeDisplay: timeDisplay,
        optionalNote: optionalNote,
      );
      final s = state;
      if (s is InterviewsLoaded) {
        emit(s.copyWith(interviews: [...s.interviews, interview]));
      }
      return interview;
    } catch (_) {
      return null;
    }
  }
}
