import path from 'path';

export const env = {
  port: Number(process.env.PORT ?? 3000),
  nodeEnv: process.env.NODE_ENV ?? 'development',
  jwtAccessSecret:
    process.env.JWT_ACCESS_SECRET ??
    'bam_smart_card_dev_access_secret_change_in_prod_32chars',
  jwtRefreshSecret:
    process.env.JWT_REFRESH_SECRET ??
    'bam_smart_card_dev_refresh_secret_change_in_prod_32chars',
  jwtAccessExpiresIn: process.env.JWT_ACCESS_EXPIRES_IN ?? '15m',
  jwtRefreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN ?? '7d',
  dynamicCvvTtlSeconds: Number(process.env.DYNAMIC_CVV_TTL_SECONDS ?? 120),
  dataFilePath:
    process.env.DATA_FILE_PATH ??
    path.resolve(process.cwd(), 'data', 'db.json'),
};
