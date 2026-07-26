'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { Radio } from 'lucide-react';

export default function LoginPage() {
  const [username, setUsername] = useState('admin');
  const [password, setPassword] = useState('admin123');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');

    try {
      const res = await fetch('http://localhost:4000/api/auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username, password }),
      });

      const json = await res.json();
      if (!res.ok || !json.success) {
        throw new Error(json.error?.message || 'Invalid credentials');
      }

      localStorage.setItem('meshtalk_admin_token', json.data.token);
      router.push('/');
    } catch (err: any) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-[#090e14] p-4">
      <div className="w-full max-w-md p-8 bg-[#0d131a] border border-[#1e2a38] rounded-2xl space-y-6">
        <div className="flex flex-col items-center gap-3 text-center">
          <div className="w-12 h-12 rounded-xl bg-[#3ed8e8]/10 border border-[#3ed8e8] flex items-center justify-center">
            <Radio className="w-6 h-6 text-[#3ed8e8]" />
          </div>
          <div>
            <h1 className="text-xl font-bold text-[#f0f3f8] tracking-wider">MESHTALK CONSOLE</h1>
            <p className="text-xs text-[#6e7e91] font-mono mt-1">Authenticate to access network control</p>
          </div>
        </div>

        {error && (
          <div className="p-3 bg-[#cf4848]/15 border border-[#cf4848] rounded-lg text-xs text-[#cf4848] text-center font-medium">
            {error}
          </div>
        )}

        <form onSubmit={handleLogin} className="space-y-4">
          <div className="space-y-1">
            <label className="text-xs font-semibold text-[#6e7e91] uppercase tracking-wider">Username</label>
            <input
              type="text"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              className="w-full px-4 py-2.5 bg-[#111820] border border-[#1e2a38] rounded-lg text-sm text-[#f0f3f8] focus:outline-none focus:border-[#3ed8e8]"
              required
            />
          </div>

          <div className="space-y-1">
            <label className="text-xs font-semibold text-[#6e7e91] uppercase tracking-wider">Password</label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full px-4 py-2.5 bg-[#111820] border border-[#1e2a38] rounded-lg text-sm text-[#f0f3f8] focus:outline-none focus:border-[#3ed8e8]"
              required
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full py-3 bg-[#3ed8e8] hover:bg-[#3ed8e8]/90 text-[#090e14] rounded-lg text-sm font-bold tracking-wider uppercase transition-colors"
          >
            {loading ? 'Authenticating...' : 'Sign In'}
          </button>
        </form>
      </div>
    </div>
  );
}
