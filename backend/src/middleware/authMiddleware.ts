import { NextFunction, Request, Response } from 'express';
import { TokenService } from '../services/tokenService';

export interface AuthenticatedRequest extends Request {
  user?: {
    id: string;
    email: string;
    role: string;
  };
}

export function createAuthMiddleware(tokenService: TokenService) {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction): void => {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Token de acceso requerido.',
        },
      });
      return;
    }

    const token = authHeader.slice('Bearer '.length).trim();
    try {
      const payload = tokenService.verifyAccessToken(token);
      req.user = {
        id: payload.sub,
        email: payload.email,
        role: payload.role,
      };
      next();
    } catch {
      res.status(401).json({
        error: {
          code: 'TOKEN_EXPIRED_OR_INVALID',
          message: 'Token de acceso inválido o expirado.',
        },
      });
    }
  };
}
