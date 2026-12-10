import React, { useCallback, useEffect, useState } from 'react';
import { Activity, AlertTriangle, CheckCircle2, Play, UserCheck } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const ChangeImpact = () => {
  const [rosters, setRosters] = useState([]);
  const [employees, setEmployees] = useState([]);
  const [loading, setLoading] = useState(true);
  const [running, setRunning] = useState(false);
  const [error, setError] = useState('');
  const [infoMsg, setInfoMsg] = useState('');

  const now = new Date();
  const defaultDate = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-15`;

  const [form, setForm] = useState({
    roster_id: '',
    employee_id: '',
    start_date: defaultDate,
    end_date: defaultDate,
    unavailability_type: 'leave',
    leave_type: 'Emergency Leave',
    reason: 'Unexpected employee leave - testing change impact',
  });

  const [report, setReport] = useState(null);

  const loadData = useCallback(async () => {
    try {
      const [rRes, eRes] = await Promise.all([api.get('/rosters'), api.get('/employees', { params: { status: 'active' } })]);
      const rList = rRes.data.rosters || [];
      const eList = eRes.data.employees || [];
      setRosters(rList);
      setEmployees(eList);

      setForm((prev) => ({
        ...prev,
        roster_id: prev.roster_id || (rList[0]?.id ? String(rList[0].id) : ''),
        employee_id: prev.employee_id || (eList.find((e) => e.employee_code === 'EMP-002')?.id ? String(eList.find((e) => e.employee_code === 'EMP-002').id) : eList[0]?.id ? String(eList[0].id) : ''),
      }));
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to load change impact options.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['roster_generated', 'roster_updated', 'roster_published'], loadData);

  const runAnalysis = async (applyChanges) => {
    if (!form.roster_id || !form.employee_id) return;
    setRunning(true);
    setError('');
    setInfoMsg('');
    try {
      const res = await api.post(`/rosters/${form.roster_id}/change-impact`, {
        employee_id: Number(form.employee_id),
        start_date: form.start_date,
        end_date: form.end_date,
        unavailability_type: form.unavailability_type,
        leave_type: form.leave_type,
        reason: form.reason,
        apply_changes: applyChanges,
      });
      const rpt = res.data.impact_report;
      setReport(rpt);
      if (applyChanges) {
        if (rpt.revision_created) {
          setForm((prev) => ({ ...prev, roster_id: String(rpt.roster_id) }));
          setInfoMsg(`Published roster preserved! Created Draft Revision #${rpt.roster_id} with recorded unavailability & revalidation.`);
        } else {
          setInfoMsg('Unavailability recorded in PostgreSQL, affected dates revalidated, and unaffected schedules preserved.');
        }
      }
      loadData();
    } catch (err) {
      setError(extractError(err, 'Change impact analysis failed.'));
    } finally {
      setRunning(false);
    }
  };

  const handleApproveReplacement = async (item, backupEmpId) => {
    if (!report) return;
    setError('');
    setInfoMsg('');
    try {
      const res = await api.post(`/rosters/${report.roster_id}/apply-replacement`, {
        date: item.date,
        brand_process_id: item.brand_process_id,
        replacement_employee_id: backupEmpId,
        reason: `Change impact replacement for ${report.employee.name}`,
      });
      setInfoMsg(
        `Backup assigned to ${item.brand_name} - ${item.process_name} on ${item.date}. ` +
          `Remaining hard conflicts: ${res.data.validation.hard_conflicts}.`
      );
      // Re-run preview on updated roster so report reflects resolved status
      const refresh = await api.post(`/rosters/${res.data.roster_id}/change-impact`, {
        employee_id: Number(form.employee_id),
        start_date: form.start_date,
        end_date: form.end_date,
        unavailability_type: form.unavailability_type,
        reason: form.reason,
        apply_changes: false,
      });
      setReport(refresh.data.impact_report);
    } catch (err) {
      setError(extractError(err, 'Failed to apply backup replacement.'));
    }
  };

  if (loading) return <Loading />;

  return (
    <div className="space-y-6">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      {infoMsg && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-800 px-4 py-3 rounded-lg flex items-center gap-2 text-sm">
          <CheckCircle2 className="w-5 h-5 text-emerald-600 shrink-0" />
          <span>{infoMsg}</span>
        </div>
      )}

      {/* Input Panel */}
      <div className="bg-white border border-slate-200 rounded-xl p-6 shadow-xs space-y-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900 flex items-center gap-2">
            <Activity className="w-5 h-5 text-blue-600" />
            Change Impact Management & Backup Resolution
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            Evaluate what happens when a single-resource brand owner or multi-employee team member becomes unavailable. Revalidates affected assignments without rebuilding unaffected schedules.
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Target Roster *</label>
            <select value={form.roster_id} onChange={(e) => setForm({ ...form, roster_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
              {rosters.map((r) => (
                <option key={r.id} value={r.id}>#{r.id} — {r.name} [{r.status}]</option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Employee Becoming Unavailable *</label>
            <select value={form.employee_id} onChange={(e) => setForm({ ...form, employee_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
              {employees.map((e) => (
                <option key={e.id} value={e.id}>{e.name} ({e.employee_code})</option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Unavailability Type</label>
            <select value={form.unavailability_type} onChange={(e) => setForm({ ...form, unavailability_type: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
              <option value="leave">Approved Leave</option>
              <option value="comp_off">Approved Comp-Off</option>
              <option value="unavailable">Date-Specific Unavailability</option>
            </select>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Start Date *</label>
            <input type="date" value={form.start_date} onChange={(e) => setForm({ ...form, start_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm" />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">End Date *</label>
            <input type="date" value={form.end_date} onChange={(e) => setForm({ ...form, end_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm" />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Reason</label>
            <input value={form.reason} onChange={(e) => setForm({ ...form, reason: e.target.value })} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm" />
          </div>
        </div>

        <div className="flex flex-wrap justify-end gap-3 pt-2">
          <button
            type="button"
            disabled={running}
            onClick={() => runAnalysis(false)}
            className="inline-flex items-center gap-2 px-4 py-2 text-sm font-medium border border-slate-300 hover:bg-slate-50 rounded-lg text-slate-800"
          >
            <Play className="w-4 h-4" />
            Simulate Impact (Dry Run)
          </button>
          <button
            type="button"
            disabled={running}
            onClick={() => runAnalysis(true)}
            className="inline-flex items-center gap-2 px-4 py-2 text-sm font-semibold bg-blue-600 hover:bg-blue-700 text-white rounded-lg"
          >
            <AlertTriangle className="w-4 h-4" />
            Record Unavailability & Update Roster
          </button>
        </div>
      </div>

      {/* Impact Report Output */}
      {report && (
        <div className="space-y-5">
          {/* Summary KPIs */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <div className="bg-white border border-slate-200 rounded-xl p-4">
              <div className="text-xs text-slate-500">Impacted Brand-Processes</div>
              <div className="text-2xl font-bold text-slate-900 mt-1">{report.summary.total_impacted_brand_processes}</div>
            </div>
            <div className="bg-white border border-emerald-200 rounded-xl p-4">
              <div className="text-xs text-emerald-700">Covered by Remaining Team</div>
              <div className="text-2xl font-bold text-emerald-800 mt-1">{report.summary.covered_by_remaining_team}</div>
            </div>
            <div className="bg-white border border-amber-200 rounded-xl p-4">
              <div className="text-xs text-amber-700">Resolvable via Backup</div>
              <div className="text-2xl font-bold text-amber-800 mt-1">{report.summary.resolvable_with_backup}</div>
            </div>
            <div className="bg-white border border-red-200 rounded-xl p-4">
              <div className="text-xs text-red-700">Unresolved Gaps (No Backup)</div>
              <div className="text-2xl font-bold text-red-700 mt-1">{report.summary.unresolved_coverage_gaps}</div>
            </div>
          </div>

          <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap gap-6 text-xs">
            <div>
              <span className="text-slate-500">Affected Brands: </span>
              <span className="font-semibold text-slate-900">
                {report.affected_brands.length > 0 ? report.affected_brands.map((b) => b.name).join(', ') : 'None (already off/unscheduled)'}
              </span>
            </div>
            <div>
              <span className="text-slate-500">Affected Processes: </span>
              <span className="font-semibold text-slate-900">
                {report.affected_processes.length > 0 ? report.affected_processes.map((p) => p.name).join(', ') : 'None'}
              </span>
            </div>
          </div>

          {/* Per-Brand-Process Impact Cards */}
          <div className="space-y-3">
            {report.impact_items.length === 0 ? (
              <div className="bg-white border border-slate-200 rounded-xl p-8 text-center text-sm text-slate-500">
                {report.employee.name} has no active Working assignments on the selected date(s). Zero coverage impact!
              </div>
            ) : (
              report.impact_items.map((item, idx) => (
                <div key={idx} className="bg-white border border-slate-200 rounded-xl p-5 shadow-xs space-y-3">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                      <div className="flex items-center gap-2">
                        <span className="font-semibold text-slate-900 text-sm">
                          {item.brand_name} — {item.process_name}
                        </span>
                        <StatusBadge status={item.impact_status} />
                      </div>
                      <div className="text-xs text-slate-500 mt-1">
                        Date: <strong>{item.date}</strong> • Required Coverage: <strong>{item.required_coverage}</strong> • Remaining Active Staff: <strong>{item.remaining_coverage}</strong>{' '}
                        {item.remaining_employees.length > 0 && `(${item.remaining_employees.join(', ')})`} • Missing: <strong className={item.missing_coverage > 0 ? 'text-red-600' : 'text-emerald-600'}>{item.missing_coverage}</strong>
                      </div>
                    </div>
                  </div>

                  {item.missing_coverage > 0 && (
                    <div className="pt-2 border-t border-slate-100 space-y-2">
                      <div className="text-xs font-semibold text-slate-700">
                        Eligible Backup Recommendations ({item.eligible_backups.length})
                      </div>
                      {item.eligible_backups.length === 0 ? (
                        <div className="p-3 bg-red-50 border border-red-200 rounded-lg text-xs text-red-700 font-medium">
                          Unresolved Coverage Gap: No qualified backup employee is available or has remaining workload capacity for {item.brand_name} — {item.process_name} on {item.date}.
                        </div>
                      ) : (
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                          {item.eligible_backups.map((b) => (
                            <div key={b.employee_id} className="p-3 bg-emerald-50/60 border border-emerald-200 rounded-lg flex items-center justify-between gap-2 text-xs">
                              <div>
                                <div className="font-semibold text-slate-900">{b.employee_name} ({b.employee_code})</div>
                                <div className="text-slate-600 mt-0.5">{b.reasons.join(' ')}</div>
                              </div>
                              {report.applied && (
                                <button
                                  onClick={() => handleApproveReplacement(item, b.employee_id)}
                                  className="inline-flex items-center gap-1 px-2.5 py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white font-semibold rounded-lg shrink-0"
                                >
                                  <UserCheck className="w-3.5 h-3.5" /> Approve
                                </button>
                              )}
                            </div>
                          ))}
                        </div>
                      )}

                      {item.ineligible_candidates.length > 0 && (
                        <details className="text-xs text-slate-500">
                          <summary className="cursor-pointer hover:text-slate-800">
                            View {item.ineligible_candidates.length} ineligible qualified candidate(s) & reasons
                          </summary>
                          <div className="mt-2 space-y-1">
                            {item.ineligible_candidates.map((c) => (
                              <div key={c.employee_id} className="p-2 bg-slate-50 border border-slate-200 rounded">
                                <strong>{c.employee_name}:</strong> {c.reasons.join(' | ')}
                              </div>
                            ))}
                          </div>
                        </details>
                      )}
                    </div>
                  )}
                </div>
              ))
            )}
          </div>
        </div>
      )}
    </div>
  );
};

export default ChangeImpact;
