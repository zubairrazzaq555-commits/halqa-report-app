import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// A labeled multiline text field for comment/description inputs.
///
/// Displays a label above a resizable text area with consistent
/// styling matching the app theme.
class LabeledTextField extends StatelessWidget {
  /// Label displayed above the text field.
  final String label;

  /// Hint text shown when the field is empty.
  final String hintText;

  /// Current value of the text field.
  final String value;

  /// Called when the user changes the text.
  final ValueChanged<String> onChanged;

  /// Minimum number of lines for the text area.
  final int minLines;

  /// Maximum number of lines before scrolling.
  final int maxLines;

  const LabeledTextField({
    super.key,
    required this.label,
    this.hintText = '',
    required this.value,
    required this.onChanged,
    this.minLines = 3,
    this.maxLines = 6,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: value.isEmpty ? null : value,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            minLines: minLines,
            maxLines: maxLines,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              alignLabelWithHint: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
