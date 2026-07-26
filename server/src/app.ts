import express from 'express';
import cors from 'cors';
import { SyncController } from './controllers/SyncController.js';
import { AdminController } from './controllers/AdminController.js';
import { AuthController } from './controllers/AuthController.js';
import { authenticateAdmin } from './middleware/authMiddleware.js';

const app = express();

app.use(cors());
app.use(express.json({ limit: '10mb' }));

const syncCtrl = new SyncController();
const adminCtrl = new AdminController();
const authCtrl = new AuthController();

// ── Health Check ──────────────────────────────────────────────────────────
app.get('/health', (_req, res) => {
  res.json({ status: 'ok', timestamp: new Date() });
});

// ── Mobile Sync Routes (No Auth required for P2P nodes) ────────────────────
app.post('/api/sync/messages', (req, res) => syncCtrl.syncMessages(req, res));
app.post('/api/sync/peers', (req, res) => syncCtrl.syncPeers(req, res));
app.post('/api/sync/channels', (req, res) => syncCtrl.syncChannels(req, res));

// ── Admin Auth ────────────────────────────────────────────────────────────
app.post('/api/auth/login', (req, res) => authCtrl.login(req, res));

// ── Admin Dashboard Routes (JWT Protected) ────────────────────────────────
app.get('/api/admin/dashboard', authenticateAdmin, (req, res) => adminCtrl.getDashboardStats(req, res));
app.get('/api/admin/users', authenticateAdmin, (req, res) => adminCtrl.getUsers(req, res));
app.put('/api/admin/users/:id/ban', authenticateAdmin, (req, res) => adminCtrl.toggleBanUser(req, res));
app.get('/api/admin/messages', authenticateAdmin, (req, res) => adminCtrl.getMessages(req, res));
app.get('/api/admin/channels', authenticateAdmin, (req, res) => adminCtrl.getChannels(req, res));
app.get('/api/admin/network', authenticateAdmin, (req, res) => adminCtrl.getNetworkGraph(req, res));

export default app;
