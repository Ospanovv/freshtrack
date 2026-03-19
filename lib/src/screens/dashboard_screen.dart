import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.role,
    required this.onRoleChanged,
    required this.onNavigateToTab,
  });

  final UserRole role;
  final ValueChanged<UserRole> onRoleChanged;
  final ValueChanged<int> onNavigateToTab;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;

  static const List<double> _salesTrend = <double>[48, 54, 51, 60, 64, 69, 72];
  static const List<double> _wasteTrend = <double>[22, 19, 18, 15, 14, 12, 10];

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 750), () {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingStateView();
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _loading = true;
        });
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (mounted) {
          setState(() {
            _loading = false;
          });
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          96,
        ),
        children: <Widget>[
          _buildHero(context),
          _buildTopSummaryGrid(context),
          _buildAiRecommendationCards(context),
          _buildAlertsBlock(context),
          _buildMiniAnalytics(context),
          _buildQuickActions(context),
          _buildComparisonBlock(context),
          _buildWhatChangedSection(context),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return SoftCard(
      gradient: AppGradients.hero,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_graph_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Good afternoon, Aigerim',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${MockData.cafeProfile.name} · ${MockData.cafeProfile.location}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: widget.role.label,
                color: Colors.white,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'AI operations score: 81/100',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: const LinearProgressIndicator(
              minHeight: 8,
              value: 0.81,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              backgroundColor: Color(0x55FFFFFF),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<UserRole>(
            selected: <UserRole>{widget.role},
            showSelectedIcon: false,
            style: ButtonStyle(
              side: WidgetStateProperty.all(
                BorderSide(color: Colors.white.withValues(alpha: 0.35)),
              ),
              backgroundColor: WidgetStateProperty.resolveWith(
                (Set<WidgetState> states) =>
                    states.contains(WidgetState.selected)
                    ? Colors.white.withValues(alpha: 0.22)
                    : Colors.transparent,
              ),
              foregroundColor: WidgetStateProperty.all(Colors.white),
            ),
            onSelectionChanged: (Set<UserRole> selection) {
              widget.onRoleChanged(selection.first);
            },
            segments: const <ButtonSegment<UserRole>>[
              ButtonSegment<UserRole>(
                value: UserRole.owner,
                label: Text('Owner'),
                icon: Icon(Icons.badge_outlined),
              ),
              ButtonSegment<UserRole>(
                value: UserRole.manager,
                label: Text('Manager'),
                icon: Icon(Icons.storefront_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopSummaryGrid(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Top Summary',
            subtitle: 'Today at a glance',
            icon: Icons.dashboard_customize_outlined,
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
                label: 'Sales Today',
                value: '\$2,140',
                subtitle: 'Target 92% reached',
                highlight: AppPalette.primary,
                icon: Icons.point_of_sale_rounded,
                trend: '+12%',
              ),
              MetricCard(
                label: 'Waste Risk',
                value: '38/100',
                subtitle: '4 items at risk',
                highlight: AppPalette.accentOrange,
                icon: Icons.delete_outline_rounded,
                trend: '-7%',
              ),
              MetricCard(
                label: 'Forecast Tomorrow',
                value: '124 cups',
                subtitle: 'Demand likely to rise',
                highlight: AppPalette.infoBlue,
                icon: Icons.insights_rounded,
                trend: '+11%',
              ),
              MetricCard(
                label: 'Profit Impact',
                value: '+\$1,240',
                subtitle: 'Monthly estimate',
                highlight: AppPalette.success,
                icon: Icons.ssid_chart_rounded,
                trend: '+9%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAiRecommendationCards(BuildContext context) {
    final List<_RecStyle> styles = <_RecStyle>[
      const _RecStyle(
        icon: Icons.local_drink_rounded,
        color: AppPalette.infoBlue,
        level: 'High impact',
      ),
      const _RecStyle(
        icon: Icons.bakery_dining_rounded,
        color: AppPalette.accentOrange,
        level: 'Medium impact',
      ),
      const _RecStyle(
        icon: Icons.campaign_rounded,
        color: AppPalette.primary,
        level: 'Growth signal',
      ),
    ];

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'AI Recommendations',
            subtitle: 'What the co-pilot suggests now',
            icon: Icons.auto_awesome_rounded,
          ),
          ...MockData.dashboardAiSuggestions.asMap().entries.map((entry) {
            final _RecStyle style = styles[entry.key % styles.length];
            return Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: style.color.withValues(alpha: 0.08),
                border: Border.all(color: style.color.withValues(alpha: 0.26)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: style.color.withValues(alpha: 0.17),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(style.icon, color: style.color, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.value,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppTag(
                          text: style.level,
                          color: style.color,
                          icon: Icons.flag,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAlertsBlock(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Smart Alerts',
            subtitle: 'Low stock and expiring item watchlist',
            icon: Icons.warning_amber_rounded,
          ),
          ...MockData.alerts
              .take(3)
              .map(
                (AppAlert alert) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FBFA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE3EBE8)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        alert.severity == AlertSeverity.critical
                            ? Icons.error_outline_rounded
                            : Icons.info_outline_rounded,
                        color: alertSeverityColor(alert.severity),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    alert.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                StatusChip(
                                  label: alert.severity.label,
                                  color: alertSeverityColor(alert.severity),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              alert.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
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

  Widget _buildMiniAnalytics(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Mini Analytics',
            subtitle: 'Real-time movement across core metrics',
            icon: Icons.query_stats_rounded,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: _miniChartCard(
                  context,
                  'Sales Momentum',
                  '\$14.8k week',
                  '+8.2%',
                  _salesTrend,
                  AppPalette.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _miniChartCard(
                  context,
                  'Waste Curve',
                  '10 kg week',
                  '-21%',
                  _wasteTrend,
                  AppPalette.accentOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniChartCard(
    BuildContext context,
    String title,
    String value,
    String trend,
    List<double> data,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppPalette.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EAE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              TrendChip(text: trend, positive: !trend.contains('-')),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SparklineChart(values: data, color: color),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Quick Actions',
            subtitle: 'Run operations in one tap',
            icon: Icons.grid_view_rounded,
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.5,
            children: <Widget>[
              QuickActionTile(
                label: 'Generate Order',
                caption: 'Auto from forecast',
                icon: Icons.auto_fix_high_rounded,
                onTap: () => widget.onNavigateToTab(3),
              ),
              QuickActionTile(
                label: 'View Forecast',
                caption: 'Next 7 days',
                icon: Icons.show_chart_rounded,
                onTap: () => widget.onNavigateToTab(2),
              ),
              QuickActionTile(
                label: 'Add Inventory',
                caption: 'Manual / voice',
                icon: Icons.inventory_2_outlined,
                onTap: () => widget.onNavigateToTab(1),
              ),
              QuickActionTile(
                label: 'Send Supplier',
                caption: 'WhatsApp ready',
                icon: Icons.chat_outlined,
                onTap: () => widget.onNavigateToTab(3),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonBlock(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'Today vs Tomorrow',
            subtitle: 'Fast planning snapshot',
            icon: Icons.compare_arrows_rounded,
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppPalette.surfaceMuted,
              border: Border.all(color: const Color(0xFFE0E9E5)),
            ),
            child: Column(
              children: <Widget>[
                _comparisonRow(
                  context,
                  'Expected cups sold',
                  '112',
                  '124',
                  '+10.7%',
                ),
                const Divider(height: AppSpacing.md),
                _comparisonRow(context, 'Milk usage (L)', '15', '18', '+20%'),
                const Divider(height: AppSpacing.md),
                _comparisonRow(
                  context,
                  'Waste estimate (kg)',
                  '3.4',
                  '2.9',
                  '-14.7%',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonRow(
    BuildContext context,
    String label,
    String today,
    String tomorrow,
    String delta,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: AppTag(
                text: 'Today $today',
                color: AppPalette.secondary,
                icon: Icons.today_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: AppPalette.secondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppTag(
                text: 'Tomorrow $tomorrow',
                color: AppPalette.infoBlue,
                icon: Icons.event_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: TrendChip(text: delta, positive: !delta.contains('-')),
        ),
      ],
    );
  }

  Widget _buildWhatChangedSection(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeading(
            title: 'What Changed Today',
            subtitle: 'Model updates and operational shifts',
            icon: Icons.update_rounded,
          ),
          ...MockData.whatChangedToday.map(
            (String change) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFFF7FBF9),
                border: Border.all(color: const Color(0xFFE2EBE7)),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppPalette.infoBlue,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      change,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ElevatedButton.icon(
            onPressed: () => widget.onNavigateToTab(3),
            icon: const Icon(Icons.local_shipping_outlined),
            label: const Text('Emergency Reorder'),
          ),
        ],
      ),
    );
  }
}

class _RecStyle {
  const _RecStyle({
    required this.icon,
    required this.color,
    required this.level,
  });

  final IconData icon;
  final Color color;
  final String level;
}
