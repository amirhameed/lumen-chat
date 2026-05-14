import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  final bool hasApiKey;
  final ValueChanged<String> onSuggestion;
  final VoidCallback onConfigure;

  const EmptyState({
    super.key,
    required this.hasApiKey,
    required this.onSuggestion,
    required this.onConfigure,
  });

  static const _suggestions = [
    'Explain Flutter\'s widget tree like I\'m a junior dev',
    'Write a Riverpod provider for paginated API calls',
    'Compare BLoC vs Riverpod for a 10-engineer team',
    'Debug: my ListView rebuilds on every state change',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.accentGlow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Talk to Gemini',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                hasApiKey
                    ? 'Ask anything. Responses stream in real time.'
                    : 'Add your free Gemini API key to get started.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              if (!hasApiKey)
                ElevatedButton.icon(
                  onPressed: onConfigure,
                  icon: const Icon(Icons.key_rounded, size: 16),
                  label: const Text('Configure API key'),
                )
              else
                Column(
                  children: [
                    Text(
                      'TRY ASKING',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        letterSpacing: 1.5,
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ..._suggestions.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SuggestionChip(text: s, onTap: () => onSuggestion(s)),
                        )),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _SuggestionChip({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.arrow_right_alt_rounded,
                size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
