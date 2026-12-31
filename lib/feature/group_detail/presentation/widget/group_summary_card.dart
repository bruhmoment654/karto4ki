import 'package:flutter/material.dart';

import 'package:quizzerg/feature/question_stats/domain/entity/study_progress_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/content_card/metric_tiles.dart';

/// Сводка группы: вопросы по состояниям плитками, как метрики в профиле.
///
/// Общая точность группы стоит в шапке экрана. Иконок у плиток нет:
/// метрику называет подпись, а четыре мелкие иконки рядом с высокими
/// цифрами только спорили бы с ними.
class GroupSummaryCard extends StatelessWidget {
  final StudyProgressEntity progress;

  const GroupSummaryCard({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ContentCard(
      type: ContentCardType.large,
      padding: const EdgeInsets.all(MetricTiles.gap),
      child: MetricTiles(
        tiles: [
          MetricTileData(
            label: l10n.groupDetailMastered,
            value: progress.masteredCount,
          ),
          MetricTileData(
            label: l10n.groupDetailLearning,
            value: progress.learningCount,
          ),
          MetricTileData(
            label: l10n.groupDetailWeak,
            value: progress.weakCount,
          ),
          MetricTileData(label: l10n.groupDetailNew, value: progress.newCount),
        ],
      ),
    );
  }
}
