import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { createApp } from '../src/app';
import { DataStore } from '../src/storage/dataStore';

describe('Smart Card Manager REST API', () => {
  let app: ReturnType<typeof createApp>['app'];
  let accessToken: string;
  let refreshToken: string;

  beforeEach(async () => {
    const store = new DataStore({ persist: false });
    const created = createApp({ store, enableRateLimit: false });
    app = created.app;

    const loginRes = await request(app)
      .post('/api/v1/auth/login')
      .send({ email: 'cliente@bam.com.gt', password: 'Bam2026!' });

    expect(loginRes.status).toBe(200);
    accessToken = loginRes.body.tokens.accessToken;
    refreshToken = loginRes.body.tokens.refreshToken;
  });

  it('returns healthy status on /health', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('healthy');
  });

  it('rejects unauthenticated access to protected card endpoints', async () => {
    const res = await request(app).get('/api/v1/cards');
    expect(res.status).toBe(401);
    expect(res.body.error.code).toBe('UNAUTHORIZED');
  });

  it('rotates refresh token and detects reuse', async () => {
    const refreshRes = await request(app)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken });

    expect(refreshRes.status).toBe(200);
    expect(refreshRes.body.tokens.accessToken).toBeTruthy();
    expect(refreshRes.body.tokens.refreshToken).not.toBe(refreshToken);

    // Reusing the revoked refresh token must fail with reuse detection
    const reuseRes = await request(app)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken });

    expect(reuseRes.status).toBe(401);
    expect(reuseRes.body.error.code).toBe('REFRESH_TOKEN_REUSE_DETECTED');
  });

  it('returns cards with masked PAN and never leaks full 16-digit PAN', async () => {
    const res = await request(app)
      .get('/api/v1/cards')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.cards.length).toBeGreaterThanOrEqual(3);
    for (const card of res.body.cards) {
      expect(card.maskedPan).toMatch(/^•••• •••• •••• \d{4}$/);
      expect(card.pan).toBeUndefined();
    }
  });

  it('freezes a card and blocks simulated purchase authorization', async () => {
    const freezeRes = await request(app)
      .patch('/api/v1/cards/card_visa_001/freeze')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ isFrozen: true });

    expect(freezeRes.status).toBe(200);
    expect(freezeRes.body.card.isFrozen).toBe(true);

    const authRes = await request(app)
      .post('/api/v1/cards/card_visa_001/authorize')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        merchant: 'Tienda Test',
        category: 'food',
        amount: 50,
        isOnline: false,
      });

    expect(authRes.status).toBe(422);
    expect(authRes.body.approved).toBe(false);
    expect(authRes.body.reasonCode).toBe('CARD_FROZEN');
  });

  it('generates dynamic CVV with TTL and validates it during online authorization', async () => {
    const cvvRes = await request(app)
      .post('/api/v1/cards/card_visa_001/cvv')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ ttlSeconds: 90 });

    expect(cvvRes.status).toBe(201);
    expect(cvvRes.body.dynamicCvv.code).toMatch(/^\d{3}$/);
    expect(cvvRes.body.dynamicCvv.ttlSeconds).toBe(90);

    // Wrong CVV fails
    const badRes = await request(app)
      .post('/api/v1/cards/card_visa_001/authorize')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        merchant: 'E-Commerce GT',
        category: 'services',
        amount: 50,
        isOnline: true,
        dynamicCvv: '000',
      });
    expect(badRes.status).toBe(422);
    expect(badRes.body.reasonCode).toBe('CVV_INVALID');

    // Correct dynamic CVV approves
    const okRes = await request(app)
      .post('/api/v1/cards/card_visa_001/authorize')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        merchant: 'E-Commerce GT',
        category: 'services',
        amount: 50,
        isOnline: true,
        dynamicCvv: cvvRes.body.dynamicCvv.code,
      });
    expect(okRes.status).toBe(201);
    expect(okRes.body.approved).toBe(true);
    expect(okRes.body.transaction.authorizationCode).toMatch(/^AUTH\d{6}$/);
  });

  it('enforces category spending limits during authorization', async () => {
    const updateRes = await request(app)
      .put('/api/v1/cards/card_visa_001/limits')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        categoryLimits: [{ category: 'services', monthlyLimit: 100, enabled: true }],
      });

    expect(updateRes.status).toBe(200);

    const exceedRes = await request(app)
      .post('/api/v1/cards/card_visa_001/authorize')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        merchant: 'Servicio Alto',
        category: 'services',
        amount: 250,
        isOnline: true,
      });

    expect(exceedRes.status).toBe(422);
    expect(exceedRes.body.reasonCode).toBe('CATEGORY_LIMIT_EXCEEDED');
  });

  it('paginates and filters transactions', async () => {
    const page1 = await request(app)
      .get('/api/v1/transactions?page=1&limit=5')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(page1.status).toBe(200);
    expect(page1.body.items).toHaveLength(5);
    expect(page1.body.pagination.hasMore).toBe(true);

    const filtered = await request(app)
      .get('/api/v1/transactions?category=food&status=approved')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(filtered.status).toBe(200);
    expect(filtered.body.items.length).toBeGreaterThan(0);
    for (const tx of filtered.body.items) {
      expect(tx.category).toBe('food');
      expect(tx.status).toBe('approved');
    }
  });

  it('computes budget analytics summary per category', async () => {
    const res = await request(app)
      .get('/api/v1/analytics/summary')
      .set('Authorization', `Bearer ${accessToken}`);

    expect(res.status).toBe(200);
    expect(res.body.totalBudget).toBeGreaterThan(0);
    expect(res.body.categories).toHaveLength(7);
  });
});
