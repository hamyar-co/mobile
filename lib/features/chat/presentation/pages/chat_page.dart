import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/hamyar_app_bar.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/strings.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/chat_model.dart';
import '../providers/chat_provider.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String chatId;

  const ChatPage({super.key, required this.chatId});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _isSending = false;
  bool _showEmoji = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    _messageController.clear();
    try {
      await ref
          .read(chatMessagesProvider(widget.chatId).notifier)
          .sendMessage(widget.chatId, text);
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در ارسال پیام: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider(widget.chatId));
    final chatsAsync = ref.watch(chatListProvider);
    final chat = chatsAsync.valueOrNull
        ?.where((c) => c.id == widget.chatId)
        .firstOrNull;
    final auth = ref.watch(authNotifierProvider).valueOrNull;
    final currentUserId = auth is AuthStateAuthenticated
        ? auth.user?.id
        : null;

    ref.listen(chatMessagesProvider(widget.chatId), (prev, next) {
      if (next.hasValue) _scrollToBottom();
    });

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: HamyarAppBar(
          title: chat?.otherUserName ?? AppStrings.chats,
          subtitle: AppStrings.online,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 22),
            onPressed: () => context.pop(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.videocam_rounded),
              onPressed: () {},
              color: AppColors.navy,
            ),
            IconButton(
              icon: const Icon(Icons.call_rounded),
              onPressed: () {},
              color: AppColors.navy,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8, start: 12),
              child: AppAvatar(
                size: 36,
                imageUrl: chat?.otherUserAvatar,
                fallbackInitials: chat?.otherUserName.isNotEmpty == true
                    ? chat!.otherUserName.substring(0, 1)
                    : '؟',
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                loading: () => const ShimmerLoading(itemHeight: 56),
                error: (e, _) => ErrorRetry(
                  onRetry: () => ref
                      .read(chatMessagesProvider(widget.chatId).notifier)
                      .refresh(),
                ),
                data: (messages) {
                  if (messages.isEmpty) {
                    return _EmptyChatView(name: chat?.otherUserName);
                  }
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    itemCount: messages.length,
                    itemBuilder: (_, i) {
                      final m = messages[i];
                      final prev = i > 0 ? messages[i - 1] : null;
                      final next = i < messages.length - 1
                          ? messages[i + 1]
                          : null;
                      final showDateDivider = prev == null ||
                          !_sameDay(
                            prev.createdAt,
                            m.createdAt,
                          );
                      return Column(
                        children: [
                          if (showDateDivider) _DateDivider(date: m.createdAt),
                          _MessageBubble(
                            message: m,
                            isMine: m.isMine || m.senderId == currentUserId,
                            isFirstInGroup: prev == null ||
                                prev.senderId != m.senderId ||
                                m.createdAt
                                        .difference(prev.createdAt)
                                        .inMinutes >
                                    1,
                            isLastInGroup: next == null ||
                                next.senderId != m.senderId ||
                                next.createdAt
                                        .difference(m.createdAt)
                                        .inMinutes >
                                    1,
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.toLocal().year == b.toLocal().year &&
        a.toLocal().month == b.toLocal().month &&
        a.toLocal().day == b.toLocal().day;
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_showEmoji)
              Container(
                height: 220,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const _EmojiGrid(),
              ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    _showEmoji
                        ? Icons.keyboard_rounded
                        : Icons.emoji_emotions_outlined,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () =>
                      setState(() => _showEmoji = !_showEmoji),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.attach_file_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {},
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _messageController,
                      focusNode: _focusNode,
                      textAlign: TextAlign.right,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: AppStrings.writeMessage,
                        border: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      style: const TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _SendButton(
                  isSending: _isSending,
                  hasText: _messageController.text.isNotEmpty,
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatefulWidget {
  final bool isSending;
  final bool hasText;
  final VoidCallback onPressed;
  const _SendButton({
    required this.isSending,
    required this.hasText,
    required this.onPressed,
  });

  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
  @override
  Widget build(BuildContext context) {
    final canSend = widget.hasText && !widget.isSending;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: canSend ? AppColors.primary : AppColors.surfaceVariant,
        shape: BoxShape.circle,
        boxShadow: canSend
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: canSend ? widget.onPressed : null,
          child: Center(
            child: widget.isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    Icons.send_rounded,
                    color: canSend ? Colors.white : AppColors.textHint,
                    size: 20,
                  ),
          ),
        ),
      ),
    );
  }
}

class _DateDivider extends StatelessWidget {
  final DateTime date;
  const _DateDivider({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _formatDate(date),
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 11,
              color: AppColors.textHint,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final dt = d.toLocal();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'امروز';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year &&
        dt.month == yesterday.month &&
        dt.day == yesterday.day) {
      return 'دیروز';
    }
    return DateFormat('EEEE d MMMM', 'fa_IR').format(dt);
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;
  final bool isFirstInGroup;
  final bool isLastInGroup;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(message.createdAt.toLocal());
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          top: isFirstInGroup ? 6 : 1,
          bottom: isLastInGroup ? 6 : 1,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: screenWidth * 0.78),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              if (message.type == MessageType.image)
                _ImageBubble(
                  isMine: isMine,
                  content: message.content,
                )
              else if (message.type == MessageType.voice)
                _VoiceBubble(
                  isMine: isMine,
                  duration: '0:${message.content}',
                )
              else
                _TextBubble(
                  content: message.content,
                  isMine: isMine,
                  isLastInGroup: isLastInGroup,
                ),
              if (isLastInGroup) ...[
                const SizedBox(height: 2),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: isMine ? 4 : 0,
                    end: isMine ? 0 : 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          timeStr,
                          style: const TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                      if (isMine) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.done_all_rounded,
                          size: 12,
                          color: AppColors.primary.withValues(alpha: 0.7),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TextBubble extends StatelessWidget {
  final String content;
  final bool isMine;
  final bool isLastInGroup;
  const _TextBubble({
    required this.content,
    required this.isMine,
    required this.isLastInGroup,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? AppColors.primary : Colors.white,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(16),
          topEnd: const Radius.circular(16),
          bottomStart: Radius.circular(isMine ? (isLastInGroup ? 16 : 4) : 16),
          bottomEnd: Radius.circular(isMine ? 16 : (isLastInGroup ? 16 : 4)),
        ),
        boxShadow: isMine
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Text(
        content,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 14,
          height: 1.5,
          color: isMine ? Colors.white : AppColors.navy,
        ),
      ),
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final bool isMine;
  final String content;
  const _ImageBubble({required this.isMine, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240, maxHeight: 240),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(16),
          topEnd: const Radius.circular(16),
          bottomStart: const Radius.circular(16),
          bottomEnd: const Radius.circular(16),
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: AppColors.primaryLight,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_rounded,
            color: AppColors.primary,
            size: 48,
          ),
        ),
      ),
    );
  }
}

class _VoiceBubble extends StatelessWidget {
  final bool isMine;
  final String duration;
  const _VoiceBubble({required this.isMine, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? AppColors.primary : Colors.white,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(16),
          topEnd: const Radius.circular(16),
          bottomStart: const Radius.circular(16),
          bottomEnd: const Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.play_arrow_rounded,
            color: isMine ? Colors.white : AppColors.primary,
          ),
          const SizedBox(width: 6),
          Container(
            width: 80,
            height: 4,
            decoration: BoxDecoration(
              color: (isMine ? Colors.white : AppColors.primary)
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              duration,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 11,
                color: isMine ? Colors.white : AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid();

  static const _emojis = [
    '😀', '😃', '😄', '😁', '😆', '😅', '😂', '🤣',
    '😊', '😇', '🙂', '🙃', '😉', '😌', '😍', '🥰',
    '😘', '😗', '😙', '😚', '😋', '😛', '😜', '🤪',
    '🤨', '🧐', '🤓', '😎', '🤩', '🥳', '😏', '😒',
    '😞', '😔', '😟', '😕', '🙁', '☹️', '😣', '😖',
    '😫', '😩', '🥺', '😢', '😭', '😤', '😠', '😡',
    '👍', '👎', '👏', '🙌', '🙏', '❤️', '🔥', '✨',
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 8,
        childAspectRatio: 1,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: _emojis.length,
      itemBuilder: (_, i) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {},
        child: Center(
          child: Text(
            _emojis[i],
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}

class _EmptyChatView extends StatelessWidget {
  final String? name;
  const _EmptyChatView({this.name});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.waving_hand_rounded,
                color: AppColors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name != null && name!.isNotEmpty
                  ? 'به ${name!} خوش آمدید!'
                  : 'گفتگوی جدید',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'اولین پیام را ارسال کنید و گفتگو را شروع کنید',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: AppColors.textHint,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
