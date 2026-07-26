import dotenv from 'dotenv';
dotenv.config();

export const config = {
  port: parseInt(process.env.PORT || '4000', 10),
  env: process.env.NODE_ENV || 'development',
  mongoUri: process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/meshtalk',
  jwtSecret: process.env.JWT_SECRET || 'meshtalk_super_secret_jwt_key_2026',
  sentryDsn: process.env.SENTRY_DSN || '',
  jwtExpiresIn: '7d',
};
