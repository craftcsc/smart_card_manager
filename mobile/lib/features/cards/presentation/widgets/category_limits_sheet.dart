import 'package:flutter/material.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/smart_card.dart';

class CategoryLimitsSheet extends StatefulWidget {
  const CategoryLimitsSheet({
    super.key,
    required this.card,
    required this.onSave,
  });

  final SmartCard card;
  final Future<void> Function(double monthlyLimit, List<CategoryLimit> limits)
      onSave;

  @override
  State<CategoryLimitsSheet> createState() => _CategoryLimitsSheetState();
}

class _CategoryLimitsSheetState extends State<CategoryLimitsSheet> {
  late double _monthlyLimit;
  late List<CategoryLimit> _limits;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _monthlyLimit = widget.card.monthlyLimit;
    _limits = List<CategoryLimit>.from(widget.card.categoryLimits);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final maxMonthly =
        widget.card.creditLimit > 1000 ? widget.card.creditLimit : 15000.0;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.categoryLimitsTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.monthlyLimitLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            _monthlyLimit,
                            currency: widget.card.currency,
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _monthlyLimit.clamp(500, maxMonthly),
                      min: 500,
                      max: maxMonthly,
                      divisions: 49,
                      onChanged: (v) =>
                          setState(() => _monthlyLimit = (v / 100).round() * 100.0),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _limits.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = _limits[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor:
                                    item.category.color.withValues(alpha: 0.14),
                                child: Icon(
                                  item.category.icon,
                                  size: 18,
                                  color: item.category.color,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.category.localizedLabel(l10n),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(
                                  item.monthlyLimit,
                                  currency: widget.card.currency,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Switch(
                                value: item.enabled,
                                onChanged: (enabled) {
                                  setState(() {
                                    _limits[index] =
                                        item.copyWith(enabled: enabled);
                                  });
                                },
                              ),
                            ],
                          ),
                          if (item.enabled)
                            Slider(
                              value: item.monthlyLimit.clamp(0, _monthlyLimit),
                              min: 0,
                              max: _monthlyLimit,
                              divisions: 40,
                              onChanged: (v) {
                                setState(() {
                                  _limits[index] = item.copyWith(
                                    monthlyLimit: (v / 50).round() * 50.0,
                                  );
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      await widget.onSave(_monthlyLimit, _limits);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
