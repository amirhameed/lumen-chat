import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

class ChatInput extends StatefulWidget {
  final bool isGenerating;
  final bool isEnabled;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  const ChatInput({
    super.key,
    required this.isGenerating,
    required this.isEnabled,
    required this.onSend,
    required this.onStop,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.isEnabled && !widget.isGenerating,
                maxLines: 6,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: AppColors.text,
                ),
                decoration: InputDecoration(
                  hintText: widget.isEnabled
                      ? 'Message Gemini…'
                      : 'Add your API key in Settings to start',
                ),
              ),
            ),
            const SizedBox(width: 8),
            _SendButton(
              isGenerating: widget.isGenerating,
              isEnabled: widget.isEnabled,
              onSend: _submit,
              onStop: widget.onStop,
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final bool isGenerating;
  final bool isEnabled;
  final VoidCallback onSend;
  final VoidCallback onStop;

  const _SendButton({
    required this.isGenerating,
    required this.isEnabled,
    required this.onSend,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final color = isGenerating
        ? AppColors.error
        : isEnabled
            ? AppColors.accent
            : AppColors.borderHi;
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: isGenerating ? onStop : (isEnabled ? onSend : null),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            isGenerating ? Icons.stop_rounded : Icons.arrow_upward_rounded,
            size: 20,
            color: AppColors.bg,
          ),
        ),
      ),
    );
  }
}
