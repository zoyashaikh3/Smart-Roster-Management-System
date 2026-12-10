import React from 'react';
import { Menu, LogOut, Radio, UserCheck } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useSocketStatus } from '../context/SocketContext';

const Navbar = ({ onMenuClick, title }) => {
  const { user, logout } = useAuth();
  const { connected } = useSocketStatus();

  return (
    <header className="h-16 bg-white border-b border-slate-200 px-4 lg:px-6 flex items-center justify-between sticky top-0 z-20">
      <div className="flex items-center gap-3">
        <button
          onClick={onMenuClick}
          className="lg:hidden p-2 rounded-lg text-slate-600 hover:bg-slate-100"
        >
          <Menu className="w-5 h-5" />
        </button>
        <h1 className="text-lg font-semibold text-slate-900 truncate">{title || 'Smart Roster Management'}</h1>
      </div>

      <div className="flex items-center gap-3 sm:gap-4">
        <div
          className={`hidden sm:flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-medium border ${
            connected
              ? 'bg-emerald-50 text-emerald-700 border-emerald-200'
              : 'bg-amber-50 text-amber-700 border-amber-200'
          }`}
          title="Real-time PostgreSQL + Socket.IO Synchronization"
        >
          <Radio className={`w-3.5 h-3.5 ${connected ? 'animate-pulse' : ''}`} />
          <span>{connected ? 'Live Sync Active' : 'Connecting...'}</span>
        </div>

        <div className="flex items-center gap-2 text-sm text-slate-700 bg-slate-50 px-3 py-1.5 rounded-lg border border-slate-200">
          <UserCheck className="w-4 h-4 text-blue-600" />
          <span className="font-medium hidden md:inline">{user?.name || 'Operations Manager'}</span>
        </div>

        <button
          onClick={logout}
          className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium text-slate-600 hover:text-red-600 hover:bg-red-50 border border-slate-200 transition-colors"
        >
          <LogOut className="w-4 h-4" />
          <span className="hidden sm:inline">Logout</span>
        </button>
      </div>
    </header>
  );
};

export default Navbar;
