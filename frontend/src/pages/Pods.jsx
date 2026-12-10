import React, { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Plus, Edit2, UserPlus, UserMinus, CalendarDays } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const Pods = () => {
  const [pods, setPods] = useState([]);
  const [employees, setEmployees] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [editingPod, setEditingPod] = useState(null);
  const [form, setForm] = useState({ pod_code: '', name: '', description: '', lead_employee_id: '', status: 'active' });

  const [memberModalPod, setMemberModalPod] = useState(null);
  const [selectedEmpId, setSelectedEmpId] = useState('');

  const loadData = useCallback(async () => {
    try {
      const [podRes, empRes] = await Promise.all([api.get('/pods'), api.get('/employees')]);
      setPods(podRes.data.pods || []);
      setEmployees(empRes.data.employees || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch pods.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['pod_updated', 'employee_created', 'employee_updated', 'employee_deactivated'], loadData);

  const openCreate = () => {
    setEditingPod(null);
    setForm({ pod_code: '', name: '', description: '', lead_employee_id: '', status: 'active' });
    setModalOpen(true);
  };

  const openEdit = (pod) => {
    setEditingPod(pod);
    setForm({
      pod_code: pod.pod_code,
      name: pod.name,
      description: pod.description || '',
      lead_employee_id: pod.lead_employee_id || '',
      status: pod.status,
    });
    setModalOpen(true);
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setError('');
    try {
      const payload = {
        ...form,
        lead_employee_id: form.lead_employee_id ? Number(form.lead_employee_id) : null,
      };
      if (editingPod) {
        await api.put(`/pods/${editingPod.id}`, payload);
      } else {
        await api.post('/pods', payload);
      }
      setModalOpen(false);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to save pod.'));
    }
  };

  const handleMemberAction = async (podId, empId, action) => {
    try {
      await api.post(`/pods/${podId}/employees`, { employee_id: Number(empId), action });
      setSelectedEmpId('');
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update pod membership.'));
    }
  };

  const activeEmployees = employees.filter((e) => e.employment_status === 'active');

  if (loading) return <Loading />;

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="flex items-center justify-between bg-white border border-slate-200 rounded-xl p-4">
        <div>
          <h2 className="text-base font-semibold text-slate-900">Operational Pods ({pods.length})</h2>
          <p className="text-xs text-slate-500">Assign Pod Leads from active employees and manage team memberships.</p>
        </div>
        <button
          onClick={openCreate}
          className="inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded-lg"
        >
          <Plus className="w-4 h-4" />
          Create Pod
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        {pods.map((pod) => (
          <div key={pod.id} className="bg-white border border-slate-200 rounded-xl p-5 shadow-xs flex flex-col justify-between">
            <div>
              <div className="flex items-start justify-between gap-2">
                <div>
                  <span className="text-xs font-mono text-slate-500">{pod.pod_code}</span>
                  <h3 className="text-base font-semibold text-slate-900">{pod.name}</h3>
                </div>
                <StatusBadge status={pod.status} />
              </div>
              <p className="text-xs text-slate-500 mt-1.5">{pod.description || 'No description provided.'}</p>

              <div className="mt-4 p-3 rounded-lg bg-slate-50 border border-slate-200 text-xs">
                <div className="text-slate-500">Pod Lead</div>
                <div className="font-semibold text-slate-900 mt-0.5">
                  {pod.lead_employee_name ? `${pod.lead_employee_name} (${pod.lead_employee_code})` : 'Unassigned'}
                </div>
              </div>

              <div className="mt-4">
                <div className="flex items-center justify-between text-xs font-semibold text-slate-700 mb-2">
                  <span>Members ({pod.employee_count} active / {pod.total_employee_count} total)</span>
                  <button
                    onClick={() => setMemberModalPod(pod)}
                    className="text-blue-600 hover:underline inline-flex items-center gap-1"
                  >
                    <UserPlus className="w-3.5 h-3.5" /> Add
                  </button>
                </div>
                <div className="max-h-48 overflow-y-auto space-y-1.5">
                  {(pod.employees || []).map((emp) => (
                    <div key={emp.id} className="flex items-center justify-between px-2.5 py-1.5 bg-slate-50 border border-slate-100 rounded text-xs">
                      <div>
                        <span className="font-medium text-slate-800">{emp.name}</span>
                        <span className="text-slate-400 ml-1.5">{emp.employee_code}</span>
                      </div>
                      <button
                        onClick={() => handleMemberAction(pod.id, emp.id, 'remove')}
                        title="Remove from pod"
                        className="text-slate-400 hover:text-red-600"
                      >
                        <UserMinus className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  ))}
                </div>
              </div>
            </div>

            <div className="mt-4 pt-3 border-t border-slate-100 flex items-center justify-between gap-2">
              <button
                onClick={() => openEdit(pod)}
                className="inline-flex items-center gap-1.5 text-xs font-medium text-slate-700 hover:text-blue-600 px-2.5 py-1.5 rounded-lg border border-slate-200"
              >
                <Edit2 className="w-3.5 h-3.5" /> Edit Pod
              </button>
              <Link
                to={`/rosters/pod?pod_id=${pod.id}`}
                className="inline-flex items-center gap-1.5 text-xs font-medium text-blue-600 hover:bg-blue-50 px-2.5 py-1.5 rounded-lg"
              >
                <CalendarDays className="w-3.5 h-3.5" /> Pod Roster
              </Link>
            </div>
          </div>
        ))}
      </div>

      {/* Create/Edit Pod Modal */}
      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title={editingPod ? `Edit ${editingPod.name}` : 'Create Operational Pod'}
      >
        <form onSubmit={handleSave} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Pod ID *</label>
              <input
                required
                value={form.pod_code}
                onChange={(e) => setForm({ ...form, pod_code: e.target.value })}
                placeholder="POD-04"
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-700 mb-1">Pod Name *</label>
              <input
                required
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
              />
            </div>
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Pod Lead (Active Employees Only)</label>
            <select
              value={form.lead_employee_id}
              onChange={(e) => setForm({ ...form, lead_employee_id: e.target.value })}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
            >
              <option value="">-- Select Pod Lead --</option>
              {activeEmployees.map((emp) => (
                <option key={emp.id} value={emp.id}>
                  {emp.name} ({emp.employee_code}) - {emp.designation}
                </option>
              ))}
            </select>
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
              Save Pod
            </button>
          </div>
        </form>
      </Modal>

      {/* Add Employee to Pod Modal */}
      <Modal
        isOpen={Boolean(memberModalPod)}
        onClose={() => setMemberModalPod(null)}
        title={memberModalPod ? `Assign Employee to ${memberModalPod.name}` : ''}
      >
        {memberModalPod && (
          <div className="space-y-4">
            <select
              value={selectedEmpId}
              onChange={(e) => setSelectedEmpId(e.target.value)}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm bg-white"
            >
              <option value="">-- Choose an employee --</option>
              {employees
                .filter((e) => e.pod_id !== memberModalPod.id)
                .map((e) => (
                  <option key={e.id} value={e.id}>
                    {e.name} ({e.employee_code}) {e.pod_name ? `[Currently: ${e.pod_name}]` : ''}
                  </option>
                ))}
            </select>
            <div className="flex justify-end gap-2">
              <button onClick={() => setMemberModalPod(null)} className="px-4 py-2 text-sm border border-slate-300 rounded-lg">
                Close
              </button>
              <button
                disabled={!selectedEmpId}
                onClick={async () => {
                  await handleMemberAction(memberModalPod.id, selectedEmpId, 'add');
                  setMemberModalPod(null);
                }}
                className="px-4 py-2 text-sm bg-blue-600 disabled:bg-blue-300 text-white font-medium rounded-lg"
              >
                Assign to Pod
              </button>
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
};

export default Pods;
