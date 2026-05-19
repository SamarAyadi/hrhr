import '../../data/models/interview_model.dart';

abstract class InterviewsState {}

class InterviewsInitial extends InterviewsState {}

class InterviewsLoading extends InterviewsState {}

class InterviewsLoaded extends InterviewsState {
  InterviewsLoaded({
    required this.interviews,
    this.activeTab = 0,
  });

  final List<InterviewModel> interviews;
  final int activeTab;

  int get pendingCount =>
      interviews.where((i) => i.status == InterviewStatus.pending).length;

  List<InterviewModel> get filtered {
    final statuses = [
      InterviewStatus.pending,
      InterviewStatus.upcoming,
      InterviewStatus.canceled,
      InterviewStatus.rejected,
      InterviewStatus.completed,
    ];
    return interviews
        .where((i) => i.status == statuses[activeTab])
        .toList();
  }

  InterviewModel? findById(String id) {
    try {
      return interviews.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  InterviewsLoaded copyWith({
    List<InterviewModel>? interviews,
    int? activeTab,
  }) {
    return InterviewsLoaded(
      interviews: interviews ?? this.interviews,
      activeTab: activeTab ?? this.activeTab,
    );
  }
}

class InterviewsError extends InterviewsState {
  InterviewsError(this.message);
  final String message;
}
