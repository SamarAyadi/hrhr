import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/search_models.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../domain/repositories/search_repository.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

/// Load popular workshots + recent searches on screen entry.
class SearchInitialized extends SearchEvent {
  const SearchInitialized();
}

/// Fired on every keystroke (debounced internally).
class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Fired when the user submits (keyboard action / taps recent chip).
class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Clear the search field and return to the default state.
class SearchCleared extends SearchEvent {
  const SearchCleared();
}

/// Apply filter selections and re-run the current query.
class SearchFiltersApplied extends SearchEvent {
  const SearchFiltersApplied(this.filters);
  final SearchFilters filters;
  @override
  List<Object?> get props => [filters];
}

/// Remove all recent search history.
class SearchRecentCleared extends SearchEvent {
  const SearchRecentCleared();
}

/// Internal event dispatched after the 300 ms debounce timer fires.
class _SearchDebounced extends SearchEvent {
  const _SearchDebounced(this.query, this.filters);
  final String query;
  final SearchFilters filters;
  @override
  List<Object?> get props => [query];
}

// ── States ────────────────────────────────────────────────────────────────────

abstract class SearchState extends Equatable {
  const SearchState();
  @override
  List<Object?> get props => [];
}

/// Default state — shows popular WorkShots grid + recent search chips.
class SearchInitial extends SearchState {
  const SearchInitial({
    this.popularWorkshots = const [],
    this.recentSearches = const [],
  });
  final List<SearchWorkshotModel> popularWorkshots;
  final List<String> recentSearches;
  @override
  List<Object?> get props => [popularWorkshots, recentSearches];
}

/// User has focused the search bar or is typing.
/// Shows recent search chips + popular search chips.
class SearchTyping extends SearchState {
  const SearchTyping({
    required this.query,
    this.recentSearches = const [],
  });
  final String query;
  final List<String> recentSearches;
  @override
  List<Object?> get props => [query, recentSearches];
}

/// Debounce fired; waiting for results.
class SearchLoading extends SearchState {
  const SearchLoading({required this.query});
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Results returned: talent cards + WorkShots grid.
class SearchLoaded extends SearchState {
  const SearchLoaded({
    required this.query,
    this.talents = const [],
    this.workshots = const [],
    this.filters = const SearchFilters(),
    this.recentSearches = const [],
  });
  final String query;
  final List<SearchTalentModel> talents;
  final List<SearchWorkshotModel> workshots;
  final SearchFilters filters;
  final List<String> recentSearches;
  @override
  List<Object?> get props => [query, talents, workshots, filters, recentSearches];
}

/// Query returned no matches.
class SearchEmpty extends SearchState {
  const SearchEmpty({required this.query});
  final String query;
  @override
  List<Object?> get props => [query];
}

/// An unexpected error occurred.
class SearchError extends SearchState {
  const SearchError({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({SearchRepository? repository})
      : _repository = repository ?? SearchRepositoryImpl(),
        super(const SearchInitial()) {
    on<SearchInitialized>(_onInitialized);
    on<SearchQueryChanged>(_onQueryChanged);
    on<_SearchDebounced>(_onDebounced);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchCleared>(_onCleared);
    on<SearchFiltersApplied>(_onFiltersApplied);
    on<SearchRecentCleared>(_onRecentCleared);
  }

  final SearchRepository _repository;

  Timer? _debounce;

  // ── Cached data shared across handlers ───────────────────────────────────
  List<String> _recents = [];
  List<SearchWorkshotModel> _popularWorkshots = [];
  SearchFilters _activeFilters = const SearchFilters();

  // ── Handlers ─────────────────────────────────────────────────────────────

  Future<void> _onInitialized(
    SearchInitialized event,
    Emitter<SearchState> emit,
  ) async {
    try {
      final results = await Future.wait([
        _repository.getPopularWorkshots(),
        _repository.getRecentSearches(),
      ]);
      _popularWorkshots = results[0] as List<SearchWorkshotModel>;
      _recents = results[1] as List<String>;
      emit(SearchInitial(
        popularWorkshots: _popularWorkshots,
        recentSearches: _recents,
      ));
    } catch (_) {
      emit(const SearchError(message: 'Could not load search data.'));
    }
  }

  /// Synchronous handler — emits SearchTyping immediately, then schedules
  /// the debounced search via Timer. Each new keystroke cancels the previous
  /// timer before starting a fresh one.
  void _onQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) {
    _debounce?.cancel();
    final q = event.query.trim();

    // Always update the typing state immediately.
    emit(SearchTyping(query: q, recentSearches: _recents));

    if (q.isEmpty) return;

    // Schedule debounced search.
    _debounce = Timer(const Duration(milliseconds: 300), () {
      add(_SearchDebounced(q, _activeFilters));
    });
  }

  Future<void> _onDebounced(
    _SearchDebounced event,
    Emitter<SearchState> emit,
  ) async {
    emit(SearchLoading(query: event.query));
    try {
      final results = await Future.wait([
        _repository.searchTalents(event.query, event.filters),
        _repository.searchWorkshots(event.query),
      ]);
      final talents = results[0] as List<SearchTalentModel>;
      final workshots = results[1] as List<SearchWorkshotModel>;

      if (talents.isEmpty && workshots.isEmpty) {
        emit(SearchEmpty(query: event.query));
      } else {
        emit(SearchLoaded(
          query: event.query,
          talents: talents,
          workshots: workshots,
          filters: event.filters,
          recentSearches: _recents,
        ));
      }
    } catch (_) {
      emit(const SearchError(message: 'Search failed. Please try again.'));
    }
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    _debounce?.cancel();
    final q = event.query.trim();
    if (q.isEmpty) return;

    // Persist to recents before searching.
    await _repository.saveRecentSearch(q);
    _recents = await _repository.getRecentSearches();

    emit(SearchLoading(query: q));
    try {
      final results = await Future.wait([
        _repository.searchTalents(q, _activeFilters),
        _repository.searchWorkshots(q),
      ]);
      final talents = results[0] as List<SearchTalentModel>;
      final workshots = results[1] as List<SearchWorkshotModel>;

      if (talents.isEmpty && workshots.isEmpty) {
        emit(SearchEmpty(query: q));
      } else {
        emit(SearchLoaded(
          query: q,
          talents: talents,
          workshots: workshots,
          filters: _activeFilters,
          recentSearches: _recents,
        ));
      }
    } catch (_) {
      emit(const SearchError(message: 'Search failed. Please try again.'));
    }
  }

  void _onCleared(SearchCleared event, Emitter<SearchState> emit) {
    _debounce?.cancel();
    emit(SearchTyping(query: '', recentSearches: _recents));
  }

  Future<void> _onFiltersApplied(
    SearchFiltersApplied event,
    Emitter<SearchState> emit,
  ) async {
    _activeFilters = event.filters;
    final s = state;
    final q = s is SearchLoaded
        ? s.query
        : s is SearchTyping
            ? s.query
            : '';
    if (q.isNotEmpty) {
      add(_SearchDebounced(q, event.filters));
    }
  }

  Future<void> _onRecentCleared(
    SearchRecentCleared event,
    Emitter<SearchState> emit,
  ) async {
    await _repository.clearRecentSearches();
    _recents = [];
    final s = state;
    if (s is SearchTyping) {
      emit(SearchTyping(query: s.query, recentSearches: []));
    } else {
      emit(SearchInitial(
        popularWorkshots: _popularWorkshots,
        recentSearches: [],
      ));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
