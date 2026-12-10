import React, { useCallback, useEffect, useState } from 'react';
import { Plus, Edit2, PowerOff } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const INITIAL_FORM = {
  employee_id: '',
  brand_id: '',
  process_id: '',
  effective_start_date: new Date().toISOString().slice(0, 10),
  effective_end_date: '',
  allocated_workload: 30,
  is_primary: true,
  notes: '',
};

const Assignments = () => {
  const [assignments, setAssignments] = useState([]);
  const [employees, setEmployees] = useState([]);
  const [brands, setBrands] = useState([]);
  const [processes, setProcesses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [empFilter, setEmpFilter] = useState('');
  const [brandFilter, setBrandFilter] = useState('');
  const [processFilter, setProcessFilter] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(INITIAL_FORM);

  const loadData = useCallback(async () => {
    try {
      const [aRes, eRes, bRes, pRes] = await Promise.all([
        api.get('/assignments', {
          params: {
            employee_id: empFilter || undefined,
            brand_id: brandFilter || undefined,
            process_id: processFilter || undefined,
          },
        }),
        api.get('/employees'),
        api.get('/brands'),
        api.get('/processes'),
      ]);
      setAssignments(aRes.data.assignments || []);
      setEmployees(eRes.data.employees || []);
      setBrands(bRes.data.brands || []);
      setProcesses(pRes.data.processes || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch resource allocations.'));
    } finally {
      setLoading(false);
    }
  }, [empFilter, brandFilter, processFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['assignment_updated', 'employee_created', 'employee_updated', 'employee_deactivated', 'brand_created'], loadData);

  const openCreate = () => {
    setEditing(null);
    setForm(INITIAL_FORM);
    setModalOpen(true);
  };

  const openEdit = (a) => {
    setEditing(a);
    setForm({
      employee_id: a.employee_id,
      brand_id: a.brand_id,
      process_id: a.process_id,
      effective_start_date: a.effective_start_date,
      effective_end_date: a.effective_end_date || '',
      allocated_workload: a.allocated_workload,
      is_primary: a.is_primary,
      notes: a.notes || '',
    });
    setModalOpen(true);
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setError('');
    try {
      const payload = {
        ...form,
        employee_id: Number(form.employee_id),
        brand_id: Number(form.brand_id),
        process_id: Number(form.process_id),
        allocated_workload: Number(form.allocated_workload),
        effective_end_date: form.effective_end_date || null,
      };
      if (editing) {
        await api.put(`/assignments/${editing.id}`, payload);
      } else {
        await api.post('/assignments', payload);
      }
      setModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save assignment.'));
    }
  };

  const handleDeactivate = async (a) => {
    try {
      await api.post(`/assignments/${a.id}/deactivate`);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to deactivate assignment.'));
    }
  };

  const columns = [
    {
      key: 'employee_name',
      label: 'Employee',
      render: (r) => (
        <div>
          <div className="font-medium text-slate-900">{r.employee_name}</div>
          <div className="text-xs text-slate-500">{r.employee_code} • {r.pod_name || 'No Pod'}</div>
        </div>
      ),
    },
    { key: 'brand_name', label: 'Brand', render: (r) => <span className="font-medium text-slate-800">{r.brand_name}</span> },
    { key: 'process_name', label: 'Process' },
    {
      key: 'allocated_workload',
      label: 'Workload / Cap',
      render: (r) => <span className="font-semibold text-slate-800">{r.allocated_workload}% / {r.max_workload}%</span>,
    },
    {
      key: 'is_primary',
      label: 'Role',
      render: (r) => (
        <StatusBadge status={r.is_primary ? 'Working' : 'Pending'} label={r.is_primary ? 'Primary' : 'Secondary/Backup'} />
      ),
    },
    {
      key: 'effective_start_date',
      label: 'Effective Dates',
      render: (r) => <span className="text-xs text-slate-600">{r.effective_start_date} → {r.effective_end_date || 'Ongoing'}</span>,
    },
    { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions',
      label: 'Actions',
      render: (r) => (
        <div className="flex items-center gap-1">
          <button onClick={() => openEdit(r)} className="p-1.5 text-slate-500 hover:text-indigo-600 hover:bg-indigo-50 rounded">
            <Edit2 className="w-4 h-4" />
          </button>
          {r.status === 'active' && (
            <button onClick={() => handleDeactivate(r)} className="p-1.5 text-slate-500 hover:text-red-600 hover:bg-red-50 rounded">
              <PowerOff className="w-4 h-4" />
            </button>
          )}
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3">
          <select value={empFilter} onChange={(e) => setEmpFilter(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
            <option value="">All Employees</option>
            {employees.map((e) => <option key={e.id} value={e.id}>{e.name} ({e.employee_code})</option>)}
          </select>
          <select value={brandFilter} onChange={(e) => setBrandFilter(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
            <option value="">All Brands</option>
            {brands.map((b) => <option key={b.id} value={b.id}>{b.name}</option>)}
          </select>
          <select value={processFilter} onChange={(e) => setProcessFilter(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white">
            <option value="">All Processes</option>
            {processes.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
          </select>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg"
        >
          <Plus className="w-4 h-4" />
          Create Allocation
        </button>
      </div>

      {loading ? <Loading /> : <DataTable columns={columns} data={assignments} />}

      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title={editing ? 'Edit Resource Allocation' : 'Create Resource Allocation'}
        subtitle="Workload capacity is strictly enforced across overlapping effective date ranges."
      >
        <form onSubmit={handleSave} className="space-y-4">
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Active Employee *</label>
            <select
              required
              disabled={Boolean(editing)}
              value={form.employee_id}
              onChange={(e) => setForm({ ...form, employee_id: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white disabled:bg-slate-100"
            >
              <option value="">-- Select Employee --</option>
              {employees.filter((e) => e.employment_status === 'active').map((e) => (
                <option key={e.id} value={e.id}>
                  {e.name} ({e.employee_code}) - Current Load: {e.allocated_workload}% / {e.default_max_workload}%
                </option>
              ))}
            </select>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Brand *</label>
              <select
                required
                disabled={Boolean(editing)}
                value={form.brand_id}
                onChange={(e) => setForm({ ...form, brand_id: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white disabled:bg-slate-100"
              >
                <option value="">-- Select Brand --</option>
                {brands.filter((b) => b.status === 'active').map((b) => <option key={b.id} value={b.id}>{b.name}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Process *</label>
              <select
                required
                disabled={Boolean(editing)}
                value={form.process_id}
                onChange={(e) => setForm({ ...form, process_id: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white disabled:bg-slate-100"
              >
                <option value="">-- Select Process --</option>
                {processes.filter((p) => p.status === 'active').map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
              </select>
            </div>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Effective Start Date *</label>
              <input
                type="date"
                required
                value={form.effective_start_date}
                onChange={(e) => setForm({ ...form, effective_start_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Effective End Date</label>
              <input
                type="date"
                value={form.effective_end_date}
                onChange={(e) => setForm({ ...form, effective_end_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          </div>
          <div className="grid grid-cols-2 gap-4 items-center">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Allocated Workload (%) *</label>
              <input
                type="number"
                min="1"
                max="200"
                required
                value={form.allocated_workload}
                onChange={(e) => setForm({ ...form, allocated_workload: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <label className="flex items-center gap-2 text-sm text-slate-700 mt-5 cursor-pointer">
              <input
                type="checkbox"
                checked={form.is_primary}
                onChange={(e) => setForm({ ...form, is_primary: e.target.checked })}
              />
              <span>Primary Resource Assignment</span>
            </label>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Notes</label>
            <input
              value={form.notes}
              onChange={(e) => setForm({ ...form, notes: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
            />
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 text-sm bg-blue-600 text-white font-medium rounded-lg">
              Save Allocation
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
};

export default Assignments;
