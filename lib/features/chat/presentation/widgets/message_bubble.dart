import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/message.dart';

/// Renders a single message. Assistant gets Markdown rendering with code
/// blocks; user messages are plain text in a subtly cyan-bordered card.
class MessageBubble extends StatelessWidget {
  final Message message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width > 720
                ? 640
                : MediaQuery.of(context).size.width * 0.88),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: isUser ? AppColors.userBubble : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUser
                ? AppColors.userBubbleBorder.withOpacity(0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _RoleLabel(isUser: isUser, isStreaming: message.isStreaming),
            const SizedBox(height: 8),
            if (message.hasError)
              _ErrorBlock(message: message.error!)
            else if (isUser)
              SelectableText(
                message.content,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: AppColors.text,
                  height: 1.55,
                ),
              )
            else
              _AssistantBody(message: message),
          ],
        ),
      ),
    );
  }
}

class _RoleLabel extends StatelessWidget {
  final bool isUser;
  final bool isStreaming;
  const _RoleLabel({required this.isUser, required this.isStreaming});

  @override
  Widget build(BuildContext context) {
    final label = isUser ? 'YOU' : 'GEMINI';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isStreaming) ...[
          const _PulsingDot(),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10,
            letterSpacing: 1.5,
            color: isUser ? AppColors.accent : AppColors.textTertiary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _AssistantBody extends StatelessWidget {
  final Message message;
  const _AssistantBody({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.content.isEmpty && message.isStreaming) {
      return Text(
        'thinking…',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.textTertiary,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return MarkdownBody(
      data: message.content,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          color: AppColors.text,
          height: 1.6,
        ),
        h1: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        h2: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        h3: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        strong: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        em: GoogleFonts.plusJakartaSans(
          fontStyle: FontStyle.italic,
          color: AppColors.text,
        ),
        code: GoogleFonts.jetBrainsMono(
          fontSize: 13,
          color: AppColors.accent,
          backgroundColor: AppColors.surfaceHi,
        ),
        codeblockDecoration: BoxDecoration(
          color: AppColors.surfaceHi,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        codeblockPadding: const EdgeInsets.all(14),
        blockquote: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: AppColors.accent.withOpacity(0.5), width: 3),
          ),
        ),
        a: GoogleFonts.plusJakartaSans(
          color: AppColors.accent,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

class _ErrorBlock extends StatelessWidget {
  final String message;
  const _ErrorBlock({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 16, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.error,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
