import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/security_confirmation_dialog.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/smart_card.dart';
import '../providers/cards_providers.dart';
import '../widgets/bank_card_widget.dart';
import '../widgets/category_limits_sheet.dart';
import '../widgets/purchase_simulator_sheet.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  Future<bool> _confirmBankingAction(
    BuildContext context,
    WidgetRef ref,
  ) {
    return confirmSensitiveAction(
      context: context,
      ref: ref,
      verifyPin: (pin) =>
          ref.read(authNotifierProvider.notifier).verifySecurityPin(pin),
    );
  }

  void _showSnack(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.dangerRed : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(cardsNotifierProvider);
    final selectedCard = state.selectedCard;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cardsTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () => ref
                .read(cardsNotifierProvider.notifier)
                .loadCards(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && state.cards.isEmpty) {
            return LoadingStateView(message: l10n.loadingCardsMessage);
          }

          if (state.errorMessage != null && state.cards.isEmpty) {
            return ErrorRetryView(
              message: state.errorMessage!,
              retryLabel: l10n.retry,
              onRetry: () => ref
                  .read(cardsNotifierProvider.notifier)
                  .loadCards(forceRefresh: true),
            );
          }

          if (selectedCard == null) {
            return EmptyStateView(
              icon: Icons.credit_card_off_outlined,
              title: l10n.noCardsFound,
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;

              final cardColumn = _buildCardPanel(
                context,
                ref,
                state,
                selectedCard,
                l10n,
              );
              final controlsColumn = _buildControlsPanel(
                context,
                ref,
                state,
                selectedCard,
                l10n,
              );

              return RefreshIndicator(
                onRefresh: () => ref
                    .read(cardsNotifierProvider.notifier)
                    .loadCards(forceRefresh: true),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.fromCache)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.warningAmber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.offline_bolt_outlined,
                              color: AppTheme.warningAmber,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(l10n.offlineCacheBanner)),
                          ],
                        ),
                      ),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: cardColumn),
                          const SizedBox(width: 20),
                          Expanded(flex: 6, child: controlsColumn),
                        ],
                      )
                    else ...[
                      cardColumn,
                      const SizedBox(height: 18),
                      controlsColumn,
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCardPanel(
    BuildContext context,
    WidgetRef ref,
    CardsState state,
    SmartCard selectedCard,
    AppLocalizations l10n,
  ) {
    final isRevealed = state.revealedCardIds.contains(selectedCard.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card selector chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < state.cards.length; i++) ...[
                ChoiceChip(
                  selected: i == state.selectedIndex,
                  label: Text(
                    '${state.cards[i].alias} ••${state.cards[i].panLast4}',
                  ),
                  onSelected: (_) =>
                      ref.read(cardsNotifierProvider.notifier).selectCard(i),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        BankCardWidget(
          card: selectedCard,
          isPanRevealed: isRevealed,
          onToggleReveal: () async {
            if (isRevealed) {
              ref
                  .read(cardsNotifierProvider.notifier)
                  .setPanReveal(selectedCard.id, false);
              return;
            }
            final confirmed = await _confirmBankingAction(context, ref);
            if (!confirmed || !context.mounted) return;
            ref
                .read(cardsNotifierProvider.notifier)
                .setPanReveal(selectedCard.id, true);
            _showSnack(context, l10n.panAutoHideNotice);
          },
        ),
        const SizedBox(height: 14),
        // Quick action buttons
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: selectedCard.isFrozen
                    ? AppTheme.tealAccent
                    : AppTheme.dangerRed,
              ),
              onPressed: state.isActionInProgress
                  ? null
                  : () async {
                      final confirmed =
                          await _confirmBankingAction(context, ref);
                      if (!confirmed || !context.mounted) return;
                      final err = await ref
                          .read(cardsNotifierProvider.notifier)
                          .toggleFreeze(
                            selectedCard.id,
                            !selectedCard.isFrozen,
                          );
                      if (!context.mounted) return;
                      if (err != null) {
                        _showSnack(context, err, isError: true);
                      } else {
                        _showSnack(
                          context,
                          selectedCard.isFrozen
                              ? l10n.cardUnfrozenSuccess
                              : l10n.cardFrozenSuccess,
                        );
                      }
                    },
              icon: Icon(
                selectedCard.isFrozen
                    ? Icons.lock_open_rounded
                    : Icons.ac_unit_rounded,
              ),
              label: Text(
                selectedCard.isFrozen ? l10n.unfreezeCard : l10n.freezeCard,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: state.isActionInProgress
                  ? null
                  : () async {
                      final confirmed =
                          await _confirmBankingAction(context, ref);
                      if (!confirmed || !context.mounted) return;
                      final err = await ref
                          .read(cardsNotifierProvider.notifier)
                          .generateDynamicCvv(selectedCard.id);
                      if (!context.mounted) return;
                      if (err != null) {
                        _showSnack(context, err, isError: true);
                      } else {
                        _showSnack(context, l10n.cvvGeneratedSuccess);
                      }
                    },
              icon: const Icon(Icons.password_rounded),
              label: Text(l10n.generateCvv),
            ),
            OutlinedButton.icon(
              onPressed: state.isActionInProgress
                  ? null
                  : () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => PurchaseSimulatorSheet(
                          card: selectedCard,
                          onSimulate: ({
                            required merchant,
                            required category,
                            required amount,
                            required isOnline,
                            dynamicCvv,
                          }) async {
                            final res = await ref
                                .read(cardsNotifierProvider.notifier)
                                .simulatePurchase(
                                  cardId: selectedCard.id,
                                  merchant: merchant,
                                  category: category,
                                  amount: amount,
                                  isOnline: isOnline,
                                  dynamicCvv: dynamicCvv,
                                );
                            if (!context.mounted) return;
                            if (res.error != null) {
                              _showSnack(context, res.error!, isError: true);
                            } else if (res.outcome != null) {
                              final o = res.outcome!;
                              _showSnack(
                                context,
                                o.approved
                                    ? '✅ APROBADA (${o.authorizationCode}): ${o.message}'
                                    : '🚫 RECHAZADA (${o.reasonCode}): ${o.message}',
                                isError: !o.approved,
                              );
                            }
                          },
                        ),
                      );
                    },
              icon: const Icon(Icons.bolt_rounded),
              label: Text(l10n.simulatePurchase),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlsPanel(
    BuildContext context,
    WidgetRef ref,
    CardsState state,
    SmartCard card,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  l10n.realtimeSecurityControlsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.shopping_cart_checkout_rounded),
                title: Text(l10n.onlinePaymentsLabel),
                value: card.onlinePaymentsEnabled,
                onChanged: state.isActionInProgress
                    ? null
                    : (v) async {
                        final err = await ref
                            .read(cardsNotifierProvider.notifier)
                            .updateControls(
                              cardId: card.id,
                              onlinePaymentsEnabled: v,
                            );
                        if (err != null && context.mounted) {
                          _showSnack(context, err, isError: true);
                        }
                      },
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.contactless_outlined),
                title: Text(l10n.contactlessPaymentsLabel),
                value: card.contactlessEnabled,
                onChanged: state.isActionInProgress
                    ? null
                    : (v) async {
                        final err = await ref
                            .read(cardsNotifierProvider.notifier)
                            .updateControls(
                              cardId: card.id,
                              contactlessEnabled: v,
                            );
                        if (err != null && context.mounted) {
                          _showSnack(context, err, isError: true);
                        }
                      },
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.public_rounded),
                title: Text(l10n.internationalPaymentsLabel),
                value: card.internationalEnabled,
                onChanged: state.isActionInProgress
                    ? null
                    : (v) async {
                        final err = await ref
                            .read(cardsNotifierProvider.notifier)
                            .updateControls(
                              cardId: card.id,
                              internationalEnabled: v,
                            );
                        if (err != null && context.mounted) {
                          _showSnack(context, err, isError: true);
                        }
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.categoryLimitsTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${l10n.monthlyLimitLabel}: ${CurrencyFormatter.format(card.monthlyLimit, currency: card.currency)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: state.isActionInProgress
                          ? null
                          : () async {
                              final confirmed =
                                  await _confirmBankingAction(context, ref);
                              if (!confirmed || !context.mounted) return;
                              await showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) => CategoryLimitsSheet(
                                  card: card,
                                  onSave: (monthlyLimit, limits) async {
                                    final err = await ref
                                        .read(cardsNotifierProvider.notifier)
                                        .updateCategoryLimits(
                                          cardId: card.id,
                                          monthlyLimit: monthlyLimit,
                                          categoryLimits: limits,
                                        );
                                    if (!context.mounted) return;
                                    if (err != null) {
                                      _showSnack(context, err, isError: true);
                                    } else {
                                      _showSnack(
                                        context,
                                        l10n.limitsUpdatedSuccess,
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                      icon: const Icon(Icons.tune_rounded),
                      label: Text(l10n.editLimits),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: card.categoryLimits.map((limit) {
                    return Chip(
                      avatar: Icon(
                        limit.category.icon,
                        size: 16,
                        color: limit.enabled
                            ? limit.category.color
                            : theme.colorScheme.outline,
                      ),
                      label: Text(
                        limit.enabled
                            ? '${limit.category.localizedLabel(l10n)}: ${CurrencyFormatter.format(limit.monthlyLimit, currency: card.currency)}'
                            : '${limit.category.localizedLabel(l10n)}: ${l10n.categoryBlockedLabel}',
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
