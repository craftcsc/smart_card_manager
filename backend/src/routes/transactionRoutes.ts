import { Router, Response } from 'express';
import { DataStore } from '../storage/dataStore';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { validateQuery } from '../middleware/validateMiddleware';
import { transactionsQuerySchema } from '../schemas/transactionSchemas';
import { SpendingCategory, TransactionStatus } from '../types/models';

export function createTransactionRoutes(store: DataStore): Router {
  const router = Router();

  router.get(
    '/',
    validateQuery(transactionsQuerySchema),
    (req: AuthenticatedRequest, res: Response) => {
      const { page, limit, cardId, category, status, search } = res.locals
        .validatedQuery as {
        page: number;
        limit: number;
        cardId?: string;
        category?: SpendingCategory;
        status?: TransactionStatus;
        search?: string;
      };

      let items = store.getTransactionsByUser(req.user!.id);

      if (cardId) {
        items = items.filter((tx) => tx.cardId === cardId);
      }
      if (category) {
        items = items.filter((tx) => tx.category === category);
      }
      if (status) {
        items = items.filter((tx) => tx.status === status);
      }
      if (search && search.trim().length > 0) {
        const q = search.trim().toLowerCase();
        items = items.filter(
          (tx) =>
            tx.merchant.toLowerCase().includes(q) ||
            tx.cardAlias.toLowerCase().includes(q) ||
            tx.category.toLowerCase().includes(q)
        );
      }

      const totalItems = items.length;
      const totalPages = Math.max(1, Math.ceil(totalItems / limit));
      const startIndex = (page - 1) * limit;
      const paginated = items.slice(startIndex, startIndex + limit);

      res.json({
        items: paginated,
        pagination: {
          page,
          limit,
          totalItems,
          totalPages,
          hasMore: page < totalPages,
        },
      });
    }
  );

  return router;
}
