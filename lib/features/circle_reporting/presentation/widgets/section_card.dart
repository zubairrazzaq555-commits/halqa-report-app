import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// A white card wrapper for form sections with a green-accented title.
///
/// Provides consistent padding, border, and heading style across
/// all report form sections.
class SectionCard extends StatelessWidget {
  /// Section title displayed at the top of the card.
  final String title;

  /// Optional icon displayed before the title.
  final IconData? icon;

  /// Child widget(s) rendered inside the card body.
  final Widget child;

  const SectionCard({
    super.key,
    required this.title,
    this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Green top accent bar ──────────────────────
          Container(
            width: double.infinity,
            height: 3,
            color: AppColors.primary,
          ),

          // ── Title row ────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(indent: 20, endIndent: 20, height: 20),

          // ── Content ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: child,
          ),
        ],
      ),
    );
  }
}
