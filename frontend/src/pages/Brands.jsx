import React, { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Plus, Edit2, Eye, PowerOff, CalendarDays } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const Brands = () => {
  const [brands, setBrands] = useState([]);
  const [processes, setProcesses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [editingBrand, setEditingBrand] = useState(null);
  const [form, setForm] = useState({ brand_code: '', name: '', description: '', status: 'active', process_ids: [] });

  const [detailBrand, setDetailBrand] = useState(null);

  const loadData = useCallback(async () => {
    try {
      const [bRes, pRes] = await Promise.all([api.get('/brands'), api.get('/processes')]);
      setBrands(bRes.data.brands || []);
      setProcesses(pRes.data.processes || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to load brands.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['brand_created', 'brand_updated', 'process_updated', 'assignment_updated'], loadData);

  const openCreate = () => {
    setEditingBrand(null);
    setForm({
      brand_code: '',
      name: '',
      description: '',
      status: 'active',
      process_ids: processes.filter((p) => p.status === 'active').slice(0, 3).map((p) => p.id),
    });
    setModalOpen(true);
  };

  const openEdit = (brand) => {
    setEditingBrand(brand);
    setForm({
      brand_code: brand.brand_code,
      name: brand.name,
      description: brand.description || '',
      status: brand.status,
      process_ids: [],
    });
    setModalOpen(true);
  };

  const openDetail = async (brand) => {
    try {
      const res = await api.get(`/brands/${brand.id}`);
      setDetailBrand(res.data.brand);
    } catch (err) {
      setError(extractError(err, 'Failed to load brand details.'));
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    try {
      if (editingBrand) {
        await api.put(`/brands/${editingBrand.id}`, form);
      } else {
        await api.post('/brands', form);
      }
      setModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save brand.'));
    }
  };

  const handleDeactivate = async (brand) => {
    if (!window.confirm(`Deactivate brand ${brand.name}?`)) return;
    try {
      await api.post(`/brands/${brand.id}/deactivate`);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to deactivate brand.'));
    }
  };

  const toggleProcessSelection = (pid) => {
    setForm((prev) => ({
      ...prev,
      process_ids: prev.process_ids.includes(pid)
        ? prev.process_ids.filter((id) => id !== pid)
        : [...prev.process_ids, pid],
    }));
  };

  const columns = [
    { key: 'brand_code', label: 'Brand ID', render: (r) => <span className="font-mono font-semibold text-slate-900">{r.brand_code}</span> },
    {
      key: 'name',
      label: 'Brand Name',
      render: (r) => (
        <div>
          <div className="font-medium text-slate-900">{r.name}</div>
          <div className="text-xs text-slate-500 truncate max-w-xs">{r.description}</div>
        </div>
      ),
    },
    { key: 'process_count', label: 'Associated Processes', render: (r) => <span className="font-medium">{r.process_count} processes</span> },
    { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
    {
      key: 'actions',
      label: 'Actions',
      render: (r) => (
        <div className="flex items-center gap-1.5">
          <button onClick={() => openDetail(r)} title="View Brand" className="p-1.5 text-slate-500 hover:text-blue-600 hover:bg-blue-50 rounded">
            <Eye className="w-4 h-4" />
          </button>
          <button onClick={() => openEdit(r)} title="Edit Brand" className="p-1.5 text-slate-500 hover:text-indigo-600 hover:bg-indigo-50 rounded">
            <Edit2 className="w-4 h-4" />
          </button>
          <Link to={`/rosters/brand?brand_id=${r.id}`} title="Brand Roster" className="p-1.5 text-slate-500 hover:text-emerald-600 hover:bg-emerald-50 rounded">
            <CalendarDays className="w-4 h-4" />
          </Link>
          {r.status === 'active' && (
            <button onClick={() => handleDeactivate(r)} title="Deactivate" className="p-1.5 text-slate-500 hover:text-red-600 hover:bg-red-50 rounded">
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

      <div className="flex items-center justify-between bg-white border border-slate-200 rounded-xl p-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900">D2C Brands ({brands.length})</h2>
          <p className="text-xs text-slate-500">Dynamically add and configure D2C client brands without source-code changes.</p>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg"
        >
          <Plus className="w-4 h-4" />
          Add Brand
        </button>
      </div>

      {loading ? <Loading /> : <DataTable columns={columns} data={brands} />}

      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title={editingBrand ? `Edit Brand (${editingBrand.name})` : 'Add New D2C Brand'}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Brand ID *</label>
              <input
                required
                value={form.brand_code}
                onChange={(e) => setForm({ ...form, brand_code: e.target.value })}
                placeholder="BRD-011"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Brand Name *</label>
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
          {!editingBrand && (
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-2">Associate Processes</label>
              <div className="grid grid-cols-2 gap-2">
                {processes.filter((p) => p.status === 'active').map((p) => (
                  <label key={p.id} className="flex items-center gap-2 text-xs p-2 border border-slate-200 rounded-lg cursor-pointer hover:bg-slate-50">
                    <input
                      type="checkbox"
                      checked={form.process_ids.includes(p.id)}
                      onChange={() => toggleProcessSelection(p.id)}
                    />
                    <span>{p.name}</span>
                  </label>
                ))}
              </div>
            </div>
          )}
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
          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" className="px-4 py-2 text-sm bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg">
              Save Brand
            </button>
          </div>
        </form>
      </Modal>

      {/* Brand Detail Modal */}
      <Modal
        isOpen={Boolean(detailBrand)}
        onClose={() => setDetailBrand(null)}
        title={detailBrand ? `${detailBrand.name} (${detailBrand.brand_code})` : ''}
        subtitle={detailBrand?.description}
        maxWidth="max-w-2xl"
      >
        {detailBrand && (
          <div className="space-y-4 text-sm">
            <div>
              <h4 className="font-semibold text-slate-900 mb-2">Associated Processes</h4>
              <div className="flex flex-wrap gap-2">
                {(detailBrand.processes || []).map((bp) => (
                  <span key={bp.id} className="px-3 py-1 bg-blue-50 text-blue-700 border border-blue-200 rounded-full text-xs font-medium">
                    {bp.process_name} ({bp.active_assignments} assignments)
                  </span>
                ))}
              </div>
            </div>
            <div>
              <h4 className="font-semibold text-slate-900 mb-2">Assigned Employees ({detailBrand.assigned_employees?.length || 0})</h4>
              <div className="space-y-1.5">
                {(detailBrand.assigned_employees || []).map((emp) => (
                  <div key={emp.id} className="p-2 bg-slate-50 border border-slate-200 rounded-lg flex justify-between text-xs">
                    <span className="font-medium">{emp.name} ({emp.employee_code})</span>
                    <span className="text-slate-500">{emp.pod_name}</span>
                  </div>
                ))}
              </div>
            </div>
            <div>
              <h4 className="font-semibold text-slate-900 mb-2">Operating Rules ({detailBrand.operating_rules?.length || 0})</h4>
              <div className="space-y-1.5">
                {(detailBrand.operating_rules || []).map((r) => (
                  <div key={r.id} className="p-2.5 border border-slate-200 rounded-lg text-xs flex justify-between items-center">
                    <span>
                      <strong>{r.process_name}</strong>: {r.sun ? '7 Days' : 'Mon-Sat'} • Holidays: {r.works_on_public_holidays ? 'Working' : 'Closed'}
                    </span>
                    <span className="font-semibold text-blue-700">Min Coverage: {r.min_coverage}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
};

export default Brands;
