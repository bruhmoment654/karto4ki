import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/sync/domain/bloc/sync_bloc.dart';
import 'package:quizzerg/feature/sync/presentation/sync_status_visual.dart';
import 'package:quizzerg/feature/sync/presentation/widget/sync_status_glyph.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';

/// Компактный индикатор синхронизации для шапки главной.
///
/// У гостя возвращает пустоту, поэтому шапку менять не нужно — виджет просто
/// вставляется в готовый слот `action`.
class SyncStatusBadge extends StatelessWidget {
  final StateStreamable<SyncState> syncState;

  /// Тап по индикатору — открытие диалога остаётся снаружи.
  final VoidCallback onTap;

  const SyncStatusBadge({
    required this.syncState,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return StateStreamableBuilder<SyncState>(
      bloc: syncState,
      builder: (context, state) {
        if (!state.status.isVisible) return const SizedBox.shrink();

        return SyncStatusBadgeView(state: state, onTap: onTap);
      },
    );
  }
}

/// Иконка-кнопка ступени S на тональной подложке с точкой-attention.
/// Про блок не знает.
class SyncStatusBadgeView extends StatelessWidget {
  static const _dotSize = 8.0;

  /// Вынос точки за рамку иконки 24 — к краю подложки 40.
  static const _dotShift = 6.0;

  final SyncState state;
  final VoidCallback onTap;

  /// «Сейчас» для подписи времени. Задаётся в тестах.
  final DateTime? now;

  const SyncStatusBadgeView({
    required this.state,
    required this.onTap,
    this.now,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visual = syncStatusVisual(
      status: state.status,
      colorScheme: colorScheme,
      appColors: AppColors.of(context),
      l10n: context.l10n,
      now: now ?? DateTime.now().toUtc(),
      lastSyncedSource: state.lastSyncedSource,
    );

    // Размеры не задаём: дефолт `IconButton` — ступень S (40 / 24, нажатие
    // 48), как у соседних кнопок шапки.
    return AppContainerIconButton(
      onPressed: onTap,
      tooltip: visual.title,
      style: IconButton.styleFrom(
        backgroundColor: SyncStatusGlyph.toneOf(visual, colorScheme),
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          SyncStatusGlyphIcon(visual: visual),
          if (visual.needsAttention)
            // Точка сидит на краю подложки: поверх глифа того же цвета она
            // сливалась бы с ним.
            Positioned(
              top: -_dotShift,
              right: -_dotShift,
              child: ShapePlate(
                kind: ShapePlateKind.circle,
                size: _dotSize,
                color: visual.color,
                child: const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}
