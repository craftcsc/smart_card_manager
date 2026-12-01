import { Router, Response } from 'express';
import { DataStore, ALL_CATEGORIES } from '../storage/dataStore';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { validateQuery } from '../middleware/validateMiddleware';
import { analyticsQuerySchema } from '../schemas/transactionSchemas';
import { SpendingCategory } from '../types/models';

export function createAnalyticsRoutes(store: DataStore): Router {
  const router = Router();

  router.get(
    '/summary',
    validateQuery(analyticsQuerySchema),
    (req: AuthenticatedRequest, res: Response) => {
      const { cardId } = res.locals.validatedQuery as { cardId?: string };

      const userCards = store.getCardsByUser(req.user!.id);
      const selectedCards = cardId
        ? userCards.filter((c) => c.id === cardId)
        : userCards;

      const selectedCardIds = new Set(selectedCards.map((c) => c.id));
      const now = new Date();
      const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);

      const monthlyApprovedTxs = store
        .getTransactionsByUser(req.user!.id)
        .filter(
          (tx) =>
            selectedCardIds.has(tx.cardId) &&
            tx.status === 'approved' &&
            new Date(tx.createdAt) >= monthStart
        );

      const declinedCount = store
        .getTransactionsByUser(req.user!.id)
        .filter(
          (tx) =>
            selectedCardIds.has(tx.cardId) &&
            tx.status === 'declined' &&
            new Date(tx.createdAt) >= monthStart
        ).length;

      const totalBudget = selectedCards.reduce((sum, c) => sum + c.monthlyLimit, 0);
      const totalSpent = Number(
        monthlyApprovedTxs.reduce((sum, tx) => sum + tx.amount, 0).toFixed(2)
      );

      const categories = ALL_CATEGORIES.map((category: SpendingCategory) => {
        const configuredLimit = selectedCards.reduce((sum, card) => {
          const rule = card.categoryLimits.find((r) => r.category === category);
          return sum + (rule && rule.enabled ? rule.monthlyLimit : 0);
        }, 0);

        const spent = Number(
          monthlyApprovedTxs
            .filter((tx) => tx.category === category)
            .reduce((sum, tx) => sum + tx.amount, 0)
            .toFixed(2)
        );

        const transactionCount = monthlyApprovedTxs.filter(
          (tx) => tx.category === category
        ).length;

        const utilizationPercent =
          configuredLimit > 0
            ? Number(((spent / configuredLimit) * 100).toFixed(1))
            : spent > 0
              ? 100
              : 0;

        let alertLevel: 'ok' | 'warning' | 'exceeded' = 'ok';
        if (utilizationPercent >= 100) {
          alertLevel = 'exceeded';
        } else if (utilizationPercent >= 80) {
          alertLevel = 'warning';
        }

        return {
          category,
          spent,
          limit: configuredLimit,
          remaining: Number(Math.max(0, configuredLimit - spent).toFixed(2)),
          utilizationPercent,
          transactionCount,
          alertLevel,
        };
      });

      const utilizationPercent =
        totalBudget > 0 ? Number(((totalSpent / totalBudget) * 100).toFixed(1)) : 0;

      res.json({
        period: `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`,
        currency: selectedCards[0]?.currency ?? 'GTQ',
        totalSpent,
        totalBudget,
        remainingBudget: Number(Math.max(0, totalBudget - totalSpent).toFixed(2)),
        utilizationPercent,
        approvedTransactionsCount: monthlyApprovedTxs.length,
        declinedTransactionsCount: declinedCount,
        categories,
      });
    }
  );

  return router;
}
