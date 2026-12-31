import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/expandable/expandable_section.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Раскрывающийся блок с заголовком-строкой: [ExpandableSection] с готовой
/// шапкой — необязательная плашка слева и заголовок.
class AppDropdown extends StatelessWidget {
  static const _horizontalPadding = 16.0;

  const AppDropdown({
    required this.title,
    required this.child,
    this.leading,
    super.key,
  });

  final String title;
  final Widget child;

  /// Необязательный виджет слева от заголовка (например, плашка-иконка).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final leading = this.leading;

    return ExpandableSection(
      headerPadding: const EdgeInsets.symmetric(
        horizontal: _horizontalPadding,
        vertical: 4,
      ),
      header: Row(
        children: [
          if (leading != null) ...[leading, const Width(14)],
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: child,
      ),
    );
  }
}
