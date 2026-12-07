import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../models/chat_message_model.dart';
import '../../shared/widgets/notice_banner.dart';
import '../../state/assessment_session.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  int _lastCount = 0;
  bool _lastSending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AssessmentSession s) {
    final text = _ctrl.text.trim();
    if (text.isEmpty || s.chatSending) return;
    _ctrl.clear();
    s.sendChat(text);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AssessmentSession>();
    if (s.messages.length != _lastCount || s.chatSending != _lastSending) {
      _lastCount = s.messages.length;
      _lastSending = s.chatSending;
      _scrollToEnd();
    }
    final canRetry = s.messages.isNotEmpty && s.messages.last.isError;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MindUp AI'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                children: [
                  _IntroCard(onNew: () => AppNav.startNewAssessment(context)),
                  const SizedBox(height: 12),
                  for (var i = 0; i < s.messages.length; i++)
                    _Bubble(
                      message: s.messages[i],
                      onRetry: (canRetry && i == s.messages.length - 1)
                          ? s.retryChat
                          : null,
                    ),
                  if (s.chatSending) const _TypingBubble(),
                ],
              ),
            ),
            _InputBar(
              controller: _ctrl,
              sending: s.chatSending,
              onSend: () => _send(s),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.onNew});
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text('Ask about your results',
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'MindUp AI can explain your results and suggest healthy habits using '
            'your answers and game scores. It cannot diagnose medical or '
            'psychological conditions.',
            style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12.5,
                height: 1.5),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: onNew,
            style: TextButton.styleFrom(
                foregroundColor: Colors.white, padding: EdgeInsets.zero),
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Start New Assessment'),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.onRetry});
  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final maxW = MediaQuery.of(context).size.width * 0.8;
    final Color bg;
    final Color fg;
    if (isUser) {
      bg = AppColors.primary;
      fg = Colors.white;
    } else if (message.isError) {
      bg = AppColors.white;
      fg = AppColors.error;
    } else {
      bg = AppColors.white;
      fg = AppColors.text;
    }
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        constraints: BoxConstraints(maxWidth: maxW),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: message.isError ? AppColors.error : AppColors.lightLavender),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isMock) ...[
              const Pill('MOCK – not an AI reply', filled: true),
              const SizedBox(height: 6),
            ],
            if (message.isError)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wifi_off_rounded,
                      size: 16, color: AppColors.error),
                  const SizedBox(width: 6),
                  Text('Message failed',
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error)),
                ]),
              ),
            Text(message.text,
                style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: fg)),
            if (onRetry != null)
              TextButton.icon(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 32)),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.lightLavender),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lavender.withValues(
                        alpha: 0.35 +
                            0.65 *
                                (((_c.value * 3) - i).clamp(0.0, 1.0) >= 0.5
                                    ? 1.0
                                    : 0.0)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar(
      {required this.controller, required this.sending, required this.onSend});
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: const InputDecoration(
                  hintText: 'Type your message…',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: sending ? AppColors.lightLavender : AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: sending ? null : onSend,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
