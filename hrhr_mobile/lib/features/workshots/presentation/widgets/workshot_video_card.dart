import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../models/workshot_model.dart';
import '../ws_colors.dart';
import 'bottom_profile_overlay.dart';
import 'floating_action_column.dart';
import 'workshot_progress_bar.dart';

/// Full-screen card for a single WorkShot — Phase 7.
///
/// Architecture:
///   • The parent [WorkShotsFeedScreen] owns and pools [VideoPlayerController]s.
///     This card receives a pre-created (possibly not yet initialized) controller
///     via [controller] and manages its lifecycle locally.
///   • [VisibilityDetector] triggers play when ≥70% visible, pause otherwise.
///   • Mute state is global (owned by the screen) and propagated via [isMuted].
///
/// Gesture map:
///   Single tap     → toggle mute / unmute (calls [onMuteToggle])
///   Double tap     → like animation + calls [onLike]
///   Long press     → pause video (shows pause indicator)
///   Long press end → resume video
///
/// Stack layers (bottom → top):
///   1. Thumbnail (CachedNetworkImage — always present, never removed)
///   2. Video layer (AnimatedOpacity fade-in when initialized)
///   3. Loading spinner (while initializing)
///   4. Error overlay (when controller reports an error)
///   5. Long-press pause indicator
///   6. Top gradient
///   7. Bottom gradient
///   8. FloatingActionColumn (right)
///   9. BottomProfileOverlay (bottom-left)
///   10. Progress bar (very bottom)
///   11. Mute indicator (brief icon on tap)
///   12. Heart animation (double-tap like)
class WorkshotVideoCard extends StatefulWidget {
  const WorkshotVideoCard({
    super.key,
    required this.workshot,
    required this.isActive,
    required this.isMuted,
    this.controller,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
    required this.onProfileTap,
    required this.onFollowTap,
    required this.onMuteToggle,
  });

  final WorkshotModel workshot;

  /// True when this card occupies the current PageView page.
  final bool isActive;

  /// Global mute state from the parent screen.
  final bool isMuted;

  /// Pre-created controller from the parent pool.
  /// May be null (video URL absent / not yet allocated) or not yet initialized.
  final VideoPlayerController? controller;

  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onProfileTap;
  final VoidCallback onFollowTap;

  /// Called when the user single-taps the video area.
  final VoidCallback onMuteToggle;

  @override
  State<WorkshotVideoCard> createState() => _WorkshotVideoCardState();
}

class _WorkshotVideoCardState extends State<WorkshotVideoCard>
    with TickerProviderStateMixin {
  // ── Video state ─────────────────────────────────────────────────────────
  bool _videoReady = false;
  bool _videoError = false;
  double _progress = 0.0;

  // ── Gesture state ────────────────────────────────────────────────────────
  bool _longPressed = false;

  // ── Heart animation ──────────────────────────────────────────────────────
  bool _showHeart = false;
  late final AnimationController _heartCtrl;
  late final Animation<double> _heartScale;
  late final Animation<double> _heartOpacity;

  // ── Mute icon flash ──────────────────────────────────────────────────────
  bool _showMuteIcon = false;
  late final AnimationController _muteCtrl;
  late final Animation<double> _muteOpacity;

  // ── Visibility tracking ──────────────────────────────────────────────────
  bool _visibleEnough = false;

  @override
  void initState() {
    super.initState();

    // Heart animation: fast scale-up with elastic overshoot, then fade out.
    _heartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.3)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_heartCtrl);
    _heartOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _heartCtrl,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );

    // Mute icon flash: quick fade in → hold → fade out.
    _muteCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _muteOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
    ]).animate(_muteCtrl);

    _attachController(widget.controller);
  }

  @override
  void didUpdateWidget(WorkshotVideoCard old) {
    super.didUpdateWidget(old);

    // Controller swapped by the parent pool.
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_onVideoUpdate);
      _videoReady = false;
      _videoError = false;
      _progress = 0.0;
      _attachController(widget.controller);
    }

    // Global mute state changed.
    if (old.isMuted != widget.isMuted) {
      widget.controller?.setVolume(widget.isMuted ? 0.0 : 1.0);
    }

    // isActive changed — sync play/pause with visibility.
    if (old.isActive != widget.isActive && !widget.isActive) {
      widget.controller?.pause();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onVideoUpdate);
    _heartCtrl.dispose();
    _muteCtrl.dispose();
    super.dispose();
  }

  // ── Controller attachment ────────────────────────────────────────────────

  void _attachController(VideoPlayerController? ctrl) {
    if (ctrl == null) return;
    ctrl.addListener(_onVideoUpdate);
    // Sync to the current initialized state in case it was already ready.
    if (ctrl.value.isInitialized) {
      _videoReady = true;
      _videoError = ctrl.value.hasError;
    }
  }

  void _onVideoUpdate() {
    if (!mounted) return;
    final ctrl = widget.controller;
    if (ctrl == null) return;
    final v = ctrl.value;
    final dur = v.duration.inMilliseconds;
    final pos = v.position.inMilliseconds;
    setState(() {
      _videoReady = v.isInitialized && !v.hasError;
      _videoError = v.hasError;
      _progress = (dur > 0) ? (pos / dur).clamp(0.0, 1.0) : 0.0;
    });
  }

  // ── Visibility ───────────────────────────────────────────────────────────

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted) return;
    final ctrl = widget.controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    final nowVisible = info.visibleFraction >= 0.70;

    if (nowVisible == _visibleEnough) return; // no change
    _visibleEnough = nowVisible;

    if (nowVisible && widget.isActive) {
      if (!ctrl.value.isPlaying && !_longPressed) ctrl.play();
    } else {
      if (ctrl.value.isPlaying) ctrl.pause();
    }
  }

  // ── Retry after error ────────────────────────────────────────────────────

  Future<void> _retryVideo() async {
    final ctrl = widget.controller;
    if (ctrl == null) return;
    setState(() {
      _videoReady = false;
      _videoError = false;
    });
    await ctrl.initialize();
    if (!mounted) return;
    ctrl.setLooping(true);
    ctrl.setVolume(widget.isMuted ? 0.0 : 1.0);
    ctrl.play();
  }

  // ── Gestures ─────────────────────────────────────────────────────────────

  void _onTap() {
    widget.onMuteToggle();
    _flashMuteIcon();
  }

  void _onDoubleTap() {
    widget.onLike();
    _triggerHeartAnimation();
  }

  void _onLongPressStart(LongPressStartDetails _) {
    setState(() => _longPressed = true);
    widget.controller?.pause();
  }

  void _onLongPressEnd(LongPressEndDetails _) {
    setState(() => _longPressed = false);
    if (_visibleEnough && widget.isActive) {
      widget.controller?.play();
    }
  }

  void _triggerHeartAnimation() {
    setState(() => _showHeart = true);
    _heartCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  void _flashMuteIcon() {
    setState(() => _showMuteIcon = true);
    _muteCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _showMuteIcon = false);
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final bottomSafeArea = MediaQuery.paddingOf(context).bottom;
    final navbarH = 64.h + bottomSafeArea;

    return VisibilityDetector(
      key: Key('ws-card-${widget.workshot.id}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        // HitTestBehavior.translucent: the gesture detector covers the whole
        // card but doesn't block taps that land on opaque child widgets
        // (FloatingActionColumn buttons, BottomProfileOverlay, etc.).
        // Those inner GestureDetectors win in Flutter's gesture arena for
        // their own tap events.
        behavior: HitTestBehavior.translucent,
        onTap: _onTap,
        onDoubleTap: _onDoubleTap,
        onLongPressStart: _onLongPressStart,
        onLongPressEnd: _onLongPressEnd,
        child: Stack(
          children: [
            // ── 1. Thumbnail (always visible, never removed) ──────────
            Positioned.fill(child: _buildThumbnail()),

            // ── 2. Video layer (fades in when ready) ──────────────────
            if (widget.controller != null)
              Positioned.fill(child: _buildVideoLayer()),

            // ── 3. Buffering spinner ───────────────────────────────────
            if (_isBuffering()) _buildBufferingSpinner(),

            // ── 4. Error overlay ───────────────────────────────────────
            if (_videoError) Positioned.fill(child: _buildErrorOverlay()),

            // ── 5. Long-press pause indicator ─────────────────────────
            if (_longPressed) Positioned.fill(child: _buildPauseIndicator()),

            // ── 6. Top gradient ────────────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 200,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: WsColors.cardTopGradient),
              ),
            ),

            // ── 7. Bottom gradient ─────────────────────────────────────
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 420,
              child: const DecoratedBox(
                decoration:
                    BoxDecoration(gradient: WsColors.cardBottomGradient),
              ),
            ),

            // ── 8. Floating action column (right) ──────────────────────
            Positioned(
              right: 12.w,
              bottom: navbarH + 80,
              child: FloatingActionColumn(
                workshot: widget.workshot,
                onLike: widget.onLike,
                onComment: widget.onComment,
                onShare: widget.onShare,
                onSave: widget.onSave,
              ),
            ),

            // ── 9. Bottom profile overlay (left / center) ──────────────
            Positioned(
              bottom: navbarH + 4,
              left: 0,
              right: 64.w,
              child: BottomProfileOverlay(
                workshot: widget.workshot,
                onProfileTap: widget.onProfileTap,
                onFollowTap: widget.onFollowTap,
              ),
            ),

            // ── 10. Progress bar ───────────────────────────────────────
            Positioned(
              bottom: navbarH,
              left: 0,
              right: 0,
              child: WorkshotProgressBar(
                value: _videoReady ? _progress : widget.workshot.progress,
              ),
            ),

            // ── 11. Mute icon flash ────────────────────────────────────
            if (_showMuteIcon)
              Center(child: _buildMuteFlash()),

            // ── 12. Heart animation ────────────────────────────────────
            if (_showHeart) Center(child: _buildHeart()),
          ],
        ),
      ),
    );
  }

  // ── Layer builders ────────────────────────────────────────────────────────

  Widget _buildThumbnail() {
    final url = widget.workshot.thumbnailUrl;
    if (url.isEmpty) {
      return Container(color: WsColors.surface);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: WsColors.surface),
      errorWidget: (_, __, ___) => Container(
        color: WsColors.card,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: WsColors.textMuted,
            size: 48.r,
          ),
        ),
      ),
    );
  }

  Widget _buildVideoLayer() {
    final ctrl = widget.controller!;
    if (!ctrl.value.isInitialized || ctrl.value.hasError) {
      return const SizedBox.shrink();
    }
    // Fill the screen while preserving the video's own aspect ratio.
    return AnimatedOpacity(
      opacity: _videoReady ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeIn,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: ctrl.value.size.width,
          height: ctrl.value.size.height,
          child: VideoPlayer(ctrl),
        ),
      ),
    );
  }

  bool _isBuffering() {
    final ctrl = widget.controller;
    if (ctrl == null) return false;
    final v = ctrl.value;
    // Show spinner while controller exists but isn't ready yet (and no error).
    return !v.isInitialized && !v.hasError;
  }

  Widget _buildBufferingSpinner() {
    return Positioned.fill(
      child: Center(
        child: SizedBox(
          width: 32.r,
          height: 32.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.videocam_off_outlined,
            color: Colors.white.withValues(alpha: 0.7),
            size: 48.r,
          ),
          SizedBox(height: 12.h),
          Text(
            'Video unavailable',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 16.h),
          GestureDetector(
            onTap: _retryVideo,
            child: Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
              decoration: BoxDecoration(
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6)),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPauseIndicator() {
    return Container(
      color: Colors.black.withValues(alpha: 0.35),
      child: Center(
        child: Icon(
          Icons.pause_rounded,
          color: Colors.white.withValues(alpha: 0.85),
          size: 72.r,
        ),
      ),
    );
  }

  Widget _buildMuteFlash() {
    return AnimatedBuilder(
      animation: _muteOpacity,
      builder: (_, __) => Opacity(
        opacity: _muteOpacity.value,
        child: Container(
          width: 64.r,
          height: 64.r,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.isMuted
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
            color: Colors.white,
            size: 30.r,
          ),
        ),
      ),
    );
  }

  Widget _buildHeart() {
    return AnimatedBuilder(
      animation: _heartCtrl,
      builder: (_, __) => Opacity(
        opacity: _heartOpacity.value,
        child: Transform.scale(
          scale: _heartScale.value,
          child: Icon(
            Icons.favorite_rounded,
            color: Colors.pinkAccent,
            size: 100.r,
          ),
        ),
      ),
    );
  }
}
