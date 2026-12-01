import fs from 'fs';
import path from 'path';
import bcrypt from 'bcryptjs';
import {
  CardRecord,
  DatabaseSchema,
  RefreshTokenRecord,
  SpendingCategory,
  TransactionRecord,
  UserRecord,
} from '../types/models';

export const ALL_CATEGORIES: SpendingCategory[] = [
  'food',
  'transport',
  'entertainment',
  'shopping',
  'health',
  'travel',
  'services',
];

function buildSeedData(): DatabaseSchema {
  const now = new Date();
  const daysAgo = (days: number, hoursOffset = 0): string => {
    const d = new Date(now.getTime() - days * 86400000 - hoursOffset * 3600000);
    return d.toISOString();
  };

  const demoUserId = 'usr_bam_001';
  const passwordHash = bcrypt.hashSync('Bam2026!', 10);
  const biometricPinHash = bcrypt.hashSync('1234', 10);

  const users: UserRecord[] = [
    {
      id: demoUserId,
      email: 'cliente@bam.com.gt',
      fullName: 'Estuardo Santos',
      passwordHash,
      role: 'customer',
      biometricPinHash,
      createdAt: daysAgo(90),
    },
  ];

  const cards: CardRecord[] = [
    {
      id: 'card_visa_001',
      userId: demoUserId,
      alias: 'BAM Visa Infinite',
      holderName: 'ESTUARDO SANTOS',
      type: 'credit',
      network: 'visa',
      currency: 'GTQ',
      panFirst6: '453289',
      panLast4: '4821',
      expiryMonth: 9,
      expiryYear: 2029,
      creditLimit: 25000,
      currentBalance: 4865.5,
      monthlyLimit: 12000,
      isFrozen: false,
      contactlessEnabled: true,
      onlinePaymentsEnabled: true,
      internationalEnabled: true,
      themeColorHex: '0xFF0A1E3D',
      categoryLimits: [
        { category: 'food', monthlyLimit: 2000, enabled: true },
        { category: 'transport', monthlyLimit: 1200, enabled: true },
        { category: 'entertainment', monthlyLimit: 800, enabled: true },
        { category: 'shopping', monthlyLimit: 2500, enabled: true },
        { category: 'health', monthlyLimit: 1500, enabled: true },
        { category: 'travel', monthlyLimit: 3000, enabled: true },
        { category: 'services', monthlyLimit: 1000, enabled: true },
      ],
      createdAt: daysAgo(180),
    },
    {
      id: 'card_mc_002',
      userId: demoUserId,
      alias: 'BAM Mastercard Débito',
      holderName: 'ESTUARDO SANTOS',
      type: 'debit',
      network: 'mastercard',
      currency: 'GTQ',
      panFirst6: '541275',
      panLast4: '9104',
      expiryMonth: 4,
      expiryYear: 2028,
      creditLimit: 15000,
      currentBalance: 2140.0,
      monthlyLimit: 8000,
      isFrozen: false,
      contactlessEnabled: true,
      onlinePaymentsEnabled: true,
      internationalEnabled: false,
      themeColorHex: '0xFF143A52',
      categoryLimits: [
        { category: 'food', monthlyLimit: 1500, enabled: true },
        { category: 'transport', monthlyLimit: 1000, enabled: true },
        { category: 'entertainment', monthlyLimit: 600, enabled: true },
        { category: 'shopping', monthlyLimit: 1500, enabled: true },
        { category: 'health', monthlyLimit: 1000, enabled: true },
        { category: 'travel', monthlyLimit: 1200, enabled: true },
        { category: 'services', monthlyLimit: 1200, enabled: true },
      ],
      createdAt: daysAgo(120),
    },
    {
      id: 'card_visa_003',
      userId: demoUserId,
      alias: 'BAM Digital Compras',
      holderName: 'ESTUARDO SANTOS',
      type: 'credit',
      network: 'visa',
      currency: 'GTQ',
      panFirst6: '491610',
      panLast4: '3370',
      expiryMonth: 11,
      expiryYear: 2027,
      creditLimit: 6000,
      currentBalance: 640.0,
      monthlyLimit: 3500,
      isFrozen: true,
      contactlessEnabled: false,
      onlinePaymentsEnabled: true,
      internationalEnabled: true,
      themeColorHex: '0xFF2B2D42',
      categoryLimits: [
        { category: 'food', monthlyLimit: 500, enabled: true },
        { category: 'transport', monthlyLimit: 400, enabled: true },
        { category: 'entertainment', monthlyLimit: 500, enabled: true },
        { category: 'shopping', monthlyLimit: 1000, enabled: true },
        { category: 'health', monthlyLimit: 300, enabled: true },
        { category: 'travel', monthlyLimit: 500, enabled: true },
        { category: 'services', monthlyLimit: 300, enabled: true },
      ],
      createdAt: daysAgo(60),
    },
  ];

  const seedTxDefs: Array<{
    cardId: string;
    merchant: string;
    category: SpendingCategory;
    amount: number;
    status: 'approved' | 'declined';
    declineReason?: string;
    isOnline: boolean;
    daysBack: number;
  }> = [
    { cardId: 'card_visa_001', merchant: 'Supermercado La Torre', category: 'food', amount: 645.5, status: 'approved', isOnline: false, daysBack: 0 },
    { cardId: 'card_visa_001', merchant: 'Uber Guatemala', category: 'transport', amount: 128.0, status: 'approved', isOnline: true, daysBack: 0 },
    { cardId: 'card_mc_002', merchant: 'Café Barista Zona 10', category: 'food', amount: 145.0, status: 'approved', isOnline: false, daysBack: 1 },
    { cardId: 'card_visa_001', merchant: 'Cemaco Online', category: 'shopping', amount: 1420.0, status: 'approved', isOnline: true, daysBack: 1 },
    { cardId: 'card_visa_001', merchant: 'Netflix Premium', category: 'entertainment', amount: 119.0, status: 'approved', isOnline: true, daysBack: 2 },
    { cardId: 'card_mc_002', merchant: 'Gasolinera Shell', category: 'transport', amount: 420.0, status: 'approved', isOnline: false, daysBack: 2 },
    { cardId: 'card_visa_001', merchant: 'Farmacias Galeno', category: 'health', amount: 385.0, status: 'approved', isOnline: false, daysBack: 3 },
    { cardId: 'card_visa_003', merchant: 'Amazon Marketplace', category: 'shopping', amount: 890.0, status: 'declined', declineReason: 'CARD_FROZEN', isOnline: true, daysBack: 3 },
    { cardId: 'card_visa_001', merchant: 'Restaurante Kloster', category: 'food', amount: 520.0, status: 'approved', isOnline: false, daysBack: 4 },
    { cardId: 'card_mc_002', merchant: 'EEGSA Energía Eléctrica', category: 'services', amount: 560.0, status: 'approved', isOnline: true, daysBack: 4 },
    { cardId: 'card_visa_001', merchant: 'Cinépolis VIP Cayalá', category: 'entertainment', amount: 310.0, status: 'approved', isOnline: false, daysBack: 5 },
    { cardId: 'card_visa_001', merchant: 'Copa Airlines', category: 'travel', amount: 1950.0, status: 'approved', isOnline: true, daysBack: 6 },
    { cardId: 'card_mc_002', merchant: 'Tigo Hogar Fibra', category: 'services', amount: 399.0, status: 'approved', isOnline: true, daysBack: 7 },
    { cardId: 'card_visa_001', merchant: 'Zara Miraflores', category: 'shopping', amount: 865.0, status: 'approved', isOnline: false, daysBack: 8 },
    { cardId: 'card_visa_003', merchant: 'Spotify Duo', category: 'entertainment', amount: 75.0, status: 'approved', isOnline: true, daysBack: 9 },
    { cardId: 'card_mc_002', merchant: 'PedidosYa Market', category: 'food', amount: 280.0, status: 'approved', isOnline: true, daysBack: 10 },
    { cardId: 'card_visa_001', merchant: 'Hospital Herrera Llerandi', category: 'health', amount: 650.0, status: 'approved', isOnline: false, daysBack: 11 },
    { cardId: 'card_visa_001', merchant: 'Spotify & Apple Cloud', category: 'entertainment', amount: 260.0, status: 'approved', isOnline: true, daysBack: 12 },
    { cardId: 'card_mc_002', merchant: 'Waze Carpool / Peaje VAS', category: 'transport', amount: 195.0, status: 'approved', isOnline: false, daysBack: 13 },
    { cardId: 'card_visa_001', merchant: 'Starbucks Fontabella', category: 'food', amount: 195.0, status: 'approved', isOnline: false, daysBack: 14 },
    { cardId: 'card_visa_001', merchant: 'Simán Oakland Mall', category: 'shopping', amount: 495.0, status: 'approved', isOnline: false, daysBack: 15 },
    { cardId: 'card_mc_002', merchant: 'Farmacia Meykos', category: 'health', amount: 141.0, status: 'approved', isOnline: false, daysBack: 16 },
    { cardId: 'card_visa_001', merchant: 'PedidosYa Cena', category: 'food', amount: 310.0, status: 'approved', isOnline: true, daysBack: 17 },
    { cardId: 'card_visa_003', merchant: 'Steam Store', category: 'entertainment', amount: 245.0, status: 'approved', isOnline: true, daysBack: 18 },
    { cardId: 'card_visa_001', merchant: 'Airbnb Antigua', category: 'travel', amount: 820.0, status: 'approved', isOnline: true, daysBack: 19 },
    { cardId: 'card_mc_002', merchant: 'Walmart Roosevelt', category: 'food', amount: 520.0, status: 'approved', isOnline: false, daysBack: 20 },
  ];

  const cardById = new Map(cards.map((c) => [c.id, c]));
  const transactions: TransactionRecord[] = seedTxDefs.map((tx, idx) => {
    const card = cardById.get(tx.cardId)!;
    return {
      id: `tx_${String(1000 + idx)}`,
      userId: demoUserId,
      cardId: card.id,
      cardAlias: card.alias,
      cardLast4: card.panLast4,
      merchant: tx.merchant,
      category: tx.category,
      amount: tx.amount,
      currency: card.currency,
      status: tx.status,
      declineReason: tx.declineReason,
      authorizationCode: tx.status === 'approved' ? `AUTH${900100 + idx}` : undefined,
      isOnline: tx.isOnline,
      createdAt: daysAgo(tx.daysBack, idx % 6),
    };
  });

  return {
    users,
    cards,
    transactions,
    refreshTokens: [],
  };
}

export class DataStore {
  private data: DatabaseSchema;
  private readonly filePath?: string;

  constructor(options?: { filePath?: string; persist?: boolean }) {
    const persist = options?.persist ?? true;
    this.filePath = persist ? options?.filePath : undefined;

    if (this.filePath && fs.existsSync(this.filePath)) {
      try {
        const raw = fs.readFileSync(this.filePath, 'utf-8');
        this.data = JSON.parse(raw) as DatabaseSchema;
      } catch {
        this.data = buildSeedData();
        this.save();
      }
    } else {
      this.data = buildSeedData();
      this.save();
    }
  }

  private save(): void {
    if (!this.filePath) return;
    const dir = path.dirname(this.filePath);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    const tmpPath = `${this.filePath}.tmp`;
    fs.writeFileSync(tmpPath, JSON.stringify(this.data, null, 2), 'utf-8');
    fs.renameSync(tmpPath, this.filePath);
  }

  resetToSeed(): void {
    this.data = buildSeedData();
    this.save();
  }

  // Users
  findUserByEmail(email: string): UserRecord | undefined {
    const normalized = email.trim().toLowerCase();
    return this.data.users.find((u) => u.email.toLowerCase() === normalized);
  }

  findUserById(id: string): UserRecord | undefined {
    return this.data.users.find((u) => u.id === id);
  }

  addUser(user: UserRecord): UserRecord {
    this.data.users.push(user);
    this.save();
    return user;
  }

  // Cards
  getCardsByUser(userId: string): CardRecord[] {
    return this.data.cards.filter((c) => c.userId === userId);
  }

  findCardById(cardId: string, userId: string): CardRecord | undefined {
    return this.data.cards.find((c) => c.id === cardId && c.userId === userId);
  }

  addCard(card: CardRecord): CardRecord {
    this.data.cards.push(card);
    this.save();
    return card;
  }

  updateCard(updated: CardRecord): CardRecord {
    const idx = this.data.cards.findIndex((c) => c.id === updated.id);
    if (idx !== -1) {
      this.data.cards[idx] = updated;
      this.save();
    }
    return updated;
  }

  // Transactions
  getTransactionsByUser(userId: string): TransactionRecord[] {
    return this.data.transactions
      .filter((t) => t.userId === userId)
      .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());
  }

  addTransaction(tx: TransactionRecord): TransactionRecord {
    this.data.transactions.unshift(tx);
    this.save();
    return tx;
  }

  // Refresh Tokens
  addRefreshToken(record: RefreshTokenRecord): void {
    this.data.refreshTokens.push(record);
    this.save();
  }

  findRefreshToken(tokenId: string): RefreshTokenRecord | undefined {
    return this.data.refreshTokens.find((t) => t.tokenId === tokenId);
  }

  revokeRefreshToken(tokenId: string): void {
    const found = this.data.refreshTokens.find((t) => t.tokenId === tokenId);
    if (found) {
      found.revoked = true;
      this.save();
    }
  }

  revokeAllUserRefreshTokens(userId: string): void {
    for (const token of this.data.refreshTokens) {
      if (token.userId === userId) {
        token.revoked = true;
      }
    }
    this.save();
  }
}
