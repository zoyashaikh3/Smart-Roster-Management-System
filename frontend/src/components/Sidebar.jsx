import React from 'react';
import { NavLink } from 'react-router-dom';
import {
  LayoutDashboard,
  Users,
  Boxes,
  ShoppingBag,
  Workflow,
  GitBranch,
  Clock,
  CalendarOff,
  CalendarPlus,
  CalendarDays,
  AlertTriangle,
  Activity,
  Settings,
  X,
} from 'lucide-react';

const NAV_SECTIONS = [
  {
    heading: null,
    items: [{ label: 'Dashboard', to: '/', icon: LayoutDashboard }],
  },
  {
    heading: 'ORGANIZATION',
    items: [
      { label: 'Employees', to: '/employees', icon: Users },
      { label: 'Pods', to: '/pods', icon: Boxes },
      { label: 'Brands', to: '/brands', icon: ShoppingBag },
      { label: 'Processes', to: '/processes', icon: Workflow },
      { label: 'Resource Allocation', to: '/assignments', icon: GitBranch },
    ],
  },
  {
    heading: 'SCHEDULING',
    items: [
      { label: 'Working Rules', to: '/working-rules', icon: Clock },
      { label: 'Availability', to: '/availability', icon: CalendarOff },
      { label: 'Generate Roster', to: '/generate-roster', icon: CalendarPlus },
      { label: 'Manage Roster', to: '/manage-roster', icon: CalendarDays },
    ],
  },
  {
    heading: 'VALIDATION',
    items: [
      { label: 'Conflicts', to: '/conflicts', icon: AlertTriangle },
      { label: 'Change Impact', to: '/change-impact', icon: Activity },
    ],
  },
  {
    heading: null,
    items: [{ label: 'Settings', to: '/settings', icon: Settings }],
  },
];

const Sidebar = ({ open, onClose }) => {
  return (
    <>
      {open && (
        <div
          className="fixed inset-0 bg-slate-900/50 z-30 lg:hidden"
          onClick={onClose}
        />
      )}
      <aside
        className={`fixed top-0 left-0 z-40 h-screen w-64 bg-[#0b1629] text-slate-300 flex flex-col border-r border-slate-800 transition-transform duration-200 lg:translate-x-0 ${
          open ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="h-16 px-5 flex items-center justify-between border-b border-slate-800/80 shrink-0">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-lg bg-blue-600 flex items-center justify-center text-white font-bold text-sm">
              DS
            </div>
            <div>
              <div className="text-sm font-bold text-white leading-tight">DataStraw</div>
              <div className="text-[11px] text-slate-400 leading-tight">Smart Roster System</div>
            </div>
          </div>
          <button onClick={onClose} className="lg:hidden text-slate-400 hover:text-white">
            <X className="w-5 h-5" />
          </button>
        </div>

        <nav className="flex-1 overflow-y-auto px-3 py-4 space-y-5">
          {NAV_SECTIONS.map((section, idx) => (
            <div key={idx}>
              {section.heading && (
                <div className="px-3 mb-2 text-[11px] font-semibold tracking-wider text-slate-500 uppercase">
                  {section.heading}
                </div>
              )}
              <div className="space-y-1">
                {section.items.map((item) => {
                  const Icon = item.icon;
                  return (
                    <NavLink
                      key={item.to}
                      to={item.to}
                      end={item.to === '/'}
                      onClick={onClose}
                      className={({ isActive }) =>
                        `flex items-center gap-3 px-3 py-2 rounded-lg text-sm font-medium transition-colors ${
                          isActive
                            ? 'bg-blue-600 text-white'
                            : 'text-slate-300 hover:bg-slate-800/80 hover:text-white'
                        }`
                      }
                    >
                      <Icon className="w-4 h-4 shrink-0" />
                      <span>{item.label}</span>
                    </NavLink>
                  );
                })}
              </div>
            </div>
          ))}
        </nav>

        <div className="p-4 border-t border-slate-800/80 text-xs text-slate-400 shrink-0">
          <div className="font-medium text-slate-300">Operations Suite v1.0</div>
          <div className="text-[11px] text-slate-500 mt-0.5">PostgreSQL + Socket.IO Live</div>
        </div>
      </aside>
    </>
  );
};

export default Sidebar;
