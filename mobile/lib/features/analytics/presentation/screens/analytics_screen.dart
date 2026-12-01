import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cards/presentation/providers/cards_providers.dart';
import '../../domain/entities/budget_summary.dart';
import '../providers/analytics_providers.dart';
import '../widgets/budget_donut_chart.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncSummary = ref.watch(analyticsNotifierProvider);
    final cards = ref.watch(cardsNotifierProvider.select((s) => s.cards));
    final selectedCardId = ref.watch(analyticsSelectedCardIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analyticsTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () =>
                ref.read(analyticsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (cards.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.filterAll),
                    selected: selectedCardId == null,
                    onSelected: (_) => ref
                        .read(analyticsSelectedCardIdProvider.notifier)
                        .state = null,
                  ),
                  const SizedBox(width: 8),
                  for (final card in cards) ...[
                    ChoiceChip(
                      label: Text('${card.alias} ••${card.panLast4}'),
                      selected: selectedCardId == card.id,
                      onSelected: (_) => ref
                          .read(analyticsSelectedCardIdProvider.notifier)
                          .state = card.id,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          Expanded(
            child: asyncSummary.when(
              loading: () => LoadingStateView(
                message: l10n.loadingAnalyticsMessage,
              ),
              error: (err, _) => ErrorRetryView(
                message: err.toString().replaceFirst('Exception: ', ''),
                retryLabel: l10n.retry,
                onRetry: () =>
                    ref.read(analyticsNotifierProvider.notifier).refresh(),
              ),
              data: (summary) => _AnalyticsBody(summary: summary, l10n: l10n),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsBody extends ConsumerWidget {
  const _AnalyticsBody({
    required this.summary,
    required this.l10n,
  });

  final BudgetSummary summary;
  final AppLocalizations l10n;

  Color _alertColor(BudgetAlertLevel level) {
    return switch (level) {
      BudgetAlertLevel.ok => AppTheme.successGreen,
      BudgetAlertLevel.warning => AppTheme.warningAmber,
      BudgetAlertLevel.exceeded => AppTheme.dangerRed,
    };
  }

  String _alertLabel(BudgetAlertLevel level) {
    return switch (level) {
      BudgetAlertLevel.ok => l10n.budgetStatusOk,
      BudgetAlertLevel.warning => l10n.budgetStatusWarning,
      BudgetAlertLevel.exceeded => l10n.budgetStatusExceeded,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final overallColor = _alertColor(summary.overallAlertLevel);

    return RefreshIndicator(
      onRefresh: () => ref.read(analyticsNotifierProvider.notifier).refresh(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          final overviewCard = Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${l10n.periodLabel} ${summary.period}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Chip(
                        backgroundColor: overallColor.withValues(alpha: 0.14),
                        side: BorderSide.none,
                        label: Text(
                          _alertLabel(summary.overallAlertLevel),
                          style: TextStyle(
                            color: overallColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BudgetDonutChart(
                    categories: summary.categories,
                    centerTitle: '${summary.utilizationPercent}%',
                    centerSubtitle: l10n.totalBudgetLabel,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _KpiBox(
                          label: l10n.totalSpentLabel,
                          value: CurrencyFormatter.format(
                            summary.totalSpent,
                            currency: summary.currency,
                          ),
                          accent: overallColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _KpiBox(
                          label: l10n.remainingBudgetLabel,
                          value: CurrencyFormatter.format(
                            summary.remainingBudget,
                            currency: summary.currency,
                          ),
                          accent: AppTheme.tealAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${l10n.approvedCountLabel}: ${summary.approvedTransactionsCount}',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '${l10n.declinedCountLabel}: ${summary.declinedTransactionsCount}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.dangerRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          final categoriesList = Column(
            children: summary.categories.map((cat) {
              final color = _alertColor(cat.alertLevel);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                cat.category.color.withValues(alpha: 0.14),
                            child: Icon(
                              cat.category.icon,
                              size: 18,
                              color: cat.category.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.category.localizedLabel(l10n),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${cat.transactionCount} ${l10n.transactionsCountSuffix}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${CurrencyFormatter.format(cat.spent, currency: summary.currency)} / ${CurrencyFormatter.format(cat.limit, currency: summary.currency)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${cat.utilizationPercent}% · ${_alertLabel(cat.alertLevel)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: cat.progressFraction,
                          minHeight: 8,
                          color: color,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: overviewCard),
                    const SizedBox(width: 18),
                    Expanded(flex: 7, child: categoriesList),
                  ],
                )
              else ...[
                overviewCard,
                const SizedBox(height: 16),
                categoriesList,
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
