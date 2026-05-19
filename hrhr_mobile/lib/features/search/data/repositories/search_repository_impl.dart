import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/search_repository.dart';
import '../models/search_models.dart';

const _u = 'https://images.unsplash.com';

/// Mock implementation of [SearchRepository].
///
/// Talent and WorkShot data is hard-coded to match the Figma designs.
/// Recent searches are persisted via SharedPreferences.
/// Replace with real API calls in a future phase.
class SearchRepositoryImpl implements SearchRepository {
  static const _recentsKey = 'search_recent_queries';
  static const _maxRecents = 10;

  // ── Mock talent catalogue ──────────────────────────────────────────────────

  static const _allTalents = <SearchTalentModel>[
    SearchTalentModel(
      id: 't1',
      fullName: 'Mark Martinez',
      avatarUrl: '$_u/photo-1507003211169-0a1dd7228f2d?w=120&h=120&fit=crop',
      role: 'UIUX Designer',
      experienceYears: 6,
      location: 'Syria, Aleppo',
      isFollowing: true,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't2',
      fullName: 'Abram Lubin',
      avatarUrl: '$_u/photo-1500648767791-00dcc994a43e?w=120&h=120&fit=crop',
      role: 'UIUX Designer',
      experienceYears: 5,
      location: 'Syria, Aleppo',
      isFollowing: true,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't3',
      fullName: 'Justin Levin',
      avatarUrl: '$_u/photo-1472099645785-5658abf4ff4e?w=120&h=120&fit=crop',
      role: 'UIUX Designer',
      experienceYears: 8,
      location: 'Syria, Aleppo',
      isFollowing: false,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't4',
      fullName: 'Sarah Chen',
      avatarUrl: '$_u/photo-1573496359142-b8d87734a5a2?w=120&h=120&fit=crop',
      role: 'Frontend Developer',
      experienceYears: 4,
      location: 'Remote',
      isFollowing: false,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't5',
      fullName: 'James Wilson',
      avatarUrl: '$_u/photo-1519085360753-af0119f7cbe7?w=120&h=120&fit=crop',
      role: 'Software Engineer',
      experienceYears: 9,
      location: 'New York, NY',
      isFollowing: false,
      isAvailableToHire: false,
    ),
    SearchTalentModel(
      id: 't6',
      fullName: 'Aisha Rahman',
      avatarUrl: '$_u/photo-1580489944761-15a19d654956?w=120&h=120&fit=crop',
      role: 'UX Researcher',
      experienceYears: 8,
      location: 'London, UK',
      isFollowing: true,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't7',
      fullName: 'Carlos Rivera',
      avatarUrl: '$_u/photo-1438761681033-6461ffad8d80?w=120&h=120&fit=crop',
      role: 'Software Engineer',
      experienceYears: 7,
      location: 'Austin, TX',
      isFollowing: false,
      isAvailableToHire: true,
    ),
    SearchTalentModel(
      id: 't8',
      fullName: 'Priya Nair',
      avatarUrl: '$_u/photo-1494790108377-be9c29b29330?w=120&h=120&fit=crop',
      role: 'UX Writing Specialist',
      experienceYears: 3,
      location: 'Bangalore, India',
      isFollowing: false,
      isAvailableToHire: true,
    ),
  ];

  // ── Mock WorkShot catalogue ────────────────────────────────────────────────

  static const _popularWorkshots = <SearchWorkshotModel>[
    SearchWorkshotModel(
      id: 'pw1',
      thumbnailUrl:
          '$_u/photo-1516321318423-f06f85e504b3?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw2',
      thumbnailUrl:
          '$_u/photo-1553877522-43269d4ea984?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw3',
      thumbnailUrl:
          '$_u/photo-1552664730-d307ca884978?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw4',
      thumbnailUrl:
          '$_u/photo-1517245386807-bb43f82c33c4?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw5',
      thumbnailUrl:
          '$_u/photo-1450101499163-c8848c66ca85?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw6',
      thumbnailUrl:
          '$_u/photo-1504868584819-f8e8b4b6d7e3?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw7',
      thumbnailUrl:
          '$_u/photo-1573497019236-17f8177b81e8?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw8',
      thumbnailUrl:
          '$_u/photo-1542744094-3a31f272c490?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw9',
      thumbnailUrl:
          '$_u/photo-1519389950473-47ba0277781c?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw10',
      thumbnailUrl:
          '$_u/photo-1531482615713-2afd69097998?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw11',
      thumbnailUrl:
          '$_u/photo-1522202176988-66273c2fd55f?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
    SearchWorkshotModel(
      id: 'pw12',
      thumbnailUrl:
          '$_u/photo-1553484771-371a605b060b?w=400&h=600&fit=crop',
      duration: '1:40', views: 500, likes: 120,
    ),
  ];

  // ── Search logic ──────────────────────────────────────────────────────────

  @override
  Future<List<SearchWorkshotModel>> searchWorkshots(String query) async {
    await Future.delayed(const Duration(milliseconds: 250));
    if (query.isEmpty) return [];
    // Return popular workshots for any non-empty query (mock behaviour).
    // In production this calls the real API filtered by query.
    return _popularWorkshots.take(9).toList();
  }

  @override
  Future<List<SearchTalentModel>> searchTalents(
    String query,
    SearchFilters filters,
  ) async {
    await Future.delayed(const Duration(milliseconds: 250));
    if (query.isEmpty) return [];

    final q = query.toLowerCase();
    var results = _allTalents
        .where(
          (t) =>
              t.fullName.toLowerCase().contains(q) ||
              t.role.toLowerCase().contains(q) ||
              t.location.toLowerCase().contains(q),
        )
        .toList();

    if (filters.availableOnly) {
      results = results.where((t) => t.isAvailableToHire).toList();
    }
    if (filters.experienceLevel == 'Senior') {
      results = results.where((t) => t.experienceYears >= 6).toList();
    } else if (filters.experienceLevel == 'Mid') {
      results =
          results.where((t) => t.experienceYears >= 3 && t.experienceYears < 6).toList();
    } else if (filters.experienceLevel == 'Junior') {
      results = results.where((t) => t.experienceYears < 3).toList();
    }
    if (filters.workType == 'Remote') {
      results = results
          .where((t) => t.location.toLowerCase().contains('remote'))
          .toList();
    }

    return results;
  }

  @override
  Future<List<SearchWorkshotModel>> getPopularWorkshots() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _popularWorkshots;
  }

  // ── Recent searches (SharedPreferences) ──────────────────────────────────

  @override
  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentsKey) ?? [];
  }

  @override
  Future<void> saveRecentSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_recentsKey) ?? [];
    // Remove duplicate, prepend, trim to max.
    current.remove(q);
    current.insert(0, q);
    final trimmed = current.take(_maxRecents).toList();
    await prefs.setStringList(_recentsKey, trimmed);
  }

  @override
  Future<void> clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentsKey);
  }
}
