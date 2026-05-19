import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../workshots/presentation/ws_colors.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';
import '../cubit/conversation_cubit.dart';
import '../cubit/conversation_state.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/voice_message_bubble.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.chatId});
  final String chatId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final ScrollController _scrollController;
  late final TextEditingController _textController;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _textController = TextEditingController();
    _textController.addListener(_onTextChanged);
    // Scroll to bottom on initial load.
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final has = _textController.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
  }

  void _scrollToBottom({bool animated = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (animated) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent,
        );
      }
    });
  }

  void _send() {
    if (!_hasText) return;
    final text = _textController.text;
    _textController.clear();
    context.read<ConversationCubit>().sendMessage(text);
    _scrollToBottom(animated: true);
  }

  void _sendVoice() {
    context.read<ConversationCubit>().sendVoice();
    _scrollToBottom(animated: true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0D0F1E) : const Color(0xFFF0EEF8);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: bg,
        resizeToAvoidBottomInset: true,
        body: BlocConsumer<ConversationCubit, ConversationState>(
          listenWhen: (prev, next) =>
              prev is ConversationLoaded && next is ConversationLoaded
                  ? prev.messages.length != next.messages.length
                  : false,
          listener: (_, state) {
            if (state is ConversationLoaded) {
              _scrollToBottom(animated: true);
            }
          },
          builder: (context, state) {
            if (state is ConversationInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            final chat = state is ConversationLoaded
                ? state.chat
                : (state as ConversationLoading).chat;
            final messages =
                state is ConversationLoaded ? state.messages : <MessageModel>[];

            return Column(
              children: [
                // ── Header ──────────────────────────────────────────────
                _ConvHeader(chat: chat, isDark: isDark),

                // ── Messages ─────────────────────────────────────────────
                Expanded(
                  child: messages.isEmpty
                      ? const Center(child: SizedBox.shrink())
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          itemCount: messages.length,
                          itemBuilder: (_, i) {
                            final msg = messages[i];
                            return Column(
                              children: [
                                if (msg.dateSeparator != null)
                                  _DateSeparator(
                                    label: msg.dateSeparator!,
                                    isDark: isDark,
                                  ),
                                if (msg.isVoice)
                                  VoiceMessageBubble(
                                    isMine: msg.isMine,
                                    durationDisplay:
                                        msg.voiceDurationDisplay ?? '0:00',
                                    timeDisplay: msg.timeDisplay,
                                  )
                                else if (msg.isMine)
                                  _MyBubble(msg: msg)
                                else
                                  _TheirBubble(msg: msg, isDark: isDark),
                              ],
                            );
                          },
                        ),
                ),

                // ── Input bar ────────────────────────────────────────────
                _InputBar(
                  controller: _textController,
                  hasText: _hasText,
                  isDark: isDark,
                  onSend: _send,
                  onMic: _sendVoice,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Conversation header ───────────────────────────────────────────────────────

class _ConvHeader extends StatelessWidget {
  const _ConvHeader({required this.chat, required this.isDark});

  final ChatModel chat;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF12141F) : Colors.white;

    return Container(
      color: bg,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => context.pop(),
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20.r,
                    color: isDark ? Colors.white : AppColors.heading,
                  ),
                ),
              ),

              SizedBox(width: 4.w),

              // Avatar (Hero matches the chat list tile)
              Hero(
                tag: 'chat_avatar_${chat.id}',
                child: ChatAvatar(
                  url: chat.participantAvatarUrl,
                  name: chat.participantName,
                  isOnline: chat.isOnline,
                  size: 42.r,
                ),
              ),

              SizedBox(width: 10.w),

              // Name + status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      chat.participantName,
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.heading,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (chat.isOnline)
                      Row(
                        children: [
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: WsColors.openToWork,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Active',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: WsColors.openToWork,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              // Call icon
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.phone_outlined,
                  size: 22.r,
                  color: isDark
                      ? WsColors.textSecondary
                      : AppColors.hintText,
                ),
              ),

              // More icon
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 22.r,
                  color: isDark
                      ? WsColors.textSecondary
                      : AppColors.hintText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Date separator ────────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.label, required this.isDark});
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isDark ? WsColors.card : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                  ),
                ],
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: isDark ? WsColors.textSecondary : AppColors.hintText,
          ),
        ),
      ),
    );
  }
}

// ── My message bubble (outgoing, gradient) ────────────────────────────────────

class _MyBubble extends StatelessWidget {
  const _MyBubble({required this.msg});
  final MessageModel msg;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(left: 60.w, bottom: 6.h),
        child: Container(
          constraints: BoxConstraints(maxWidth: 0.72.sw),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(4.r),
              bottomLeft: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                msg.text ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                msg.timeDisplay,
                style: GoogleFonts.poppins(
                  fontSize: 10.sp,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Their message bubble (incoming) ──────────────────────────────────────────

class _TheirBubble extends StatelessWidget {
  const _TheirBubble({required this.msg, required this.isDark});
  final MessageModel msg;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(right: 60.w, bottom: 6.h),
        child: Container(
          constraints: BoxConstraints(maxWidth: 0.72.sw),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2140) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(18.r),
              bottomRight: Radius.circular(18.r),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                msg.text ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: isDark ? Colors.white : AppColors.heading,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                msg.timeDisplay,
                style: GoogleFonts.poppins(
                  fontSize: 10.sp,
                  color:
                      isDark ? WsColors.textSecondary : AppColors.hintText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.hasText,
    required this.isDark,
    required this.onSend,
    required this.onMic,
  });

  final TextEditingController controller;
  final bool hasText;
  final bool isDark;
  final VoidCallback onSend;
  final VoidCallback onMic;

  @override
  Widget build(BuildContext context) {
    final barBg = isDark ? const Color(0xFF12141F) : Colors.white;
    final fieldBg = isDark ? WsColors.card : AppColors.background;
    final iconColor =
        isDark ? WsColors.textSecondary : AppColors.hintText;

    return Container(
      color: barBg,
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 8.h,
        bottom: MediaQuery.paddingOf(context).bottom + 8.h,
      ),
      child: Row(
        children: [
          // Attachment
          Icon(Icons.attach_file_rounded, size: 22.r, color: iconColor),

          SizedBox(width: 8.w),

          // Text field
          Expanded(
            child: Container(
              constraints: BoxConstraints(minHeight: 42.h),
              decoration: BoxDecoration(
                color: fieldBg,
                borderRadius: BorderRadius.circular(21.r),
              ),
              padding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: isDark ? Colors.white : AppColors.heading,
                ),
                decoration: InputDecoration(
                  hintText: 'Write your message',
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
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 10.h),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // Camera
          Icon(Icons.camera_alt_outlined, size: 22.r, color: iconColor),

          SizedBox(width: 8.w),

          // Send / Mic
          GestureDetector(
            onTap: hasText ? onSend : onMic,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) =>
                  AppColors.primaryGradient.createShader(bounds),
              child: Icon(
                hasText ? Icons.send_rounded : Icons.mic_outlined,
                size: 24.r,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
