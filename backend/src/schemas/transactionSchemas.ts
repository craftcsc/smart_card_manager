import { z } from 'zod';
import { spendingCategoryEnum } from './cardSchemas';

export const transactionsQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(10),
  cardId: z.string().optional(),
  category: spendingCategoryEnum.optional(),
  status: z.enum(['approved', 'declined', 'pending']).optional(),
  search: z.string().max(60).optional(),
});

export const analyticsQuerySchema = z.object({
  cardId: z.string().optional(),
});
