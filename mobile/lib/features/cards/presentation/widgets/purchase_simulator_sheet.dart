import 'package:flutter/material.dart';
import '../../../../core/utils/category_meta.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/smart_card.dart';

class PurchaseSimulatorSheet extends StatefulWidget {
  const PurchaseSimulatorSheet({
    super.key,
    required this.card,
    required this.onSimulate,
  });

  final SmartCard card;
  final Future<void> Function({
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  }) onSimulate;

  @override
  State<PurchaseSimulatorSheet> createState() => _PurchaseSimulatorSheetState();
}

class _PurchaseSimulatorSheetState extends State<PurchaseSimulatorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _merchantController = TextEditingController(text: 'Comercio BAM Demo');
  final _amountController = TextEditingController(text: '250.00');
  final _cvvController = TextEditingController();

  SpendingCategory _category = SpendingCategory.food;
  bool _isOnline = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final activeCvv = widget.card.dynamicCvv;
    if (activeCvv != null && !activeCvv.isExpired()) {
      _cvvController.text = activeCvv.code;
    }
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.simulatePurchase} (${widget.card.panLast4})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _submitting ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  l10n.simulatorDescription,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _merchantController,
                  decoration: InputDecoration(
                    labelText: l10n.merchantLabel,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<SpendingCategory>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: l10n.categoryLabel,
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: SpendingCategory.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.localizedLabel(l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '${l10n.amountLabel} (${widget.card.currency})',
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                  validator: (v) {
                    final parsed = double.tryParse(v ?? '');
                    if (parsed == null || parsed <= 0) {
                      return '> 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.onlinePaymentsLabel),
                  subtitle: Text(l10n.onlineToggleSubtitle),
                  value: _isOnline,
                  onChanged: (v) => setState(() => _isOnline = v),
                ),
                if (_isOnline) ...[
                  TextFormField(
                    controller: _cvvController,
                    keyboardType: TextInputType.number,
                    maxLength: 3,
                    decoration: InputDecoration(
                      labelText: l10n.dynamicCvvOptionalLabel,
                      prefixIcon: const Icon(Icons.shield_outlined),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _submitting
                      ? null
                      : () async {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setState(() => _submitting = true);
                          await widget.onSimulate(
                            merchant: _merchantController.text.trim(),
                            category: _category,
                            amount: double.parse(_amountController.text.trim()),
                            isOnline: _isOnline,
                            dynamicCvv: _isOnline &&
                                    _cvvController.text.trim().isNotEmpty
                                ? _cvvController.text.trim()
                                : null,
                          );
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                  icon: const Icon(Icons.bolt_rounded),
                  label: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.simulatePurchase),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
