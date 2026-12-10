import React from 'react';
import StatusBadge from './StatusBadge';

const CELL_COLORS = {
  Working: 'bg-emerald-50 hover:bg-emerald-100 border-emerald-200 text-emerald-800',
  'Weekly Off': 'bg-slate-100 hover:bg-slate-200 border-slate-200 text-slate-600',
  Leave: 'bg-amber-50 hover:bg-amber-100 border-amber-200 text-amber-800',
  'Comp-Off': 'bg-amber-50 hover:bg-amber-100 border-amber-200 text-amber-800',
  'Public Holiday': 'bg-sky-50 hover:bg-sky-100 border-sky-200 text-sky-800',
  Unavailable: 'bg-red-50 hover:bg-red-100 border-red-200 text-red-700',
  Unassigned: 'bg-slate-50 hover:bg-slate-100 border-slate-200 text-slate-500',
};

const SHORT_CODE = {
  Working: 'W',
  'Weekly Off': 'WO',
  Leave: 'LV',
  'Comp-Off': 'CO',
  'Public Holiday': 'PH',
  Unavailable: 'UN',
  Unassigned: 'UA',
};

/**
 * Interactive Monthly Roster Matrix Calendar
 * Displays employees as rows and dates of the month as columns,
 * highlighting conflicts, backups, manual edits, and assignments.
 */
const Calendar = ({ dates = [], entries = [], conflicts = [], onCellClick }) => {
  if (!dates.length) {
    return (
      <div className="bg-white border border-slate-200 rounded-xl p-8 text-center text-slate-500 text-sm">
        No calendar dates available for this roster.
      </div>
    );
  }

  // Group entries by employee
  const empMap = new Map();
  entries.forEach((e) => {
    if (!empMap.has(e.employee_id)) {
      empMap.set(e.employee_id, {
        employee_id: e.employee_id,
        employee_code: e.employee_code,
        employee_name: e.employee_name,
        pod_name: e.pod_name,
        byDate: {},
      });
    }
    empMap.get(e.employee_id).byDate[e.roster_date] = e;
  });

  const employeesList = Array.from(empMap.values()).sort((a, b) =>
    (a.employee_code || '').localeCompare(b.employee_code || '')
  );

  // Index conflicts by (employee_id, date)
  const conflictSet = new Set();
  conflicts
    .filter((c) => c.resolution_status === 'Open' && c.severity === 'hard' && c.employee_id && c.date)
    .forEach((c) => conflictSet.add(`${c.employee_id}_${c.date}`));

  return (
    <div className="bg-white border border-slate-200 rounded-xl overflow-hidden shadow-xs">
      <div className="px-4 py-3 border-b border-slate-200 flex flex-wrap items-center justify-between gap-2 bg-slate-50">
        <div className="text-xs font-medium text-slate-600">
          Click any cell to manually edit schedule, reassign brand-processes, or mark weekly off/unavailability.
        </div>
        <div className="flex flex-wrap items-center gap-2 text-[11px]">
          <StatusBadge status="Working" label="W: Working" />
          <StatusBadge status="Weekly Off" label="WO: Weekly Off" />
          <StatusBadge status="Leave" label="LV: Leave" />
          <StatusBadge status="Comp-Off" label="CO: Comp-Off" />
          <StatusBadge status="Public Holiday" label="PH: Holiday" />
          <StatusBadge status="Unavailable" label="UN: Unavailable" />
        </div>
      </div>

      <div className="overflow-x-auto">
        <table className="min-w-full border-collapse text-xs">
          <thead>
            <tr className="bg-slate-50 border-b border-slate-200">
              <th className="sticky left-0 z-10 bg-slate-50 px-3 py-2.5 text-left font-semibold text-slate-700 border-r border-slate-200 min-w-[200px]">
                Employee
              </th>
              {dates.map((iso) => {
                const d = new Date(`${iso}T00:00:00`);
                const dayNum = iso.slice(8, 10);
                const weekday = d.toLocaleDateString('en-US', { weekday: 'short' });
                const isSun = d.getDay() === 0;
                return (
                  <th
                    key={iso}
                    className={`px-1.5 py-2 text-center font-semibold border-r border-slate-100 min-w-[44px] ${
                      isSun ? 'bg-slate-100/80 text-slate-700' : 'text-slate-600'
                    }`}
                  >
                    <div>{dayNum}</div>
                    <div className="text-[10px] font-normal text-slate-400">{weekday}</div>
                  </th>
                );
              })}
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {employeesList.length === 0 ? (
              <tr>
                <td colSpan={dates.length + 1} className="py-10 text-center text-slate-500">
                  No roster entries match the current filters.
                </td>
              </tr>
            ) : (
              employeesList.map((emp) => (
                <tr key={emp.employee_id} className="hover:bg-slate-50/60">
                  <td className="sticky left-0 z-10 bg-white px-3 py-2 border-r border-slate-200">
                    <div className="font-medium text-slate-900 truncate max-w-[185px]">{emp.employee_name}</div>
                    <div className="text-[11px] text-slate-500">
                      {emp.employee_code} {emp.pod_name ? `• ${emp.pod_name.split(' - ')[0]}` : ''}
                    </div>
                  </td>
                  {dates.map((iso) => {
                    const entry = emp.byDate[iso];
                    if (!entry) {
                      return (
                        <td key={iso} className="px-1 py-1 text-center border-r border-slate-100 text-slate-300">
                          —
                        </td>
                      );
                    }
                    const hasConflict = conflictSet.has(`${emp.employee_id}_${iso}`);
                    const colorClass = CELL_COLORS[entry.status] || 'bg-slate-50 border-slate-200 text-slate-600';
                    const brandsSummary =
                      entry.assignments && entry.assignments.length > 0
                        ? entry.assignments.map((a) => `${a.brand_name}: ${a.process_name}`).join(', ')
                        : entry.notes || entry.status;

                    return (
                      <td key={iso} className="p-0.5 border-r border-slate-100 text-center">
                        <button
                          type="button"
                          onClick={() => onCellClick && onCellClick(entry)}
                          title={`${emp.employee_name} (${iso}): ${entry.status} | ${brandsSummary}`}
                          className={`w-full py-1.5 px-1 rounded border text-[11px] font-semibold transition-colors relative ${colorClass} ${
                            hasConflict ? 'ring-2 ring-red-500' : ''
                          }`}
                        >
                          <span>{SHORT_CODE[entry.status] || '?'}</span>
                          {entry.assignments && entry.assignments.length > 0 && (
                            <span className="block text-[9px] font-normal opacity-80 leading-none mt-0.5">
                              {entry.assignments.length}p
                            </span>
                          )}
                          {entry.is_manually_edited && (
                            <span
                              className="absolute top-0.5 right-0.5 w-1.5 h-1.5 rounded-full bg-blue-600"
                              title="Manually edited"
                            />
                          )}
                        </button>
                      </td>
                    );
                  })}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default Calendar;
