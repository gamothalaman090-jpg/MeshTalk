import { Schema, model, Document } from 'mongoose';

export interface IChannel extends Document {
  channelId: string;
  name: string;
  createdBy: string;
  createdAt: Date;
  totalMessages: number;
  colorValue: number;
}

const ChannelSchema = new Schema<IChannel>(
  {
    channelId: { type: String, required: true, unique: true, index: true },
    name: { type: String, required: true },
    createdBy: { type: String, required: true },
    createdAt: { type: Date, default: Date.now },
    totalMessages: { type: Number, default: 0 },
    colorValue: { type: Number, required: true },
  },
  { timestamps: true }
);

export const Channel = model<IChannel>('Channel', ChannelSchema);
