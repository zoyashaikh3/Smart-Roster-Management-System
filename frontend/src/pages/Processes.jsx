import React, { useCallback, useEffect, useState } from 'react';
import { Plus, Edit2, Link2 } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const Processes = () => {
  const [processes, setProcesses] = useState([]);
  const [brands, setBrands] = useState([]);
  const [brandProcesses, setBrandProcesses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [procModalOpen, setProcModalOpen] = useState(false);
  const [editingProc, setEditingProc] = useState(null);
  const [form, setForm] = useState({ process_code: '', name: '', description: '', incompatible_group: '', status: 'active' });

  const [assocModalOpen, setAssocModalOpen] = useState(false);
  const [assocForm, setAssocForm] = useState({ brand_id: '', process_id: '' });

  const loadData = useCallback(async () => {
    try {
      const [pRes, bRes, bpRes] = await Promise.all([
        api.get('/processes'),
        api.get('/brands'),
        api.get('/brand-processes'),
      ]);
      setProcesses(pRes.data.processes || []);
      setBrands(bRes.data.brands || []);
      setBrandProcesses(bpRes.data.brand_processes || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch processes.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['process_updated', 'brand_created', 'brand_updated'], loadData);

  const openCreate = () => {
    setEditingProc(null);
    setForm({ process_code: '', name: '', description: '', incompatible_group: '', status: 'active' });
    setProcModalOpen(true);
  };

  const openEdit = (proc) => {
    setEditingProc(proc);
    setForm({
      process_code: proc.process_code,
      name: proc.name,
      description: proc.description || '',
      incompatible_group: proc.incompatible_group || '',
      status: proc.status,
    });
    setProcModalOpen(true);
  };

  const handleSaveProcess = async (e) => {
    e.preventDefault();
    setError('');
    try {
      if (editingProc) {
        await api.put(`/processes/${editingProc.id}`, form);
      } else {
        await api.post('/processes', form);
      }
      setProcModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save process.'));
    }
  };

  const handleAssociate = async (e) => {
    e.preventDefault();
    setError('');
    try {
      await api.post('/brand-processes', {
        brand_id: Number(assocForm.brand_id),
        process_id: Number(assocForm.process_id),
      });
      setAssocModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to associate process with brand.'));
    }
  };

  const toggleBpStatus = async (bp) => {
    try {
      await api.put(`/brand-processes/${bp.id}`, {
        status: bp.status === 'active' ? 'inactive' : 'active',
      });
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update association status.'));
    }
  };

  const columns = [
    { key: 'process_code', label: 'Code', render: (r) => <span className="font-mono font-semibold text-slate-900">{r.process_code}</span> },
    {
      key: 'name',
      label: 'Process Name',
      render: (r) => (
        <div>
          <div className="font-medium text-slate-900">{r.name}</div>
          <div className="text-xs text-slate-500">{r.description}</div>
        </div>
      ),
    },
    { key: 'incompatible_group', label: 'Exclusion Group', render: (r) => r.incompatible_group || <span className="text-slate-400">Compatible with all</span> },
    { key: 'brand_count', label: 'Active Brands', render: (r) => `${r.brand_count} brands` },
    { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions',
      label: 'Actions',
      render: (r) => (
        <button onClick={() => openEdit(r)} className="p-1.5 text-slate-500 hover:text-indigo-600 hover:bg-indigo-50 rounded">
          <Edit2 className="w-4 h-4" />
        </button>
      ),
    },
  ];

  const bpColumns = [
    { key: 'brand_name', label: 'Brand', render: (r) => <span className="font-medium text-slate-900">{r.brand_name}</span> },
    { key: 'process_name', label: 'Process' },
    { key: 'active_assignments', label: 'Active Allocations' },
    { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions',
      label: 'Toggle',
      render: (r) => (
        <button
          onClick={() => toggleBpStatus(r)}
          className="text-xs px-2.5 py-1 border border-slate-200 rounded hover:bg-slate-50 font-medium"
        >
          {r.status === 'active' ? 'Deactivate' : 'Activate'}
        </button>
      ),
    },
  ];

  if (loading) return <Loading />;

  return (
    <div className="space-y-6">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="flex flex-wrap items-center justify-between gap-3 bg-white border border-slate-200 rounded-xl p-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900">Centralized Operational Processes</h2>
          <p className="text-xs text-slate-500">Reusable process definitions shared across multiple D2C brands.</p>
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={() => setAssocModalOpen(true)}
            className="inline-flex items-center gap-2 bg-slate-800 hover:bg-slate-900 text-white text-sm font-medium px-3.5 py-2 rounded-lg"
          >
            <Link2 className="w-4 h-4" />
            Associate Brand & Process
          </button>
          <button
            onClick={openCreate}
            className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg"
          >
            <Plus className="w-4 h-4" />
            Add Process
          </button>
        </div>
      </div>

      <DataTable columns={columns} data={processes} />

      <div>
        <h3 className="text-sm font-semibold text-slate-900 mb-3">Brand-to-Process Associations ({brandProcesses.length})</h3>
        <DataTable columns={bpColumns} data={brandProcesses} />
      </div>

      <Modal
        isOpen={procModalOpen}
        onClose={() => setProcModalOpen(false)}
        title={editingProc ? `Edit ${editingProc.name}` : 'Create Operational Process'}
      >
        <form onSubmit={handleSaveProcess} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Process Code *</label>
              <input
                required
                value={form.process_code}
                onChange={(e) => setForm({ ...form, process_code: e.target.value })}
                placeholder="PROC-QA"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Process Name *</label>
              <input
                required
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Description</label>
            <textarea
              rows={2}
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
            />
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Incompatible Group (Optional)</label>
              <input
                value={form.incompatible_group}
                onChange={(e) => setForm({ ...form, incompatible_group: e.target.value })}
                placeholder="e.g. EXCLUSIVE_VOICE"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Status</label>
              <select
                value={form.status}
                onChange={(e) => setForm({ ...form, status: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
              >
                <option value="active">Active</option>
                <option value="inactive">Inactive</option>
              </select>
            </div>
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setProcModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 text-sm bg-blue-600 text-white font-medium rounded-lg">
              Save Process
            </button>
          </div>
        </form>
      </Modal>

      <Modal
        isOpen={assocModalOpen}
        onClose={() => setAssocModalOpen(false)}
        title="Associate Process with Brand"
      >
        <form onSubmit={handleAssociate} className="space-y-4">
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Brand *</label>
            <select
              required
              value={assocForm.brand_id}
              onChange={(e) => setAssocForm({ ...assocForm, brand_id: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
            >
              <option value="">-- Select Brand --</option>
              {brands.filter((b) => b.status === 'active').map((b) => (
                <option key={b.id} value={b.id}>{b.name}</option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Process *</label>
            <select
              required
              value={assocForm.process_id}
              onChange={(e) => setAssocForm({ ...assocForm, process_id: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
            >
              <option value="">-- Select Process --</option>
              {processes.filter((p) => p.status === 'active').map((p) => (
                <option key={p.id} value={p.id}>{p.name}</option>
              ))}
            </select>
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setAssocModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 text-sm bg-blue-600 text-white font-medium rounded-lg">
              Associate
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
};

export default Processes;
