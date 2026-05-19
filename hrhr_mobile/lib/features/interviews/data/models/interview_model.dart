import 'package:flutter/material.dart';

enum InterviewStatus {
  pending,
  upcoming,
  canceled,
  rejected,
  completed;

  String get label {
    switch (this) {
      case pending:
        return 'Pending';
      case upcoming:
        return 'Upcoming';
      case canceled:
        return 'Canceled';
      case rejected:
        return 'Rejected';
      case completed:
        return 'Completed';
    }
  }

  Color get dotColor {
    switch (this) {
      case pending:
        return const Color(0xFFF59F00);
      case upcoming:
        return const Color(0xFF5A8FE0);
      case canceled:
        return const Color(0xFF9CA3AF);
      case rejected:
        return const Color(0xFFE53E3E);
      case completed:
        return const Color(0xFF12B76A);
    }
  }

  Color get badgeBg {
    switch (this) {
      case pending:
        return const Color(0xFFFFF4E0);
      case upcoming:
        return const Color(0xFFE8F0FF);
      case canceled:
        return const Color(0xFFF5F5F5);
      case rejected:
        return const Color(0xFFFFE8E8);
      case completed:
        return const Color(0xFFE8FFF5);
    }
  }

  Color get badgeBorder {
    switch (this) {
      case pending:
        return const Color(0xFFF59F00);
      case upcoming:
        return const Color(0xFF5A8FE0);
      case canceled:
        return const Color(0xFF9CA3AF);
      case rejected:
        return const Color(0xFFE53E3E);
      case completed:
        return const Color(0xFF12B76A);
    }
  }
}

class InterviewModel {
  const InterviewModel({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.companySubtitle,
    required this.rating,
    required this.employeesCount,
    required this.positionsCount,
    required this.interviewDate,
    required this.timeDisplay,
    required this.location,
    required this.position,
    required this.employmentType,
    required this.workType,
    required this.seniority,
    required this.status,
    required this.postedAgo,
    this.meetingLink,
    this.feedback,
    this.cancelReason,
    this.rejectionReason,
    this.meetingType = 'In-person',
    this.candidateId,
    this.candidateName,
    this.candidateAvatarUrl,
    this.requestedAt,
    this.optionalNote,
  });

  final String id;
  final String companyId;
  final String companyName;
  final String companySubtitle;
  final double rating;
  final String employeesCount;
  final String positionsCount;
  final DateTime interviewDate;
  final String timeDisplay;
  final String location;
  final String position;
  final String employmentType;
  final String workType;
  final String seniority;
  final InterviewStatus status;
  final String postedAgo;
  final String? meetingLink;
  final String? feedback;
  final String? cancelReason;
  final String? rejectionReason;
  final String meetingType;

  /// Candidate who will be interviewed (set when HR creates a request).
  final String? candidateId;
  final String? candidateName;
  final String? candidateAvatarUrl;
  final DateTime? requestedAt;
  final String? optionalNote;

  String get formattedDate {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
    ];
    final dow = days[interviewDate.weekday - 1];
    final month = months[interviewDate.month - 1];
    return '$dow, $month ${interviewDate.day}, ${interviewDate.year}';
  }

  InterviewModel copyWith({
    String? id,
    String? companyId,
    String? companyName,
    String? companySubtitle,
    double? rating,
    String? employeesCount,
    String? positionsCount,
    DateTime? interviewDate,
    String? timeDisplay,
    String? location,
    String? position,
    String? employmentType,
    String? workType,
    String? seniority,
    InterviewStatus? status,
    String? postedAgo,
    String? meetingLink,
    String? feedback,
    String? cancelReason,
    String? rejectionReason,
    String? meetingType,
    String? candidateId,
    String? candidateName,
    String? candidateAvatarUrl,
    DateTime? requestedAt,
    String? optionalNote,
  }) {
    return InterviewModel(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      companySubtitle: companySubtitle ?? this.companySubtitle,
      rating: rating ?? this.rating,
      employeesCount: employeesCount ?? this.employeesCount,
      positionsCount: positionsCount ?? this.positionsCount,
      interviewDate: interviewDate ?? this.interviewDate,
      timeDisplay: timeDisplay ?? this.timeDisplay,
      location: location ?? this.location,
      position: position ?? this.position,
      employmentType: employmentType ?? this.employmentType,
      workType: workType ?? this.workType,
      seniority: seniority ?? this.seniority,
      status: status ?? this.status,
      postedAgo: postedAgo ?? this.postedAgo,
      meetingLink: meetingLink ?? this.meetingLink,
      feedback: feedback ?? this.feedback,
      cancelReason: cancelReason ?? this.cancelReason,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      meetingType: meetingType ?? this.meetingType,
      candidateId: candidateId ?? this.candidateId,
      candidateName: candidateName ?? this.candidateName,
      candidateAvatarUrl: candidateAvatarUrl ?? this.candidateAvatarUrl,
      requestedAt: requestedAt ?? this.requestedAt,
      optionalNote: optionalNote ?? this.optionalNote,
    );
  }
}
