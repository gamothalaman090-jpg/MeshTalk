import { Schema, model, Document } from 'mongoose';

export interface IUser extends Document {
  deviceId: string;
  displayName: string;
  firstSeen: Date;
  lastSeen: Date;
  totalMessages: number;
  channelsJoined: string[];
  isBanned: boolean;
  notes?: string;
}

const UserSchema = new Schema<IUser>(
  {
    deviceId: { type: String, required: true, unique: true, index: true },
    displayName: { type: String, required: true },
    firstSeen: { type: Date, default: Date.now },
    lastSeen: { type: Date, default: Date.now },
    totalMessages: { type: Number, default: 0 },
    channelsJoined: [{ type: String }],
    isBanned: { type: Boolean, default: false },
    notes: { type: String, default: '' },
  },
  { timestamps: true }
);

export const User = model<IUser>('User', UserSchema);
