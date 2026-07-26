import { Request, Response } from 'express';
import { BaseController } from './BaseController.js';
import { User } from '../models/User.js';
import { Message } from '../models/Message.js';
import { Channel } from '../models/Channel.js';
import { PeerLog } from '../models/PeerLog.js';

export class AdminController extends BaseController {
  async getDashboardStats(_req: Request, res: Response): Promise<void> {
    try {
      const [totalUsers, totalMessages, totalChannels, activeLast24h] = await Promise.all([
        User.countDocuments(),
        Message.countDocuments(),
        Channel.countDocuments(),
        User.countDocuments({ lastSeen: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) } }),
      ]);

      this.handleSuccess(res, {
        totalUsers,
        totalMessages,
        totalChannels,
        activeLast24h,
      });
    } catch (error) {
      this.handleError(error, res, 'getDashboardStats');
    }
  }

  async getUsers(_req: Request, res: Response): Promise<void> {
    try {
      const users = await User.find().sort({ lastSeen: -1 }).limit(100);
      this.handleSuccess(res, users);
    } catch (error) {
      this.handleError(error, res, 'getUsers');
    }
  }

  async toggleBanUser(req: Request, res: Response): Promise<void> {
    try {
      const { id } = req.params;
      const user = await User.findById(id);
      if (!user) {
        res.status(404).json({ success: false, error: { message: 'User not found' } });
        return;
      }

      user.isBanned = !user.isBanned;
      await user.save();

      this.handleSuccess(res, user);
    } catch (error) {
      this.handleError(error, res, 'toggleBanUser');
    }
  }

  async getMessages(req: Request, res: Response): Promise<void> {
    try {
      const { channelId, search } = req.query;
      const filter: any = {};
      if (channelId) filter.channelId = channelId;
      if (search) filter.content = { $regex: search, $options: 'i' };

      const messages = await Message.find(filter).sort({ timestamp: -1 }).limit(200);
      this.handleSuccess(res, messages);
    } catch (error) {
      this.handleError(error, res, 'getMessages');
    }
  }

  async getChannels(_req: Request, res: Response): Promise<void> {
    try {
      const channels = await Channel.find().sort({ createdAt: -1 });
      this.handleSuccess(res, channels);
    } catch (error) {
      this.handleError(error, res, 'getChannels');
    }
  }

  async getNetworkGraph(_req: Request, res: Response): Promise<void> {
    try {
      const logs = await PeerLog.find().sort({ discoveredAt: -1 }).limit(500);

      // Build unique nodes and edges
      const nodeMap = new Map<string, { id: string; name: string }>();
      const edgeSet = new Set<string>();
      const edges: { source: string; target: string; isConnected: boolean }[] = [];

      for (const log of logs) {
        nodeMap.set(log.reporterId, { id: log.reporterId, name: log.reporterId.substring(0, 8) });
        nodeMap.set(log.peerId, { id: log.peerId, name: log.peerName });

        const edgeKey = [log.reporterId, log.peerId].sort().join('--');
        if (!edgeSet.has(edgeKey)) {
          edgeSet.add(edgeKey);
          edges.push({
            source: log.reporterId,
            target: log.peerId,
            isConnected: log.isConnected,
          });
        }
      }

      this.handleSuccess(res, {
        nodes: Array.from(nodeMap.values()),
        edges,
      });
    } catch (error) {
      this.handleError(error, res, 'getNetworkGraph');
    }
  }
}
