import crypto from 'crypto';
import { env } from '../config/env';
import { DynamicCvvRecord } from '../types/models';

export class CvvService {
  generateDynamicCvv(ttlSeconds: number = env.dynamicCvvTtlSeconds): DynamicCvvRecord {
    const code = String(crypto.randomInt(100, 1000));
    const now = Date.now();
    return {
      code,
      ttlSeconds,
      generatedAt: new Date(now).toISOString(),
      expiresAt: new Date(now + ttlSeconds * 1000).toISOString(),
    };
  }

  isDynamicCvvValid(record: DynamicCvvRecord | undefined, candidateCode: string): {
    valid: boolean;
    reason?: 'CVV_NOT_GENERATED' | 'CVV_EXPIRED' | 'CVV_INVALID';
  } {
    if (!record) {
      return { valid: false, reason: 'CVV_NOT_GENERATED' };
    }
    if (new Date(record.expiresAt).getTime() <= Date.now()) {
      return { valid: false, reason: 'CVV_EXPIRED' };
    }
    if (record.code !== candidateCode) {
      return { valid: false, reason: 'CVV_INVALID' };
    }
    return { valid: true };
  }
}
