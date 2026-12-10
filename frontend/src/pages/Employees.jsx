import React, { useCallback, useEffect, useState } from 'react';
import { Plus, Search, Edit2, Eye, UserX, UserCheck } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const INITIAL_FORM = {
  employee_code: '',
  name: '',
  email: '',
  contact_number: '',
  designation: '',
  pod_id: '',
  joining_date: new Date().toISOString().slice(0, 10),
  last_working_date: '',
  employment_status: 'active',
  default_max_workload: 100,
};

const Employees = () => {
  const [employees, setEmployees] = useState([]);
  const [pods, setPods] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [podFilter, setPodFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [editingEmployee, setEditingEmployee] = useState(null);
  const [form, setForm] = useState(INITIAL_FORM);
  const [saving, setSaving] = useState(false);

  const [profileEmployee, setProfileEmployee] = useState(null);

  const loadData = useCallback(async () => {
    try {
      const [empRes, podRes] = await Promise.all([
        api.get('/employees', {
          params: {
            search: search || undefined,
            pod_id: podFilter || undefined,
            status: statusFilter || undefined,
          },
        }),
        api.get('/pods'),
      ]);
      setEmployees(empRes.data.employees || []);
      setPods(podRes.data.pods || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch employees.'));
    } finally {
      setLoading(false);
    }
  }, [search, podFilter, statusFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['employee_created', 'employee_updated', 'employee_deactivated', 'pod_updated', 'assignment_updated'], loadData);

  const openCreateModal = () => {
    setEditingEmployee(null);
    setForm(INITIAL_FORM);
    setModalOpen(true);
  };

  const openEditModal = (emp) => {
    setEditingEmployee(emp);
    setForm({
      employee_code: emp.employee_code || '',
      name: emp.name || '',
      email: emp.email || '',
      contact_number: emp.contact_number || '',
      designation: emp.designation || '',
      pod_id: emp.pod_id || '',
      joining_date: emp.joining_date || '',
      last_working_date: emp.last_working_date || '',
      employment_status: emp.employment_status || 'active',
      default_max_workload: emp.default_max_workload || 100,
    });
    setModalOpen(true);
  };

  const openProfile = async (emp) => {
    try {
      const res = await api.get(`/employees/${emp.id}`);
      setProfileEmployee(res.data.employee);
    } catch (err) {
      setError(extractError(err, 'Failed to load employee profile.'));
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      const payload = {
        ...form,
        pod_id: form.pod_id ? Number(form.pod_id) : null,
        last_working_date: form.last_working_date || null,
        default_max_workload: Number(form.default_max_workload),
      };
      if (editingEmployee) {
        await api.put(`/employees/${editingEmployee.id}`, payload);
      } else {
        await api.post('/employees', payload);
      }
      setModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save employee.'));
    } finally {
      setSaving(false);
    }
  };

  const handleToggleStatus = async (emp) => {
    try {
      if (emp.employment_status === 'active') {
        if (!window.confirm(`Deactivate ${emp.name}? Existing historical rosters will be preserved.`)) return;
        await api.post(`/employees/${emp.id}/deactivate`, { deactivate_assignments: true });
      } else {
        await api.post(`/employees/${emp.id}/activate`);
      }
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update employee status.'));
    }
  };

  const columns = [
    { key: 'employee_code', label: 'Employee ID', render: (r) => <span className="font-mono font-semibold text-slate-900">{r.employee_code}</span> },
    {
      key: 'name',
      label: 'Name & Email',
      render: (r) => (
        <div>
          <div className="font-medium text-slate-900">{r.name}</div>
          <div className="text-xs text-slate-500">{r.email}</div>
        </div>
      ),
    },
    { key: 'designation', label: 'Designation' },
    { key: 'pod_name', label: 'Pod', render: (r) => r.pod_name || <span className="text-slate-400">Unassigned</span> },
    {
      key: 'allocated_workload',
      label: 'Workload',
      render: (r) => (
        <div className="w-28">
          <div className="text-xs font-medium text-slate-700 mb-1">
            {r.allocated_workload}% / {r.default_max_workload}%
          </div>
          <div className="w-full h-1.5 bg-slate-100 rounded-full overflow-hidden">
            <div
              className={`h-full ${r.allocated_workload > r.default_max_workload ? 'bg-red-500' : 'bg-blue-600'}`}
              style={{ width: `${Math.min(100, (r.allocated_workload / (r.default_max_workload || 100)) * 100)}%` }}
            />
          </div>
        </div>
      ),
    },
    { key: 'employment_status', label: 'Status', render: (r) => <StatusBadge status={r.employment_status} /> },
    {
      key: 'actions',
      label: 'Actions',
      render: (r) => (
        <div className="flex items-center gap-1.5">
          <button onClick={() => openProfile(r)} title="View Profile" className="p-1.5 text-slate-500 hover:text-blue-600 hover:bg-blue-50 rounded">
            <Eye className="w-4 h-4" />
          </button>
          <button onClick={() => openEditModal(r)} title="Edit Employee" className="p-1.5 text-slate-500 hover:text-indigo-600 hover:bg-indigo-50 rounded">
            <Edit2 className="w-4 h-4" />
          </button>
          <button
            onClick={() => handleToggleStatus(r)}
            title={r.employment_status === 'active' ? 'Deactivate' : 'Activate'}
            className={`p-1.5 rounded ${
              r.employment_status === 'active'
                ? 'text-slate-500 hover:text-red-600 hover:bg-red-50'
                : 'text-slate-500 hover:text-emerald-600 hover:bg-emerald-50'
            }`}
          >
            {r.employment_status === 'active' ? <UserX className="w-4 h-4" /> : <UserCheck className="w-4 h-4" />}
          </button>
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3 flex-1">
          <div className="relative min-w-[220px] flex-1 max-w-xs">
            <Search className="w-4 h-4 text-slate-400 absolute left-3 top-2.5" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search name, ID, email..."
              className="w-full pl-9 pr-3 py-2 border border-slate-300 rounded-lg text-sm outline-none focus:ring-2 focus:ring-blue-500"
            />
          </div>
          <select
            value={podFilter}
            onChange={(e) => setPodFilter(e.target.value)}
            className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
          >
            <option value="">All Pods</option>
            {pods.map((p) => (
              <option key={p.id} value={p.id}>{p.name}</option>
            ))}
          </select>
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
          >
            <option value="">All Statuses</option>
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
          </select>
        </div>
        <button
          onClick={openCreateModal}
          className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg transition-colors"
        >
          <Plus className="w-4 h-4" />
          Add Employee
        </button>
      </div>

      {loading ? <Loading /> : <DataTable columns={columns} data={employees} emptyMessage="No employees found." />}

      {/* Add / Edit Modal */}
      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title={editingEmployee ? `Edit Employee (${editingEmployee.employee_code})` : 'Add New Employee'}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Employee ID *</label>
              <input
                required
                value={form.employee_code}
                onChange={(e) => setForm({ ...form, employee_code: e.target.value })}
                placeholder="EMP-035"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Full Name *</label>
              <input
                required
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Email *</label>
              <input
                type="email"
                required
                value={form.email}
                onChange={(e) => setForm({ ...form, email: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Contact Number</label>
              <input
                value={form.contact_number}
                onChange={(e) => setForm({ ...form, contact_number: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Designation *</label>
              <input
                required
                value={form.designation}
                onChange={(e) => setForm({ ...form, designation: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Assigned Pod</label>
              <select
                value={form.pod_id}
                onChange={(e) => setForm({ ...form, pod_id: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
              >
                <option value="">-- Unassigned --</option>
                {pods.map((p) => (
                  <option key={p.id} value={p.id}>{p.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Joining Date *</label>
              <input
                type="date"
                required
                value={form.joining_date}
                onChange={(e) => setForm({ ...form, joining_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Max Workload Capacity (%)</label>
              <input
                type="number"
                min="10"
                max="200"
                required
                value={form.default_max_workload}
                onChange={(e) => setForm({ ...form, default_max_workload: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Status</label>
              <select
                value={form.employment_status}
                onChange={(e) => setForm({ ...form, employment_status: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
              >
                <option value="active">Active</option>
                <option value="inactive">Inactive</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Last Working Date (Optional)</label>
              <input
                type="date"
                value={form.last_working_date}
                onChange={(e) => setForm({ ...form, last_working_date: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          </div>

          <div className="flex justify-end gap-2 pt-3 border-t border-slate-200">
            <button type="button" onClick={() => setModalOpen(false)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
              Cancel
            </button>
            <button type="submit" disabled={saving} className="px-4 py-2 text-sm bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg">
              {saving ? 'Saving...' : editingEmployee ? 'Save Changes' : 'Create Employee'}
            </button>
          </div>
        </form>
      </Modal>

      {/* Profile Modal */}
      <Modal
        isOpen={Boolean(profileEmployee)}
        onClose={() => setProfileEmployee(null)}
        title={profileEmployee ? `${profileEmployee.name} (${profileEmployee.employee_code})` : ''}
        subtitle={profileEmployee ? `${profileEmployee.designation} • ${profileEmployee.pod_name || 'No Pod'}` : ''}
        maxWidth="max-w-2xl"
      >
        {profileEmployee && (
          <div className="space-y-4 text-sm">
            <div className="grid grid-cols-2 gap-3 bg-slate-50 p-3 rounded-lg border border-slate-200">
              <div><span className="text-slate-500">Email:</span> <span className="font-medium">{profileEmployee.email}</span></div>
              <div><span className="text-slate-500">Phone:</span> <span className="font-medium">{profileEmployee.contact_number || '—'}</span></div>
              <div><span className="text-slate-500">Joined:</span> <span className="font-medium">{profileEmployee.joining_date}</span></div>
              <div><span className="text-slate-500">Status:</span> <StatusBadge status={profileEmployee.employment_status} /></div>
            </div>

            <div>
              <h4 className="font-semibold text-slate-900 mb-2">Resource Allocations ({profileEmployee.assignments?.length || 0})</h4>
              <div className="space-y-1.5">
                {(profileEmployee.assignments || []).map((a) => (
                  <div key={a.id} className="flex items-center justify-between p-2 border border-slate-200 rounded-lg text-xs">
                    <span><strong>{a.brand_name}</strong> — {a.process_name}</span>
                    <div className="flex items-center gap-2">
                      <span className="font-semibold">{a.allocated_workload}%</span>
                      <StatusBadge status={a.status} />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <h4 className="font-semibold text-slate-900 mb-1.5">Weekly Offs</h4>
                {(profileEmployee.weekly_offs || []).map((w) => (
                  <div key={w.id} className="text-xs p-2 bg-slate-50 border border-slate-200 rounded mb-1">
                    {w.day_name} (from {w.effective_start_date}) — <StatusBadge status={w.status} />
                  </div>
                ))}
              </div>
              <div>
                <h4 className="font-semibold text-slate-900 mb-1.5">Leaves</h4>
                {(profileEmployee.leaves || []).length === 0 ? (
                  <p className="text-xs text-slate-500">No leaves recorded.</p>
                ) : (
                  profileEmployee.leaves.map((lv) => (
                    <div key={lv.id} className="text-xs p-2 bg-slate-50 border border-slate-200 rounded mb-1 flex justify-between">
                      <span>{lv.start_date} to {lv.end_date}</span>
                      <StatusBadge status={lv.status} />
                    </div>
                  ))
                )}
              </div>
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
};

export default Employees;
