import { Router, Response } from 'express';
import { DataStore } from '../storage/dataStore';
import { CvvService } from '../services/cvvService';
import { BankingAuthorizationEngine } from '../services/authEngineService';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { validateBody } from '../middleware/validateMiddleware';
import {
  authorizePurchaseSchema,
  freezeCardSchema,
  generateCvvSchema,
  updateCardControlsSchema,
  updateCategoryLimitsSchema,
} from '../schemas/cardSchemas';
import { CardRecord, SpendingCategory } from '../types/models';

/**
 * Formats card payload with PCI-DSS-inspired PAN masking:
 * Never exposes full PAN over standard endpoints.
 */
function serializeCard(card: CardRecord) {
  const activeCvv =
    card.dynamicCvv && new Date(card.dynamicCvv.expiresAt).getTime() > Date.now()
      ? card.dynamicCvv
      : undefined;

  return {
    id: card.id,
    alias: card.alias,
    holderName: card.holderName,
    type: card.type,
    network: card.network,
    currency: card.currency,
    maskedPan: `•••• •••• •••• ${card.panLast4}`,
    panBin: card.panFirst6,
    panLast4: card.panLast4,
    expiryMonth: card.expiryMonth,
    expiryYear: card.expiryYear,
    creditLimit: card.creditLimit,
    currentBalance: card.currentBalance,
    availableCredit: Number(Math.max(0, card.creditLimit - card.currentBalance).toFixed(2)),
    monthlyLimit: card.monthlyLimit,
    isFrozen: card.isFrozen,
    contactlessEnabled: card.contactlessEnabled,
    onlinePaymentsEnabled: card.onlinePaymentsEnabled,
    internationalEnabled: card.internationalEnabled,
    categoryLimits: card.categoryLimits,
    dynamicCvv: activeCvv,
    themeColorHex: card.themeColorHex,
  };
}

export function createCardRoutes(
  store: DataStore,
  cvvService: CvvService,
  authEngine: BankingAuthorizationEngine
): Router {
  const router = Router();

  router.get('/', (req: AuthenticatedRequest, res: Response) => {
    const cards = store.getCardsByUser(req.user!.id).map(serializeCard);
    res.json({ cards });
  });

  router.get('/:cardId', (req: AuthenticatedRequest, res: Response) => {
    const card = store.findCardById(String(req.params.cardId), req.user!.id);
    if (!card) {
      res.status(404).json({
        error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
      });
      return;
    }
    res.json({ card: serializeCard(card) });
  });

  router.patch(
    '/:cardId/freeze',
    validateBody(freezeCardSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const card = store.findCardById(String(req.params.cardId), req.user!.id);
      if (!card) {
        res.status(404).json({
          error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
        });
        return;
      }

      const { isFrozen } = req.body as { isFrozen: boolean };
      const updated = store.updateCard({ ...card, isFrozen });
      res.json({
        card: serializeCard(updated),
        message: isFrozen
          ? 'Tarjeta congelada en tiempo real.'
          : 'Tarjeta descongelada y lista para operar.',
      });
    }
  );

  router.patch(
    '/:cardId/controls',
    validateBody(updateCardControlsSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const card = store.findCardById(String(req.params.cardId), req.user!.id);
      if (!card) {
        res.status(404).json({
          error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
        });
        return;
      }

      const body = req.body as {
        contactlessEnabled?: boolean;
        onlinePaymentsEnabled?: boolean;
        internationalEnabled?: boolean;
        monthlyLimit?: number;
      };

      const updated = store.updateCard({
        ...card,
        contactlessEnabled: body.contactlessEnabled ?? card.contactlessEnabled,
        onlinePaymentsEnabled: body.onlinePaymentsEnabled ?? card.onlinePaymentsEnabled,
        internationalEnabled: body.internationalEnabled ?? card.internationalEnabled,
        monthlyLimit: body.monthlyLimit ?? card.monthlyLimit,
      });

      res.json({ card: serializeCard(updated) });
    }
  );

  router.put(
    '/:cardId/limits',
    validateBody(updateCategoryLimitsSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const card = store.findCardById(String(req.params.cardId), req.user!.id);
      if (!card) {
        res.status(404).json({
          error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
        });
        return;
      }

      const { monthlyLimit, categoryLimits } = req.body as {
        monthlyLimit?: number;
        categoryLimits: Array<{
          category: SpendingCategory;
          monthlyLimit: number;
          enabled: boolean;
        }>;
      };

      const mergedMap = new Map(card.categoryLimits.map((c) => [c.category, c]));
      for (const incoming of categoryLimits) {
        mergedMap.set(incoming.category, incoming);
      }

      const updated = store.updateCard({
        ...card,
        monthlyLimit: monthlyLimit ?? card.monthlyLimit,
        categoryLimits: Array.from(mergedMap.values()),
      });

      res.json({
        card: serializeCard(updated),
        message: 'Límites de consumo actualizados correctamente.',
      });
    }
  );

  router.post(
    '/:cardId/cvv',
    validateBody(generateCvvSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const card = store.findCardById(String(req.params.cardId), req.user!.id);
      if (!card) {
        res.status(404).json({
          error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
        });
        return;
      }

      if (card.isFrozen) {
        res.status(409).json({
          error: {
            code: 'CARD_FROZEN',
            message: 'Descongela la tarjeta antes de generar un CVV dinámico.',
          },
        });
        return;
      }

      const { ttlSeconds } = req.body as { ttlSeconds?: number };
      const dynamicCvv = cvvService.generateDynamicCvv(ttlSeconds);
      const updated = store.updateCard({ ...card, dynamicCvv });

      res.status(201).json({
        dynamicCvv,
        card: serializeCard(updated),
      });
    }
  );

  router.post(
    '/:cardId/authorize',
    validateBody(authorizePurchaseSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const card = store.findCardById(String(req.params.cardId), req.user!.id);
      if (!card) {
        res.status(404).json({
          error: { code: 'CARD_NOT_FOUND', message: 'Tarjeta no encontrada.' },
        });
        return;
      }

      const { merchant, category, amount, isOnline, dynamicCvv } = req.body as {
        merchant: string;
        category: SpendingCategory;
        amount: number;
        isOnline: boolean;
        dynamicCvv?: string;
      };

      const result = authEngine.authorizePurchase({
        userId: req.user!.id,
        cardId: card.id,
        merchant,
        category,
        amount,
        isOnline,
        dynamicCvv,
      });

      res.status(result.approved ? 201 : 422).json({
        approved: result.approved,
        reasonCode: result.reasonCode,
        message: result.message,
        transaction: result.transaction,
        card: serializeCard(result.updatedCard),
      });
    }
  );

  return router;
}
