import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 720), () {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    });
  }

  List<ForecastPoint> get _profitTrend {
    final DateTime base = DateTime(2026, 3, 17);
    return List<ForecastPoint>.generate(
      MockData.salesVsWaste.length,
      (int index) => ForecastPoint(
        date: base.add(Duration(days: index)),
        demand:
            (MockData.salesVsWaste[index].sales -
            MockData.salesVsWaste[index].waste),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingStateView(message: 'Compiling insight narrative...');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        96,
      ),
      children: <Widget>[
        _buildKpiGrid(context),
        _buildMultiCharts(context),
        _buildWasteVsProfitComparison(context),
        _buildRecommendationFeed(context),
      ],
    );
  }

  Widget _buildKpiGrid(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Weekly KPI Snapshot',
            subtitle: 'Performance indicators for owners and managers',
            icon: Icons.analytics_rounded,
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.2,
            children: const <Widget>[
              MetricCard(
                label: 'Waste Reduction',
                value: '-23%',
                subtitle: 'compared to baseline',
                highlight: AppPalette.success,
                icon: Icons.delete_sweep_rounded,
                trend: '-23%',
              ),
              MetricCard(
                label: 'Profit Lift',
                value: '+11.6%',
                subtitle: 'weekly performance',
                highlight: AppPalette.primary,
                icon: Icons.attach_money_rounded,
                trend: '+11.6%',
              ),
              MetricCard(
                label: 'Inventory Efficiency',
                value: '81/100',
                subtitle: 'flow and freshness',
                highlight: AppPalette.infoBlue,
                icon: Icons.speed_rounded,
                trend: '+6 pts',
              ),
              MetricCard(
                label: 'Forecast Accuracy',
                value: '87%',
                subtitle: 'last 7 days',
                highlight: AppPalette.accentOrange,
                icon: Icons.track_changes_rounded,
                trend: '+4 pts',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMultiCharts(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Multi-Chart Analytics',
            subtitle: 'Line and bar views for waste vs revenue patterns',
            icon: Icons.query_stats_rounded,
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFFF8FBFA),
              border: Border.all(color: const Color(0xFFE2ECE8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Profit Trend',
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    const TrendChip(text: '+9.1%', positive: true),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ForecastLineChart(points: _profitTrend, height: 170),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFFF8FBFA),
              border: Border.all(color: const Color(0xFFE2ECE8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: const <Widget>[
                    AppTag(text: 'Sales', color: AppPalette.primary),
                    SizedBox(width: AppSpacing.xs),
                    AppTag(text: 'Waste', color: AppPalette.accentOrange),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                SalesWasteComparisonChart(points: MockData.salesVsWaste),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWasteVsProfitComparison(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Waste vs Profit Comparison',
            subtitle: 'Where to focus next for higher margins',
            icon: Icons.balance_rounded,
          ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool stackVertically = constraints.maxWidth < 360;
              if (stackVertically) {
                return Column(
                  children: <Widget>[
                    _comparisonList(
                      context,
                      title: 'Top Waste Drivers',
                      items: MockData.topWasteItems,
                      color: AppPalette.criticalRed,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _comparisonList(
                      context,
                      title: 'Top Profit Drivers',
                      items: MockData.topProfitableItems,
                      color: AppPalette.success,
                    ),
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(
                    child: _comparisonList(
                      context,
                      title: 'Top Waste Drivers',
                      items: MockData.topWasteItems,
                      color: AppPalette.criticalRed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _comparisonList(
                      context,
                      title: 'Top Profit Drivers',
                      items: MockData.topProfitableItems,
                      color: AppPalette.success,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _comparisonList(
    BuildContext context, {
    required String title,
    required List<RankedItem> items,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...items
              .take(3)
              .map(
                (RankedItem item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.circle, size: 8, color: color),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '${item.name} · ${item.metric}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildRecommendationFeed(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Recommendation Feed',
            subtitle: 'Live strategy prompts from FreshTrack AI',
            icon: Icons.dynamic_feed_rounded,
          ),
          ...MockData.insightsAiRecommendations.asMap().entries.map((
            MapEntry<int, String> entry,
          ) {
            final Color color = switch (entry.key % 3) {
              0 => AppPalette.primary,
              1 => AppPalette.infoBlue,
              _ => AppPalette.accentOrange,
            };
            return FeedCard(
              icon: Icons.auto_awesome_rounded,
              title: 'AI Strategy Update ${entry.key + 1}',
              message: entry.value,
              time: 'Updated just now',
              color: color,
            );
          }),
        ],
      ),
    );
  }
}
