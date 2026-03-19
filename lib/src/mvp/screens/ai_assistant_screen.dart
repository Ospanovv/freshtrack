import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../models/app_user_profile.dart';
import '../models/inventory_item_record.dart';
import '../models/supplier_order.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/user_repository.dart';
import '../services/ai_copilot_service.dart';
import '../widgets/mvp_widgets.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key, required this.onNavigateToTab});

  final ValueChanged<int> onNavigateToTab;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  static const String _supplierPhone = '+77001234567';

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _conversation = <_ChatMessage>[];
  bool _sending = false;
  bool _savingSetup = false;
  String _posSystemName = '';
  String _dataInputMode = '';

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'AI assistant needs your account data.',
      );
    }

    final UserRepository userRepo = context.read<UserRepository>();
    final InventoryRepository inventoryRepo = context
        .read<InventoryRepository>();
    final OrderRepository orderRepo = context.read<OrderRepository>();

    return StreamBuilder<AppUserProfile?>(
      stream: userRepo.watchProfile(user.uid),
      builder: (BuildContext context, AsyncSnapshot<AppUserProfile?> profileSnap) {
        return StreamBuilder<List<InventoryItemRecord>>(
          stream: inventoryRepo.watchInventory(user.uid),
          builder:
              (
                BuildContext context,
                AsyncSnapshot<List<InventoryItemRecord>> inventorySnap,
              ) {
                return StreamBuilder<List<SupplierOrder>>(
                  stream: orderRepo.watchOrders(user.uid),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<SupplierOrder>> orderSnap,
                      ) {
                        if (profileSnap.connectionState ==
                                ConnectionState.waiting ||
                            inventorySnap.connectionState ==
                                ConnectionState.waiting ||
                            orderSnap.connectionState ==
                                ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (profileSnap.hasError ||
                            inventorySnap.hasError ||
                            orderSnap.hasError) {
                          return const StateView(
                            icon: Icons.error_outline_rounded,
                            title: 'Assistant unavailable',
                            message: 'Could not load data right now.',
                          );
                        }

                        final AppUserProfile? profile = profileSnap.data;
                        final List<InventoryItemRecord> inventory =
                            inventorySnap.data ?? <InventoryItemRecord>[];
                        final List<SupplierOrder> orders =
                            orderSnap.data ?? <SupplierOrder>[];

                        final CopilotDigest digest =
                            AiCopilotService.buildDigest(
                              profile: profile,
                              inventory: inventory,
                              orders: orders,
                            );
                        final String selectedPosSystem = _posSystemName.isEmpty
                            ? (profile?.posSystemName ?? '')
                            : _posSystemName;
                        final String selectedDataMode = _dataInputMode.isEmpty
                            ? (profile?.dataInputMode.isEmpty ?? true
                                  ? (profile?.hasPos == true
                                        ? 'Connect POS'
                                        : 'Manual Entry')
                                  : profile!.dataInputMode)
                            : _dataInputMode;

                        final List<_ChatMessage> messages = <_ChatMessage>[
                          _ChatMessage(
                            fromAi: true,
                            text:
                                'Hi ${profile?.name.split(' ').first ?? 'there'}! ${digest.mainRecommendation}',
                            actions: const <_ChatAction>[
                              _ChatAction(
                                label: 'Order Now',
                                type: _ChatActionType.orderNow,
                              ),
                              _ChatAction(
                                label: 'View Inventory',
                                type: _ChatActionType.viewInventory,
                              ),
                            ],
                          ),
                          if (digest.signals.riskyItems.isNotEmpty)
                            _ChatMessage(
                              fromAi: true,
                              text:
                                  '${digest.signals.riskyItems.length} items are risky: ${digest.signals.riskyItems.take(3).join(', ')}.',
                              actions: const <_ChatAction>[
                                _ChatAction(
                                  label: 'Apply Suggestion',
                                  type: _ChatActionType.applySuggestion,
                                ),
                                _ChatAction(
                                  label: 'Add to Order',
                                  type: _ChatActionType.addToOrder,
                                ),
                              ],
                            ),
                          ..._conversation,
                        ];

                        return Column(
                          children: <Widget>[
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  AppSpacing.sm,
                                  AppSpacing.md,
                                  AppSpacing.sm,
                                ),
                                itemCount: messages.length + 2,
                                itemBuilder: (BuildContext context, int index) {
                                  if (index == 0) {
                                    return _dataSourceSetupCard(
                                      context,
                                      uid: user.uid,
                                      profile: profile,
                                      selectedPosSystem: selectedPosSystem,
                                      selectedDataMode: selectedDataMode,
                                    );
                                  }

                                  if (index == messages.length + 1) {
                                    return _quickQuestions(
                                      context,
                                      profile,
                                      inventory,
                                      orders,
                                    );
                                  }
                                  final _ChatMessage message =
                                      messages[index - 1];
                                  return _chatBubble(
                                    context,
                                    message,
                                    inventory,
                                    user.uid,
                                  );
                                },
                              ),
                            ),
                            _inputBar(context, profile, inventory, orders),
                          ],
                        );
                      },
                );
              },
        );
      },
    );
  }

  Widget _chatBubble(
    BuildContext context,
    _ChatMessage message,
    List<InventoryItemRecord> inventory,
    String uid,
  ) {
    final bool ai = message.fromAi;
    return Align(
      alignment: ai ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: ai ? Colors.white : AppPalette.primary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(ai ? 6 : 16),
              bottomRight: Radius.circular(ai ? 16 : 6),
            ),
            border: ai ? Border.all(color: AppPalette.neutral300) : null,
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ai ? AppPalette.neutral700 : Colors.white,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
              if (ai && message.actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: message.actions.map((_ChatAction action) {
                    return OutlinedButton(
                      onPressed: () =>
                          _onAction(action, inventory: inventory, uid: uid),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppPalette.neutral300),
                      ),
                      child: Text(
                        action.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickQuestions(
    BuildContext context,
    AppUserProfile? profile,
    List<InventoryItemRecord> inventory,
    List<SupplierOrder> orders,
  ) {
    const List<String> questions = <String>[
      'What should I order?',
      'What is running low?',
      'What is expiring?',
      'Show today summary',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: questions.map((String question) {
          return ActionChip(
            label: Text(question, maxLines: 1, overflow: TextOverflow.ellipsis),
            onPressed: () => _askQuestion(
              question,
              profile: profile,
              inventory: inventory,
              orders: orders,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _inputBar(
    BuildContext context,
    AppUserProfile? profile,
    List<InventoryItemRecord> inventory,
    List<SupplierOrder> orders,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppPalette.background,
        border: Border(top: BorderSide(color: AppPalette.neutral300)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _inputController,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendTyped(profile, inventory, orders),
              decoration: const InputDecoration(
                hintText: 'Ask AI what to do next...',
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton.filled(
            onPressed: _sending
                ? null
                : () => _sendTyped(profile, inventory, orders),
            icon: _sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }

  Widget _dataSourceSetupCard(
    BuildContext context, {
    required String uid,
    required AppUserProfile? profile,
    required String selectedPosSystem,
    required String selectedDataMode,
  }) {
    const List<String> posSystems = <String>[
      'iiko',
      'Poster',
      'Square',
      'Other',
    ];
    const List<String> dataModes = <String>[
      'Connect POS',
      'Upload CSV/Excel',
      'Manual Entry',
    ];
    final String modeBadgeLabel = selectedDataMode
        .replaceAll('Upload CSV/Excel', 'CSV/Excel')
        .replaceAll('Manual Entry', 'Manual')
        .replaceAll('Connect POS', 'POS');

    return MvpCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: 'Data Source Setup',
            subtitle: profile?.hasPos == true
                ? 'Select POS or upload Excel for stronger AI recommendations'
                : 'No POS yet? You can still upload Excel or continue manually',
            icon: Icons.settings_input_component_outlined,
            trailing: StatusBadge(
              label: modeBadgeLabel,
              color: AppPalette.infoBlue,
            ),
          ),
          Text(
            'POS System',
            style: Theme.of(context).textTheme.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: posSystems.map((String system) {
              return ChoiceChip(
                label: Text(
                  system,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                selected: selectedPosSystem == system,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() {
                    _posSystemName = system;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Input Mode',
            style: Theme.of(context).textTheme.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: dataModes.map((String mode) {
              return ChoiceChip(
                label: Text(mode, maxLines: 1, overflow: TextOverflow.ellipsis),
                selected: selectedDataMode == mode,
                onSelected: (bool selected) {
                  if (!selected) {
                    return;
                  }
                  setState(() {
                    _dataInputMode = mode;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _savingSetup
                  ? null
                  : () => _saveDataSetup(
                      uid: uid,
                      posSystemName: _posSystemName.isEmpty
                          ? selectedPosSystem
                          : _posSystemName,
                      dataInputMode: _dataInputMode.isEmpty
                          ? selectedDataMode
                          : _dataInputMode,
                    ),
              icon: _savingSetup
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _savingSetup ? 'Saving...' : 'Save Data Setup',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendTyped(
    AppUserProfile? profile,
    List<InventoryItemRecord> inventory,
    List<SupplierOrder> orders,
  ) async {
    final String question = _inputController.text.trim();
    if (question.isEmpty || _sending) {
      return;
    }
    _inputController.clear();
    await _askQuestion(
      question,
      profile: profile,
      inventory: inventory,
      orders: orders,
    );
  }

  Future<void> _askQuestion(
    String question, {
    required AppUserProfile? profile,
    required List<InventoryItemRecord> inventory,
    required List<SupplierOrder> orders,
  }) async {
    setState(() {
      _sending = true;
      _conversation.add(_ChatMessage(fromAi: false, text: question));
    });

    final String answer = _answerForQuestion(
      question,
      profile: profile,
      inventory: inventory,
      orders: orders,
    );

    await Future<void>.delayed(const Duration(milliseconds: 220));

    if (!mounted) {
      return;
    }

    setState(() {
      _conversation.add(
        _ChatMessage(
          fromAi: true,
          text: answer,
          actions: const <_ChatAction>[
            _ChatAction(label: 'Order Now', type: _ChatActionType.orderNow),
            _ChatAction(
              label: 'View Inventory',
              type: _ChatActionType.viewInventory,
            ),
          ],
        ),
      );
      _sending = false;
    });

    _scrollToBottom();
  }

  Future<void> _saveDataSetup({
    required String uid,
    required String posSystemName,
    required String dataInputMode,
  }) async {
    if (_savingSetup) {
      return;
    }
    if (posSystemName.trim().isEmpty && dataInputMode.trim().isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select POS or input mode first.')),
      );
      return;
    }

    setState(() {
      _savingSetup = true;
    });

    try {
      await context.read<UserRepository>().updatePosSetup(
        uid: uid,
        posSystemName: posSystemName,
        dataInputMode: dataInputMode,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data setup saved successfully.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save setup. Try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingSetup = false;
        });
      }
    }
  }

  String _answerForQuestion(
    String question, {
    required AppUserProfile? profile,
    required List<InventoryItemRecord> inventory,
    required List<SupplierOrder> orders,
  }) {
    final String q = question.toLowerCase();

    final List<InventoryItemRecord> low =
        inventory.where((InventoryItemRecord item) => item.isLowStock).toList()
          ..sort((InventoryItemRecord a, InventoryItemRecord b) {
            final double pA = a.lowStockThreshold - a.quantity;
            final double pB = b.lowStockThreshold - b.quantity;
            return pB.compareTo(pA);
          });

    final List<InventoryItemRecord> expiring = inventory
        .where(
          (InventoryItemRecord item) =>
              item.expiryDate.difference(DateTime.now()).inDays <= 1,
        )
        .toList();

    if (q.contains('order')) {
      if (low.isEmpty) {
        return 'No urgent reorder now. Keep monitoring usage today.';
      }
      final InventoryItemRecord item = low.first;
      final double qty = math.max(
        1,
        (item.lowStockThreshold + (item.dailyUsage * 2) - item.quantity)
            .ceilToDouble(),
      );
      return 'Order ${OrderLineItem.formatQuantity(qty, item.unit)} ${item.unit} of ${item.name} for tomorrow.';
    }

    if (q.contains('low')) {
      if (low.isEmpty) {
        return 'Everything looks stable. No low-stock items now.';
      }
      return 'Running low: ${low.take(3).map((InventoryItemRecord e) => e.name).join(', ')}.';
    }

    if (q.contains('expir')) {
      if (expiring.isEmpty) {
        return 'No critical expiry today. Good job.';
      }
      return '${expiring.length} items expiring soon: ${expiring.take(3).map((InventoryItemRecord e) => e.name).join(', ')}.';
    }

    if (q.contains('summary') || q.contains('today')) {
      final int draftCount = orders
          .where((SupplierOrder order) => order.status == 'Draft')
          .length;
      return '${profile?.businessTypeLabel ?? 'Cafe'} summary: ${inventory.length} items tracked, ${low.length} low stock, ${expiring.length} expiring, $draftCount drafts.';
    }

    return 'I can help with ordering, low stock, expiry risk, and daily summary. Try one of the quick questions.';
  }

  Future<void> _onAction(
    _ChatAction action, {
    required List<InventoryItemRecord> inventory,
    required String uid,
  }) async {
    switch (action.type) {
      case _ChatActionType.viewInventory:
        widget.onNavigateToTab(1);
        break;
      case _ChatActionType.applySuggestion:
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suggestion applied to today plan.')),
        );
        break;
      case _ChatActionType.orderNow:
        await _createOrderFromChat(
          inventory: inventory,
          uid: uid,
          preview: true,
        );
        break;
      case _ChatActionType.addToOrder:
        await _createOrderFromChat(
          inventory: inventory,
          uid: uid,
          preview: false,
        );
        break;
    }
  }

  Future<void> _createOrderFromChat({
    required List<InventoryItemRecord> inventory,
    required String uid,
    required bool preview,
  }) async {
    final List<InventoryItemRecord> low =
        inventory.where((InventoryItemRecord item) => item.isLowStock).toList()
          ..sort((InventoryItemRecord a, InventoryItemRecord b) {
            final double pA = a.lowStockThreshold - a.quantity;
            final double pB = b.lowStockThreshold - b.quantity;
            return pB.compareTo(pA);
          });

    if (low.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No low-stock items to order now.')),
      );
      return;
    }

    final List<OrderLineItem> lines = low.take(3).map((
      InventoryItemRecord item,
    ) {
      final double qty = math.max(
        1,
        (item.lowStockThreshold + (item.dailyUsage * 2) - item.quantity)
            .ceilToDouble(),
      );
      return OrderLineItem(
        itemId: item.id,
        name: item.name,
        quantity: qty,
        unit: item.unit,
        unitCost: item.unitCost,
      );
    }).toList();

    final String supplierName = lines.length == 1
        ? low.first.supplier
        : 'Mixed Suppliers';

    final SupplierOrder order = await context
        .read<OrderRepository>()
        .createDraftOrder(uid: uid, supplierName: supplierName, items: lines);

    if (!mounted) {
      return;
    }

    if (!preview) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to order draft.')));
      return;
    }

    _showOrderPreview(order);
  }

  void _showOrderPreview(SupplierOrder order) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final String lines = order.items
            .map(
              (OrderLineItem item) =>
                  '${item.formattedQuantity} ${item.unit} ${item.name}',
            )
            .join(', ');

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Order Preview',
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                lines,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _sendWhatsAppMessage(order);
                  },
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Send via WhatsApp'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _sendWhatsAppMessage(SupplierOrder order) async {
    final String lines = order.items
        .map(
          (OrderLineItem item) =>
              '${item.formattedQuantity}${item.unit} ${item.name}',
        )
        .join(', ');
    final String message =
        'Hello, we would like to order $lines for tomorrow.';
    final String digits = _supplierPhone.replaceAll(RegExp(r'[^0-9]'), '');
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

  void _scrollToBottom() {
    if (!_scrollController.hasClients) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.fromAi,
    required this.text,
    this.actions = const <_ChatAction>[],
  });

  final bool fromAi;
  final String text;
  final List<_ChatAction> actions;
}

enum _ChatActionType { orderNow, addToOrder, viewInventory, applySuggestion }

class _ChatAction {
  const _ChatAction({required this.label, required this.type});

  final String label;
  final _ChatActionType type;
}
