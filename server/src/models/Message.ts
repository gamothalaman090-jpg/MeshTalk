import { Schema, model, Document } from 'mongoose';

export interface IMessage extends Document {
  messageId: string;
  channelId: string;
  senderId: string;
  senderName: string;
  content: string;
  timestamp: Date;
  hopCount: number;
  isRelayed: boolean;
  syncedAt: Date;
}

const MessageSchema = new Schema<IMessage>(
  {
    messageId: { type: String, required: true, unique: true, index: true },
    channelId: { type: String, required: true, index: true },
    senderId: { type: String, required: true, index: true },
    senderName: { type: String, required: true },
    content: { type: String, required: true },
    timestamp: { type: Date, required: true, index: true },
    hopCount: { type: Number, default: 0 },
    isRelayed: { type: Boolean, default: false },
    syncedAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

export const Message = model<IMessage>('Message', MessageSchema);
