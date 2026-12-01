import { createApp } from './app';
import { env } from './config/env';

const { app } = createApp();

app.listen(env.port, () => {
  console.log(`Smart Card Manager API running on http://localhost:${env.port}`);
  console.log(`Health check: http://localhost:${env.port}/health`);
  console.log('Demo credentials: cliente@bam.com.gt / Bam2026! (Security PIN: 1234)');
});
