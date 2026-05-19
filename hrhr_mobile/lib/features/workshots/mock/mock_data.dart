import '../models/workshot_model.dart';
import '../models/comment_model.dart';
import '../models/notification_model.dart';

const _u = 'https://images.unsplash.com';

/// Short sample MP4s from Google's public bucket — all ≤ 12 MB so they
/// load quickly on real Android devices over mobile data.
/// BigBuckBunny (158 MB) and ElephantsDream (97 MB) were replaced here
/// because they time-out on mobile connections.
const _v1 =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4';
const _v2 =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/WhatCarCanYouGetForAGrand.mp4';
const _v3 =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4';
const _v4 =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4';
const _v5 =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4';

/// All local mock data used as offline fallback (Phase 6+).
abstract class MockWorkshotsData {
  // ── WorkShots ────────────────────────────────────────────────────────

  static const List<WorkshotModel> workshots = [
    WorkshotModel(
      id: 'ws1',
      thumbnailUrl:
          '$_u/photo-1507003211169-0a1dd7228f2d?w=600&h=1000&fit=crop',
      videoUrl: _v1,
      fullName: 'Mark Martinez',
      headline: 'Senior Product Designer',
      avatarUrl:
          '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop&face=true',
      description:
          '🚀 Transforming complex ideas into beautiful, user-centered products. '
          '5+ years of experience building intuitive interfaces at top tech companies.',
      likes: 24000,
      comments: 180,
      shares: 30,
      saves: 2,
      progress: 0.40,
      location: 'San Francisco, CA',
      experienceYears: 6,
      education: "Bachelor's",
      age: 28,
      isOpenToWork: true,
      videoType: 'profile',
    ),
    WorkshotModel(
      id: 'ws2',
      thumbnailUrl:
          '$_u/photo-1573496359142-b8d87734a5a2?w=600&h=1000&fit=crop',
      videoUrl: _v2,
      fullName: 'Sarah Chen',
      headline: 'Full Stack Engineer',
      avatarUrl:
          '$_u/photo-1573496359142-b8d87734a5a2?w=120&h=120&fit=crop',
      description:
          '💻 Building scalable backend systems and elegant front-end experiences. '
          'React, Node.js, and AWS specialist. Open to remote opportunities.',
      likes: 18500,
      comments: 94,
      shares: 45,
      saves: 12,
      progress: 0.65,
      location: 'Remote',
      experienceYears: 4,
      education: "Master's",
      age: 26,
      isOpenToWork: true,
      videoType: 'profile',
    ),
    WorkshotModel(
      id: 'ws3',
      thumbnailUrl:
          '$_u/photo-1519085360753-af0119f7cbe7?w=600&h=1000&fit=crop',
      videoUrl: _v3,
      fullName: 'James Wilson',
      headline: 'Data Science Lead',
      avatarUrl:
          '$_u/photo-1519085360753-af0119f7cbe7?w=120&h=120&fit=crop',
      description:
          '📊 Turning raw data into actionable insights. Machine learning & AI enthusiast. '
          'Previously at Google and Meta. Looking for leadership roles.',
      likes: 32100,
      comments: 210,
      shares: 88,
      saves: 35,
      isLiked: true,
      progress: 0.80,
      location: 'New York, NY',
      experienceYears: 9,
      education: 'PhD',
      age: 34,
      isOpenToWork: false,
      videoType: 'profile',
    ),
    WorkshotModel(
      id: 'ws4',
      thumbnailUrl:
          '$_u/photo-1580489944761-15a19d654956?w=600&h=1000&fit=crop',
      videoUrl: _v4,
      fullName: 'Aisha Rahman',
      headline: 'UX Research Manager',
      avatarUrl:
          '$_u/photo-1580489944761-15a19d654956?w=120&h=120&fit=crop',
      description:
          '🎯 Advocating for users through rigorous research and empathy. '
          'I help teams build products that actually solve real problems. 8 years in UX.',
      likes: 9800,
      comments: 67,
      shares: 22,
      saves: 8,
      progress: 0.30,
      location: 'London, UK',
      experienceYears: 8,
      education: "Bachelor's",
      age: 31,
      isOpenToWork: true,
      videoType: 'job',
    ),
    WorkshotModel(
      id: 'ws5',
      thumbnailUrl:
          '$_u/photo-1472099645785-5658abf4ff4e?w=600&h=1000&fit=crop',
      videoUrl: _v5,
      fullName: 'Carlos Rivera',
      headline: 'Mobile Engineer (iOS/Android)',
      avatarUrl:
          '$_u/photo-1472099645785-5658abf4ff4e?w=120&h=120&fit=crop',
      description:
          '📱 Shipping polished mobile apps for 7 years. Flutter & Swift expert. '
          'Looking for my next challenge in fintech or healthtech space.',
      likes: 14200,
      comments: 143,
      shares: 56,
      saves: 19,
      isFollowing: true,
      progress: 0.55,
      location: 'Austin, TX',
      experienceYears: 7,
      education: "Bachelor's",
      age: 30,
      isOpenToWork: true,
      videoType: 'job',
    ),
  ];

  // ── Comments ──────────────────────────────────────────────────────────

  static const List<CommentModel> comments = [
    CommentModel(
      id: 'c1',
      fullName: 'Maude Hall',
      avatarUrl: '$_u/photo-1438761681033-6461ffad8d80?w=80&h=80&fit=crop',
      text:
          "That's a fantastic new app feature. You and your team did an excellent "
          'job of incorporating user testing feedback.',
      timeAgo: '14 min',
      likes: 4,
    ),
    CommentModel(
      id: 'c2',
      fullName: 'Maude Hall',
      avatarUrl: '$_u/photo-1438761681033-6461ffad8d80?w=80&h=80&fit=crop',
      text:
          "That's a fantastic new app feature. You and your team did an excellent "
          'job of incorporating user testing feedback.',
      timeAgo: '1w',
      likes: 2,
    ),
    CommentModel(
      id: 'c3',
      fullName: 'Alex Thompson',
      avatarUrl: '$_u/photo-1570295999919-56ceb5ecca61?w=80&h=80&fit=crop',
      text:
          'Really impressive work! The attention to detail in the animations really '
          'sets this apart from competitors.',
      timeAgo: '2w',
      likes: 7,
    ),
    CommentModel(
      id: 'c4',
      fullName: 'Priya Nair',
      avatarUrl: '$_u/photo-1494790108377-be9c29b29330?w=80&h=80&fit=crop',
      text:
          'Your design process is so inspiring. Would love to see a behind-the-scenes '
          'video of how you prototype!',
      timeAgo: '3w',
      likes: 12,
    ),
    CommentModel(
      id: 'c5',
      fullName: 'Jordan Lee',
      avatarUrl: '$_u/photo-1506794778202-cad84cf45f1d?w=80&h=80&fit=crop',
      text:
          'Following for more content like this. Exactly what I needed to see as a '
          'junior designer trying to level up.',
      timeAgo: '1m',
      likes: 3,
    ),
  ];

  // ── Notifications ─────────────────────────────────────────────────────

  static const List<NotificationModel> notifications = [
    NotificationModel(
      id: 'n1',
      title: 'New Interview!',
      subtitle: 'Mohamad Requested an interview',
      avatarUrl: '$_u/photo-1507003211169-0a1dd7228f2d?w=80&h=80&fit=crop',
      type: NotificationType.interview,
      groupLabel: 'Today',
    ),
    NotificationModel(
      id: 'n2',
      title: 'Add new post!',
      subtitle: 'Mohamad added new posts',
      avatarUrl: '$_u/photo-1570295999919-56ceb5ecca61?w=80&h=80&fit=crop',
      type: NotificationType.post,
      groupLabel: 'Today',
    ),
    NotificationModel(
      id: 'n3',
      title: 'Announcement!',
      subtitle: 'New offer coming 2025',
      type: NotificationType.announcement,
      groupLabel: 'Today',
      isRead: true,
    ),
    NotificationModel(
      id: 'n4',
      title: 'New Interview!',
      subtitle: 'Mohamad Requested an interview',
      avatarUrl: '$_u/photo-1570295999919-56ceb5ecca61?w=80&h=80&fit=crop',
      type: NotificationType.interview,
      groupLabel: '16 Dec 2025',
      isRead: true,
    ),
    NotificationModel(
      id: 'n5',
      title: 'Announcement!',
      subtitle: 'New offer coming 2025',
      type: NotificationType.announcement,
      groupLabel: '16 Dec 2025',
      isRead: true,
    ),
    NotificationModel(
      id: 'n6',
      title: 'New Post!',
      subtitle: 'Sarah Chen shared a new WorkShot',
      avatarUrl: '$_u/photo-1573496359142-b8d87734a5a2?w=80&h=80&fit=crop',
      type: NotificationType.post,
      groupLabel: '16 Dec 2025',
      isRead: true,
    ),
  ];
}
