import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/content_card/metric_tiles.dart';

/// Сводные числа профиля высоким шрифтом: четыре плитки. Число ответов
/// «всего» стоит в карточке «Статистика».
class ProfileMetricsCard extends StatelessWidget {
  final ProfileSummaryEntity summary;

  const ProfileMetricsCard({required this.summary, super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ContentCard(
      type: ContentCardType.large,
      padding: const EdgeInsets.all(MetricTiles.gap),
      child: MetricTiles(
        tiles: [
          MetricTileData(
            label: l10n.profileMetricCards,
            value: summary.totalCards,
          ),
          MetricTileData(
            label: l10n.profileMetricWeak,
            value: summary.weakCardsCount,
          ),
          MetricTileData(
            label: l10n.profileMetricActiveDays,
            value: summary.activeDaysCount,
          ),
          MetricTileData(
            label: l10n.profileMetricAvgPerDay,
            text: NumberFormat(
              '0.0',
              l10n.localeName,
            ).format(summary.avgAnswersPerDay),
          ),
        ],
      ),
    );
  }
}
