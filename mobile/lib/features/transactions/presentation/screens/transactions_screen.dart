import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_meta.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/card_transaction.dart';
import '../providers/transactions_providers.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 220) {
      unawaited(ref.read(transactionsNotifierProvider.notifier).loadNextPage());
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(
        ref.read(transactionsNotifierProvider.notifier).setSearchQuery(value),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(transactionsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionsTitle),
        actions: [
          IconButton(
            tooltip: l10n.retry,
            onPressed: () => ref
                .read(transactionsNotifierProvider.notifier)
                .refresh(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          unawaited(
                            ref
                                .read(transactionsNotifierProvider.notifier)
                                .setSearchQuery(''),
                          );
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l10n.filterAll),
                  selected: state.filter.status == null,
                  onSelected: (_) => ref
                      .read(transactionsNotifierProvider.notifier)
                      .setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.statusApproved),
                  selected: state.filter.status == TransactionStatus.approved,
                  onSelected: (_) => ref
                      .read(transactionsNotifierProvider.notifier)
                      .setStatusFilter(TransactionStatus.approved),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.statusDeclined),
                  selected: state.filter.status == TransactionStatus.declined,
                  onSelected: (_) => ref
                      .read(transactionsNotifierProvider.notifier)
                      .setStatusFilter(TransactionStatus.declined),
                ),
                const SizedBox(width: 12),
                for (final category in SpendingCategory.values) ...[
                  FilterChip(
                    avatar: Icon(category.icon, size: 16, color: category.color),
                    label: Text(category.localizedLabel(l10n)),
                    selected: state.filter.category == category,
                    onSelected: (selected) => ref
                        .read(transactionsNotifierProvider.notifier)
                        .setCategoryFilter(selected ? category : null),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          if (state.fromCache)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.warningAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cached_rounded,
                    size: 18,
                    color: AppTheme.warningAmber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.offlineCacheBanner,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildListBody(context, state, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    TransactionsState state,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return LoadingStateView(message: l10n.loadingTransactionsMessage);
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return ErrorRetryView(
        message: state.errorMessage!,
        retryLabel: l10n.retry,
        onRetry: () => ref
            .read(transactionsNotifierProvider.notifier)
            .refresh(forceRefresh: true),
      );
    }

    if (state.items.isEmpty) {
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: l10n.noTransactions,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref
          .read(transactionsNotifierProvider.notifier)
          .refresh(forceRefresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: state.isFetchingMore
                    ? const CircularProgressIndicator(strokeWidth: 2.5)
                    : OutlinedButton(
                        onPressed: () => ref
                            .read(transactionsNotifierProvider.notifier)
                            .loadNextPage(),
                        child: Text(l10n.loadMore),
                      ),
              ),
            );
          }

          final tx = state.items[index];
          return _TransactionTile(tx: tx, l10n: l10n);
        },
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.tx,
    required this.l10n,
  });

  final CardTransaction tx;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDeclined = tx.status == TransactionStatus.declined;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: tx.category.color.withValues(alpha: 0.14),
          child: Icon(tx.category.icon, color: tx.category.color),
        ),
        title: Text(
          tx.merchant,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '${tx.category.localizedLabel(l10n)} · ••${tx.cardLast4} · ${tx.isOnline ? l10n.channelOnline : l10n.channelInPerson}',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              CurrencyFormatter.formatDateTime(tx.createdAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (isDeclined && tx.declineReason != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${l10n.declineReasonPrefix}: ${tx.declineReason}',
                  style: const TextStyle(
                    color: AppTheme.dangerRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(tx.amount, currency: tx.currency),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                decoration: isDeclined ? TextDecoration.lineThrough : null,
                color: isDeclined ? AppTheme.dangerRed : null,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: (isDeclined ? AppTheme.dangerRed : AppTheme.successGreen)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isDeclined ? l10n.statusDeclined : l10n.statusApproved,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color:
                      isDeclined ? AppTheme.dangerRed : AppTheme.successGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
