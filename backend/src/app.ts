import express, { Express } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { env } from './config/env';
import { DataStore } from './storage/dataStore';
import { TokenService } from './services/tokenService';
import { CvvService } from './services/cvvService';
import { BankingAuthorizationEngine } from './services/authEngineService';
import { createAuthMiddleware } from './middleware/authMiddleware';
import { errorMiddleware } from './middleware/errorMiddleware';
import { createAuthRoutes } from './routes/authRoutes';
import { createCardRoutes } from './routes/cardRoutes';
import { createTransactionRoutes } from './routes/transactionRoutes';
import { createAnalyticsRoutes } from './routes/analyticsRoutes';

export interface AppDependencies {
  store?: DataStore;
  enableRateLimit?: boolean;
}

export function createApp(deps?: AppDependencies): {
  app: Express;
  store: DataStore;
} {
  const store = deps?.store ?? new DataStore({ filePath: env.dataFilePath });
  const tokenService = new TokenService(store);
  const cvvService = new CvvService();
  const authEngine = new BankingAuthorizationEngine(store, cvvService);
  const authMiddleware = createAuthMiddleware(tokenService);

  const app = express();

  app.use(helmet());
  app.use(
    cors({
      origin: '*',
      methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
      allowedHeaders: ['Content-Type', 'Authorization'],
    })
  );
  app.use(express.json({ limit: '100kb' }));

  if (deps?.enableRateLimit ?? env.nodeEnv !== 'test') {
    const authLimiter = rateLimit({
      windowMs: 15 * 60 * 1000,
      max: 60,
      standardHeaders: true,
      legacyHeaders: false,
      message: {
        error: {
          code: 'RATE_LIMIT_EXCEEDED',
          message: 'Demasiados intentos. Intenta nuevamente en unos minutos.',
        },
      },
    });
    app.use('/api/v1/auth/login', authLimiter);
  }

  app.get('/health', (_req, res) => {
    res.json({
      status: 'healthy',
      service: 'smart-card-manager-api',
      version: '1.0.0',
      timestamp: new Date().toISOString(),
    });
  });

  app.use('/api/v1/auth', createAuthRoutes(store, tokenService, authMiddleware));
  app.use('/api/v1/cards', authMiddleware, createCardRoutes(store, cvvService, authEngine));
  app.use('/api/v1/transactions', authMiddleware, createTransactionRoutes(store));
  app.use('/api/v1/analytics', authMiddleware, createAnalyticsRoutes(store));

  app.use((_req, res) => {
    res.status(404).json({
      error: {
        code: 'ROUTE_NOT_FOUND',
        message: 'Endpoint no encontrado.',
      },
    });
  });

  app.use(errorMiddleware);

  return { app, store };
}
