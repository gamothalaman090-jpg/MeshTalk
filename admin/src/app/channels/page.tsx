'use client';

import React, { useEffect, useState, useRef } from 'react';
import anime from 'animejs';
import { fetchApi } from '@/lib/api';
import { Lock } from 'lucide-react';

interface Channel {
  _id: string;
  channelId: string;
  name: string;
  createdBy: string;
  createdAt: string;
  colorValue: number;
}

export default function ChannelsPage() {
  const [channels, setChannels] = useState<Channel[]>([]);
  const [loading, setLoading] = useState(true);
  const gridRef = useRef<HTMLDivElement>(null);

  const loadChannels = async () => {
    setLoading(true);
    try {
      const data = await fetchApi<Channel[]>('/admin/channels');
      setChannels(data);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadChannels();
  }, []);

  useEffect(() => {
    if (channels.length > 0 && gridRef.current) {
      anime({
        targets: gridRef.current.querySelectorAll('.ch-card'),
        scale: [0.95, 1],
        opacity: [0, 1],
        delay: anime.stagger(60),
        easing: 'easeOutCubic',
        duration: 400,
      });
    }
  }, [channels]);

  return (
    <div className="space-y-6">
      <div className="border-b border-[#1e2a38] pb-6">
        <h1 className="text-2xl font-bold tracking-tight text-[#f0f3f8]">MONITORED CHANNELS</h1>
        <p className="text-xs text-[#6e7e91] font-mono mt-1">Encrypted communication rooms created across the mesh network</p>
      </div>

      <div ref={gridRef} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {loading ? (
          <div className="col-span-full p-12 text-center text-[#6e7e91] text-xs">Loading channels...</div>
        ) : channels.length === 0 ? (
          <div className="col-span-full p-12 text-center text-[#6e7e91] text-xs">No active channels synced yet.</div>
        ) : (
          channels.map((ch) => (
            <div
              key={ch._id}
              className="ch-card p-5 bg-[#0d131a] border border-[#1e2a38] rounded-xl space-y-4 hover:border-[#3ed8e8]/50 transition-colors"
            >
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="p-2 rounded-lg bg-[#3ed8e8]/10 text-[#3ed8e8] border border-[#3ed8e8]/30">
                    <Lock className="w-4 h-4" />
                  </div>
                  <div>
                    <h3 className="font-bold text-sm text-[#f0f3f8]"># {ch.name}</h3>
                    <p className="text-[10px] font-mono text-[#6e7e91]">ID: {ch.channelId.substring(0, 8)}</p>
                  </div>
                </div>
              </div>
              <div className="space-y-1.5 text-xs text-[#acbacc] font-mono bg-[#111820] p-3 rounded-lg border border-[#1e2a38]">
                <div className="flex justify-between">
                  <span className="text-[#6e7e91]">Creator:</span>
                  <span>{ch.createdBy.substring(0, 8)}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-[#6e7e91]">Created:</span>
                  <span>{new Date(ch.createdAt).toLocaleDateString()}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-[#6e7e91]">Encryption:</span>
                  <span className="text-[#3ecb7a]">AES-256-GCM</span>
                </div>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
