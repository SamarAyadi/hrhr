import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../features/workshots/presentation/widgets/gradient_bottom_navbar.dart';
import '../../data/models/search_models.dart';
import '../../search_colors.dart';
import '../bloc/search_bloc.dart';
import '../widgets/search_chip.dart';
import '../widgets/search_filters_sheet.dart';
import '../widgets/talent_result_card.dart';
import '../widgets/workshot_grid_item.dart';

/// Full search experience — WorkShots + Talent discovery.
///
/// State flow:
///   SearchInitial  → Popular WorkShots grid + recent/popular chips
///   SearchTyping   → Recent search chips + Popular search chips
///   SearchLoading  → Centred spinner
///   SearchLoaded   → Talent cards section + WorkShots grid section
///   SearchEmpty    → Gradient-ring empty state illustration
///   SearchError    → Error message with retry
///
/// Adapts to dark / light mode via [SearchColors].
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _searchCtrl;
  late final FocusNode _focusNode;

  static const _popularSearches = [
    'UX Writing',
    'Software Engineer',
    'Frontend',
    'UI/UX Designer',
    'Mark Martinez',
    'Product Designer',
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
    // Kick off initial data load (popular workshots + recent searches).
    context.read<SearchBloc>().add(const SearchInitialized());
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // Transition to typing state as soon as the search bar is focused,
    // even before the user types anything.
    if (_focusNode.hasFocus) {
      context.read<SearchBloc>().add(
            SearchQueryChanged(_searchCtrl.text),
          );
    }
  }

  void _onQueryChanged(String value) {
    context.read<SearchBloc>().add(SearchQueryChanged(value));
  }

  void _onSubmit(String value) {
    final q = value.trim();
    if (q.isNotEmpty) {
      context.read<SearchBloc>().add(SearchSubmitted(q));
    }
  }

  void _onRecentTap(String query) {
    _searchCtrl.text = query;
    _searchCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: query.length),
    );
    context.read<SearchBloc>().add(SearchSubmitted(query));
    _focusNode.unfocus();
  }

  void _onClear() {
    _searchCtrl.clear();
    context.read<SearchBloc>().add(const SearchCleared());
  }

  void _onFilterTap(SearchFilters current) {
    showSearchFiltersSheet(
      context,
      current: current,
      onApply: (filters) {
        context.read<SearchBloc>().add(SearchFiltersApplied(filters));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sc = SearchColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: sc.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
      backgroundColor: sc.bg,
      body: BlocConsumer<SearchBloc, SearchState>(
        listener: (ctx, state) {
          // Sync controller text when the bloc resets to initial.
          if (state is SearchInitial && _searchCtrl.text.isNotEmpty) {
            _searchCtrl.clear();
          }
          // Dismiss keyboard when the query finds no results.
          if (state is SearchEmpty || state is SearchLoaded) {
            FocusScope.of(ctx).unfocus();
          }
        },
        builder: (ctx, state) {
          final currentFilters = state is SearchLoaded
              ? state.filters
              : const SearchFilters();

          return Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top),

              // ── Top bar ────────────────────────────────────────────────
              _buildTopBar(sc),

              // ── Search bar + filter button ─────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
                child: _SearchBarRow(
                  controller: _searchCtrl,
                  focusNode: _focusNode,
                  sc: sc,
                  onChanged: _onQueryChanged,
                  onSubmit: _onSubmit,
                  onClear: _onClear,
                  onFilterTap: () => _onFilterTap(currentFilters),
                ),
              ),

              // ── Active filter chips (animated in/out) ─────────────────
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: state is SearchLoaded && state.filters.hasActiveFilters
                    ? _ActiveFilterRow(
                        filters: state.filters,
                        sc: sc,
                        onRemove: (label) {
                          final updated = state.filters.removeChip(label);
                          context
                              .read<SearchBloc>()
                              .add(SearchFiltersApplied(updated));
                        },
                      )
                    : const SizedBox.shrink(),
              ),

              // ── Body (animated between states) ─────────────────────────
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.topCenter,
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: _buildBody(state, sc),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: GradientBottomNavbar(
        selectedIndex: 0,
        onTap: (_) => Navigator.of(context).maybePop(),
      ),
    ),
    );
  }

  // ── Top bar ───────────────────────────────────────────────────────────────

  Widget _buildTopBar(SearchColors sc) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: sc.surface,
                shape: BoxShape.circle,
                border: Border.all(color: sc.border),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: sc.textPrimary,
                size: 16.r,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            'Search',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: sc.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── State dispatcher ──────────────────────────────────────────────────────

  Widget _buildBody(SearchState state, SearchColors sc) {
    if (state is SearchInitial) {
      return _PopularWorkshotsBody(
        key: const ValueKey('initial'),
        state: state,
        sc: sc,
      );
    }
    if (state is SearchTyping) {
      return _TypingBody(
        key: const ValueKey('typing'),
        state: state,
        sc: sc,
        popularSearches: _popularSearches,
        onRecentTap: _onRecentTap,
        onPopularTap: _onRecentTap,
        onClearRecents: () =>
            context.read<SearchBloc>().add(const SearchRecentCleared()),
      );
    }
    if (state is SearchLoading) {
      return _LoadingBody(
        key: const ValueKey('loading'),
        query: state.query,
        sc: sc,
      );
    }
    if (state is SearchLoaded) {
      return _ResultsBody(
        key: ValueKey('loaded_${state.query}'),
        state: state,
        sc: sc,
      );
    }
    if (state is SearchEmpty) {
      return _EmptyBody(
        key: const ValueKey('empty'),
        query: state.query,
        sc: sc,
      );
    }
    if (state is SearchError) {
      return _ErrorBody(
        key: const ValueKey('error'),
        message: state.message,
        sc: sc,
        onRetry: () =>
            context.read<SearchBloc>().add(const SearchInitialized()),
      );
    }
    return const SizedBox.shrink();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Active filter chip row
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveFilterRow extends StatelessWidget {
  const _ActiveFilterRow({
    required this.filters,
    required this.sc,
    required this.onRemove,
  });

  final SearchFilters filters;
  final SearchColors sc;
  final void Function(String label) onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: filters.activeChipLabels.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final label = filters.activeChipLabels[i];
          return SearchChip(
            label: label,
            style: SearchChipStyle.activeFilter,
            onRemove: () => onRemove(label),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Search bar row
// ─────────────────────────────────────────────────────────────────────────────

class _SearchBarRow extends StatelessWidget {
  const _SearchBarRow({
    required this.controller,
    required this.focusNode,
    required this.sc,
    required this.onChanged,
    required this.onSubmit,
    required this.onClear,
    required this.onFilterTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final SearchColors sc;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Search input pill
        Expanded(
          child: Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: sc.inputBg,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: sc.border),
            ),
            child: Row(
              children: [
                SizedBox(width: 14.w),
                Icon(
                  Icons.search_rounded,
                  color: sc.textSecondary,
                  size: 20.r,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onSubmitted: onSubmit,
                    textInputAction: TextInputAction.search,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.none,
                    cursorColor: AppColors.gradientMid,
                    cursorWidth: 1.5,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: sc.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search talents, skills…',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: sc.textSecondary,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                // Clear button (when text present) or mic icon (empty)
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, value, __) {
                    if (value.text.isNotEmpty) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onClear,
                        child: SizedBox(
                          width: 44.r,
                          height: 44.r,
                          child: Icon(
                            Icons.close_rounded,
                            color: sc.textSecondary,
                            size: 18.r,
                          ),
                        ),
                      );
                    }
                    return SizedBox(
                      width: 44.r,
                      height: 44.r,
                      child: Icon(
                        Icons.mic_rounded,
                        color: sc.textSecondary,
                        size: 18.r,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),

        // Filter button
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onFilterTap,
          child: Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: sc.surface,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: sc.border),
            ),
            child: Icon(
              Icons.tune_rounded,
              color: sc.textPrimary,
              size: 20.r,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// State bodies
// ─────────────────────────────────────────────────────────────────────────────

/// Default state — Popular WorkShots 3-col grid.
class _PopularWorkshotsBody extends StatelessWidget {
  const _PopularWorkshotsBody({super.key, required this.state, required this.sc});
  final SearchInitial state;
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
          sliver: SliverToBoxAdapter(
            child: _SectionHeader(
              title: 'Popular WorkShots',
              sc: sc,
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 100.h),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 6.h,
              crossAxisSpacing: 6.w,
              childAspectRatio: 0.70,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, i) => WorkshotGridItem(
                workshot: state.popularWorkshots[i],
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                        'Video playback from search — coming soon'),
                    backgroundColor: sc.card,
                    behavior: SnackBarBehavior.floating,
                  ),
                ),
              ),
              childCount: state.popularWorkshots.length,
            ),
          ),
        ),
      ],
    );
  }
}

/// Typing / focused state — Recent + Popular search chips.
class _TypingBody extends StatelessWidget {
  const _TypingBody({
    super.key,
    required this.state,
    required this.sc,
    required this.popularSearches,
    required this.onRecentTap,
    required this.onPopularTap,
    required this.onClearRecents,
  });

  final SearchTyping state;
  final SearchColors sc;
  final List<String> popularSearches;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onPopularTap;
  final VoidCallback onClearRecents;

  @override
  Widget build(BuildContext context) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 100.h),
      children: [
        // Recent searches
        if (state.recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionHeader(title: 'Recent', sc: sc),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClearRecents,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 4.w, vertical: 8.h),
                  child: Text(
                    'Clear All',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: AppColors.gradientMid,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: state.recentSearches
                .map(
                  (q) => SearchChip(
                    label: q,
                    style: SearchChipStyle.recent,
                    onTap: () => onRecentTap(q),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: 8.h),
          Divider(color: sc.divider, height: 28.h),
        ],

        // Popular searches
        _SectionHeader(title: 'Popular Search', sc: sc),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: popularSearches
              .map(
                (q) => SearchChip(
                  label: q,
                  style: SearchChipStyle.popular,
                  onTap: () => onPopularTap(q),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

/// Loading spinner — shown during the debounced search request.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody({
    super.key,
    required this.query,
    required this.sc,
  });

  final String query;
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32.r,
            height: 32.r,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.gradientMid,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Searching for "$query"…',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              color: sc.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Results — Talent cards + WorkShots grid.
class _ResultsBody extends StatelessWidget {
  const _ResultsBody({
    super.key,
    required this.state,
    required this.sc,
  });

  final SearchLoaded state;
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        // ── Talent section ──────────────────────────────────────────────
        if (state.talents.isNotEmpty) ...[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
            sliver: SliverToBoxAdapter(
              child: _SectionHeader(title: 'Recent', sc: sc),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => TalentResultCard(talent: state.talents[i]),
                childCount: state.talents.length,
              ),
            ),
          ),
        ],

        // ── WorkShots section ───────────────────────────────────────────
        if (state.workshots.isNotEmpty) ...[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            sliver: SliverToBoxAdapter(
              child: _SectionHeader(title: 'WorkShots', sc: sc),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 100.h),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6.h,
                crossAxisSpacing: 6.w,
                childAspectRatio: 0.70,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => WorkshotGridItem(
                  workshot: state.workshots[i],
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                          'Video playback from search — coming soon'),
                      backgroundColor: sc.card,
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                ),
                childCount: state.workshots.length,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Empty state — gradient rings + message.
class _EmptyBody extends StatelessWidget {
  const _EmptyBody({super.key, required this.query, required this.sc});
  final String query;
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gradient ring illustration
            _GradientRings(sc: sc),
            SizedBox(height: 28.h),
            Text(
              'No Results',
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: sc.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'There were no results for "$query"',
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: sc.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              'Try a new search.',
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: sc.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error state.
class _ErrorBody extends StatelessWidget {
  const _ErrorBody({
    super.key,
    required this.message,
    required this.sc,
    required this.onRetry,
  });

  final String message;
  final SearchColors sc;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48.r,
              color: sc.textSecondary,
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: sc.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: 24.w, vertical: 12.h),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: AppColors.gradientMid,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.sc});
  final String title;
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 17.sp,
        fontWeight: FontWeight.w700,
        color: sc.textPrimary,
      ),
    );
  }
}

/// Two concentric gradient rings with a search icon — used for the empty state.
class _GradientRings extends StatelessWidget {
  const _GradientRings({required this.sc});
  final SearchColors sc;

  @override
  Widget build(BuildContext context) {
    final size = 160.r.clamp(0.0, 160.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring — gradient stroke simulated via nested containers.
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.gradientMid.withValues(alpha: 0.18),
                  AppColors.gradientStart.withValues(alpha: 0.06),
                ],
              ),
            ),
            child: Center(
              child: Container(
                width: size * 0.95,
                height: size * 0.95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.gradientMid.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  color: sc.bg,
                ),
              ),
            ),
          ),
          // Inner ring
          Container(
            width: size * 0.70,
            height: size * 0.70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.gradientMid.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
            child: Center(
              child: Container(
                width: size * 0.656,
                height: size * 0.656,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.gradientStart.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  color: sc.bg,
                ),
              ),
            ),
          ),
          // Search icon with brand gradient
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (b) => AppColors.primaryGradient.createShader(b),
            child: Icon(
              Icons.search_rounded,
              size: (size * 0.25).clamp(28.0, 40.0),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
