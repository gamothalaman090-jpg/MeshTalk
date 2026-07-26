'use client';

import React, { useEffect, useState, useRef } from 'react';
import anime from 'animejs';
import { fetchApi } from '@/lib/api';
import { Search, MessageSquare } from 'lucide-react';

interface Message {
  _id: string;
  messageId: string;
  channelId: string;
  senderName: string;
  senderId: string;
  content: string;
  timestamp: string;
  hopCount: number;
  isRelayed: boolean;
}

export default function MessagesPage() {
  const [messages, setMessages] = useState<Message[]>([]);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const listRef = useRef<HTMLDivElement>(null);

  const loadMessages = async (query = '') => {
    setLoading(true);
    try {
      const data = await fetchApi<Message[]>(`/admin/messages${query ? `?search=${encodeURIComponent(query)}` : ''}`);
      setMessages(data);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadMessages();
  }, []);

  useEffect(() => {
    if (messages.length > 0 && listRef.current) {
      anime({
        targets: listRef.current.querySelectorAll('.msg-card'),
        opacity: [0, 1],
        translateX: [-10, 0],
        delay: anime.stagger(30),
        easing: 'easeOutQuad',
        duration: 350,
      });
    }
  }, [messages]);

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    loadMessages(search);
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between border-b border-[#1e2a38] pb-6">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-[#f0f3f8]">MESSAGE AUDIT LOG</h1>
          <p className="text-xs text-[#6e7e91] font-mono mt-1">Decrypted message transcripts synced from offline nodes</p>
        </div>
        <form onSubmit={handleSearch} className="flex gap-2">
          <div className="relative">
            <Search className="w-4 h-4 text-[#6e7e91] absolute left-3 top-2.5" />
            <input
              type="text"
              placeholder="Search content..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="pl-9 pr-4 py-2 bg-[#0d131a] border border-[#1e2a38] rounded-lg text-xs text-[#f0f3f8] focus:outline-none focus:border-[#3ed8e8] w-64"
            />
          </div>
          <button
            type="submit"
            className="px-4 py-2 bg-[#3ed8e8] hover:bg-[#3ed8e8]/90 text-[#090e14] rounded-lg text-xs font-bold transition-colors"
          >
            Search
          </button>
        </form>
      </div>

      <div ref={listRef} className="space-y-3">
        {loading ? (
          <div className="p-12 text-center text-[#6e7e91] text-xs">Loading audit logs...</div>
        ) : messages.length === 0 ? (
          <div className="p-12 text-center text-[#6e7e91] text-xs">No synced messages found.</div>
        ) : (
          messages.map((msg) => (
            <div
              key={msg._id}
              className="msg-card p-4 bg-[#0d131a] border border-[#1e2a38] rounded-xl flex items-start gap-4"
            >
              <div className="p-2.5 bg-[#111820] border border-[#1e2a38] rounded-lg text-[#3ed8e8]">
                <MessageSquare className="w-4 h-4" />
              </div>
              <div className="flex-1 space-y-1">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <span className="font-bold text-sm text-[#f0f3f8]">{msg.senderName}</span>
                    <span className="text-[10px] font-mono text-[#6e7e91]">({msg.senderId.substring(0, 8)})</span>
                    <span className="text-[10px] font-mono px-2 py-0.5 bg-[#111820] border border-[#1e2a38] text-[#e8c040] rounded">
                      Channel: {msg.channelId.substring(0, 8)}
                    </span>
                  </div>
                  <div className="flex items-center gap-3">
                    {msg.isRelayed && (
                      <span className="text-[10px] font-mono text-[#e8c040]">
                        {msg.hopCount} HOPS RELAYED
                      </span>
                    )}
                    <span className="text-[10px] font-mono text-[#6e7e91]">
                      {new Date(msg.timestamp).toLocaleString()}
                    </span>
                  </div>
                </div>
                <p className="text-xs text-[#acbacc] font-mono bg-[#111820] p-3 rounded-lg border border-[#1e2a38]">
                  {msg.content}
                </p>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
