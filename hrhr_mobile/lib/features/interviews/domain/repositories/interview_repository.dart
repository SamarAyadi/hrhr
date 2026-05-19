import '../../data/models/interview_model.dart';

abstract class InterviewRepository {
  Future<List<InterviewModel>> getAllInterviews();

  Future<InterviewModel> updateStatus(
    String id,
    InterviewStatus newStatus, {
    String? reason,
  });

  Future<InterviewModel> reschedule(
    String id,
    DateTime newDate,
    String newTime,
  );

  Future<InterviewModel> requestInterview({
    required String candidateId,
    required String candidateName,
    String? candidateAvatarUrl,
    required String position,
    required DateTime interviewDate,
    required String timeDisplay,
    String? optionalNote,
  });
}
