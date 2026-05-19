import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';
import '../../data/mock/mock_chats_data.dart';
import '../widgets/chat_avatar.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  late final TextEditingController _searchController;
  String _query = '';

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

  List<ContactEntry> get _filtered {
    final q = _query.toLowerCase();
    if (q.isEmpty) return MockChatsData.contacts;
    return MockChatsData.contacts
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();
  }

  /// Group contacts by first letter of name.
  Map<String, List<ContactEntry>> get _grouped {
    final map = <String, List<ContactEntry>>{};
    for (final c in _filtered) {
      final letter = c.name[0].toUpperCase();
      (map[letter] ??= []).add(c);
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  void _openConversation(ContactEntry contact) {
    // Find the existing chat for this participant in the mock database.
    String? chatId;
    try {
      chatId = MockChatsData.chats
          .firstWhere((c) => c.participantId == contact.id)
          .id;
    } catch (_) {}

    if (chatId != null) {
      // pushReplacement keeps the navigation stack clean — no pop+push race.
      context.pushReplacement('/chat/$chatId');
    } else {
      // No existing chat — in production this would create one.
      context.pop();
    }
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
              _NewChatHeader(isDark: isDark),

              SizedBox(height: 16.h),

              // ── Search ───────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _SearchBar(
                  controller: _searchController,
                  isDark: isDark,
                  onChanged: (q) => setState(() => _query = q),
                ),
              ),

              SizedBox(height: 12.h),

              // ── Alphabetical contact list ─────────────────────────────
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(bottom: 20.h),
                  itemCount: _grouped.length,
                  itemBuilder: (_, sectionIndex) {
                    final letter = _grouped.keys.elementAt(sectionIndex);
                    final group = _grouped[letter]!;

                    return _ContactSection(
                      letter: letter,
                      contacts: group,
                      isDark: isDark,
                      onTap: _openConversation,
                    );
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

// ── New Chat Header ───────────────────────────────────────────────────────────

class _NewChatHeader extends StatelessWidget {
  const _NewChatHeader({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final iconBg = isDark ? WsColors.card : Colors.white;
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
            'New Chat',
            style: GoogleFonts.poppins(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.heading,
            ),
          ),
          const Spacer(),
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
              boxShadow: shadow,
            ),
            child: Center(
              child: Text(
                '≡A',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? WsColors.textSecondary
                      : AppColors.hintText,
                ),
              ),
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
                  color: isDark
                      ? WsColors.textSecondary
                      : AppColors.hintText,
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

// ── Contact section (letter + group of tiles) ─────────────────────────────────

class _ContactSection extends StatelessWidget {
  const _ContactSection({
    required this.letter,
    required this.contacts,
    required this.isDark,
    required this.onTap,
  });

  final String letter;
  final List<ContactEntry> contacts;
  final bool isDark;
  final ValueChanged<ContactEntry> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Letter label
          SizedBox(
            width: 28.w,
            child: Padding(
              padding: EdgeInsets.only(top: 18.h),
              child: Text(
                letter,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.heading,
                ),
              ),
            ),
          ),

          SizedBox(width: 4.w),

          // Contact tiles
          Expanded(
            child: Column(
              children: contacts
                  .map((c) => _ContactTile(
                        contact: c,
                        isDark: isDark,
                        onTap: () => onTap(c),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Contact tile ──────────────────────────────────────────────────────────────

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.contact,
    required this.isDark,
    required this.onTap,
  });

  final ContactEntry contact;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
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
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            ChatAvatar(
              url: contact.avatarUrl,
              name: contact.name,
              isOnline: contact.isOnline,
              size: 48.r,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color:
                          isDark ? Colors.white : AppColors.heading,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    contact.lastSeen,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: isDark
                          ? WsColors.textSecondary
                          : AppColors.hintText,
                    ),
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
