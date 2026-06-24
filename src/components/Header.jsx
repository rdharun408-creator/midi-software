import React from 'react';
import { Music } from 'lucide-react';

export default function Header({ midiState, activeTab, isLocked }) {
  const { isConnected, sustainActive, sendSustain, outputs, selectedOutputId } = midiState || {};

  const selectedOutput = outputs?.find(o => o.id === selectedOutputId);
  const deviceName = selectedOutput ? (selectedOutput.name || 'MIDI Device') : 'No MIDI Output';

  const getPageTitle = (tab) => {
    switch (tab) {
      case 'dashboard': return 'Voice Presets';
      case 'banks': return 'Performance Banks';
      case 'stage': return 'Stage Control';
      case 'live': return 'Live Performance';
      case 'connect': return 'Device Connection';
      case 'monitor': return 'MIDI Monitor';
      case 'guide': return 'User Guide';
      default: return 'Synthesizer Control';
    }
  };

  return (
    <header className="sticky top-0 z-30 w-full glass-header py-4 px-6 md:px-8 flex justify-between items-center transition-all duration-300">
      {/* Page Title & Status (Desktop) / Brand (Mobile) */}
      <div className="flex items-center gap-3">
        {/* On mobile, show Logo. On desktop, show current page title */}
        <div className="flex md:hidden items-center gap-2.5">
          <div className="bg-gradient-to-tr from-indigo-500 via-purple-500 to-pink-500 p-1.5 rounded-lg text-white">
            <Music size={16} />
          </div>
          <span className="font-extrabold text-sm tracking-tight bg-clip-text text-transparent bg-gradient-to-r from-white to-slate-300 font-sans">
            MIDI Voice
          </span>
        </div>
        
        <div className="hidden md:flex flex-col">
          <h1 className="text-xl font-extrabold text-white tracking-tight font-sans">
            {getPageTitle(activeTab)}
          </h1>
          <span className="text-[10px] text-slate-400 font-bold tracking-widest uppercase mt-0.5 font-sans">
            {isConnected ? `Active Out: ${deviceName}` : 'Offline Mode'}
          </span>
        </div>
      </div>

      {/* Global Sustain Button & Mobile Status Pill */}
      <div className="flex items-center gap-3">
        {/* Sustain Button */}
        <button
          onClick={() => sendSustain(!sustainActive)}
          className={`flex items-center gap-2 px-3 py-2 md:px-4 md:py-2.5 rounded-xl border text-xs font-extrabold uppercase tracking-widest transition-all duration-300 active:scale-95 cursor-pointer font-sans select-none ${
            sustainActive
              ? 'bg-gradient-to-r from-emerald-500/20 to-teal-500/20 text-emerald-400 border-emerald-500/40 shadow-[0_0_20px_rgba(16,185,129,0.25)]'
              : 'bg-white/3 text-slate-400 border-white/5 hover:text-slate-200 hover:bg-white/5 hover:border-white/10'
          }`}
          title="Toggle Sustain Pedal (Press Spacebar)"
        >
          {/* Piano Pedal Icon */}
          <svg className={`w-3.5 h-3.5 transition-transform duration-300 ${sustainActive ? 'scale-110 text-emerald-400 fill-emerald-400/20' : 'text-slate-400'}`} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
            <path d="M12 4v16" />
            <path d="M8 8h8" />
            <path d="M6 20h12" />
          </svg>
          <span className="text-[10px] md:text-xs">Sustain</span>
          <span className={`hidden sm:inline-block px-1.5 py-0.5 rounded text-[8px] font-bold border transition-colors ${
            sustainActive 
              ? 'bg-emerald-500/10 border-emerald-500/25 text-emerald-400' 
              : 'bg-white/5 border-white/10 text-slate-500'
          }`}>
            Space
          </span>
        </button>

        {/* Compact status pill (Mobile only) */}
        <div className={`md:hidden flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-semibold ${
          isConnected 
            ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20' 
            : 'bg-amber-500/10 text-amber-400 border border-amber-500/20'
        }`}>
          <span className={`w-1.5 h-1.5 rounded-full ${isConnected ? 'bg-emerald-400 animate-pulse' : 'bg-amber-400 animate-pulse'}`}></span>
          <span className="text-[9px] uppercase font-extrabold tracking-wider">{isConnected ? 'Connected' : 'Offline'}</span>
        </div>
      </div>
    </header>
  );
}
