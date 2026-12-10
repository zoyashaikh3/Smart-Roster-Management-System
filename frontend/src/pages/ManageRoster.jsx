import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import {
  Download,
  ShieldCheck,
  Send,
  AlertTriangle,
  History,
  Edit3,
  CheckCircle2,
} from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import Calendar from '../components/Calendar';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const VIEW_TABS = [
  { id: 'company', label: 'Company-Wide' },
  { id: 'pod', label: 'Pod-Wise' },
  { id: 'brand', label: 'Brand-Wise' },
  { id: 'process', label: 'Process-Wise' },
  { id: 'employee', label: 'Employee-Wise' },
];

const ManageRoster = ({ defaultView = 'company' }) => {
  const [searchParams] = useSearchParams();
  const [viewType, setViewType] = useState(defaultView);

  const [rosters, setRosters] = useState([]);
  const [selectedRosterId, setSelectedRosterId] = useState(searchParams.get('roster_id') || '');
  const [rosterData, setRosterData] = useState(null);

  const [pods, setPods] = useState([]);
  const [brands, setBrands] = useState([]);
  const [processes, setProcesses] = useState([]);
  const [employees, setEmployees] = useState([]);
  const [brandProcesses, setBrandProcesses] = useState([]);
  const [workingRules, setWorkingRules] = useState([]);

  const [podId, setPodId] = useState(searchParams.get('pod_id') || '');
  const [brandId, setBrandId] = useState(searchParams.get('brand_id') || '');
  const [processId, setProcessId] = useState(searchParams.get('process_id') || '');
  const [employeeId, setEmployeeId] = useState(searchParams.get('employee_id') || '');

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [infoMsg, setInfoMsg] = useState('');
  const [subTab, setSubTab] = useState('schedule'); // schedule | coverage | conflicts | history

  // Manual Edit Modal state
  const [editEntry, setEditEntry] = useState(null);
  const [editForm, setEditForm] = useState({
    status: 'Working',
    shift_name: 'Standard Shift',
    brand_process_ids: [],
    notes: '',
    reason: '',
    allow_conflicts: true,
  });
  const [savingEdit, setSavingEdit] = useState(false);

  useEffect(() => {
    setViewType(defaultView);
  }, [defaultView]);

  const loadMetadata = useCallback(async () => {
    try {
      const [rRes, pRes, bRes, prRes, eRes, bpRes, wrRes] = await Promise.all([
        api.get('/rosters'),
        api.get('/pods'),
        api.get('/brands'),
        api.get('/processes'),
        api.get('/employees'),
        api.get('/brand-processes'),
        api.get('/working-rules'),
      ]);
      const rosterList = rRes.data.rosters || [];
      setRosters(rosterList);
      setPods(pRes.data.pods || []);
      setBrands(bRes.data.brands || []);
      setProcesses(prRes.data.processes || []);
      setEmployees(eRes.data.employees || []);
      setBrandProcesses(bpRes.data.brand_processes || []);
      setWorkingRules(wrRes.data.working_rules || []);

      setSelectedRosterId((prev) => {
        if (prev && rosterList.some((r) => String(r.id) === String(prev))) return prev;
        return rosterList.length > 0 ? String(rosterList[0].id) : '';
      });
    } catch (err) {
      setError(extractError(err, 'Failed to load roster metadata.'));
      setLoading(false);
    }
  }, []);

  const loadRosterDetail = useCallback(async () => {
    if (!selectedRosterId) {
      setRosterData(null);
      setLoading(false);
      return;
    }
    try {
      const params = {};
      if (viewType === 'pod' && podId) params.pod_id = podId;
      if (viewType === 'brand' && brandId) params.brand_id = brandId;
      if (viewType === 'process' && processId) params.process_id = processId;
      if (viewType === 'employee' && employeeId) params.employee_id = employeeId;
      // Also allow secondary filters in company view
      if (viewType === 'company') {
        if (podId) params.pod_id = podId;
        if (brandId) params.brand_id = brandId;
        if (processId) params.process_id = processId;
        if (employeeId) params.employee_id = employeeId;
      }

      const res = await api.get(`/rosters/${selectedRosterId}`, { params });
      setRosterData(res.data);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to load roster details.'));
    } finally {
      setLoading(false);
    }
  }, [selectedRosterId, viewType, podId, brandId, processId, employeeId]);

  useEffect(() => {
    loadMetadata();
  }, [loadMetadata]);

  useEffect(() => {
    if (selectedRosterId) {
      loadRosterDetail();
    }
  }, [selectedRosterId, loadRosterDetail]);

  // Auto-select first entity when switching into focused Pod / Brand / Process / Employee view
  useEffect(() => {
    if (viewType === 'pod' && !podId && pods.length > 0) setPodId(String(pods[0].id));
    if (viewType === 'brand' && !brandId && brands.length > 0) setBrandId(String(brands[0].id));
    if (viewType === 'process' && !processId && processes.length > 0) setProcessId(String(processes[0].id));
    if (viewType === 'employee' && !employeeId && employees.length > 0) setEmployeeId(String(employees[0].id));
  }, [viewType, podId, brandId, processId, employeeId, pods, brands, processes, employees]);

  const syncAll = useCallback(() => {
    loadMetadata();
    loadRosterDetail();
  }, [loadMetadata, loadRosterDetail]);

  useSocketSync(
    ['roster_generated', 'roster_updated', 'roster_validated', 'roster_published', 'conflict_created', 'availability_updated'],
    syncAll
  );

  const openEditModal = (entry) => {
    setEditEntry(entry);
    setEditForm({
      status: entry.status,
      shift_name: entry.shift_name || 'Standard Shift',
      brand_process_ids: (entry.assignments || []).map((a) => a.brand_process_id),
      notes: entry.notes || '',
      reason: '',
      allow_conflicts: true,
    });
  };

  const toggleBpInEdit = (bpId) => {
    setEditForm((prev) => ({
      ...prev,
      brand_process_ids: prev.brand_process_ids.includes(bpId)
        ? prev.brand_process_ids.filter((id) => id !== bpId)
        : [...prev.brand_process_ids, bpId],
    }));
  };

  const handleSaveManualEdit = async (e) => {
    e.preventDefault();
    if (!editEntry) return;
    setSavingEdit(true);
    setError('');
    setInfoMsg('');
    try {
      const res = await api.put(`/rosters/${selectedRosterId}/entries/${editEntry.id}`, editForm);
      const newRosterId = res.data.roster?.id;
      if (res.data.revision_created && newRosterId) {
        setSelectedRosterId(String(newRosterId));
        setInfoMsg(`Published roster preserved! Created Draft Revision #${newRosterId} for this edit.`);
      } else {
        setInfoMsg(
          `Entry updated & revalidated: ${res.data.validation?.hard_conflicts ?? 0} hard conflict(s), ${
            res.data.validation?.soft_conflicts ?? 0
          } soft warning(s).`
        );
      }
      setEditEntry(null);
      syncAll();
    } catch (err) {
      setError(extractError(err, 'Failed to save manual edit.'));
    } finally {
      setSavingEdit(false);
    }
  };

  const handleValidate = async () => {
    if (!selectedRosterId) return;
    setError('');
    setInfoMsg('');
    try {
      const res = await api.post(`/rosters/${selectedRosterId}/validate`);
      const v = res.data.validation;
      setInfoMsg(`Validation finished: ${v.hard_conflicts} hard conflict(s), ${v.soft_conflicts} soft warning(s).`);
      syncAll();
    } catch (err) {
      setError(extractError(err, 'Validation failed.'));
    }
  };

  const handlePublish = async () => {
    if (!selectedRosterId) return;
    setError('');
    setInfoMsg('');
    try {
      await api.post(`/rosters/${selectedRosterId}/publish`);
      setInfoMsg('Roster published successfully and preserved as an official historical record.');
      syncAll();
    } catch (err) {
      setError(extractError(err, 'Cannot publish roster.'));
    }
  };

  const handleExportCsv = async () => {
    if (!selectedRosterId) return;
    try {
      const res = await api.get(`/export/roster/${selectedRosterId}/csv`, {
        params: {
          view_type: viewType,
          pod_id: podId || undefined,
          brand_id: brandId || undefined,
          process_id: processId || undefined,
          employee_id: employeeId || undefined,
        },
        responseType: 'blob',
      });
      const url = window.URL.createObjectURL(new Blob([res.data]));
      const link = document.createElement('a');
      link.href = url;
      link.setAttribute('download', `roster_${selectedRosterId}_${viewType}.csv`);
      document.body.appendChild(link);
      link.click();
      link.remove();
      window.URL.revokeObjectURL(url);
    } catch (err) {
      setError(extractError(err, 'CSV export failed.'));
    }
  };

  const roster = rosterData?.roster;
  const entries = rosterData?.entries || [];
  const dates = rosterData?.dates || [];
  const coverage = rosterData?.coverage || [];
  const conflicts = rosterData?.conflicts || [];
  const history = rosterData?.change_history || [];

  // Contextual summaries for Pod, Brand, Process, Employee views
  const selectedPod = pods.find((p) => String(p.id) === String(podId));
  const selectedBrand = brands.find((b) => String(b.id) === String(brandId));
  const selectedProcess = processes.find((p) => String(p.id) === String(processId));
  const selectedEmployee = employees.find((e) => String(e.id) === String(employeeId));

  const employeeStats = useMemo(() => {
    if (viewType !== 'employee' || !entries.length) return null;
    return {
      working: entries.filter((e) => e.status === 'Working').length,
      weeklyOff: entries.filter((e) => e.status === 'Weekly Off').length,
      leave: entries.filter((e) => e.status === 'Leave').length,
      compOff: entries.filter((e) => e.status === 'Comp-Off').length,
      holiday: entries.filter((e) => e.status === 'Public Holiday').length,
    };
  }, [viewType, entries]);

  if (loading && !rosterData) return <Loading />;

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      {infoMsg && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-800 px-4 py-3 rounded-lg flex items-center gap-2 text-sm">
          <CheckCircle2 className="w-5 h-5 text-emerald-600 shrink-0" />
          <span>{infoMsg}</span>
        </div>
      )}

      {/* Top Controls & Five-View Switcher */}
      <div className="bg-white border border-slate-200 rounded-xl p-4 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-wrap items-center gap-2">
            {VIEW_TABS.map((t) => (
              <button
                key={t.id}
                onClick={() => setViewType(t.id)}
                className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors ${
                  viewType === t.id ? 'bg-slate-900 text-white' : 'bg-slate-100 text-slate-700 hover:bg-slate-200'
                }`}
              >
                {t.label}
              </button>
            ))}
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <select
              value={selectedRosterId}
              onChange={(e) => setSelectedRosterId(e.target.value)}
              className="border border-slate-300 rounded-lg px-3 py-1.5 text-xs font-medium bg-white"
            >
              {rosters.map((r) => (
                <option key={r.id} value={r.id}>
                  #{r.id} — {r.name} [{r.status}]
                </option>
              ))}
            </select>
            {roster && <StatusBadge status={roster.status} />}
          </div>
        </div>

        {/* Scope Filters + Workflow Buttons */}
        <div className="flex flex-wrap items-center justify-between gap-3 pt-3 border-t border-slate-100">
          <div className="flex flex-wrap items-center gap-2.5">
            {(viewType === 'pod' || viewType === 'company') && (
              <select value={podId} onChange={(e) => setPodId(e.target.value)} className="border border-slate-300 rounded-lg px-2.5 py-1.5 text-xs bg-white">
                {viewType === 'company' && <option value="">All Pods</option>}
                {pods.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
              </select>
            )}
            {(viewType === 'brand' || viewType === 'company') && (
              <select value={brandId} onChange={(e) => setBrandId(e.target.value)} className="border border-slate-300 rounded-lg px-2.5 py-1.5 text-xs bg-white">
                {viewType === 'company' && <option value="">All Brands</option>}
                {brands.map((b) => <option key={b.id} value={b.id}>{b.name}</option>)}
              </select>
            )}
            {(viewType === 'process' || viewType === 'company') && (
              <select value={processId} onChange={(e) => setProcessId(e.target.value)} className="border border-slate-300 rounded-lg px-2.5 py-1.5 text-xs bg-white">
                {viewType === 'company' && <option value="">All Processes</option>}
                {processes.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
              </select>
            )}
            {(viewType === 'employee' || viewType === 'company') && (
              <select value={employeeId} onChange={(e) => setEmployeeId(e.target.value)} className="border border-slate-300 rounded-lg px-2.5 py-1.5 text-xs bg-white">
                {viewType === 'company' && <option value="">All Employees</option>}
                {employees.map((e) => <option key={e.id} value={e.id}>{e.name} ({e.employee_code})</option>)}
              </select>
            )}
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <button
              onClick={handleValidate}
              disabled={!roster}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-indigo-50 text-indigo-700 hover:bg-indigo-100 border border-indigo-200"
            >
              <ShieldCheck className="w-3.5 h-3.5" /> Validate
            </button>
            {roster && roster.status !== 'Published' && (
              <button
                onClick={handlePublish}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-blue-600 text-white hover:bg-blue-700"
              >
                <Send className="w-3.5 h-3.5" /> Publish Roster
              </button>
            )}
            <button
              onClick={handleExportCsv}
              disabled={!roster}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-slate-800 text-white hover:bg-slate-900"
            >
              <Download className="w-3.5 h-3.5" /> Export CSV
            </button>
          </div>
        </div>
      </div>

      {/* Contextual Summary Card for Focused Views */}
      {viewType === 'pod' && selectedPod && (
        <div className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
          <div>
            <span className="text-slate-500">Pod Name</span>
            <div className="font-semibold text-slate-900 text-sm">{selectedPod.name}</div>
          </div>
          <div>
            <span className="text-slate-500">Pod Lead</span>
            <div className="font-semibold text-slate-900 text-sm">{selectedPod.lead_employee_name || 'Unassigned'}</div>
          </div>
          <div>
            <span className="text-slate-500">Team Size</span>
            <div className="font-semibold text-slate-900 text-sm">{selectedPod.employee_count} Active Employees</div>
          </div>
        </div>
      )}

      {viewType === 'brand' && selectedBrand && (
        <div className="bg-white border border-slate-200 rounded-xl p-4 space-y-2 text-xs">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <span className="text-slate-500">Brand Overview: </span>
              <span className="font-semibold text-slate-900 text-sm">{selectedBrand.name}</span>
            </div>
            <div className="flex flex-wrap gap-1.5">
              {workingRules
                .filter((r) => String(r.brand_id) === String(brandId))
                .map((r) => (
                  <span key={r.id} className="px-2 py-0.5 rounded bg-slate-100 text-slate-700 border border-slate-200">
                    {r.process_name}: {r.sun ? '7d' : 'Mon-Sat'} (Min {r.min_coverage})
                  </span>
                ))}
            </div>
          </div>
        </div>
      )}

      {viewType === 'process' && selectedProcess && (
        <div className="bg-white border border-slate-200 rounded-xl p-4 text-xs flex flex-wrap items-center justify-between gap-3">
          <div>
            <span className="text-slate-500">Process: </span>
            <span className="font-semibold text-slate-900 text-sm">{selectedProcess.name}</span>
            <span className="text-slate-500 ml-2">({selectedProcess.description})</span>
          </div>
          <span className="font-semibold text-blue-700">{selectedProcess.brand_count} Associated Brands</span>
        </div>
      )}

      {viewType === 'employee' && selectedEmployee && employeeStats && (
        <div className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-2 sm:grid-cols-6 gap-3 text-xs">
          <div className="col-span-2 sm:col-span-1">
            <div className="text-slate-500">Employee</div>
            <div className="font-semibold text-slate-900">{selectedEmployee.name}</div>
            <div className="text-slate-500">{selectedEmployee.pod_name || 'No Pod'}</div>
          </div>
          <div className="bg-emerald-50 p-2.5 rounded-lg border border-emerald-200">
            <div className="text-emerald-700">Working</div>
            <div className="text-lg font-bold text-emerald-900">{employeeStats.working}</div>
          </div>
          <div className="bg-slate-50 p-2.5 rounded-lg border border-slate-200">
            <div className="text-slate-600">Weekly Offs</div>
            <div className="text-lg font-bold text-slate-900">{employeeStats.weeklyOff}</div>
          </div>
          <div className="bg-amber-50 p-2.5 rounded-lg border border-amber-200">
            <div className="text-amber-700">Leaves</div>
            <div className="text-lg font-bold text-amber-900">{employeeStats.leave}</div>
          </div>
          <div className="bg-amber-50 p-2.5 rounded-lg border border-amber-200">
            <div className="text-amber-700">Comp-Offs</div>
            <div className="text-lg font-bold text-amber-900">{employeeStats.compOff}</div>
          </div>
          <div className="bg-sky-50 p-2.5 rounded-lg border border-sky-200">
            <div className="text-sky-700">Public Holidays</div>
            <div className="text-lg font-bold text-sky-900">{employeeStats.holiday}</div>
          </div>
        </div>
      )}

      {/* Sub-Tabs */}
      <div className="flex gap-2 border-b border-slate-200">
        {[
          { id: 'schedule', label: 'Schedule Grid' },
          { id: 'coverage', label: `Daily Coverage (${coverage.filter((c) => c.missing_coverage > 0).length} Gaps)` },
          { id: 'conflicts', label: `Conflicts (${conflicts.length})` },
          { id: 'history', label: `Change History (${history.length})` },
        ].map((st) => (
          <button
            key={st.id}
            onClick={() => setSubTab(st.id)}
            className={`px-4 py-2 text-xs font-semibold border-b-2 transition-colors ${
              subTab === st.id
                ? 'border-blue-600 text-blue-600'
                : 'border-transparent text-slate-500 hover:text-slate-800'
            }`}
          >
            {st.label}
          </button>
        ))}
      </div>

      {/* SCHEDULE GRID OR EMPLOYEE TABLE */}
      {subTab === 'schedule' && (
        <>
          <Calendar dates={dates} entries={entries} conflicts={conflicts} onCellClick={openEditModal} />

          {viewType === 'employee' && (
            <div className="bg-white border border-slate-200 rounded-xl overflow-hidden">
              <div className="px-4 py-3 bg-slate-50 border-b border-slate-200 text-xs font-semibold text-slate-700">
                Day-by-Day Employee Schedule ({entries.length} days)
              </div>
              <div className="overflow-x-auto">
                <table className="min-w-full divide-y divide-slate-200 text-xs">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Date</th>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Status</th>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Assigned Brands & Processes</th>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Workload</th>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Notes</th>
                      <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Edit</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {entries.map((e) => (
                      <tr key={e.id} className="hover:bg-slate-50">
                        <td className="px-4 py-2 font-mono">{e.roster_date}</td>
                        <td className="px-4 py-2"><StatusBadge status={e.status} /></td>
                        <td className="px-4 py-2">
                          {e.assignments?.length > 0
                            ? e.assignments.map((a) => `${a.brand_name} (${a.process_name} ${a.allocated_workload}%)`).join(', ')
                            : '—'}
                        </td>
                        <td className="px-4 py-2 font-semibold">{e.total_workload}%</td>
                        <td className="px-4 py-2 text-slate-500">{e.notes || '—'}</td>
                        <td className="px-4 py-2">
                          <button onClick={() => openEditModal(e)} className="text-blue-600 hover:underline inline-flex items-center gap-1">
                            <Edit3 className="w-3.5 h-3.5" /> Edit
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </>
      )}

      {/* DAILY COVERAGE TABLE */}
      {subTab === 'coverage' && (
        <div className="bg-white border border-slate-200 rounded-xl overflow-hidden">
          <div className="overflow-x-auto max-h-[520px]">
            <table className="min-w-full divide-y divide-slate-200 text-xs">
              <thead className="bg-slate-50 sticky top-0">
                <tr>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Date</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Brand</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Process</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Operating</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Required</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Actual</th>
                  <th className="px-4 py-2.5 text-left font-semibold text-slate-600">Gap</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {coverage.filter((c) => c.is_operating || c.actual_coverage > 0).map((c, idx) => (
                  <tr key={idx} className={c.missing_coverage > 0 ? 'bg-red-50/50' : ''}>
                    <td className="px-4 py-2 font-mono">{c.date}</td>
                    <td className="px-4 py-2 font-medium text-slate-900">{c.brand_name}</td>
                    <td className="px-4 py-2">{c.process_name}</td>
                    <td className="px-4 py-2">
                      <StatusBadge status={c.is_operating ? 'Working' : 'Weekly Off'} label={c.is_operating ? 'Operating' : 'Closed'} />
                    </td>
                    <td className="px-4 py-2 font-semibold">{c.required_coverage}</td>
                    <td className="px-4 py-2 font-semibold">{c.actual_coverage}</td>
                    <td className="px-4 py-2">
                      {c.missing_coverage > 0 ? (
                        <StatusBadge status="hard" label={`-${c.missing_coverage} Gap`} />
                      ) : (
                        <StatusBadge status="Validated" label="Covered" />
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* CONFLICTS TAB */}
      {subTab === 'conflicts' && (
        <div className="space-y-2.5">
          {conflicts.length === 0 ? (
            <div className="bg-white border border-slate-200 rounded-xl p-8 text-center text-sm text-slate-500">
              No conflicts detected for this roster! Ready for publication.
            </div>
          ) : (
            conflicts.map((c) => (
              <div key={c.id} className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3 text-xs">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <StatusBadge status={c.severity} />
                    <span className="font-mono font-semibold text-slate-700">{c.conflict_type}</span>
                    {c.date && <span className="text-slate-500">• {c.date}</span>}
                  </div>
                  <p className="text-slate-700 text-sm">{c.explanation}</p>
                </div>
                <StatusBadge status={c.resolution_status} />
              </div>
            ))
          )}
        </div>
      )}

      {/* HISTORY TAB */}
      {subTab === 'history' && (
        <div className="bg-white border border-slate-200 rounded-xl divide-y divide-slate-100">
          {history.length === 0 ? (
            <div className="p-8 text-center text-sm text-slate-500">No change history recorded.</div>
          ) : (
            history.map((h) => (
              <div key={h.id} className="p-3.5 text-xs flex flex-wrap items-center justify-between gap-2">
                <div>
                  <span className="font-semibold text-slate-900 uppercase mr-2">{h.change_type}</span>
                  {h.employee_name && <span className="font-medium text-blue-700 mr-2">[{h.employee_name}]</span>}
                  <span className="text-slate-700">{h.reason}</span>
                  {h.previous_value && h.new_value && (
                    <div className="text-slate-500 mt-0.5">
                      {h.previous_value} → {h.new_value}
                    </div>
                  )}
                </div>
                <div className="text-slate-400">
                  {h.changed_by} • {h.created_at ? new Date(h.created_at).toLocaleString() : ''}
                </div>
              </div>
            ))
          )}
        </div>
      )}

      {/* Manual Edit Modal */}
      <Modal
        isOpen={Boolean(editEntry)}
        onClose={() => setEditEntry(null)}
        title={editEntry ? `Manual Edit: ${editEntry.employee_name} on ${editEntry.roster_date}` : ''}
        subtitle={
          roster?.status === 'Published'
            ? 'Editing a Published roster creates a new Draft revision while preserving the published history.'
            : 'All manual changes are validated against hard constraints in PostgreSQL.'
        }
        maxWidth="max-w-2xl"
      >
        {editEntry && (
          <form onSubmit={handleSaveManualEdit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-xs font-medium text-slate-700 mb-1">Schedule Status</label>
                <select
                  value={editForm.status}
                  onChange={(e) => setEditForm({ ...editForm, status: e.target.value })}
                  className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
                >
                  <option value="Working">Working</option>
                  <option value="Weekly Off">Weekly Off</option>
                  <option value="Leave">Leave</option>
                  <option value="Comp-Off">Comp-Off</option>
                  <option value="Public Holiday">Public Holiday</option>
                  <option value="Unavailable">Unavailable</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-medium text-slate-700 mb-1">Shift</label>
                <input
                  value={editForm.shift_name}
                  onChange={(e) => setEditForm({ ...editForm, shift_name: e.target.value })}
                  className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                />
              </div>
            </div>

            {editForm.status === 'Working' && (
              <div>
                <label className="block text-xs font-medium text-slate-700 mb-2">
                  Assigned Brand-Processes ({editForm.brand_process_ids.length} selected)
                </label>
                <div className="max-h-52 overflow-y-auto grid grid-cols-1 sm:grid-cols-2 gap-2 border border-slate-200 rounded-lg p-3 bg-slate-50">
                  {brandProcesses.filter((bp) => bp.status === 'active').map((bp) => (
                    <label key={bp.id} className="flex items-center gap-2 text-xs p-1.5 bg-white border border-slate-200 rounded cursor-pointer">
                      <input
                        type="checkbox"
                        checked={editForm.brand_process_ids.includes(bp.id)}
                        onChange={() => toggleBpInEdit(bp.id)}
                      />
                      <span className="truncate">
                        <strong>{bp.brand_name}</strong> — {bp.process_name}
                      </span>
                    </label>
                  ))}
                </div>
              </div>
            )}

            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Reason for Change *</label>
              <input
                required
                value={editForm.reason}
                onChange={(e) => setEditForm({ ...editForm, reason: e.target.value })}
                placeholder="e.g. Shift swap approved / Backup coverage"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>

            <label className="flex items-center gap-2 text-xs text-slate-700">
              <input
                type="checkbox"
                checked={editForm.allow_conflicts}
                onChange={(e) => setEditForm({ ...editForm, allow_conflicts: e.target.checked })}
              />
              <span>Save as Draft even if conflicts arise (otherwise reject invalid edits)</span>
            </label>

            <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
              <button type="button" onClick={() => setEditEntry(null)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
                Cancel
              </button>
              <button type="submit" disabled={savingEdit} className="px-4 py-2 text-sm bg-blue-600 text-white font-medium rounded-lg">
                {savingEdit ? 'Validating & Saving...' : 'Save & Revalidate'}
              </button>
            </div>
          </form>
        )}
      </Modal>
    </div>
  );
};

export default ManageRoster;
