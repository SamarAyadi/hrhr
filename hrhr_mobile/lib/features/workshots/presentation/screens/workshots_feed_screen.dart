import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/feed_bloc.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/feed_error_widget.dart';
import '../widgets/feed_fallback_banner.dart';
import '../widgets/feed_loading_widget.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/glass_top_bar.dart';
import '../widgets/gradient_bottom_navbar.dart';
import '../widgets/workshot_video_card.dart';
import '../ws_colors.dart';
import '../../models/workshot_model.dart';

/// Main WorkShots feed — TikTok-style vertical PageView.
///
/// Phase 7: real video playback via `video_player`.
///
/// Controller pool strategy
/// ─────────────────────────
/// • Controllers are keyed by [WorkshotModel.id] (String), not list index.
///   This makes tab-filtered views work correctly without index remapping.
/// • On startup and each page change, we initialize the current item
///   and pre-load the next one.
/// • Controllers for items > 2 positions away from current are disposed.
///
/// Tab filtering
/// ─────────────
/// • [_selectedTab] drives [_applyTabFilter]: Profile(0) / All(1) / Jobs(2).
/// • The PageView always shows the filtered subset.
/// • Switching tabs resets to page 0 and pauses the current video.
///
/// Mute state
/// ──────────
/// • [_isMuted] starts true (platform autoplay policy), toggled by single-tap.
class WorkShotsFeedScreen extends StatefulWidget {
  const WorkShotsFeedScreen({super.key});

  @override
  State<WorkShotsFeedScreen> createState() => _WorkShotsFeedScreenState();
}

class _WorkShotsFeedScreenState extends State<WorkShotsFeedScreen> {
  // ── PageView ──────────────────────────────────────────────────────────────
  late final PageController _pageController;
  int _currentPage = 0;

  // ── UI state ──────────────────────────────────────────────────────────────
  int _selectedTab = 1; // 0=Profile 1=All 2=Jobs
  int _navIndex = 0;    // 0=Home 1=Chat 2=Add 3=Calendar 4=Profile

  // ── Video controller pool (keyed by workshot.id) ──────────────────────────
  final Map<String, VideoPlayerController> _controllers = {};
  final Set<String> _initializing = {};

  /// Tracks the id of the currently-visible item for auto-play.
  String? _currentItemId;

  /// Global mute flag — starts muted to comply with platform autoplay policies.
  bool _isMuted = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    context.read<FeedBloc>().add(const FeedLoadRequested());
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    _controllers.clear();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    super.dispose();
  }

  // ── Tab filter ────────────────────────────────────────────────────────────

  List<WorkshotModel> _applyTabFilter(List<WorkshotModel> items) {
    switch (_selectedTab) {
      case 0: // Profile — candidate self-introduction videos
        return items.where((w) => w.videoType == 'profile').toList();
      case 2: // Jobs — company job-posting videos
        return items.where((w) => w.videoType == 'job').toList();
      default: // All (tab 1)
        return items;
    }
  }

  // ── Controller pool ────────────────────────────────────────────────────────

  /// Ensure controllers exist for [displayed[pageIdx]] and [displayed[pageIdx+1]].
  /// Dispose anything more than 2 positions away.
  void _manageControllers(int pageIdx, List<WorkshotModel> displayed) {
    if (displayed.isEmpty) return;

    final safeIdx = pageIdx.clamp(0, displayed.length - 1);
    _currentItemId = displayed[safeIdx].id;

    _ensureController(displayed[safeIdx]);
    if (safeIdx + 1 < displayed.length) {
      _ensureController(displayed[safeIdx + 1]);
    }

    // Build set of IDs that should stay loaded (±2 window).
    final activeIds = <String>{};
    for (int i = (safeIdx - 2).clamp(0, displayed.length - 1);
        i <= (safeIdx + 2).clamp(0, displayed.length - 1);
        i++) {
      activeIds.add(displayed[i].id);
    }

    // Evict far-away controllers.
    final toEvict = _controllers.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in toEvict) {
      _controllers[id]!.dispose();
      _controllers.remove(id);
      _initializing.remove(id);
    }
  }

  Future<void> _ensureController(WorkshotModel item) async {
    final id = item.id;
    if (_controllers.containsKey(id)) return;
    if (_initializing.contains(id)) return;

    final url = item.videoUrl;
    if (url == null || url.isEmpty) return;

    _initializing.add(id);
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(url));
    _controllers[id] = ctrl;

    try {
      await ctrl.initialize();
      if (!mounted) {
        ctrl.dispose();
        _controllers.remove(id);
        return;
      }
      ctrl.setLooping(true);
      ctrl.setVolume(_isMuted ? 0.0 : 1.0);

      // Auto-play only if this item is still the current one.
      if (id == _currentItemId) {
        ctrl.play();
      }

      if (mounted) setState(() {});
    } catch (_) {
      // Controller stays in the map; card shows the error overlay via
      // ctrl.value.hasError being true after a failed initialize().
      if (mounted) setState(() {});
    } finally {
      _initializing.remove(id);
    }
  }

  // ── Mute toggle ────────────────────────────────────────────────────────────

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    final volume = _isMuted ? 0.0 : 1.0;
    for (final ctrl in _controllers.values) {
      ctrl.setVolume(volume);
    }
  }

  // ── Page change ────────────────────────────────────────────────────────────

  void _onPageChanged(int index, FeedLoaded state) {
    final displayed = _applyTabFilter(state.items);

    // Pause the previous item.
    if (_currentItemId != null) {
      _controllers[_currentItemId!]?.pause();
    }

    setState(() => _currentPage = index);

    if (index >= 0 && index < displayed.length) {
      final item = displayed[index];
      _currentItemId = item.id;

      final ctrl = _controllers[item.id];
      if (ctrl != null && ctrl.value.isInitialized) {
        ctrl.play();
      }

      _manageControllers(index, displayed);
    }

    // BLoC pagination (only active in "All" tab with server data).
    if (_selectedTab == 1 &&
        state.hasMore &&
        !state.isPaginating &&
        index >= displayed.length - 3) {
      context.read<FeedBloc>().add(const FeedNextPageRequested());
    }
  }

  // ── Share ──────────────────────────────────────────────────────────────────

  void _onShare(WorkshotModel w) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: WsColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(0, 12.h, 0, 32.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: WsColors.textMuted,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Share WorkShot',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: WsColors.textPrimary,
              ),
            ),
            SizedBox(height: 4.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                '${w.fullName} · ${w.headline}',
                style: TextStyle(fontSize: 12.sp, color: WsColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 8.h),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.link_rounded, color: WsColors.textPrimary),
              title: Text(
                'Copy Link',
                style: TextStyle(color: WsColors.textPrimary, fontSize: 14.sp),
              ),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link copied to clipboard'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.send_rounded, color: WsColors.textPrimary),
              title: Text(
                'Send via Message',
                style: TextStyle(color: WsColors.textPrimary, fontSize: 14.sp),
              ),
              onTap: () {
                Navigator.pop(ctx);
                context.push(AppRoutes.chats);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Other sheet openers ────────────────────────────────────────────────────

  void _showComments(WorkshotModel w) => showCommentsSheet(context, w);
  void _showProfilePreview(WorkshotModel w) =>
      context.push('/profile/${w.id}');
  void _showFilters() => showFiltersSheet(context);

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) context.go(AppRoutes.login);
      },
      child: Scaffold(
        backgroundColor: WsColors.bg,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: BlocConsumer<FeedBloc, FeedState>(
          buildWhen: (prev, curr) => prev != curr,
          listener: (context, state) {
            if (state is FeedLoaded) {
              final displayed = _applyTabFilter(state.items);
              if (displayed.isNotEmpty) {
                _manageControllers(
                  _currentPage.clamp(0, displayed.length - 1),
                  displayed,
                );
              }
            }
          },
          builder: (context, feedState) {
            return Stack(
              children: [
                _buildFeedBody(feedState),

                // Offline demo banner.
                if (feedState is FeedLoaded && feedState.isFallback)
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 80.h,
                    left: 0,
                    right: 0,
                    child: const FeedFallbackBanner(),
                  ),

                // Glass top bar.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: GlassTopBar(
                    selectedTab: _selectedTab,
                    onTabChanged: (i) {
                      if (i == _selectedTab) return;
                      // Pause current video before switching tab.
                      if (_currentItemId != null) {
                        _controllers[_currentItemId!]?.pause();
                      }
                      _currentItemId = null;
                      setState(() {
                        _selectedTab = i;
                        _currentPage = 0;
                      });
                      if (_pageController.hasClients) {
                        _pageController.jumpToPage(0);
                      }
                      // Pre-load controllers for the new tab's first items.
                      final fs = context.read<FeedBloc>().state;
                      if (fs is FeedLoaded) {
                        final disp = _applyTabFilter(fs.items);
                        if (disp.isNotEmpty) {
                          _manageControllers(0, disp);
                        }
                      }
                    },
                    onNotificationTap: () =>
                        context.push(AppRoutes.notifications),
                    onSearchTap: () => context.push(AppRoutes.search),
                    onFilterTap: _showFilters,
                  ),
                ),

                // Bottom navbar.
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GradientBottomNavbar(
                    selectedIndex: _navIndex,
                    onTap: (i) {
                      if (i == 1) {
                        context.push(AppRoutes.chats);
                      } else if (i == 2) {
                        context.push(AppRoutes.pickVideo);
                      } else if (i == 3) {
                        context.push(AppRoutes.interviews);
                      } else if (i == 4) {
                        context.push(AppRoutes.myProfile);
                      } else {
                        setState(() => _navIndex = i);
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Feed body dispatcher ───────────────────────────────────────────────────

  Widget _buildFeedBody(FeedState state) {
    if (state is FeedLoading || state is FeedInitial) {
      return const FeedLoadingWidget();
    }
    if (state is FeedLoaded) {
      return _buildPageView(state);
    }
    if (state is FeedError) {
      return FeedErrorWidget(
        message: state.message,
        onRetry: () =>
            context.read<FeedBloc>().add(const FeedLoadRequested()),
      );
    }
    return const FeedLoadingWidget();
  }

  // ── PageView ───────────────────────────────────────────────────────────────

  Widget _buildPageView(FeedLoaded state) {
    final displayed = _applyTabFilter(state.items);

    // Pre-load controllers for the current position on every rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && displayed.isNotEmpty) {
        _manageControllers(
          _currentPage.clamp(0, displayed.length - 1),
          displayed,
        );
      }
    });

    if (displayed.isEmpty) {
      return _buildEmptyTabState();
    }

    // Pagination loader only shows in "All" tab where server pages are active.
    final extraItem = (state.isPaginating && _selectedTab == 1) ? 1 : 0;

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: displayed.length + extraItem,
      onPageChanged: (i) => _onPageChanged(i, state),
      itemBuilder: (_, i) {
        if (i >= displayed.length) return _PaginationLoader();

        final w = displayed[i];
        // Map back to original index for BLoC events (like/save/follow).
        final origIdx = state.items.indexOf(w);

        return WorkshotVideoCard(
          key: ValueKey(w.id),
          workshot: w,
          isActive: i == _currentPage,
          isMuted: _isMuted,
          controller: _controllers[w.id],
          onLike: () {
            if (origIdx >= 0) {
              context.read<FeedBloc>().add(FeedLikeToggled(origIdx));
            }
          },
          onComment: () => _showComments(w),
          onShare: () => _onShare(w),
          onSave: () {
            if (origIdx >= 0) {
              context.read<FeedBloc>().add(FeedSaveToggled(origIdx));
            }
          },
          onProfileTap: () => _showProfilePreview(w),
          onFollowTap: () {
            if (origIdx >= 0) {
              context.read<FeedBloc>().add(FeedFollowToggled(origIdx));
            }
          },
          onMuteToggle: _toggleMute,
        );
      },
    );
  }

  // ── Empty tab state ────────────────────────────────────────────────────────

  Widget _buildEmptyTabState() {
    final label = _selectedTab == 0 ? 'No profile videos' : 'No job postings';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.video_collection_outlined,
            size: 56.r,
            color: WsColors.textMuted,
          ),
          SizedBox(height: 16.h),
          Text(
            label,
            style: TextStyle(
              color: WsColors.textSecondary,
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Check back soon',
            style: TextStyle(
              color: WsColors.textMuted,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }

  // ── Logout dialog ──────────────────────────────────────────────────────────

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: WsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Sign out?',
          style: TextStyle(color: WsColors.textPrimary),
        ),
        content: Text(
          'You will be redirected to the login screen.',
          style: TextStyle(color: WsColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: WsColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(const LogoutRequested());
            },
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (b) =>
                  AppColors.primaryGradient.createShader(b),
              child: const Text(
                'Sign out',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Full-card spinner shown as the last PageView item while the next API
/// page is loading.
class _PaginationLoader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: WsColors.bg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28.r,
              height: 28.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(Color(0xFF5334FE)),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Loading more…',
              style: TextStyle(
                fontSize: 13.sp,
                color: WsColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
