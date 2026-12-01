import { z } from 'zod';

export const spendingCategoryEnum = z.enum([
  'food',
  'transport',
  'entertainment',
  'shopping',
  'health',
  'travel',
  'services',
]);

export const freezeCardSchema = z.object({
  isFrozen: z.boolean(),
});

export const updateCardControlsSchema = z.object({
  contactlessEnabled: z.boolean().optional(),
  onlinePaymentsEnabled: z.boolean().optional(),
  internationalEnabled: z.boolean().optional(),
  monthlyLimit: z.number().positive().max(100000).optional(),
});

export const updateCategoryLimitsSchema = z.object({
  monthlyLimit: z.number().positive().max(100000).optional(),
  categoryLimits: z
    .array(
      z.object({
        category: spendingCategoryEnum,
        monthlyLimit: z.number().min(0).max(100000),
        enabled: z.boolean(),
      })
    )
    .min(1),
});

export const generateCvvSchema = z.object({
  ttlSeconds: z.number().int().min(30).max(300).optional(),
});

export const authorizePurchaseSchema = z.object({
  merchant: z.string().min(2, 'Nombre de comercio requerido').max(80),
  category: spendingCategoryEnum,
  amount: z.number().positive('El monto debe ser mayor a 0').max(100000),
  isOnline: z.boolean().default(true),
  dynamicCvv: z
    .string()
    .regex(/^\d{3}$/, 'El CVV debe tener 3 dígitos')
    .optional(),
});
