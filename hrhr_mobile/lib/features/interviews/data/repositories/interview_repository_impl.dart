import '../../domain/repositories/interview_repository.dart';
import '../models/interview_model.dart';

class InterviewRepositoryImpl implements InterviewRepository {
  static final List<InterviewModel> _db = [
    // ── Pending ──────────────────────────────────────────────────────────────
    InterviewModel(
      id: 'int_p1',
      companyId: 'meta',
      companyName: 'Meta',
      companySubtitle: 'Social Media & Technology',
      rating: 4.5,
      employeesCount: '86K+',
      positionsCount: '320+',
      interviewDate: DateTime(2024, 11, 10),
      timeDisplay: '07:00 AM',
      location: 'San Francisco',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'On-site',
      seniority: 'Senior Level',
      status: InterviewStatus.pending,
      postedAgo: '2 Days ago',
      meetingType: 'In-person',
    ),
    InterviewModel(
      id: 'int_p2',
      companyId: 'microsoft',
      companyName: 'Microsoft',
      companySubtitle: 'Software and Service Company',
      rating: 4.5,
      employeesCount: '12K+',
      positionsCount: '500+',
      interviewDate: DateTime(2024, 11, 13),
      timeDisplay: '09:00 AM',
      location: 'Remote',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'Senior Level',
      status: InterviewStatus.pending,
      postedAgo: '2 Days ago',
      meetingType: 'Virtual Meeting',
      meetingLink: 'https://teams.microsoft.com/meeting/abc123',
    ),
    InterviewModel(
      id: 'int_p3',
      companyId: 'google',
      companyName: 'Google',
      companySubtitle: 'Search & Cloud Technology',
      rating: 4.8,
      employeesCount: '140K+',
      positionsCount: '750+',
      interviewDate: DateTime(2024, 11, 15),
      timeDisplay: '10:00 AM',
      location: 'New York',
      position: 'Product Designer',
      employmentType: 'Full-time',
      workType: 'Hybrid',
      seniority: 'Mid Level',
      status: InterviewStatus.pending,
      postedAgo: '5 Days ago',
      meetingType: 'Virtual Meeting',
      meetingLink: 'https://meet.google.com/xyz789',
    ),

    // ── Upcoming ─────────────────────────────────────────────────────────────
    InterviewModel(
      id: 'int_u1',
      companyId: 'meta',
      companyName: 'Meta',
      companySubtitle: 'Social Media & Technology',
      rating: 4.5,
      employeesCount: '86K+',
      positionsCount: '320+',
      interviewDate: DateTime(2024, 12, 5),
      timeDisplay: '11:00 AM to 12:00 PM',
      location: 'San Francisco',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'On-site',
      seniority: 'Senior Level',
      status: InterviewStatus.upcoming,
      postedAgo: '1 Day ago',
      meetingType: 'In-person',
    ),
    InterviewModel(
      id: 'int_u2',
      companyId: 'microsoft',
      companyName: 'Microsoft',
      companySubtitle: 'Software and Service Company',
      rating: 4.5,
      employeesCount: '12K+',
      positionsCount: '500+',
      interviewDate: DateTime(2024, 12, 13),
      timeDisplay: '06:00 PM - 07:00 PM',
      location: 'Virtual Meeting',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'Senior Level',
      status: InterviewStatus.upcoming,
      postedAgo: '3 Days ago',
      meetingType: 'Virtual Meeting',
      meetingLink: 'https://teams.microsoft.com/meeting/def456',
    ),

    // ── Canceled ─────────────────────────────────────────────────────────────
    InterviewModel(
      id: 'int_c1',
      companyId: 'meta',
      companyName: 'Meta',
      companySubtitle: 'Social Media & Technology',
      rating: 4.5,
      employeesCount: '86K+',
      positionsCount: '320+',
      interviewDate: DateTime(2024, 11, 10),
      timeDisplay: '07:00 AM',
      location: 'San Francisco',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'On-site',
      seniority: 'Senior Level',
      status: InterviewStatus.canceled,
      postedAgo: '2 Days ago',
      cancelReason: 'Canceled due to scheduling conflict.',
    ),
    InterviewModel(
      id: 'int_c2',
      companyId: 'microsoft',
      companyName: 'Microsoft',
      companySubtitle: 'Software and Service Company',
      rating: 4.5,
      employeesCount: '12K+',
      positionsCount: '500+',
      interviewDate: DateTime(2024, 11, 13),
      timeDisplay: '09:00 AM',
      location: 'Remote',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'Senior Level',
      status: InterviewStatus.canceled,
      postedAgo: '2 Days ago',
      cancelReason: 'Position has been filled internally.',
    ),

    // ── Rejected ─────────────────────────────────────────────────────────────
    InterviewModel(
      id: 'int_r1',
      companyId: 'meta',
      companyName: 'Meta',
      companySubtitle: 'Social Media & Technology',
      rating: 4.5,
      employeesCount: '86K+',
      positionsCount: '320+',
      interviewDate: DateTime(2024, 11, 10),
      timeDisplay: '07:00 AM',
      location: 'San Francisco',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'On-site',
      seniority: 'Senior Level',
      status: InterviewStatus.rejected,
      postedAgo: '2 Days ago',
      feedback:
          'Strong presentation skills and cultural fit, but looking for more '
          'specialized background in B2B marketing.',
      rejectionReason: 'Canceled due to scheduling conflict.',
    ),
    InterviewModel(
      id: 'int_r2',
      companyId: 'microsoft',
      companyName: 'Microsoft',
      companySubtitle: 'Software and Service Company',
      rating: 4.8,
      employeesCount: '12K+',
      positionsCount: '500+',
      interviewDate: DateTime(2024, 11, 13),
      timeDisplay: '09:00 AM',
      location: 'Remote',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'Senior Level',
      status: InterviewStatus.rejected,
      postedAgo: '2 Days ago',
      feedback: 'Good portfolio and communication. Needs more enterprise-scale '
          'design system experience.',
      rejectionReason:
          'Looking for candidates with enterprise SaaS design experience.',
    ),

    // ── Completed ─────────────────────────────────────────────────────────────
    InterviewModel(
      id: 'int_co1',
      companyId: 'meta',
      companyName: 'Meta',
      companySubtitle: 'Social Media & Technology',
      rating: 4.5,
      employeesCount: '86K+',
      positionsCount: '320+',
      interviewDate: DateTime(2024, 10, 28),
      timeDisplay: '07:00 AM',
      location: 'San Francisco',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'On-site',
      seniority: 'Senior Level',
      status: InterviewStatus.completed,
      postedAgo: '2 Weeks ago',
    ),
    InterviewModel(
      id: 'int_co2',
      companyId: 'microsoft',
      companyName: 'Microsoft',
      companySubtitle: 'Software and Service Company',
      rating: 4.5,
      employeesCount: '12K+',
      positionsCount: '500+',
      interviewDate: DateTime(2024, 10, 30),
      timeDisplay: '09:00 AM',
      location: 'Remote',
      position: 'UI/UX Designer',
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'Senior Level',
      status: InterviewStatus.completed,
      postedAgo: '2 Weeks ago',
    ),
  ];

  @override
  Future<List<InterviewModel>> getAllInterviews() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_db);
  }

  @override
  Future<InterviewModel> updateStatus(
    String id,
    InterviewStatus newStatus, {
    String? reason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _db.indexWhere((i) => i.id == id);
    if (index == -1) throw Exception('Interview not found');
    final updated = _db[index].copyWith(
      status: newStatus,
      cancelReason: newStatus == InterviewStatus.canceled ? reason : _db[index].cancelReason,
      rejectionReason: newStatus == InterviewStatus.rejected ? reason : _db[index].rejectionReason,
    );
    _db[index] = updated;
    return updated;
  }

  @override
  Future<InterviewModel> reschedule(
    String id,
    DateTime newDate,
    String newTime,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _db.indexWhere((i) => i.id == id);
    if (index == -1) throw Exception('Interview not found');
    final updated = _db[index].copyWith(
      interviewDate: newDate,
      timeDisplay: newTime,
      status: InterviewStatus.upcoming,
    );
    _db[index] = updated;
    return updated;
  }

  @override
  Future<InterviewModel> requestInterview({
    required String candidateId,
    required String candidateName,
    String? candidateAvatarUrl,
    required String position,
    required DateTime interviewDate,
    required String timeDisplay,
    String? optionalNote,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final interview = InterviewModel(
      id: 'int_req_${DateTime.now().millisecondsSinceEpoch}',
      companyId: 'my_company',
      companyName: 'Your Company',
      companySubtitle: 'Hiring Company',
      rating: 4.8,
      employeesCount: '50+',
      positionsCount: '5+',
      interviewDate: interviewDate,
      timeDisplay: timeDisplay,
      location: 'To Be Determined',
      position: position,
      employmentType: 'Full-time',
      workType: 'Remote',
      seniority: 'To Be Discussed',
      status: InterviewStatus.pending,
      postedAgo: 'Just now',
      candidateId: candidateId,
      candidateName: candidateName,
      candidateAvatarUrl: candidateAvatarUrl,
      requestedAt: DateTime.now(),
      optionalNote: optionalNote,
    );
    _db.add(interview);
    return interview;
  }
}
