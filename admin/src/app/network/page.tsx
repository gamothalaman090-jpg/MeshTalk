'use client';

import React, { useEffect, useState, useRef } from 'react';
import anime from 'animejs';
import { fetchApi } from '@/lib/api';
import { Network, RefreshCw } from 'lucide-react';

interface NetworkData {
  nodes: { id: string; name: string }[];
  edges: { source: string; target: string; isConnected: boolean }[];
}

export default function NetworkPage() {
  const [data, setData] = useState<NetworkData | null>(null);
  const [loading, setLoading] = useState(true);
  const svgRef = useRef<SVGSVGElement>(null);

  const loadNetwork = async () => {
    setLoading(true);
    try {
      const res = await fetchApi<NetworkData>('/admin/network');
      setData(res);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadNetwork();
  }, []);

  useEffect(() => {
    if (data && svgRef.current) {
      anime({
        targets: svgRef.current.querySelectorAll('.node-pulse'),
        scale: [1, 1.2, 1],
        opacity: [0.3, 0.8, 0.3],
        loop: true,
        duration: 2500,
        easing: 'easeInOutSine',
        delay: anime.stagger(200),
      });
    }
  }, [data]);

  // Layout positions on canvas circle
  const width = 800;
  const height = 500;
  const cx = width / 2;
  const cy = height / 2;
  const radius = 180;

  const nodePositions = new Map<string, { x: number; y: number; name: string }>();
  if (data) {
    data.nodes.forEach((node, i) => {
      const angle = (i / Math.max(data.nodes.length, 1)) * 2 * Math.PI;
      const x = cx + radius * Math.cos(angle);
      const y = cy + radius * Math.sin(angle);
      nodePositions.set(node.id, { x, y, name: node.name });
    });
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between border-b border-[#1e2a38] pb-6">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-[#f0f3f8]">MESH NETWORK TOPOLOGY</h1>
          <p className="text-xs text-[#6e7e91] font-mono mt-1">Live peer-to-peer connection graph reconstructed from node reports</p>
        </div>
        <button
          onClick={loadNetwork}
          disabled={loading}
          className="flex items-center gap-2 px-4 py-2 bg-[#111820] hover:bg-[#172030] border border-[#1e2a38] rounded-lg text-xs font-semibold text-[#3ed8e8] transition-colors"
        >
          <RefreshCw className={`w-3.5 h-3.5 ${loading ? 'animate-spin' : ''}`} />
          Refresh Graph
        </button>
      </div>

      <div className="bg-[#0d131a] border border-[#1e2a38] rounded-xl p-6 flex flex-col items-center">
        {loading ? (
          <div className="p-24 text-center text-[#6e7e91] text-xs">Reconstructing mesh topology...</div>
        ) : !data || data.nodes.length === 0 ? (
          <div className="p-24 text-center text-[#6e7e91] text-xs">
            No topology reports available yet. Nodes report peer discovery logs upon internet sync.
          </div>
        ) : (
          <div className="relative w-full max-w-4xl overflow-hidden flex justify-center">
            <svg ref={svgRef} viewBox={`0 0 ${width} ${height}`} className="w-full h-auto">
              {/* Edges */}
              {data.edges.map((edge, idx) => {
                const sourcePos = nodePositions.get(edge.source);
                const targetPos = nodePositions.get(edge.target);
                if (!sourcePos || !targetPos) return null;

                return (
                  <line
                    key={idx}
                    x1={sourcePos.x}
                    y1={sourcePos.y}
                    x2={targetPos.x}
                    y2={targetPos.y}
                    stroke={edge.isConnected ? '#3ecb7a' : '#1e2a38'}
                    strokeWidth={edge.isConnected ? 2 : 1}
                    strokeDasharray={edge.isConnected ? 'none' : '4,4'}
                  />
                );
              })}

              {/* Nodes */}
              {Array.from(nodePositions.entries()).map(([id, pos]) => (
                <g key={id} transform={`translate(${pos.x}, ${pos.y})`}>
                  {/* Pulsing aura */}
                  <circle className="node-pulse" r="24" fill="#3ed8e8" opacity="0.3" />
                  {/* Inner node */}
                  <circle r="14" fill="#0d131a" stroke="#3ed8e8" strokeWidth="2" />
                  <text
                    textAnchor="middle"
                    dy="4"
                    fill="#f0f3f8"
                    fontSize="10"
                    fontFamily="Space Grotesk"
                    fontWeight="bold"
                  >
                    {pos.name[0]?.toUpperCase()}
                  </text>
                  <text
                    textAnchor="middle"
                    dy="32"
                    fill="#acbacc"
                    fontSize="11"
                    fontFamily="Space Grotesk"
                  >
                    {pos.name}
                  </text>
                </g>
              ))}
            </svg>
          </div>
        )}
      </div>
    </div>
  );
}
