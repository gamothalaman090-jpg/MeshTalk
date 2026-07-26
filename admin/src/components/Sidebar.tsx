'use client';

import React, { useEffect, useRef } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import anime from 'animejs';
import { Radio, Users, Lock, MessageSquare, Network, LogOut } from 'lucide-react';

const navItems = [
  { href: '/', label: 'Overview', icon: Radio },
  { href: '/users', label: 'Nodes / Users', icon: Users },
  { href: '/channels', label: 'Channels', icon: Lock },
  { href: '/messages', label: 'Message Audit Log', icon: MessageSquare },
  { href: '/network', label: 'Mesh Topology', icon: Network },
];

export function Sidebar() {
  const pathname = usePathname();
  const navRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (navRef.current) {
      anime({
        targets: navRef.current.querySelectorAll('.nav-item'),
        translateX: [-15, 0],
        opacity: [0, 1],
        delay: anime.stagger(80),
        easing: 'easeOutCubic',
        duration: 500,
      });
    }
  }, []);

  return (
    <aside className="w-64 bg-[#0d131a] border-r border-[#1e2a38] flex flex-col h-screen sticky top-0">
      <div className="p-6 border-b border-[#1e2a38] flex items-center gap-3">
        <div className="w-8 h-8 rounded-lg bg-[#3ed8e8]/10 border border-[#3ed8e8] flex items-center justify-center">
          <Radio className="w-4 h-4 text-[#3ed8e8]" />
        </div>
        <div>
          <h1 className="font-bold text-sm tracking-wider text-[#f0f3f8]">MESHTALK</h1>
          <p className="text-[10px] text-[#6e7e91] font-mono">ADMIN CONSOLE v1.0</p>
        </div>
      </div>

      <nav ref={navRef} className="flex-1 p-4 space-y-1">
        {navItems.map((item) => {
          const isActive = pathname === item.href;
          const Icon = item.icon;
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`nav-item flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors ${
                isActive
                  ? 'bg-[#172030] text-[#3ed8e8] border border-[#3ed8e8]/30'
                  : 'text-[#acbacc] hover:bg-[#111820] hover:text-[#f0f3f8]'
              }`}
            >
              <Icon className="w-4 h-4" />
              {item.label}
            </Link>
          );
        })}
      </nav>

      <div className="p-4 border-t border-[#1e2a38]">
        <button
          onClick={() => {
            localStorage.removeItem('meshtalk_admin_token');
            window.location.href = '/login';
          }}
          className="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-sm text-[#cf4848] hover:bg-[#cf4848]/10 transition-colors"
        >
          <LogOut className="w-4 h-4" />
          Sign Out
        </button>
      </div>
    </aside>
  );
}
