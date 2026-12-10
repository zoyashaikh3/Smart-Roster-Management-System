import React from 'react';

const STATUS_STYLES = {
  // Green: Working, successful, validated, active, approved, resolved
  active: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  Working: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  Validated: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  Published: 'bg-blue-50 text-blue-700 border-blue-200',
  Approved: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  Resolved: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  COVERED_BY_REMAINING_TEAM: 'bg-emerald-50 text-emerald-700 border-emerald-200',

  // Red: Critical conflict, coverage gap, rejected, hard
  hard: 'bg-red-50 text-red-700 border-red-200',
  Open: 'bg-red-50 text-red-700 border-red-200',
  Rejected: 'bg-red-50 text-red-700 border-red-200',
  Unavailable: 'bg-red-50 text-red-700 border-red-200',
  UNRESOLVED_COVERAGE_GAP: 'bg-red-50 text-red-700 border-red-200',

  // Amber: Warning, pending, draft, soft, backup
  Pending: 'bg-amber-50 text-amber-700 border-amber-200',
  Draft: 'bg-amber-50 text-amber-700 border-amber-200',
  soft: 'bg-amber-50 text-amber-700 border-amber-200',
  Acknowledged: 'bg-amber-50 text-amber-700 border-amber-200',
  Leave: 'bg-amber-50 text-amber-700 border-amber-200',
  'Comp-Off': 'bg-amber-50 text-amber-700 border-amber-200',
  BACKUP_AVAILABLE: 'bg-amber-50 text-amber-700 border-amber-200',

  // Grey: Weekly off, inactive, archived
  inactive: 'bg-slate-100 text-slate-600 border-slate-200',
  'Weekly Off': 'bg-slate-100 text-slate-600 border-slate-200',
  Unassigned: 'bg-slate-100 text-slate-600 border-slate-200',
  Archived: 'bg-slate-100 text-slate-600 border-slate-200',

  // Blue: Information, Public Holiday
  'Public Holiday': 'bg-sky-50 text-sky-700 border-sky-200',
};

const LABEL_MAP = {
  hard: 'Hard Conflict',
  soft: 'Soft Warning',
  COVERED_BY_REMAINING_TEAM: 'Covered by Team',
  BACKUP_AVAILABLE: 'Backup Available',
  UNRESOLVED_COVERAGE_GAP: 'Unresolved Gap',
};

const StatusBadge = ({ status, label, className = '' }) => {
  const style = STATUS_STYLES[status] || 'bg-slate-100 text-slate-700 border-slate-200';
  const display = label || LABEL_MAP[status] || status || 'Unknown';
  return (
    <span
      className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium border whitespace-nowrap ${style} ${className}`}
    >
      {display}
    </span>
  );
};

export default StatusBadge;
