import 'package:flutter/material.dart';

class NumberBox extends StatelessWidget {
  const NumberBox({
    super.key,
    required this.label,
    required this.value,
    required this.size,
    this.color,
  });

  final String label;
  final String value;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color ?? theme.colorScheme.surfaceContainerHighest,
            border: Border.all(color: theme.colorScheme.outline, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
