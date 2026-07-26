'use client';

import React, { useEffect, useState, useRef } from 'react';
import anime from 'animejs';
import { fetchApi } from '@/lib/api';
import { ShieldAlert, ShieldCheck } from 'lucide-react';

interface User {
  _id: string;
  deviceId: string;
  displayName: string;
  totalMessages: number;
  lastSeen: string;
  isBanned: boolean;
}

export default function UsersPage() {
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const tableRef = useRef<HTMLTableSectionElement>(null);

  const loadUsers = async () => {
    setLoading(true);
    try {
      const data = await fetchApi<User[]>('/admin/users');
      setUsers(data);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  const toggleBan = async (id: string) => {
    try {
      await fetchApi(`/admin/users/${id}/ban`, { method: 'PUT' });
      loadUsers();
    } catch (e) {
      console.error(e);
    }
  };

  useEffect(() => {
    loadUsers();
  }, []);

  useEffect(() => {
    if (users.length > 0 && tableRef.current) {
      anime({
        targets: tableRef.current.querySelectorAll('tr'),
        opacity: [0, 1],
        translateY: [10, 0],
        delay: anime.stagger(40),
        easing: 'easeOutQuad',
        duration: 400,
      });
    }
  }, [users]);

  return (
    <div className="space-y-6">
      <div className="border-b border-[#1e2a38] pb-6">
        <h1 className="text-2xl font-bold tracking-tight text-[#f0f3f8]">REGISTERED MESH NODES</h1>
        <p className="text-xs text-[#6e7e91] font-mono mt-1">Manage network access and view node metadata</p>
      </div>

      <div className="bg-[#0d131a] border border-[#1e2a38] rounded-xl overflow-hidden">
        <table className="w-full text-left text-xs">
          <thead className="bg-[#111820] text-[#6e7e91] uppercase tracking-wider font-mono border-b border-[#1e2a38]">
            <tr>
              <th className="p-4">Node Callsign</th>
              <th className="p-4">Device UUID</th>
              <th className="p-4">Total Messages</th>
              <th className="p-4">Last Active</th>
              <th className="p-4">Status</th>
              <th className="p-4">Action</th>
            </tr>
          </thead>
          <tbody ref={tableRef} className="divide-y divide-[#1e2a38] text-[#acbacc]">
            {loading ? (
              <tr>
                <td colSpan={6} className="p-8 text-center text-[#6e7e91]">
                  Loading nodes...
                </td>
              </tr>
            ) : users.length === 0 ? (
              <tr>
                <td colSpan={6} className="p-8 text-center text-[#6e7e91]">
                  No mesh nodes synced yet.
                </td>
              </tr>
            ) : (
              users.map((user) => (
                <tr key={user._id} className="hover:bg-[#111820] transition-colors">
                  <td className="p-4 font-bold text-[#f0f3f8]">{user.displayName}</td>
                  <td className="p-4 font-mono text-[#3ed8e8]">{user.deviceId}</td>
                  <td className="p-4 font-mono">{user.totalMessages}</td>
                  <td className="p-4 font-mono">{new Date(user.lastSeen).toLocaleString()}</td>
                  <td className="p-4">
                    <span
                      className={`px-2 py-1 rounded text-[10px] font-bold ${
                        user.isBanned ? 'bg-[#cf4848]/20 text-[#cf4848]' : 'bg-[#3ecb7a]/20 text-[#3ecb7a]'
                      }`}
                    >
                      {user.isBanned ? 'BANNED' : 'ACTIVE'}
                    </span>
                  </td>
                  <td className="p-4">
                    <button
                      onClick={() => toggleBan(user._id)}
                      className={`flex items-center gap-1.5 px-3 py-1.5 rounded text-xs font-medium transition-colors ${
                        user.isBanned
                          ? 'bg-[#3ecb7a]/10 hover:bg-[#3ecb7a]/20 text-[#3ecb7a]'
                          : 'bg-[#cf4848]/10 hover:bg-[#cf4848]/20 text-[#cf4848]'
                      }`}
                    >
                      {user.isBanned ? (
                        <>
                          <ShieldCheck className="w-3.5 h-3.5" /> Unban
                        </>
                      ) : (
                        <>
                          <ShieldAlert className="w-3.5 h-3.5" /> Ban
                        </>
                      )}
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
