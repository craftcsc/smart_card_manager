export type CardType = 'credit' | 'debit';
export type CardNetwork = 'visa' | 'mastercard';
export type SpendingCategory =
  | 'food'
  | 'transport'
  | 'entertainment'
  | 'shopping'
  | 'health'
  | 'travel'
  | 'services';

export type TransactionStatus = 'approved' | 'declined' | 'pending';

export interface UserRecord {
  id: string;
  email: string;
  fullName: string;
  passwordHash: string;
  role: 'customer' | 'admin';
  biometricPinHash: string;
  createdAt: string;
}

export interface CategoryLimit {
  category: SpendingCategory;
  monthlyLimit: number;
  enabled: boolean;
}

export interface DynamicCvvRecord {
  code: string;
  expiresAt: string;
  ttlSeconds: number;
  generatedAt: string;
}

export interface CardRecord {
  id: string;
  userId: string;
  alias: string;
  holderName: string;
  type: CardType;
  network: CardNetwork;
  currency: string;
  /** Only stored encrypted/tokenized in real banking; here masked for API responses */
  panLast4: string;
  panFirst6: string;
  expiryMonth: number;
  expiryYear: number;
  creditLimit: number;
  currentBalance: number;
  monthlyLimit: number;
  isFrozen: boolean;
  contactlessEnabled: boolean;
  onlinePaymentsEnabled: boolean;
  internationalEnabled: boolean;
  categoryLimits: CategoryLimit[];
  dynamicCvv?: DynamicCvvRecord;
  themeColorHex: string;
  createdAt: string;
}

export interface TransactionRecord {
  id: string;
  userId: string;
  cardId: string;
  cardAlias: string;
  cardLast4: string;
  merchant: string;
  category: SpendingCategory;
  amount: number;
  currency: string;
  status: TransactionStatus;
  declineReason?: string;
  authorizationCode?: string;
  isOnline: boolean;
  createdAt: string;
}

export interface RefreshTokenRecord {
  tokenId: string;
  userId: string;
  tokenHash: string;
  expiresAt: string;
  revoked: boolean;
  createdAt: string;
}

export interface DatabaseSchema {
  users: UserRecord[];
  cards: CardRecord[];
  transactions: TransactionRecord[];
  refreshTokens: RefreshTokenRecord[];
}
