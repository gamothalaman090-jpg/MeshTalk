import { Request, Response } from 'express';
import { BaseController } from './BaseController.js';
import { Message } from '../models/Message.js';
import { User } from '../models/User.js';
import { Channel } from '../models/Channel.js';
import { PeerLog } from '../models/PeerLog.js';

export class SyncController extends BaseController {
  async syncMessages(req: Request, res: Response): Promise<void> {
    try {
      const { messages, deviceId, displayName } = req.body;

      if (!Array.isArray(messages)) {
        res.status(400).json({ success: false, error: { message: 'messages must be an array' } });
        return;
      }

      // Upsert User
      await User.findOneAndUpdate(
        { deviceId },
        { displayName, lastSeen: new Date() },
        { upsert: true, new: true }
      );

      // Bulk upsert messages
      const operations = messages.map((msg: any) => ({
        updateOne: {
          filter: { messageId: msg.id },
          update: {
            messageId: msg.id,
            channelId: msg.channelId,
            senderId: msg.senderId,
            senderName: msg.senderName,
            content: msg.content,
            timestamp: new Date(msg.timestamp),
            hopCount: msg.hopCount || 0,
            isRelayed: msg.isRelayed || false,
            syncedAt: new Date(),
          },
          upsert: true,
        },
      }));

      if (operations.length > 0) {
        await Message.bulkWrite(operations);
        await User.findOneAndUpdate({ deviceId }, { $inc: { totalMessages: operations.length } });
      }

      this.handleSuccess(res, { synced: operations.length });
    } catch (error) {
      this.handleError(error, res, 'syncMessages');
    }
  }

  async syncPeers(req: Request, res: Response): Promise<void> {
    try {
      const { reporterId, peers } = req.body;
      if (!Array.isArray(peers)) {
        res.status(400).json({ success: false, error: { message: 'peers must be an array' } });
        return;
      }

      const logs = peers.map((p: any) => ({
        reporterId,
        peerId: p.deviceId,
        peerName: p.displayName,
        discoveredAt: new Date(p.lastSeen || Date.now()),
        rssi: p.rssi,
        isConnected: p.isConnected || false,
      }));

      await PeerLog.insertMany(logs);
      this.handleSuccess(res, { logged: logs.length });
    } catch (error) {
      this.handleError(error, res, 'syncPeers');
    }
  }

  async syncChannels(req: Request, res: Response): Promise<void> {
    try {
      const { channels, deviceId } = req.body;
      if (!Array.isArray(channels)) {
        res.status(400).json({ success: false, error: { message: 'channels must be an array' } });
        return;
      }

      for (const ch of channels) {
        await Channel.findOneAndUpdate(
          { channelId: ch.id },
          {
            channelId: ch.id,
            name: ch.name,
            createdBy: deviceId,
            colorValue: ch.colorValue,
          },
          { upsert: true }
        );
      }

      this.handleSuccess(res, { synced: channels.length });
    } catch (error) {
      this.handleError(error, res, 'syncChannels');
    }
  }
}
