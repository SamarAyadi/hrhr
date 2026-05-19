import '../../data/models/search_models.dart';

/// Contract for the search data layer.
abstract class SearchRepository {
  /// Returns workshots matching [query], filtered by [filters].
  Future<List<SearchWorkshotModel>> searchWorkshots(String query);

  /// Returns talents matching [query], filtered by [filters].
  Future<List<SearchTalentModel>> searchTalents(
    String query,
    SearchFilters filters,
  );

  /// Returns curated popular workshots shown on the default search screen.
  Future<List<SearchWorkshotModel>> getPopularWorkshots();

  /// Returns recently searched terms (newest first), max 10.
  Future<List<String>> getRecentSearches();

  /// Persists [query] to recent searches (deduplicates, trims to 10).
  Future<void> saveRecentSearch(String query);

  /// Removes all stored recent searches.
  Future<void> clearRecentSearches();
}
