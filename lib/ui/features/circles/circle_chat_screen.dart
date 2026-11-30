import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../domain/models/circle_thread.dart';
import '../../core/widgets/veil_widgets.dart';
import 'circles_view_model.dart';

/// Interactive Whisper Room where masked messages stay veiled until tapped.
class CircleChatScreen extends StatefulWidget {
  const CircleChatScreen({
    super.key,
    required this.viewModel,
    required this.circleId,
  });

  final CirclesViewModel viewModel;
  final String circleId;

  @override
  State<CircleChatScreen> createState() => _CircleChatScreenState();
}

class _CircleChatScreenState extends State<CircleChatScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  bool _sendAsMasked = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    await widget.viewModel.sendWhisper(
      circleId: widget.circleId,
      text: text,
      isMasked: _sendAsMasked,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (BuildContext context, _) {
        final circle = widget.viewModel.circleById(widget.circleId);
        if (circle == null) {
          return const Scaffold(
            body: Center(child: Text('Circle not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: <Widget>[
                Text(circle.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        circle.name,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${circle.memberCount} members • ${circle.vibeTag}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: StreakPill(days: circle.streakDays, compact: true),
                ),
              ],
            ),
          ),
          body: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.bgCardStroke),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.cyanGlow,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Masked Whispers stay hidden until you tap them.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  itemCount: circle.messages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final msg = circle.messages[index];
                    return _WhisperBubble(
                      message: msg,
                      onRevealTap: () => widget.viewModel.revealWhisper(
                        circle.id,
                        msg.id,
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.bgSurface,
                    border: Border(
                      top: BorderSide(color: AppColors.bgCardStroke),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () =>
                            setState(() => _sendAsMasked = !_sendAsMasked),
                        tooltip: _sendAsMasked
                            ? 'Masked Whisper ON'
                            : 'Normal Message',
                        style: IconButton.styleFrom(
                          backgroundColor: _sendAsMasked
                              ? AppColors.neonCoral.withValues(alpha: 0.25)
                              : AppColors.bgElevated,
                        ),
                        icon: Icon(
                          _sendAsMasked
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: _sendAsMasked
                              ? AppColors.neonCoral
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: InputDecoration(
                            hintText: _sendAsMasked
                                ? 'Send a masked secret whisper...'
                                : 'Message ${circle.name}...',
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WhisperBubble extends StatelessWidget {
  const _WhisperBubble({
    required this.message,
    required this.onRevealTap,
  });

  final WhisperMessage message;
  final VoidCallback onRevealTap;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: message.shouldObscure ? onRevealTap : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          constraints: const BoxConstraints(maxWidth: 290),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            gradient: isMine && !message.shouldObscure
                ? AppColors.brandGradient
                : null,
            color: message.shouldObscure
                ? AppColors.bgElevated
                : (isMine ? null : AppColors.bgSurface),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: message.shouldObscure
                  ? AppColors.neonCoral.withValues(alpha: 0.65)
                  : AppColors.bgCardStroke,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!isMine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${message.senderEmoji} ${message.senderName}',
                    style: const TextStyle(
                      color: AppColors.cyanGlow,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (message.shouldObscure)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.visibility_off_rounded,
                      size: 16,
                      color: AppColors.neonCoral,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Masked Whisper — Tap to Reveal 🤫',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              const SizedBox(height: 5),
              Text(
                TimeFormatter.timeAgo(message.createdAt),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
