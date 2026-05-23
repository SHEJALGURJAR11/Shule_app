import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../model/message_model.dart';
import '../utils/date_formatter.dart';
import 'sender_avatar.dart';

/// Chat message row matching Figma: actions + bubble in one row, meta below.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.onDelete,
    this.onReply,
  });

  final MessageModel message;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;

  void _showMenu(BuildContext context, Offset position) {
    final items = <PopupMenuEntry<String>>[];
    if (onReply != null) {
      items.add(const PopupMenuItem(value: 'reply', child: Text('Reply')));
    }
    if (onDelete != null) {
      items.add(
        const PopupMenuItem(
          value: 'delete',
          child: Text('Delete', style: TextStyle(color: Colors.red)),
        ),
      );
    }
    if (items.isEmpty) return;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy - 48,
        position.dx + 1,
        position.dy,
      ),
      items: items,
    ).then((value) {
      switch (value) {
        case 'reply':
          onReply?.call();
        case 'delete':
          onDelete?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (message.isSystem) return _SystemBubble(content: message.content);

    final text = message.content.trim();
    if (text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: message.isMine
          ? _OutgoingBubble(
              message: message,
              text: text,
              onMenu: (pos) => _showMenu(context, pos),
            )
          : _IncomingBubble(
              message: message,
              text: text,
              onMenu: (pos) => _showMenu(context, pos),
            ),
    );
  }
}

/// Sender: [emoji][⋮] then bubble — width hugs text (no stretch).
class _OutgoingBubble extends StatelessWidget {
  const _OutgoingBubble({
    required this.message,
    required this.text,
    required this.onMenu,
  });

  final MessageModel message;
  final String text;
  final ValueChanged<Offset> onMenu;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.72;
    final reply = message.replyToContent?.trim();

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (reply != null && reply.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _ReplyPreview(content: reply),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _MessageActionsRow(onMenu: onMenu),
                const SizedBox(width: 6),
                _BubbleWithMeta(
                  text: text,
                  backgroundColor: AppColors.outgoingBubble,
                  textColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: Border.all(color: AppColors.border, width: 0.5),
                  meta: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MetaTime(createdAt: message.createdAt),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            message.isOptimistic
                                ? Icons.schedule
                                : Icons.done,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'You',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Receiver: avatar + bubble + [emoji][⋮] — width hugs text.
class _IncomingBubble extends StatelessWidget {
  const _IncomingBubble({
    required this.message,
    required this.text,
    required this.onMenu,
  });

  final MessageModel message;
  final String text;
  final ValueChanged<Offset> onMenu;

  @override
  Widget build(BuildContext context) {
    final senderName = message.sender?.name ?? 'Unknown';
    final maxWidth = MediaQuery.sizeOf(context).width * 0.65;
    final reply = message.replyToContent?.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        SenderAvatar(
          name: senderName,
          imageUrl: message.sender?.avatarUrl,
          radius: 18,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reply != null && reply.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _ReplyPreview(content: reply),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _BubbleWithMeta(
                        text: text,
                        backgroundColor: AppColors.primaryDark,
                        textColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        meta: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                senderName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _MetaTime(createdAt: message.createdAt),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      _MessageActionsRow(onMenu: onMenu),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bubble + metadata; width follows message text (IntrinsicWidth).
class _BubbleWithMeta extends StatelessWidget {
  const _BubbleWithMeta({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    required this.padding,
    required this.meta,
    this.border,
  });

  final String text;
  final Color backgroundColor;
  final Color textColor;
  final EdgeInsets padding;
  final Widget meta;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: border,
            ),
            child: Text(
              text,
              style: TextStyle(fontSize: 14, height: 1.35, color: textColor),
            ),
          ),
          const SizedBox(height: 4),
          meta,
        ],
      ),
    );
  }
}

class _MessageActionsRow extends StatelessWidget {
  const _MessageActionsRow({required this.onMenu});

  final ValueChanged<Offset> onMenu;

  void _openMenu(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    onMenu(box?.localToGlobal(Offset.zero) ?? Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Builder(
          builder: (ctx) => _ActionIcon(
            icon: Icons.sentiment_satisfied_alt_outlined,
            onTap: () => _openMenu(ctx),
          ),
        ),
        Builder(
          builder: (ctx) => _ActionIcon(
            icon: Icons.more_vert,
            onTap: () => _openMenu(ctx),
          ),
        ),
      ],
    );
  }
}

class _MetaTime extends StatelessWidget {
  const _MetaTime({required this.createdAt});

  final DateTime? createdAt;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.schedule, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 3),
        Text(
          DateFormatter.formatMessageTime(createdAt),
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _SystemBubble extends StatelessWidget {
  const _SystemBubble({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.systemBubble,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          content,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

/// Compact reply strip — only when reply text exists; does not stretch full width.
class _ReplyPreview extends StatelessWidget {
  const _ReplyPreview({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(6),
        border: const Border(
          left: BorderSide(color: AppColors.primaryDark, width: 3),
        ),
      ),
      child: Text(
        content,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
