import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

/// Describes a single numeric field within a [NumericInputRow].
class NumericField {
  /// Display label shown above the input (e.g., "Total", "Increase").
  final String label;

  /// Current value to display in the field.
  final int value;

  /// Called when the user changes the value.
  final ValueChanged<int> onChanged;

  const NumericField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
}

/// A horizontal row showing a category title and multiple compact
/// numeric inputs side by side.
///
/// Adapts to narrow screens by letting fields wrap if needed.
///
/// Example usage:
/// ```dart
/// NumericInputRow(
///   title: 'Ruqafa',
///   fields: [
///     NumericField(label: 'Total', value: 0, onChanged: (v) {}),
///     NumericField(label: 'Increase', value: 0, onChanged: (v) {}),
///     NumericField(label: 'Decrease', value: 0, onChanged: (v) {}),
///   ],
/// )
/// ```
class NumericInputRow extends StatelessWidget {
  /// Category title displayed as a row header.
  final String title;

  /// The numeric fields to render horizontally.
  final List<NumericField> fields;

  const NumericInputRow({
    super.key,
    required this.title,
    required this.fields,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Row title ────────────────────────────────
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 10),

          // ── Fields row ───────────────────────────────
          Row(
            children: [
              for (int i = 0; i < fields.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: _NumericFieldWidget(field: fields[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Internal widget for a single compact numeric input.
class _NumericFieldWidget extends StatefulWidget {
  final NumericField field;

  const _NumericFieldWidget({required this.field});

  @override
  State<_NumericFieldWidget> createState() => _NumericFieldWidgetState();
}

class _NumericFieldWidgetState extends State<_NumericFieldWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.field.value == 0 ? '' : widget.field.value.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant _NumericFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update if the value changed externally (e.g., reset)
    // and differs from what the user typed.
    final currentText = _controller.text;
    final newValueStr =
        widget.field.value == 0 ? '' : widget.field.value.toString();
    if (currentText != newValueStr) {
      // Check if the parsed int of current text matches — if so, no update
      final currentInt = int.tryParse(currentText) ?? 0;
      if (currentInt != widget.field.value) {
        _controller.text = newValueStr;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: newValueStr.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.field.label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 46,
          child: TextFormField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 10,
              ),
              hintText: '0',
              hintStyle: TextStyle(
                color: AppColors.disabled,
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.outline,
                  width: 0.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
            onChanged: (text) {
              final parsed = int.tryParse(text) ?? 0;
              widget.field.onChanged(parsed);
            },
          ),
        ),
      ],
    );
  }
}
