import mongoose from 'mongoose';
import app from './app.js';
import { config } from './config/unifiedConfig.js';

async function startServer() {
  try {
    console.log('Connecting to MongoDB at:', config.mongoUri);
    await mongoose.connect(config.mongoUri);
    console.log('✅ Connected to MongoDB');

    app.listen(config.port, () => {
      console.log(`🚀 MeshTalk Backend API running on http://localhost:${config.port}`);
    });
  } catch (error) {
    console.error('❌ Server startup error:', error);
    process.exit(1);
  }
}

startServer();
