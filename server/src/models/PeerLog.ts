import { Schema, model, Document } from 'mongoose';

export interface IPeerLog extends Document {
  reporterId: string;
  peerId: string;
  peerName: string;
  discoveredAt: Date;
  rssi?: number;
  isConnected: boolean;
}

const PeerLogSchema = new Schema<IPeerLog>(
  {
    reporterId: { type: String, required: true, index: true },
    peerId: { type: String, required: true, index: true },
    peerName: { type: String, required: true },
    discoveredAt: { type: Date, default: Date.now },
    rssi: { type: Number },
    isConnected: { type: Boolean, default: false },
  },
  { timestamps: true }
);

export const PeerLog = model<IPeerLog>('PeerLog', PeerLogSchema);
