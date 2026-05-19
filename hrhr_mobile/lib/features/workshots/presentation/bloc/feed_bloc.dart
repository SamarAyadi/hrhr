import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_exception.dart';
import '../../data/repositories/feed_repository_impl.dart';
import '../../domain/repositories/feed_repository.dart';
import '../../mock/mock_data.dart';
import '../../models/workshot_model.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class FeedEvent extends Equatable {
  const FeedEvent();
  @override
  List<Object?> get props => [];
}

/// Load the first page — or refresh the entire feed.
class FeedLoadRequested extends FeedEvent {
  const FeedLoadRequested({this.skill, this.search, this.location});
  final String? skill;
  final String? search;
  final String? location;
  @override
  List<Object?> get props => [skill, search, location];
}

/// Load the next page and append to existing items.
class FeedNextPageRequested extends FeedEvent {
  const FeedNextPageRequested();
}

// ── Local interaction events (Phase 7 will persist these to the server) ───────

class FeedLikeToggled extends FeedEvent {
  const FeedLikeToggled(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class FeedSaveToggled extends FeedEvent {
  const FeedSaveToggled(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class FeedFollowToggled extends FeedEvent {
  const FeedFollowToggled(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

// ── States ────────────────────────────────────────────────────────────────────

abstract class FeedState extends Equatable {
  const FeedState();
  @override
  List<Object?> get props => [];
}

/// Before any request has been made.
class FeedInitial extends FeedState {
  const FeedInitial();
}

/// First-page loading (full-screen spinner).
class FeedLoading extends FeedState {
  const FeedLoading();
}

/// Feed is showing items. [isPaginating] is true while the next page loads.
class FeedLoaded extends FeedState {
  const FeedLoaded({
    required this.items,
    required this.hasMore,
    required this.currentPage,
    this.isPaginating = false,
    this.isFallback = false, // true when showing mock data after API failure
  });

  final List<WorkshotModel> items;
  final bool hasMore;
  final int currentPage;
  final bool isPaginating;

  /// When true, items come from the local mock — used for a UI banner.
  final bool isFallback;

  FeedLoaded copyWith({
    List<WorkshotModel>? items,
    bool? hasMore,
    int? currentPage,
    bool? isPaginating,
    bool? isFallback,
  }) =>
      FeedLoaded(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        currentPage: currentPage ?? this.currentPage,
        isPaginating: isPaginating ?? this.isPaginating,
        isFallback: isFallback ?? this.isFallback,
      );

  @override
  List<Object?> get props =>
      [items, hasMore, currentPage, isPaginating, isFallback];
}

/// API failed and no items could be shown.
class FeedError extends FeedState {
  const FeedError({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc({FeedRepository? repository})
      : _repository = repository ?? FeedRepositoryImpl(),
        super(const FeedInitial()) {
    on<FeedLoadRequested>(_onLoadRequested);
    on<FeedNextPageRequested>(_onNextPageRequested);
    on<FeedLikeToggled>(_onLikeToggled);
    on<FeedSaveToggled>(_onSaveToggled);
    on<FeedFollowToggled>(_onFollowToggled);
  }

  final FeedRepository _repository;

  // ── Load / Refresh ────────────────────────────────────────────────────

  Future<void> _onLoadRequested(
    FeedLoadRequested event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    try {
      final result = await _repository.getFeedVideos(
        page: 1,
        search: event.search,
        skill: event.skill,
        location: event.location,
      );

      if (result.items.isEmpty) {
        // API returned no videos at all — fall back to mock so the UI
        // always has content to show during development.
        // ── MOCK FALLBACK (remove in production) ─────────────────────
        emit(FeedLoaded(
          items: MockWorkshotsData.workshots.toList(),
          hasMore: false,
          currentPage: 1,
          isFallback: true,
        ));
        return;
      }

      emit(FeedLoaded(
        items: result.items,
        hasMore: result.pagination.hasNextPage,
        currentPage: 1,
      ));
    } on AppException catch (e) {
      // ── MOCK FALLBACK — API unreachable (dev / no server) ─────────────
      // Show mock data so the feed is always usable during development.
      // A banner in the UI signals the fallback to developers.
      emit(FeedLoaded(
        items: MockWorkshotsData.workshots.toList(),
        hasMore: false,
        currentPage: 1,
        isFallback: true,
      ));
      // Suppress the error silently after providing fallback;
      // developers can see the DioException in the Dio log interceptor.
      addError(AppException(message: e.message));
    } catch (_) {
      // ── MOCK FALLBACK — unexpected error ──────────────────────────────
      emit(FeedLoaded(
        items: MockWorkshotsData.workshots.toList(),
        hasMore: false,
        currentPage: 1,
        isFallback: true,
      ));
    }
  }

  // ── Pagination ────────────────────────────────────────────────────────

  Future<void> _onNextPageRequested(
    FeedNextPageRequested event,
    Emitter<FeedState> emit,
  ) async {
    final current = state;
    if (current is! FeedLoaded) return;
    if (current.isPaginating || !current.hasMore || current.isFallback) return;

    final nextPage = current.currentPage + 1;
    emit(current.copyWith(isPaginating: true));

    try {
      final result = await _repository.getFeedVideos(page: nextPage);
      emit(current.copyWith(
        items: [...current.items, ...result.items],
        hasMore: result.pagination.hasNextPage,
        currentPage: nextPage,
        isPaginating: false,
      ));
    } on AppException {
      // Pagination failure: stop spinner, keep existing items.
      emit(current.copyWith(isPaginating: false));
    } catch (_) {
      emit(current.copyWith(isPaginating: false));
    }
  }

  // ── Local interaction toggles (Phase 7: sync to server) ───────────────

  void _onLikeToggled(FeedLikeToggled event, Emitter<FeedState> emit) {
    final current = state;
    if (current is! FeedLoaded) return;
    final index = event.index;
    if (index < 0 || index >= current.items.length) return;

    final w = current.items[index];
    final updated = List<WorkshotModel>.from(current.items)
      ..[index] = w.copyWith(
        isLiked: !w.isLiked,
        likes: w.isLiked ? w.likes - 1 : w.likes + 1,
      );
    emit(current.copyWith(items: updated));
  }

  void _onSaveToggled(FeedSaveToggled event, Emitter<FeedState> emit) {
    final current = state;
    if (current is! FeedLoaded) return;
    final index = event.index;
    if (index < 0 || index >= current.items.length) return;

    final w = current.items[index];
    final updated = List<WorkshotModel>.from(current.items)
      ..[index] = w.copyWith(
        isSaved: !w.isSaved,
        saves: w.isSaved ? w.saves - 1 : w.saves + 1,
      );
    emit(current.copyWith(items: updated));
  }

  void _onFollowToggled(FeedFollowToggled event, Emitter<FeedState> emit) {
    final current = state;
    if (current is! FeedLoaded) return;
    final index = event.index;
    if (index < 0 || index >= current.items.length) return;

    final w = current.items[index];
    final updated = List<WorkshotModel>.from(current.items)
      ..[index] = w.copyWith(isFollowing: !w.isFollowing);
    emit(current.copyWith(items: updated));
  }
}
