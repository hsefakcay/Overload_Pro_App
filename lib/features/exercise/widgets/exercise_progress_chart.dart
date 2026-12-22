import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/mixins/localization_mixin.dart';
import 'package:overload_pro_app/core/utils/date_labels.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/core/widgets/set_type_chip.dart';
import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

class ExerciseProgressChart extends StatefulWidget {
  const ExerciseProgressChart({
    required this.progressData,
    required this.exerciseName,
    super.key,
  });
  final List<SetModel> progressData;
  final String exerciseName;

  @override
  State<ExerciseProgressChart> createState() => _ExerciseProgressChartState();
}

class _ExerciseProgressChartState extends State<ExerciseProgressChart>
    with LocalizationMixin {
  /// Index of the point whose details are shown; null when none is.
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.progressData.isEmpty) {
      return Center(
        child: Text(l10n.noWorkoutsDetail, style: context.bodyMedium),
      );
    }

    // Sort data by date
    final sortedData = List<SetModel>.from(widget.progressData)
      ..sort(
        (a, b) =>
            a.completedAt?.compareTo(b.completedAt ?? DateTime.now()) ?? 0,
      );

    final highest = heaviestSet(sortedData);
    final lowest = lightestSet(sortedData);
    final maxY = highest.weight;
    final minY = lowest.weight;
    final colors = Theme.of(context).colorScheme;
    final yMargin = (maxY - minY) * 0.2;

    // Adjust X-axis range for single data point
    final isSinglePoint = sortedData.length == 1;
    final effectiveMinX = isSinglePoint ? -0.5 : 0;
    final effectiveMaxX = isSinglePoint ? 0.5 : sortedData.length - 1.0;

    final bar = LineChartBarData(
      spots: sortedData.asMap().entries.map((entry) {
        return FlSpot(entry.key.toDouble(), entry.value.weight);
      }).toList(),
      isCurved: true,
      gradient: LinearGradient(
        colors: [
          Theme.of(context).colorScheme.primary,
          Theme.of(context).colorScheme.primary,
        ],
      ),
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: context.lowValue / 1.3,
            color: Theme.of(context).colorScheme.primary,
            strokeWidth: 2,
            strokeColor: Theme.of(context).scaffoldBackgroundColor,
          );
        },
        checkToShowDot: (spot, barData) => true,
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            Theme.of(context).colorScheme.primary.withValues(alpha: 0),
          ],
        ),
      ),
    );

    return Column(
      children: [
        Padding(
          padding: context.paddingLow,
          child: Text(
            l10n.progressChart(widget.exerciseName),
            style: context.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        Container(
          height: context.dynamicHeight(0.4),
          margin: context.paddingMedium,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(context.lowValue * 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: context.paddingMedium,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  horizontalInterval: 5,
                  verticalInterval: 100,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Theme.of(context).dividerColor
                          .withValues(alpha: 0.2),
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: Theme.of(context).dividerColor
                          .withValues(alpha: 0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: context.highValue,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 &&
                            value.toInt() < sortedData.length) {
                          final index = value.toInt();
                          final date = sortedData[index].completedAt;
                          // Several sets share a day; label the day once.
                          final sameDayAsPrevious =
                              index > 0 &&
                              dayOf(sortedData[index - 1]) ==
                                  dayOf(sortedData[index]);
                          if (date != null && !sameDayAsPrevious) {
                            return Padding(
                              padding: EdgeInsets.only(top: context.lowValue),
                              child: Text(
                                DateFormat.Md(context.l10n.localeName)
                                    .format(date),
                                style: context.bodySmall,
                              ),
                            );
                          }
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 5,
                      getTitlesWidget: (double value, meta) {
                        return Padding(
                          padding: EdgeInsets.only(
                            right: context.lowValue * 0.5,
                          ),
                          child: Text(
                            '${value.round()}',
                            style: context.bodySmall,
                          ),
                        );
                      },
                      reservedSize: context.highValue * 1.3,
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: Theme.of(context).dividerColor
                        .withValues(alpha: 0.2),
                  ),
                ),
                minX: effectiveMinX.toDouble(),
                maxX: effectiveMaxX,
                minY: minY - yMargin,
                maxY: maxY + yMargin,
                lineBarsData: [
                  bar.copyWith(
                    showingIndicators: [
                      if (_selectedIndex case final index?) index,
                    ],
                  ),
                ],
                showingTooltipIndicators: [
                  if (_selectedIndex case final index?)
                    ShowingTooltipIndicators([
                      LineBarSpot(bar, 0, bar.spots[index]),
                    ]),
                ],
                lineTouchData: LineTouchData(
                  // Keep the details of the tapped point on screen instead of
                  // only while the finger is down.
                  handleBuiltInTouches: false,
                  touchSpotThreshold: 32,
                  touchCallback: (event, response) {
                    if (event is! FlTapUpEvent &&
                        event is! FlPanUpdateEvent &&
                        event is! FlLongPressMoveUpdate) {
                      return;
                    }
                    final spots = response?.lineBarSpots;
                    final index = spots == null || spots.isEmpty
                        ? null
                        : spots.first.spotIndex;
                    if (index != _selectedIndex) {
                      setState(() => _selectedIndex = index);
                    }
                  },
                  touchTooltipData: LineTouchTooltipData(
                    // Inverse surface: light box on the dark chart and the
                    // other way round, so the text always has contrast.
                    getTooltipColor: (_) => colors.inverseSurface,
                    tooltipBorderRadius: BorderRadius.circular(12),
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    tooltipMargin: 12,
                    maxContentWidth: 180,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      final textColor = colors.onInverseSurface;
                      return touchedSpots.map((spot) {
                        final set = sortedData[spot.x.toInt()];
                        final date = set.completedAt;
                        return LineTooltipItem(
                          '${formatDecimal(set.weight, l10n.localeName)} '
                          '${l10n.kg} × ${set.reps}',
                          context.bodyLarge.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                          children: [
                            TextSpan(
                              text: '\n${set.setType.label(l10n)}',
                              style: context.bodySmall.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (date != null)
                              TextSpan(
                                text: '\n${dayLabel(date, l10n)}',
                                style: context.bodySmall.copyWith(
                                  color: textColor.withValues(alpha: 0.7),
                                ),
                              ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                  getTouchedSpotIndicator:
                      (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((spotIndex) {
                          return TouchedSpotIndicatorData(
                            FlLine(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            FlDotData(
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: context.lowValue / 1.5,
                                  color: Theme.of(context).colorScheme.primary,
                                  strokeWidth: 1,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: context.paddingMedium,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ExtremeSetCard(
                    label: l10n.highest,
                    icon: AppIcons.trendUp,
                    accent: colors.primary,
                    set: highest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ExtremeSetCard(
                    label: l10n.lowest,
                    icon: AppIcons.trendDown,
                    accent: colors.onSurfaceVariant,
                    set: lowest,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Highest or lowest set: weight × reps, set type and when it was done.
class _ExtremeSetCard extends StatelessWidget {
  const _ExtremeSetCard({
    required this.label,
    required this.icon,
    required this.accent,
    required this.set,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final SetModel set;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final muted = context.bodySmall.copyWith(color: colors.onSurfaceVariant);
    final date = set.completedAt;
    final weight = formatDecimal(set.weight, l10n.localeName);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: accent),
                const SizedBox(width: 6),
                Text(label, style: muted),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$weight ${l10n.kg} × ${set.reps}',
              style: context.titleMedium.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SetTypeChip(setType: set.setType),
            if (date != null) ...[
              const SizedBox(height: 6),
              Text(dayLabel(date, l10n), style: muted),
            ],
          ],
        ),
      ),
    );
  }
}
