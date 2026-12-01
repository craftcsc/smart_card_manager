import { v4 as uuidv4 } from 'uuid';
import { DataStore } from '../storage/dataStore';
import { CvvService } from './cvvService';
import {
  CardRecord,
  SpendingCategory,
  TransactionRecord,
} from '../types/models';

export interface AuthorizationRequest {
  userId: string;
  cardId: string;
  merchant: string;
  category: SpendingCategory;
  amount: number;
  isOnline: boolean;
  dynamicCvv?: string;
}

export interface AuthorizationResult {
  approved: boolean;
  reasonCode:
    | 'APPROVED'
    | 'CARD_FROZEN'
    | 'ONLINE_PAYMENTS_DISABLED'
    | 'CVV_NOT_GENERATED'
    | 'CVV_EXPIRED'
    | 'CVV_INVALID'
    | 'CATEGORY_DISABLED'
    | 'CATEGORY_LIMIT_EXCEEDED'
    | 'MONTHLY_LIMIT_EXCEEDED'
    | 'INSUFFICIENT_CREDIT_LIMIT';
  message: string;
  transaction: TransactionRecord;
  updatedCard: CardRecord;
}

export class BankingAuthorizationEngine {
  constructor(
    private readonly store: DataStore,
    private readonly cvvService: CvvService
  ) {}

  authorizePurchase(req: AuthorizationRequest): AuthorizationResult {
    const card = this.store.findCardById(req.cardId, req.userId);
    if (!card) {
      throw new Error('CARD_NOT_FOUND');
    }

    const now = new Date();
    const currentMonthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const userTxs = this.store.getTransactionsByUser(req.userId);
    const monthlyCardApproved = userTxs.filter(
      (tx) =>
        tx.cardId === card.id &&
        tx.status === 'approved' &&
        new Date(tx.createdAt) >= currentMonthStart
    );

    const monthlyCardSpent = monthlyCardApproved.reduce((sum, tx) => sum + tx.amount, 0);
    const monthlyCategorySpent = monthlyCardApproved
      .filter((tx) => tx.category === req.category)
      .reduce((sum, tx) => sum + tx.amount, 0);

    const categoryRule = card.categoryLimits.find((c) => c.category === req.category);

    let reasonCode: AuthorizationResult['reasonCode'] = 'APPROVED';
    let message = 'Transacción autorizada por reglas bancarias BAM.';

    // Rule 1: Card frozen check
    if (card.isFrozen) {
      reasonCode = 'CARD_FROZEN';
      message = 'Tarjeta congelada temporalmente. Descongélala para autorizar consumos.';
    }
    // Rule 2: Online channel toggle + Dynamic CVV TTL verification
    else if (req.isOnline && !card.onlinePaymentsEnabled) {
      reasonCode = 'ONLINE_PAYMENTS_DISABLED';
      message = 'Compras en línea deshabilitadas para esta tarjeta.';
    } else if (req.isOnline && req.dynamicCvv !== undefined && req.dynamicCvv.trim() !== '') {
      const cvvCheck = this.cvvService.isDynamicCvvValid(card.dynamicCvv, req.dynamicCvv.trim());
      if (!cvvCheck.valid) {
        reasonCode = cvvCheck.reason ?? 'CVV_INVALID';
        message =
          reasonCode === 'CVV_EXPIRED'
            ? 'El CVV dinámico expiró (TTL vencido). Genera uno nuevo.'
            : reasonCode === 'CVV_NOT_GENERATED'
              ? 'No existe un CVV dinámico activo para esta tarjeta.'
              : 'El CVV dinámico ingresado no coincide.';
      }
    }
    // Rule 3: Category enabled & category monthly spending limit
    else if (categoryRule && !categoryRule.enabled) {
      reasonCode = 'CATEGORY_DISABLED';
      message = `Los consumos en la categoría "${req.category}" están bloqueados.`;
    } else if (
      categoryRule &&
      monthlyCategorySpent + req.amount > categoryRule.monthlyLimit
    ) {
      reasonCode = 'CATEGORY_LIMIT_EXCEEDED';
      const remaining = Math.max(0, categoryRule.monthlyLimit - monthlyCategorySpent);
      message = `Excede el límite mensual de la categoría "${req.category}" (disponible: ${card.currency} ${remaining.toFixed(2)}).`;
    }
    // Rule 4: Card monthly limit
    else if (monthlyCardSpent + req.amount > card.monthlyLimit) {
      reasonCode = 'MONTHLY_LIMIT_EXCEEDED';
      const remaining = Math.max(0, card.monthlyLimit - monthlyCardSpent);
      message = `Excede el límite mensual configurado de la tarjeta (disponible: ${card.currency} ${remaining.toFixed(2)}).`;
    }
    // Rule 5: Total credit/account limit
    else if (card.currentBalance + req.amount > card.creditLimit) {
      reasonCode = 'INSUFFICIENT_CREDIT_LIMIT';
      message = 'Saldo o línea de crédito insuficiente para completar la operación.';
    }

    const approved = reasonCode === 'APPROVED';

    const tx: TransactionRecord = {
      id: `tx_${uuidv4().slice(0, 8)}`,
      userId: req.userId,
      cardId: card.id,
      cardAlias: card.alias,
      cardLast4: card.panLast4,
      merchant: req.merchant.trim(),
      category: req.category,
      amount: Number(req.amount.toFixed(2)),
      currency: card.currency,
      status: approved ? 'approved' : 'declined',
      declineReason: approved ? undefined : reasonCode,
      authorizationCode: approved
        ? `AUTH${Math.floor(100000 + Math.random() * 900000)}`
        : undefined,
      isOnline: req.isOnline,
      createdAt: now.toISOString(),
    };

    this.store.addTransaction(tx);

    let updatedCard = card;
    if (approved) {
      updatedCard = this.store.updateCard({
        ...card,
        currentBalance: Number((card.currentBalance + tx.amount).toFixed(2)),
      });
    }

    return {
      approved,
      reasonCode,
      message,
      transaction: tx,
      updatedCard,
    };
  }
}
