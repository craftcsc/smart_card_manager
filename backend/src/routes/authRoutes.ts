import { Router, Response } from 'express';
import bcrypt from 'bcryptjs';
import { v4 as uuidv4 } from 'uuid';
import { DataStore, ALL_CATEGORIES } from '../storage/dataStore';
import { TokenService } from '../services/tokenService';
import { validateBody } from '../middleware/validateMiddleware';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import {
  loginSchema,
  logoutSchema,
  refreshSchema,
  registerSchema,
  verifyPinSchema,
} from '../schemas/authSchemas';

export function createAuthRoutes(
  store: DataStore,
  tokenService: TokenService,
  authMiddleware: ReturnType<typeof import('../middleware/authMiddleware').createAuthMiddleware>
): Router {
  const router = Router();

  router.post('/login', validateBody(loginSchema), (req, res: Response) => {
    const { email, password } = req.body as { email: string; password: string };
    const user = store.findUserByEmail(email);

    if (!user || !bcrypt.compareSync(password, user.passwordHash)) {
      res.status(401).json({
        error: {
          code: 'INVALID_CREDENTIALS',
          message: 'Correo o contraseña incorrectos.',
        },
      });
      return;
    }

    const tokens = tokenService.issueTokenPair(user);
    res.json({
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        role: user.role,
      },
      tokens,
    });
  });

  router.post('/register', validateBody(registerSchema), (req, res: Response) => {
    const { fullName, email, password } = req.body as {
      fullName: string;
      email: string;
      password: string;
    };

    if (store.findUserByEmail(email)) {
      res.status(409).json({
        error: {
          code: 'EMAIL_ALREADY_EXISTS',
          message: 'El correo electrónico ya está registrado.',
        },
      });
      return;
    }

    const userId = `usr_${uuidv4().slice(0, 8)}`;
    const now = new Date().toISOString();
    const user = store.addUser({
      id: userId,
      email: email.trim().toLowerCase(),
      fullName: fullName.trim(),
      passwordHash: bcrypt.hashSync(password, 10),
      role: 'customer',
      biometricPinHash: bcrypt.hashSync('1234', 10),
      createdAt: now,
    });

    // Provision starter card for newly registered user
    store.addCard({
      id: `card_${uuidv4().slice(0, 8)}`,
      userId: user.id,
      alias: 'BAM Visa Digital',
      holderName: user.fullName.toUpperCase(),
      type: 'credit',
      network: 'visa',
      currency: 'GTQ',
      panFirst6: '453289',
      panLast4: String(Math.floor(1000 + Math.random() * 9000)),
      expiryMonth: 12,
      expiryYear: 2029,
      creditLimit: 12000,
      currentBalance: 0,
      monthlyLimit: 6000,
      isFrozen: false,
      contactlessEnabled: true,
      onlinePaymentsEnabled: true,
      internationalEnabled: true,
      themeColorHex: '0xFF0A1E3D',
      categoryLimits: ALL_CATEGORIES.map((category) => ({
        category,
        monthlyLimit: 1000,
        enabled: true,
      })),
      createdAt: now,
    });

    const tokens = tokenService.issueTokenPair(user);
    res.status(201).json({
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        role: user.role,
      },
      tokens,
    });
  });

  router.post('/refresh', validateBody(refreshSchema), (req, res: Response) => {
    const { refreshToken } = req.body as { refreshToken: string };
    try {
      const { user, tokens } = tokenService.rotateRefreshToken(refreshToken);
      res.json({
        user: {
          id: user.id,
          email: user.email,
          fullName: user.fullName,
          role: user.role,
        },
        tokens,
      });
    } catch (err) {
      const code = err instanceof Error ? err.message : 'INVALID_REFRESH_TOKEN';
      res.status(401).json({
        error: {
          code,
          message: 'No fue posible renovar la sesión. Inicia sesión nuevamente.',
        },
      });
    }
  });

  router.post('/logout', validateBody(logoutSchema), (req, res: Response) => {
    const { refreshToken } = req.body as { refreshToken?: string };
    if (refreshToken) {
      tokenService.revokeRefreshToken(refreshToken);
    }
    res.json({ success: true });
  });

  router.get('/me', authMiddleware, (req: AuthenticatedRequest, res: Response) => {
    const user = store.findUserById(req.user!.id);
    if (!user) {
      res.status(404).json({
        error: { code: 'USER_NOT_FOUND', message: 'Usuario no encontrado.' },
      });
      return;
    }
    res.json({
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        role: user.role,
      },
    });
  });

  router.post(
    '/verify-pin',
    authMiddleware,
    validateBody(verifyPinSchema),
    (req: AuthenticatedRequest, res: Response) => {
      const { pin } = req.body as { pin: string };
      const user = store.findUserById(req.user!.id);
      if (!user) {
        res.status(404).json({
          error: { code: 'USER_NOT_FOUND', message: 'Usuario no encontrado.' },
        });
        return;
      }
      const valid = bcrypt.compareSync(pin, user.biometricPinHash);
      if (!valid) {
        res.status(403).json({
          error: {
            code: 'INVALID_SECURITY_PIN',
            message: 'PIN de seguridad incorrecto.',
          },
        });
        return;
      }
      res.json({ verified: true });
    }
  );

  return router;
}
