import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../models/supplier_order.dart';
import '../repositories/order_repository.dart';
import '../widgets/mvp_widgets.dart';
import 'order_detail_screen.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  static const String _supplierPhoneDisplay = '+7 700 123 45 67';
  static const String _supplierPhoneRaw = '+77001234567';

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'Order records are linked to your account.',
      );
    }

    final OrderRepository orderRepo = context.read<OrderRepository>();

    return StreamBuilder<List<SupplierOrder>>(
      stream: orderRepo.watchOrders(user.uid),
      builder: (BuildContext context, AsyncSnapshot<List<SupplierOrder>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return StateView(
            icon: Icons.error_outline_rounded,
            title: 'Orders unavailable',
            message:
                'Could not load orders from Firestore. ${_compactError(snapshot.error)}',
          );
        }

        final List<SupplierOrder> orders = snapshot.data ?? <SupplierOrder>[];
        final SupplierOrder? activeDraft = orders
            .cast<SupplierOrder?>()
            .firstWhere(
              (SupplierOrder? order) => order?.status == 'Draft',
              orElse: () => orders.isNotEmpty ? orders.first : null,
            );

        final double subtotal =
            activeDraft?.items.fold<double>(
              0,
              (double sum, OrderLineItem item) => sum + item.totalCost,
            ) ??
            0;
        final double serviceFee = subtotal * 0.04;
        final double estimatedTotal = subtotal + serviceFee;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            96,
          ),
          children: <Widget>[
            const WorkflowGuideCard(
              title: 'How to finish supplier order',
              subtitle: 'Finalize draft and send without missing a step',
              steps: <WorkflowGuideStep>[
                WorkflowGuideStep(
                  icon: Icons.edit_note_rounded,
                  text:
                      'Open draft and quickly review quantities and supplier.',
                ),
                WorkflowGuideStep(
                  icon: Icons.calculate_outlined,
                  text: 'Check price breakdown before sending.',
                ),
                WorkflowGuideStep(
                  icon: Icons.chat_rounded,
                  text: 'Send via WhatsApp and update status to Sent.',
                ),
              ],
              color: AppPalette.whatsapp,
            ),
            if (activeDraft != null)
              MvpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      title: 'Order Summary',
                      subtitle: 'Current supplier draft from AI workflow',
                      icon: Icons.description_outlined,
                      trailing: StatusBadge(
                        label: activeDraft.status,
                        color: _statusColor(activeDraft.status),
                      ),
                    ),
                    _summaryRow(context, 'Supplier', activeDraft.supplierName),
                    _summaryRow(
                      context,
                      'Items',
                      '${activeDraft.items.length} lines',
                    ),
                    _summaryRow(
                      context,
                      'Created',
                      '${activeDraft.createdAt.day}/${activeDraft.createdAt.month}/${activeDraft.createdAt.year}',
                    ),
                    _summaryRow(
                      context,
                      'Total estimated',
                      '\$${activeDraft.totalCost.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...activeDraft.items.take(4).map((OrderLineItem item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.name,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${item.formattedQuantity} ${item.unit}',
                              style: Theme.of(context).textTheme.labelSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OrderDetailScreen(orderId: activeDraft.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_note_rounded),
                        label: const Text('Open & Edit Draft'),
                      ),
                    ),
                  ],
                ),
              )
            else
              const MvpCard(
                child: StateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'No order drafts yet',
                  message:
                      'Generate an order from Forecast or Inventory first.',
                ),
              ),
            MvpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: 'Price Breakdown',
                    subtitle: 'Estimated cost before sending to supplier',
                    icon: Icons.calculate_outlined,
                  ),
                  _summaryRow(
                    context,
                    'Subtotal',
                    '\$${subtotal.toStringAsFixed(2)}',
                  ),
                  _summaryRow(
                    context,
                    'Service fee (4%)',
                    '\$${serviceFee.toStringAsFixed(2)}',
                  ),
                  _summaryRow(
                    context,
                    'Estimated total',
                    '\$${estimatedTotal.toStringAsFixed(2)}',
                    emphasize: true,
                  ),
                ],
              ),
            ),
            MvpCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: 'Supplier Contact',
                    subtitle: 'Send final quantity via WhatsApp',
                    icon: Icons.storefront_outlined,
                  ),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppPalette.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.local_shipping_outlined),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              activeDraft?.supplierName ?? 'Default Supplier',
                              style: Theme.of(context).textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _supplierPhoneDisplay,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: activeDraft == null
                          ? null
                          : () => _sendWhatsAppDirect(activeDraft),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.whatsapp,
                      ),
                      icon: const Icon(Icons.chat_rounded),
                      label: const Text('Send via WhatsApp'),
                    ),
                  ),
                ],
              ),
            ),
            MvpCard(
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle(
                    title: 'Order History Timeline',
                    subtitle: 'Draft → Sent → Confirmed → Delivered',
                    icon: Icons.timeline_rounded,
                  ),
                  if (orders.isEmpty)
                    Text(
                      'No historical orders yet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    ...orders.map((SupplierOrder order) {
                      final Color color = _statusColor(order.status);
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OrderDetailScreen(orderId: order.id),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Column(
                                children: <Widget>[
                                  TimelineDot(color: color, active: true),
                                  Container(
                                    width: 2,
                                    height: 34,
                                    color: const Color(0x1A1A1A1A),
                                  ),
                                ],
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            order.supplierName,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        StatusBadge(
                                          label: order.status,
                                          color: color,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '\$${order.totalCost.toStringAsFixed(2)} • ${order.items.length} items',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _sendWhatsAppDirect(SupplierOrder order) async {
    final String lines = order.items
        .map(
          (OrderLineItem item) =>
              '${item.formattedQuantity} ${item.unit} ${item.name}',
        )
        .join(', ');

    final String message =
        'Hello, we would like to order $lines for tomorrow. Thank you!';
    final String digits = _supplierPhoneRaw.replaceAll(RegExp(r'[^0-9]'), '');
    final String encoded = Uri.encodeComponent(message);

    final Uri appUri = Uri.parse('whatsapp://send?phone=$digits&text=$encoded');
    final Uri webUri = Uri.parse('https://wa.me/$digits?text=$encoded');

    final bool opened =
        await launchUrl(appUri, mode: LaunchMode.externalApplication) ||
        await launchUrl(webUri, mode: LaunchMode.externalApplication);

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open WhatsApp. Check if it is installed.'),
        ),
      );
    }
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    String value, {
    bool emphasize = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasize
                  ? Theme.of(context).textTheme.titleSmall
                  : Theme.of(context).textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Sent':
        return AppPalette.infoBlue;
      case 'Confirmed':
      case 'Delivered':
        return AppPalette.success;
      case 'Draft':
        return AppPalette.accentOrange;
      default:
        return AppPalette.neutral700;
    }
  }

  String _compactError(Object? error) {
    final String raw = (error ?? 'unknown').toString().replaceAll('\n', ' ');
    return raw.length > 120 ? '${raw.substring(0, 120)}...' : raw;
  }
}
