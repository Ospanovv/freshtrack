import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late List<AppAlert> _alerts;
  bool _showResolved = false;

  @override
  void initState() {
    super.initState();
    _alerts = List<AppAlert>.from(MockData.alerts);
  }

  @override
  Widget build(BuildContext context) {
    final List<AppAlert> visible =
        _alerts
            .where((AppAlert alert) => _showResolved || !alert.resolved)
            .toList()
          ..sort((AppAlert a, AppAlert b) => b.time.compareTo(a.time));

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications & Alerts')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          SoftCard(
            child: SwitchListTile.adaptive(
              value: _showResolved,
              contentPadding: EdgeInsets.zero,
              title: const Text('Show resolved alerts'),
              subtitle: const Text('Keep your operations queue focused'),
              onChanged: (bool value) {
                setState(() {
                  _showResolved = value;
                });
              },
            ),
          ),
          if (visible.isEmpty)
            const SizedBox(
              height: 320,
              child: EmptyStateView(
                title: 'All caught up',
                description:
                    'No active alerts at the moment. Great operational health today.',
                icon: Icons.notifications_active_outlined,
              ),
            )
          else
            ...visible.map((AppAlert alert) => _buildAlertCard(context, alert)),
        ],
      ),
    );
  }

  Widget _buildAlertCard(BuildContext context, AppAlert alert) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                alert.severity == AlertSeverity.critical
                    ? Icons.error_outline_rounded
                    : alert.severity == AlertSeverity.warning
                    ? Icons.warning_amber_rounded
                    : Icons.info_outline_rounded,
                color: alertSeverityColor(alert.severity),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.title,
                  style: Theme.of(context).textTheme.titleMedium,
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
          const SizedBox(height: AppSpacing.xs),
          Text(alert.message, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Text(
                '${alert.time.hour.toString().padLeft(2, '0')}:${alert.time.minute.toString().padLeft(2, '0')}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              if (!alert.resolved)
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _alerts = _alerts
                          .map(
                            (AppAlert existing) => existing.id == alert.id
                                ? existing.copyWith(resolved: true)
                                : existing,
                          )
                          .toList();
                    });
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark Resolved'),
                )
              else
                const AppTag(text: 'Resolved'),
            ],
          ),
        ],
      ),
    );
  }
}
