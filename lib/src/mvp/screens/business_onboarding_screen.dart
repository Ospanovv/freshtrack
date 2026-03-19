import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../repositories/user_repository.dart';
import '../widgets/mvp_widgets.dart';

class BusinessOnboardingScreen extends StatefulWidget {
  const BusinessOnboardingScreen({super.key});

  @override
  State<BusinessOnboardingScreen> createState() =>
      _BusinessOnboardingScreenState();
}

class _BusinessOnboardingScreenState extends State<BusinessOnboardingScreen> {
  int _step = 0;
  bool _saving = false;

  String? _businessType;
  String? _businessSize;
  String? _posStatus;
  String? _inventoryManagement;
  String? _mainGoal;

  static const int _totalSteps = 5;

  Future<void> _next() async {
    if (!_validStep(_step)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select one option.')),
      );
      return;
    }

    if (_step == _totalSteps - 1) {
      await _save();
      return;
    }

    setState(() {
      _step += 1;
    });
  }

  void _back() {
    if (_step == 0) {
      return;
    }
    setState(() {
      _step -= 1;
    });
  }

  bool _validStep(int step) {
    switch (step) {
      case 0:
        return _businessType != null;
      case 1:
        return _businessSize != null;
      case 2:
        return _posStatus != null;
      case 3:
        return _inventoryManagement != null;
      case 4:
        return _mainGoal != null;
      default:
        return false;
    }
  }

  Future<void> _save() async {
    final User? user = context.read<User?>();
    if (user == null) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await context.read<UserRepository>().saveBusinessOnboarding(
        uid: user.uid,
        businessType: _businessType ?? '',
        businessSize: _businessSize ?? '',
        posStatus: _posStatus ?? '',
        inventoryManagement: _inventoryManagement ?? '',
        mainGoal: _mainGoal ?? '',
        posSystemName: '',
        dataInputMode: '',
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<User?>();
    if (user == null) {
      return const StateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in required',
        message: 'Please sign in to continue.',
      );
    }

    final double progress = ((_step + 1) / _totalSteps).clamp(0, 1);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            28,
          ),
          children: <Widget>[
            MvpCard(
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Quick setup',
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Step ${_step + 1} of $_totalSteps',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                    color: AppPalette.primary,
                    backgroundColor: AppPalette.neutral300,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _stepContent(context),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      if (_step > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _saving ? null : _back,
                            child: const Text('Back'),
                          ),
                        ),
                      if (_step > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _next,
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _step == _totalSteps - 1
                                      ? Icons.check_rounded
                                      : Icons.arrow_forward_rounded,
                                ),
                          label: Text(
                            _saving
                                ? 'Saving...'
                                : (_step == _totalSteps - 1
                                      ? 'Continue'
                                      : 'Next'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepContent(BuildContext context) {
    switch (_step) {
      case 0:
        return _optionList(
          context,
          title: 'What type of business do you run?',
          value: _businessType,
          options: const <_Option>[
            _Option('Cafe', Icons.local_cafe_outlined),
            _Option('Coffee Shop', Icons.coffee_outlined),
            _Option('Bakery', Icons.bakery_dining_outlined),
            _Option('Small Restaurant', Icons.restaurant_outlined),
            _Option('Fast Food', Icons.fastfood_outlined),
            _Option('Grocery / Mini Market', Icons.storefront_outlined),
            _Option('Other', Icons.widgets_outlined),
          ],
          onSelect: (String v) => setState(() => _businessType = v),
        );
      case 1:
        return _optionList(
          context,
          title: 'What size is your business?',
          value: _businessSize,
          options: const <_Option>[
            _Option('Small', Icons.looks_one_outlined),
            _Option('Medium', Icons.looks_two_outlined),
            _Option('Growing / Multi-branch', Icons.hub_outlined),
          ],
          onSelect: (String v) => setState(() => _businessSize = v),
        );
      case 2:
        return _optionList(
          context,
          title: 'Do you use a POS system?',
          value: _posStatus,
          options: const <_Option>[
            _Option('Yes', Icons.point_of_sale_outlined),
            _Option('No', Icons.cancel_outlined),
            _Option('Planning to use one', Icons.schedule_outlined),
          ],
          onSelect: (String v) => setState(() => _posStatus = v),
        );
      case 3:
        return _optionList(
          context,
          title: 'How do you currently manage inventory?',
          value: _inventoryManagement,
          options: const <_Option>[
            _Option('Manually', Icons.edit_note_outlined),
            _Option('Excel / Sheets', Icons.table_chart_outlined),
            _Option('POS system', Icons.point_of_sale_outlined),
            _Option('Other software', Icons.apps_outlined),
          ],
          onSelect: (String v) => setState(() => _inventoryManagement = v),
        );
      case 4:
        return _optionList(
          context,
          title: 'What is your main goal?',
          value: _mainGoal,
          options: const <_Option>[
            _Option('Reduce waste', Icons.delete_outline_rounded),
            _Option('Improve ordering', Icons.shopping_cart_outlined),
            _Option('Save time', Icons.timelapse_outlined),
            _Option('Increase profit', Icons.trending_up_outlined),
            _Option('Better forecasting', Icons.auto_graph_outlined),
          ],
          onSelect: (String v) => setState(() => _mainGoal = v),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _optionList(
    BuildContext context, {
    required String title,
    required String? value,
    required List<_Option> options,
    required ValueChanged<String> onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.sm),
        ...options.map((_Option option) {
          final bool selected = option.value == value;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: InkWell(
              onTap: () => onSelect(option.value),
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: selected
                      ? AppPalette.primary.withValues(alpha: 0.1)
                      : AppPalette.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? AppPalette.primary.withValues(alpha: 0.4)
                        : AppPalette.neutral300,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(option.icon, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        option.value,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: selected
                          ? AppPalette.primary
                          : AppPalette.neutral500,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _Option {
  const _Option(this.value, this.icon);

  final String value;
  final IconData icon;
}
