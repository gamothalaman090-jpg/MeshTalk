'use client';

import React, { useEffect, useState, useRef } from 'react';
import anime from 'animejs';
import { fetchApi } from '@/lib/api';
import { Users, Radio, Lock, MessageSquare, RefreshCw } from 'lucide-react';

interface Stats {
  totalUsers: number;
  totalMessages: number;
  totalChannels: number;
  activeLast24h: number;
}

export default function DashboardPage() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [loading, setLoading] = useState(true);
  const statsRef = useRef<HTMLDivElement>(null);

  const loadStats = async () => {
    setLoading(true);
    try {
      const data = await fetchApi<Stats>('/admin/dashboard');
      setStats(data);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadStats();
  }, []);

  useEffect(() => {
    if (stats && statsRef.current) {
      anime({
        targets: statsRef.current.querySelectorAll('.stat-card'),
        translateY: [20, 0],
        opacity: [0, 1],
        delay: anime.stagger(100),
        easing: 'easeOutQuad',
        duration: 600,
      });
    }
  }, [stats]);

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between border-b border-[#1e2a38] pb-6">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-[#f0f3f8]">SYSTEM OVERVIEW</h1>
          <p className="text-xs text-[#6e7e91] font-mono mt-1">Real-time statistics synced from offline mesh nodes</p>
        </div>
        <button
          onClick={loadStats}
          disabled={loading}
          className="flex items-center gap-2 px-4 py-2 bg-[#111820] hover:bg-[#172030] border border-[#1e2a38] rounded-lg text-xs font-semibold text-[#3ed8e8] transition-colors"
        >
          <RefreshCw className={`w-3.5 h-3.5 ${loading ? 'animate-spin' : ''}`} />
          Refresh Sync
        </button>
      </div>

      <div ref={statsRef} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard
          icon={Users}
          label="Registered Nodes"
          value={stats?.totalUsers ?? 0}
          accent="#3ed8e8"
        />
        <StatCard
          icon={Radio}
          label="Active (24h)"
          value={stats?.activeLast24h ?? 0}
          accent="#3ecb7a"
        />
        <StatCard
          icon={Lock}
          label="Encrypted Channels"
          value={stats?.totalChannels ?? 0}
          accent="#e8c040"
        />
        <StatCard
          icon={MessageSquare}
          label="Total Messages"
          value={stats?.totalMessages ?? 0}
          accent="#9b6fe0"
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="p-6 bg-[#0d131a] border border-[#1e2a38] rounded-xl space-y-4">
          <h2 className="text-sm font-bold text-[#f0f3f8] tracking-wider uppercase">Protocol Architecture</h2>
          <div className="space-y-3 text-xs text-[#acbacc]">
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>P2P Transport</span>
              <span className="font-mono text-[#3ed8e8]">BLE + Wi-Fi Direct</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Encryption</span>
              <span className="font-mono text-[#3ecb7a]">AES-256-GCM</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Key Derivation</span>
              <span className="font-mono text-[#e8c040]">PBKDF2-HMAC-SHA256</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Mesh Hop Limit (TTL)</span>
              <span className="font-mono text-[#9b6fe0]">7 Hops</span>
            </div>
          </div>
        </div>

        <div className="p-6 bg-[#0d131a] border border-[#1e2a38] rounded-xl space-y-4">
          <h2 className="text-sm font-bold text-[#f0f3f8] tracking-wider uppercase">Sync Engine Status</h2>
          <div className="space-y-3 text-xs text-[#acbacc]">
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Database Engine</span>
              <span className="font-mono text-[#3ed8e8]">MongoDB Atlas</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Sync Protocol</span>
              <span className="font-mono text-[#3ecb7a]">Store-and-Forward HTTP</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Audit Mode</span>
              <span className="font-mono text-[#3ecb7a]">Decrypted Audit Enabled</span>
            </div>
            <div className="flex justify-between p-3 bg-[#111820] rounded-lg border border-[#1e2a38]">
              <span>Admin API Status</span>
              <span className="font-mono text-[#3ecb7a]">ONLINE</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function StatCard({ icon: Icon, label, value, accent }: { icon: any; label: string; value: number; accent: string }) {
  return (
    <div className="stat-card p-6 bg-[#0d131a] border border-[#1e2a38] rounded-xl space-y-3">
      <div className="flex items-center justify-between">
        <span className="text-xs font-semibold text-[#6e7e91] uppercase tracking-wider">{label}</span>
        <div className="p-2 rounded-lg" style={{ backgroundColor: `${accent}15`, color: accent }}>
          <Icon className="w-4 h-4" />
        </div>
      </div>
      <div className="text-3xl font-bold font-mono text-[#f0f3f8]">{value.toLocaleString()}</div>
    </div>
  );
}
