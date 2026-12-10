import React, { useCallback, useEffect, useState } from 'react';
import { Plus, Edit2 } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const DAYS = [
  { key: 'mon', label: 'Mon', dow: 0 },
  { key: 'tue', label: 'Tue', dow: 1 },
  { key: 'wed', label: 'Wed', dow: 2 },
  { key: 'thu', label: 'Thu', dow: 3 },
  { key: 'fri', label: 'Fri', dow: 4 },
  { key: 'sat', label: 'Sat', dow: 5 },
  { key: 'sun', label: 'Sun', dow: 6 },
];

const INITIAL_FORM = {
  brand_id: '',
  process_id: '',
  mon: true,
  tue: true,
  wed: true,
  thu: true,
  fri: true,
  sat: true,
  sun: false,
  works_on_public_holidays: false,
  min_coverage: 1,
  weekday_coverage: {},
  effective_start_date: new Date().toISOString().slice(0, 10),
  effective_end_date: '',
};

const WorkingRules = () => {
  const [rules, setRules] = useState([]);
  const [brands, setBrands] = useState([]);
  const [processes, setProcesses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [brandFilter, setBrandFilter] = useState('');
  const [modalOpen, setModalOpen] = useState(false);
  const [editingRule, setEditingRule] = useState(null);
  const [form, setForm] = useState(INITIAL_FORM);

  const loadData = useCallback(async () => {
    try {
      const [rRes, bRes, pRes] = await Promise.all([
        api.get('/working-rules', { params: { brand_id: brandFilter || undefined } }),
        api.get('/brands'),
        api.get('/processes'),
      ]);
      setRules(rRes.data.working_rules || []);
      setBrands(bRes.data.brands || []);
      setProcesses(pRes.data.processes || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to load working rules.'));
    } finally {
      setLoading(false);
    }
  }, [brandFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['working_rule_updated', 'brand_created', 'process_updated'], loadData);

  const openCreate = () => {
    setEditingRule(null);
    setForm(INITIAL_FORM);
    setModalOpen(true);
  };

  const openEdit = (rule) => {
    setEditingRule(rule);
    setForm({
      brand_id: rule.brand_id,
      process_id: rule.process_id,
      mon: rule.mon,
      tue: rule.tue,
      wed: rule.wed,
      thu: rule.thu,
      fri: rule.fri,
      sat: rule.sat,
      sun: rule.sun,
      works_on_public_holidays: rule.works_on_public_holidays,
      min_coverage: rule.min_coverage,
      weekday_coverage: rule.weekday_coverage || {},
      effective_start_date: rule.effective_start_date,
      effective_end_date: rule.effective_end_date || '',
    });
    setModalOpen(true);
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setError('');
    try {
      const payload = {
        ...form,
        brand_id: Number(form.brand_id),
        process_id: Number(form.process_id),
        min_coverage: Number(form.min_coverage),
        effective_end_date: form.effective_end_date || null,
      };
      if (editingRule) {
        await api.put(`/working-rules/${editingRule.id}`, payload);
      } else {
        await api.post('/working-rules', payload);
      }
      setModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save working rule.'));
    }
  };

  const columns = [
    { key: 'brand_name', label: 'Brand', render: (r) => <span className="font-semibold text-slate-900">{r.brand_name}</span> },
    { key: 'process_name', label: 'Process' },
    {
      key: 'days',
      label: 'Operating Days',
      render: (r) => (
        <div className="flex gap-1">
          {DAYS.map((d) => (
            <span
              key={d.key}
              className={`px-1.5 py-0.5 rounded text-[11px] font-medium ${
                r[d.key] ? 'bg-emerald-50 text-emerald-700 border border-emerald-200' : 'bg-slate-100 text-slate-400'
              }`}
            >
              {d.label}
            </span>
          ))}
        </div>
      ),
    },
    {
      key: 'works_on_public_holidays',
      label: 'Public Holidays',
      render: (r) => (
        <StatusBadge
          status={r.works_on_public_holidays ? 'Working' : 'Public Holiday'}
          label={r.works_on_public_holidays ? 'Operates' : 'Closed'}
        />
      ),
    },
    {
      key: 'min_coverage',
      label: 'Min Staffing',
      render: (r) => {
        const overrides = Object.entries(r.weekday_coverage || {});
        return (
          <div className="text-xs">
            <span className="font-semibold text-slate-900">{r.min_coverage} min</span>
            {overrides.length > 0 && (
              <div className="text-slate-500">
                Overrides: {overrides.map(([d, c]) => `${DAYS[d]?.label}:${c}`).join(', ')}
              </div>
            )}
          </div>
        );
      },
    },
    { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions',
      label: 'Edit',
      render: (r) => (
        <button onClick={() => openEdit(r)} className="p-1.5 text-slate-500 hover:text-blue-600 hover:bg-blue-50 rounded">
          <Edit2 className="w-4 h-4" />
        </button>
      ),
    },
  ];

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <select value={brandFilter} onChange={(e) => setBrandFilter(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
            <option value="">All Brands</option>
            {brands.map((b) => <option key={b.id} value={b.id}>{b.name}</option>)}
          </select>
          <span className="text-xs text-slate-500">Each brand-process has its own operating calendar & minimum staffing rules.</span>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg"
        >
          <Plus className="w-4 h-4" />
          Configure Working Rule
        </button>
      </div>

      {loading ? <Loading /> : <DataTable columns={columns} data={rules} />}

      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title={editingRule ? `Edit Rule: ${editingRule.brand_name} - ${editingRule.process_name}` : 'Configure Brand-Process Operating Rule'}
        maxWidth="max-w-2xl"
      >
        <form onSubmit={handleSave} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Brand *</label>
              <select
                required
                disabled={Boolean(editingRule)}
                value={form.brand_id}
                onChange={(e) => setForm({ ...form, brand_id: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white disabled:bg-slate-100"
              >
                <option value="">-- Select Brand --</option>
                {brands.map((b) => <option key={b.id} value={b.id}>{b.name}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Process *</label>
              <select
                required
                disabled={Boolean(editingRule)}
                value={form.process_id}
                onChange={(e) => setForm({ ...form, process_id: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white disabled:bg-slate-100"
              >
                <option value="">-- Select Process --</option>
                {processes.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
              </select>
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-slate-700 mb-2">Operating Days & Per-Weekday Coverage Overrides</label>
            <div className="grid grid-cols-7 gap-2">
              {DAYS.map((d) => (
                <div key={d.key} className="border border-slate-200 rounded-lg p-2 text-center bg-slate-50">
                  <label className="flex flex-col items-center gap-1 cursor-pointer">
                    <span className="text-xs font-semibold text-slate-700">{d.label}</span>
                    <input
                      type="checkbox"
                      checked={Boolean(form[d.key])}
                      onChange={(e) => setForm({ ...form, [d.key]: e.target.checked })}
                    />
                  </label>
                  <input
                    type="number"
                    min="0"
                    placeholder="Def"
                    title={`Optional ${d.label} min coverage override`}
                    value={form.weekday_coverage?.[d.dow] ?? ''}
                    onChange={(e) =>
                      setForm({
                        ...form,
                        weekday_coverage: { ...form.weekday_coverage, [d.dow]: e.target.value },
                      })
                    }
                    className="mt-2 w-full border border-slate-300 rounded px-1 py-0.5 text-[11px] text-center bg-white"
                  />
                </div>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 items-center">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Default Min Coverage *</label>
              <input
                type="number"
                min="0"
                max="50"
                required
                value={form.min_coverage}
                onChange={(e) => setForm({ ...form, min_coverage: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Effective Start *</label>
              <input
                type="date"
                required
                value={form.effective_start_date}
                onChange={(e) => setForm({ ...form, effective_start_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Effective End</label>
              <input
                type="date"
                value={form.effective_end_date}
                onChange={(e) => setForm({ ...form, effective_end_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          </div>

          <label className="flex items-center gap-2 text-sm text-slate-800 bg-slate-50 p-3 rounded-lg border border-slate-200 cursor-pointer">
            <input
              type="checkbox"
              checked={form.works_on_public_holidays}
              onChange={(e) => setForm({ ...form, works_on_public_holidays: e.target.checked })}
            />
            <span>Operates on Public Holidays (uncheck if closed on public holidays)</span>
          </label>

          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 text-sm bg-blue-600 text-white font-medium rounded-lg">
              Save Working Rule
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
};

export default WorkingRules;
