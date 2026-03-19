import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

enum ForecastRange { tomorrow, week }

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  bool _loading = true;
  ForecastRange _selectedRange = ForecastRange.week;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    });
  }

  List<ForecastPoint> get _activePoints {
    return _selectedRange == ForecastRange.week
        ? MockData.next7DayDemand
        : MockData.next7DayDemand.take(3).toList();
  }

  double get _avgConfidence {
    final double total = MockData.forecastRecommendations.fold<double>(
      0,
      (double sum, ForecastRecommendation item) => sum + item.confidence,
    );
    return total / MockData.forecastRecommendations.length;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingStateView(
        message: 'Training demand model for latest signals...',
      );
    }

    final ForecastPoint tomorrow = MockData.next7DayDemand.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        96,
      ),
      children: <Widget>[
        SoftCard(
          gradient: const LinearGradient(
            colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF2F8F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeading(
                title: 'Demand Forecast Co-pilot',
                subtitle: 'AI predictions with confidence and explanation',
                icon: Icons.auto_graph_rounded,
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: MetricCard(
                      label: 'Tomorrow Demand',
                      value: '${tomorrow.demand.toInt()} items',
                      subtitle: 'Expected across drinks + pastries',
                      highlight: AppPalette.primary,
                      icon: Icons.bar_chart_rounded,
                      trend: '+11%',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: MetricCard(
                      label: 'Confidence',
                      value: '${(_avgConfidence * 100).round()}%',
                      subtitle: 'Model certainty level',
                      highlight: AppPalette.infoBlue,
                      icon: Icons.verified_rounded,
                      trend: '+4 pts',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Confidence indicator',
                style: Theme.of(context).textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: LinearProgressIndicator(
                  minHeight: 10,
                  value: _avgConfidence,
                  backgroundColor: const Color(0xFFE2EBE7),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppPalette.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<ForecastRange>(
                selected: <ForecastRange>{_selectedRange},
                showSelectedIcon: false,
                onSelectionChanged: (Set<ForecastRange> selection) {
                  setState(() {
                    _selectedRange = selection.first;
                  });
                },
                segments: const <ButtonSegment<ForecastRange>>[
                  ButtonSegment<ForecastRange>(
                    value: ForecastRange.tomorrow,
                    label: Text('Tomorrow'),
                    icon: Icon(Icons.today_rounded),
                  ),
                  ButtonSegment<ForecastRange>(
                    value: ForecastRange.week,
                    label: Text('7 Days'),
                    icon: Icon(Icons.date_range_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SectionHeading(
                title: _selectedRange == ForecastRange.week
                    ? '7-Day Demand Trend'
                    : 'Tomorrow Trend Snapshot',
                subtitle: 'Line chart powered by historical + external signals',
                icon: Icons.show_chart_rounded,
              ),
              ForecastLineChart(points: _activePoints),
            ],
          ),
        ),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeading(
                title: 'Expected Demand by Product',
                subtitle: 'Bar chart for top products to reorder',
                icon: Icons.stacked_bar_chart_rounded,
              ),
              ProductDemandBarChart(
                recommendations: MockData.forecastRecommendations,
              ),
            ],
          ),
        ),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeading(
                title: 'Recommendation Cards',
                subtitle: 'Editable reorder targets',
                icon: Icons.recommend_rounded,
              ),
              ...MockData.forecastRecommendations.map(
                (ForecastRecommendation recommendation) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FBF9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2ECE7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              recommendation.item,
                              style: Theme.of(context).textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TrendChip(
                            text:
                                '${(recommendation.confidence * 100).round()}%',
                            positive: recommendation.confidence > 0.8,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppTag(
                              text:
                                  'Demand ${recommendation.expectedDemand.toStringAsFixed(0)} ${recommendation.unit}',
                              color: AppPalette.infoBlue,
                              icon: Icons.trending_up_rounded,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: AppTag(
                              text:
                                  'Order ${recommendation.recommendedOrder.toStringAsFixed(0)} ${recommendation.unit}',
                              color: AppPalette.primary,
                              icon: Icons.shopping_cart_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: recommendation.factors
                            .map(
                              (String factor) => AppTag(
                                text: factor,
                                color: AppPalette.secondary,
                                icon: Icons.tune_rounded,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeading(
                title: 'AI Explanation',
                subtitle: 'Why the model made this recommendation',
                icon: Icons.psychology_alt_outlined,
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppPalette.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDCE9E2)),
                ),
                child: Text(
                  'Demand is higher tomorrow because of weekend traffic, cooler weather, '
                  'and a local event near your location. Historical Saturday data also shows '
                  'strong iced latte conversion when temperature stays below 16°C.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: MockData.forecastFactors
                    .map(
                      (String factor) => AppTag(
                        text: factor,
                        color: AppPalette.infoBlue,
                        icon: Icons.bubble_chart_rounded,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
