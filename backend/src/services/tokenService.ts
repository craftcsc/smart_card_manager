import crypto from 'crypto';
import jwt, { SignOptions } from 'jsonwebtoken';
import { v4 as uuidv4 } from 'uuid';
import { env } from '../config/env';
import { DataStore } from '../storage/dataStore';
import { UserRecord } from '../types/models';

export interface AccessTokenPayload {
  sub: string;
  email: string;
  role: string;
  type: 'access';
}

export interface RefreshTokenPayload {
  sub: string;
  jti: string;
  type: 'refresh';
}

export interface TokenPair {
  accessToken: string;
  refreshToken: string;
  expiresInSeconds: number;
}

function hashToken(raw: string): string {
  return crypto.createHash('sha256').update(raw).digest('hex');
}

export class TokenService {
  constructor(private readonly store: DataStore) {}

  issueTokenPair(user: UserRecord): TokenPair {
    const accessPayload: AccessTokenPayload = {
      sub: user.id,
      email: user.email,
      role: user.role,
      type: 'access',
    };

    const tokenId = uuidv4();
    const refreshPayload: RefreshTokenPayload = {
      sub: user.id,
      jti: tokenId,
      type: 'refresh',
    };

    const accessToken = jwt.sign(accessPayload, env.jwtAccessSecret, {
      expiresIn: env.jwtAccessExpiresIn as SignOptions['expiresIn'],
    });

    const refreshToken = jwt.sign(refreshPayload, env.jwtRefreshSecret, {
      expiresIn: env.jwtRefreshExpiresIn as SignOptions['expiresIn'],
    });

    const decodedRefresh = jwt.decode(refreshToken) as { exp?: number } | null;
    const expiresAt = decodedRefresh?.exp
      ? new Date(decodedRefresh.exp * 1000).toISOString()
      : new Date(Date.now() + 7 * 86400000).toISOString();

    this.store.addRefreshToken({
      tokenId,
      userId: user.id,
      tokenHash: hashToken(refreshToken),
      expiresAt,
      revoked: false,
      createdAt: new Date().toISOString(),
    });

    const decodedAccess = jwt.decode(accessToken) as { exp?: number; iat?: number } | null;
    const expiresInSeconds =
      decodedAccess?.exp && decodedAccess?.iat
        ? decodedAccess.exp - decodedAccess.iat
        : 900;

    return {
      accessToken,
      refreshToken,
      expiresInSeconds,
    };
  }

  verifyAccessToken(token: string): AccessTokenPayload {
    const payload = jwt.verify(token, env.jwtAccessSecret) as AccessTokenPayload;
    if (payload.type !== 'access') {
      throw new Error('INVALID_TOKEN_TYPE');
    }
    return payload;
  }

  rotateRefreshToken(rawRefreshToken: string): { user: UserRecord; tokens: TokenPair } {
    const payload = jwt.verify(rawRefreshToken, env.jwtRefreshSecret) as RefreshTokenPayload;
    if (payload.type !== 'refresh' || !payload.jti) {
      throw new Error('INVALID_REFRESH_TOKEN');
    }

    const stored = this.store.findRefreshToken(payload.jti);
    if (!stored) {
      throw new Error('REFRESH_TOKEN_NOT_FOUND');
    }

    if (stored.revoked) {
      // Reuse detection (banking best practice): revoke all tokens for this user
      this.store.revokeAllUserRefreshTokens(payload.sub);
      throw new Error('REFRESH_TOKEN_REUSE_DETECTED');
    }

    if (stored.tokenHash !== hashToken(rawRefreshToken)) {
      throw new Error('REFRESH_TOKEN_MISMATCH');
    }

    if (new Date(stored.expiresAt).getTime() <= Date.now()) {
      this.store.revokeRefreshToken(stored.tokenId);
      throw new Error('REFRESH_TOKEN_EXPIRED');
    }

    const user = this.store.findUserById(payload.sub);
    if (!user) {
      throw new Error('USER_NOT_FOUND');
    }

    // Rotate: revoke old and issue new pair
    this.store.revokeRefreshToken(stored.tokenId);
    const tokens = this.issueTokenPair(user);
    return { user, tokens };
  }

  revokeRefreshToken(rawRefreshToken: string): void {
    try {
      const payload = jwt.verify(rawRefreshToken, env.jwtRefreshSecret) as RefreshTokenPayload;
      if (payload.jti) {
        this.store.revokeRefreshToken(payload.jti);
      }
    } catch {
      // Ignore already invalid/expired tokens during logout
    }
  }
}
