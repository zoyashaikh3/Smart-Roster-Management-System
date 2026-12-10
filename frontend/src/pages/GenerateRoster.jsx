import React, { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { CalendarPlus, CheckCircle2, Eye, Send, ShieldCheck } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const MONTHS = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const GenerateRoster = () => {
  const navigate = useNavigate();
  const now = new Date();
  const [month, setMonth] = useState(now.getMonth() + 1);
  const [year, setYear] = useState(now.getFullYear());
  const [scope, setScope] = useState('company');
  const [scopeId, setScopeId] = useState('');
  const [notes, setNotes] = useState('');

  const [pods, setPods] = useState([]);
  const [brands, setBrands] = useState([]);
  const [rosters, setRosters] = useState([]);
  const [loading, setLoading] = useState(true);
  const [generating, setGenerating] = useState(false);
  const [error, setError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const loadData = useCallback(async () => {
    try {
      const [rRes, pRes, bRes] = await Promise.all([
        api.get('/rosters'),
        api.get('/pods'),
        api.get('/brands'),
      ]);
      setRosters(rRes.data.rosters || []);
      setPods(pRes.data.pods || []);
      setBrands(bRes.data.brands || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch rosters.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['roster_generated', 'roster_validated', 'roster_published', 'roster_updated'], loadData);

  const handleGenerate = async (e) => {
    e.preventDefault();
    setGenerating(true);
    setError('');
    setSuccessMsg('');
    try {
      const res = await api.post('/rosters/generate', {
        month: Number(month),
        year: Number(year),
        scope,
        scope_id: scope !== 'company' && scopeId ? Number(scopeId) : null,
        notes,
      });
      const r = res.data.roster;
      const val = res.data.validation;
      setSuccessMsg(
        `Generated "${r.name}" (${r.status}) with ${val.hard_conflicts} hard conflict(s) and ${val.soft_conflicts} soft warning(s).`
      );
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to generate roster.'));
    } finally {
      setGenerating(false);
    }
  };

  const handleValidate = async (id) => {
    setError('');
    try {
      await api.post(`/rosters/${id}/validate`);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Validation failed.'));
    }
  };

  const handlePublish = async (id) => {
    setError('');
    try {
      await api.post(`/rosters/${id}/publish`);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Cannot publish roster.'));
    }
  };

  const columns = [
    {
      key: 'name',
      label: 'Roster Name',
      render: (r) => (
        <div>
          <div className="font-semibold text-slate-900">{r.name}</div>
          <div className="text-xs text-slate-500">
            {MONTHS[r.month - 1]} {r.year} • Scope: {r.scope} • v{r.version}
          </div>
        </div>
      ),
    },
    { key: 'status', label: 'State', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'summary',
      label: 'Entries & Staffing',
      render: (r) => (
        <div className="text-xs text-slate-600">
          <span className="font-semibold text-emerald-700">{r.summary?.working ?? 0} Working</span> •{' '}
          <span>{r.summary?.weekly_off ?? 0} WO</span> • <span>{r.summary?.leave ?? 0} LV</span>
        </div>
      ),
    },
    {
      key: 'conflicts',
      label: 'Validation',
      render: (r) => (
        <div className="flex items-center gap-1.5">
          <StatusBadge
            status={(r.summary?.hard_conflicts ?? 0) > 0 ? 'hard' : 'Validated'}
            label={`${r.summary?.hard_conflicts ?? 0} Hard`}
          />
          <StatusBadge status="soft" label={`${r.summary?.soft_conflicts ?? 0} Soft`} />
        </div>
      ),
    },
    {
      key: 'actions',
      label: 'Workflow Actions',
      render: (r) => (
        <div className="flex items-center gap-1.5">
          <button
            onClick={() => navigate(`/manage-roster?roster_id=${r.id}`)}
            className="inline-flex items-center gap-1 px-2.5 py-1 text-xs font-medium bg-slate-100 hover:bg-slate-200 rounded text-slate-700"
          >
            <Eye className="w-3.5 h-3.5" /> Open
          </button>
          <button
            onClick={() => handleValidate(r.id)}
            className="inline-flex items-center gap-1 px-2.5 py-1 text-xs font-medium bg-indigo-50 hover:bg-indigo-100 rounded text-indigo-700"
          >
            <ShieldCheck className="w-3.5 h-3.5" /> Validate
          </button>
          {r.status !== 'Published' && (
            <button
              onClick={() => handlePublish(r.id)}
              className="inline-flex items-center gap-1 px-2.5 py-1 text-xs font-medium bg-blue-600 hover:bg-blue-700 rounded text-white"
            >
              <Send className="w-3.5 h-3.5" /> Publish
            </button>
          )}
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-6">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      {successMsg && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-800 px-4 py-3 rounded-lg flex items-center gap-2 text-sm">
          <CheckCircle2 className="w-5 h-5 text-emerald-600 shrink-0" />
          <span>{successMsg}</span>
        </div>
      )}

      {/* Generator Card */}
      <form onSubmit={handleGenerate} className="bg-white border border-slate-200 rounded-xl p-6 shadow-xs space-y-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900">Generate Monthly Roster</h2>
          <p className="text-xs text-slate-500 mt-0.5">
            Runs the deterministic constraint-aware algorithm over active employees, operating calendars, leaves, weekly offs, and workload limits.
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Month *</label>
            <select value={month} onChange={(e) => setMonth(e.target.value)} className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
              {MONTHS.map((m, idx) => <option key={idx + 1} value={idx + 1}>{m}</option>)}
            </select>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Year *</label>
            <input
              type="number"
              min="2020"
              max="2035"
              value={year}
              onChange={(e) => setYear(e.target.value)}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Scope</label>
            <select
              value={scope}
              onChange={(e) => {
                setScope(e.target.value);
                setScopeId('');
              }}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
            >
              <option value="company">Company-Wide</option>
              <option value="pod">Pod-Wise</option>
              <option value="brand">Brand-Wise</option>
            </select>
          </div>

          {scope !== 'company' ? (
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">
                Select {scope === 'pod' ? 'Pod' : 'Brand'} *
              </label>
              <select
                required
                value={scopeId}
                onChange={(e) => setScopeId(e.target.value)}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
              >
                <option value="">-- Choose --</option>
                {(scope === 'pod' ? pods : brands).map((item) => (
                  <option key={item.id} value={item.id}>{item.name}</option>
                ))}
              </select>
            </div>
          ) : (
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Notes (Optional)</label>
              <input
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                placeholder="e.g. Holiday peak schedule"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          )}
        </div>

        <div className="flex justify-end pt-2">
          <button
            type="submit"
            disabled={generating}
            className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 disabled:bg-blue-400 text-white text-sm font-semibold px-5 py-2.5 rounded-lg transition-colors"
          >
            <CalendarPlus className="w-4 h-4" />
            <span>{generating ? 'Generating Roster...' : 'Generate Roster'}</span>
          </button>
        </div>
      </form>

      {/* Roster History */}
      <div>
        <h3 className="text-sm font-semibold text-slate-900 mb-3">Generated & Historical Rosters ({rosters.length})</h3>
        {loading ? <Loading /> : <DataTable columns={columns} data={rosters} />}
      </div>
    </div>
  );
};

export default GenerateRoster;
