import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_router.dart';
import '../../../workshots/presentation/ws_colors.dart';
import '../../data/models/chat_model.dart';
import '../cubit/chats_cubit.dart';
import '../cubit/chats_state.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/empty_chats_widget.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0D0F1E) : AppColors.background;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),

              // ── Header ───────────────────────────────────────────────
              _Header(isDark: isDark),

              SizedBox(height: 16.h),

              // ── Search bar ───────────────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _SearchBar(
                  controller: _searchController,
                  isDark: isDark,
                  onChanged: context.read<ChatsCubit>().search,
                ),
              ),

              SizedBox(height: 12.h),

              // ── Filter chips ─────────────────────────────────────────
              BlocBuilder<ChatsCubit, ChatsState>(
                buildWhen: (p, n) =>
                    p is ChatsLoaded && n is ChatsLoaded
                        ? (p).filter != (n as ChatsLoaded).filter
                        : p.runtimeType != n.runtimeType,
                builder: (context, state) {
                  final active =
                      state is ChatsLoaded ? state.filter : ChatsFilter.all;
                  return _FilterRow(
                    activeFilter: active,
                    isDark: isDark,
                    onTap: context.read<ChatsCubit>().setFilter,
                  );
                },
              ),

              SizedBox(height: 4.h),

              // ── Chat list / empty state ───────────────────────────────
              Expanded(
                child: BlocBuilder<ChatsCubit, ChatsState>(
                  builder: (context, state) {
                    if (state is ChatsLoading || state is ChatsInitial) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (state is ChatsError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              size: 48.r,
                              color: isDark
                                  ? WsColors.textSecondary
                                  : AppColors.hintText,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Could not load chats',
                              style: GoogleFonts.poppins(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.heading,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            GestureDetector(
                              onTap: () =>
                                  context.read<ChatsCubit>().load(),
                              child: ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (b) =>
                                    AppColors.primaryGradient
                                        .createShader(b),
                                child: Text(
                                  'Tap to retry',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is ChatsLoaded) {
                      final chats = state.filtered;
                      if (chats.isEmpty) {
                        return const EmptyChatsWidget();
                      }
                      return RefreshIndicator(
                        onRefresh: context.read<ChatsCubit>().load,
                        color: AppColors.gradientMid,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(
                            top: 4.h,
                            bottom: 20.h,
                          ),
                          itemCount: chats.length,
                          itemBuilder: (_, i) => _ChatTile(
                            chat: chats[i],
                            isDark: isDark,
                            onTap: () {
                              context
                                  .read<ChatsCubit>()
                                  .markRead(chats[i].id);
                              context.push(
                                '/chat/${chats[i].id}',
                                extra: chats[i],
                              );
                            },
                          ),
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final iconBg = isDark ? WsColors.card : Colors.white;
    final iconColor =
        isDark ? WsColors.textSecondary : AppColors.hintText;
    final shadow = isDark
        ? <BoxShadow>[]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 8,
            ),
          ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
                boxShadow: shadow,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18.r,
                color: isDark ? Colors.white : AppColors.heading,
              ),
            ),
          ),

          SizedBox(width: 12.w),

          Text(
            'Chats',
            style: GoogleFonts.poppins(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.heading,
            ),
          ),

          const Spacer(),

          // New chat button
          GestureDetector(
            onTap: () => context.push(AppRoutes.newChat),
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
                boxShadow: shadow,
              ),
              child: Icon(
                Icons.add_box_outlined,
                size: 22.r,
                color: iconColor,
              ),
            ),
          ),

          SizedBox(width: 8.w),

          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
              boxShadow: shadow,
            ),
            child: Icon(
              Icons.more_vert_rounded,
              size: 22.r,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search bar ────────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.isDark,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool isDark;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: isDark ? WsColors.card : Colors.white,
        borderRadius: BorderRadius.circular(23.r),
        border: isDark
            ? Border.all(color: WsColors.divider, width: 0.5)
            : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          SizedBox(width: 14.w),
          Icon(
            Icons.search_rounded,
            size: 20.r,
            color: isDark ? WsColors.textSecondary : AppColors.hintText,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: isDark ? Colors.white : AppColors.heading,
              ),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color:
                      isDark ? WsColors.textSecondary : AppColors.hintText,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          SizedBox(width: 14.w),
        ],
      ),
    );
  }
}

// ── Filter chips row ──────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.activeFilter,
    required this.isDark,
    required this.onTap,
  });

  final ChatsFilter activeFilter;
  final bool isDark;
  final ValueChanged<ChatsFilter> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        children: ChatsFilter.values.map((f) {
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: GestureDetector(
              onTap: () => onTap(f),
              child: _FilterChip(
                label: f.label,
                isActive: f == activeFilter,
                isDark: isDark,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.isDark,
  });

  final String label;
  final bool isActive;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (isActive) {
      return Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: const EdgeInsets.all(1.5),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0D0F1E) : Colors.white,
            borderRadius: BorderRadius.circular(18.5.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) =>
                AppColors.primaryGradient.createShader(bounds),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? WsColors.card : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isDark ? WsColors.divider : AppColors.border,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
          color: isDark ? WsColors.textSecondary : AppColors.bodyText,
        ),
      ),
    );
  }
}

// ── Chat tile ─────────────────────────────────────────────────────────────────

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.chat,
    required this.isDark,
    required this.onTap,
  });

  final ChatModel chat;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isDark ? WsColors.card : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: isDark
              ? Border.all(color: WsColors.divider, width: 0.5)
              : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Avatar with Hero transition to conversation header
            Hero(
              tag: 'chat_avatar_${chat.id}',
              child: ChatAvatar(
                url: chat.participantAvatarUrl,
                name: chat.participantName,
                isOnline: chat.isOnline,
                size: 52.r,
              ),
            ),

            SizedBox(width: 12.w),

            // Name, preview, timestamp, badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.participantName,
                          style: GoogleFonts.poppins(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? Colors.white : AppColors.heading,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        chat.lastMessageDisplay,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: isDark
                              ? WsColors.textSecondary
                              : AppColors.hintText,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 5.h),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.lastMessage,
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: isDark
                                ? WsColors.textSecondary
                                : AppColors.hintText,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (chat.unreadCount > 0) ...[
                        SizedBox(width: 8.w),
                        Container(
                          constraints: BoxConstraints(
                            minWidth: 20.r,
                            minHeight: 20.r,
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                          ),
                          padding: EdgeInsets.all(3.r),
                          child: Center(
                            child: Text(
                              '${chat.unreadCount}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

