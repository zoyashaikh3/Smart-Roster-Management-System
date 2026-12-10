import React, { useCallback, useEffect, useState } from 'react';
import { Check, X, Plus, Trash2 } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import DataTable from '../components/DataTable';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const WEEKDAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const Availability = () => {
  const [tab, setTab] = useState('leaves');
  const [employees, setEmployees] = useState([]);
  const [data, setData] = useState({
    weekly_offs: [],
    leaves: [],
    comp_offs: [],
    public_holidays: [],
    availability_overrides: [],
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  // Inline forms per tab
  const [woForm, setWoForm] = useState({ employee_id: '', day_of_week: 6, effective_start_date: new Date().toISOString().slice(0, 10), replace_existing: true });
  const [leaveForm, setLeaveForm] = useState({ employee_id: '', leave_type: 'Planned Leave', start_date: '', end_date: '', reason: '', status: 'Approved' });
  const [coForm, setCoForm] = useState({ employee_id: '', comp_off_date: '', reason: '', status: 'Approved' });
  const [holForm, setHolForm] = useState({ name: '', holiday_date: '', description: '', applicable_calendar: 'National' });
  const [ovForm, setOvForm] = useState({ employee_id: '', date: '', is_available: false, reason: '' });

  const loadData = useCallback(async () => {
    try {
      const [avRes, empRes] = await Promise.all([api.get('/availability'), api.get('/employees')]);
      setData(avRes.data);
      setEmployees(empRes.data.employees || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to fetch availability records.'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['availability_updated', 'leave_approved', 'employee_created', 'employee_updated'], loadData);

  const activeEmps = employees.filter((e) => e.employment_status === 'active');

  const handleLeaveStatus = async (leaveId, status) => {
    try {
      await api.put(`/leaves/${leaveId}`, { status });
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update leave status.'));
    }
  };

  const handleCompOffStatus = async (coId, status) => {
    try {
      await api.put(`/comp-offs/${coId}`, { status });
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update comp-off status.'));
    }
  };

  const submitWeeklyOff = async (e) => {
    e.preventDefault();
    try {
      await api.post('/weekly-offs', { ...woForm, employee_id: Number(woForm.employee_id), day_of_week: Number(woForm.day_of_week) });
      loadData();
    } catch (err) {
      setError(extractError(err));
    }
  };

  const submitLeave = async (e) => {
    e.preventDefault();
    try {
      await api.post('/leaves', { ...leaveForm, employee_id: Number(leaveForm.employee_id) });
      setLeaveForm({ ...leaveForm, start_date: '', end_date: '', reason: '' });
      loadData();
    } catch (err) {
      setError(extractError(err));
    }
  };

  const submitCompOff = async (e) => {
    e.preventDefault();
    try {
      await api.post('/comp-offs', { ...coForm, employee_id: Number(coForm.employee_id) });
      setCoForm({ ...coForm, comp_off_date: '', reason: '' });
      loadData();
    } catch (err) {
      setError(extractError(err));
    }
  };

  const submitHoliday = async (e) => {
    e.preventDefault();
    try {
      await api.post('/public-holidays', holForm);
      setHolForm({ name: '', holiday_date: '', description: '', applicable_calendar: 'National' });
      loadData();
    } catch (err) {
      setError(extractError(err));
    }
  };

  const submitOverride = async (e) => {
    e.preventDefault();
    try {
      await api.post('/availability', { ...ovForm, employee_id: Number(ovForm.employee_id) });
      setOvForm({ ...ovForm, date: '', reason: '' });
      loadData();
    } catch (err) {
      setError(extractError(err));
    }
  };

  const deleteHoliday = async (id) => {
    await api.delete(`/public-holidays/${id}`);
    loadData();
  };

  const deleteOverride = async (id) => {
    await api.delete(`/availability/${id}`);
    loadData();
  };

  if (loading) return <Loading />;

  const tabs = [
    { id: 'leaves', label: `Planned Leaves (${data.leaves.length})` },
    { id: 'weekly_offs', label: `Weekly Offs (${data.weekly_offs.length})` },
    { id: 'comp_offs', label: `Comp-Offs (${data.comp_offs.length})` },
    { id: 'holidays', label: `Public Holidays (${data.public_holidays.length})` },
    { id: 'overrides', label: `Date Overrides (${data.availability_overrides.length})` },
  ];

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      <div className="flex flex-wrap gap-2 bg-white border border-slate-200 rounded-xl p-2">
        {tabs.map((t) => (
          <button
            key={t.id}
            onClick={() => setTab(t.id)}
            className={`px-3.5 py-2 rounded-lg text-xs font-semibold transition-colors ${
              tab === t.id ? 'bg-blue-600 text-white' : 'text-slate-600 hover:bg-slate-100'
            }`}
          >
            {t.label}
          </button>
        ))}
      </div>

      {/* PLANNED LEAVES */}
      {tab === 'leaves' && (
        <div className="space-y-4">
          <form onSubmit={submitLeave} className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-6 gap-3 items-end">
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Employee *</label>
              <select required value={leaveForm.employee_id} onChange={(e) => setLeaveForm({ ...leaveForm, employee_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="">Select</option>
                {activeEmps.map((e) => <option key={e.id} value={e.id}>{e.name}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Leave Type</label>
              <select value={leaveForm.leave_type} onChange={(e) => setLeaveForm({ ...leaveForm, leave_type: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option>Planned Leave</option>
                <option>Sick Leave</option>
                <option>Casual Leave</option>
                <option>Emergency Leave</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Start Date *</label>
              <input type="date" required value={leaveForm.start_date} onChange={(e) => setLeaveForm({ ...leaveForm, start_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">End Date *</label>
              <input type="date" required value={leaveForm.end_date} onChange={(e) => setLeaveForm({ ...leaveForm, end_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Initial Status</label>
              <select value={leaveForm.status} onChange={(e) => setLeaveForm({ ...leaveForm, status: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="Pending">Pending</option>
                <option value="Approved">Approved</option>
              </select>
            </div>
            <button type="submit" className="bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded-lg flex items-center justify-center gap-1">
              <Plus className="w-4 h-4" /> Add Leave
            </button>
          </form>

          <DataTable
            columns={[
              { key: 'employee_name', label: 'Employee', render: (r) => <div><div className="font-medium">{r.employee_name}</div><div className="text-xs text-slate-500">{r.employee_code}</div></div> },
              { key: 'leave_type', label: 'Type' },
              { key: 'start_date', label: 'Dates', render: (r) => `${r.start_date} → ${r.end_date}` },
              { key: 'reason', label: 'Reason', render: (r) => r.reason || '—' },
              { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
              {
                key: 'actions',
                label: 'Review',
                render: (r) => (
                  <div className="flex gap-1">
                    {r.status !== 'Approved' && (
                      <button onClick={() => handleLeaveStatus(r.id, 'Approved')} title="Approve" className="p-1.5 text-emerald-600 hover:bg-emerald-50 rounded">
                        <Check className="w-4 h-4" />
                      </button>
                    )}
                    {r.status !== 'Rejected' && (
                      <button onClick={() => handleLeaveStatus(r.id, 'Rejected')} title="Reject" className="p-1.5 text-red-600 hover:bg-red-50 rounded">
                        <X className="w-4 h-4" />
                      </button>
                    )}
                  </div>
                ),
              },
            ]}
            data={data.leaves}
          />
        </div>
      )}

      {/* WEEKLY OFFS */}
      {tab === 'weekly_offs' && (
        <div className="space-y-4">
          <form onSubmit={submitWeeklyOff} className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-4 gap-3 items-end">
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Employee *</label>
              <select required value={woForm.employee_id} onChange={(e) => setWoForm({ ...woForm, employee_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="">Select</option>
                {activeEmps.map((e) => <option key={e.id} value={e.id}>{e.name} ({e.employee_code})</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Weekly Off Day *</label>
              <select value={woForm.day_of_week} onChange={(e) => setWoForm({ ...woForm, day_of_week: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                {WEEKDAYS.map((day, idx) => <option key={idx} value={idx}>{day}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Effective Start *</label>
              <input type="date" required value={woForm.effective_start_date} onChange={(e) => setWoForm({ ...woForm, effective_start_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <button type="submit" className="bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded-lg">
              Set Weekly Off
            </button>
          </form>

          <DataTable
            columns={[
              { key: 'employee_code', label: 'ID', render: (r) => <span className="font-mono font-semibold">{r.employee_code}</span> },
              { key: 'employee_name', label: 'Employee' },
              { key: 'day_name', label: 'Weekly Off Day', render: (r) => <StatusBadge status="Weekly Off" label={r.day_name} /> },
              { key: 'effective_start_date', label: 'Effective From' },
              { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
            ]}
            data={data.weekly_offs}
          />
        </div>
      )}

      {/* COMP-OFFS */}
      {tab === 'comp_offs' && (
        <div className="space-y-4">
          <form onSubmit={submitCompOff} className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-5 gap-3 items-end">
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Employee *</label>
              <select required value={coForm.employee_id} onChange={(e) => setCoForm({ ...coForm, employee_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="">Select</option>
                {activeEmps.map((e) => <option key={e.id} value={e.id}>{e.name}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Comp-Off Date *</label>
              <input type="date" required value={coForm.comp_off_date} onChange={(e) => setCoForm({ ...coForm, comp_off_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Reason</label>
              <input value={coForm.reason} onChange={(e) => setCoForm({ ...coForm, reason: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Status</label>
              <select value={coForm.status} onChange={(e) => setCoForm({ ...coForm, status: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="Approved">Approved</option>
                <option value="Pending">Pending</option>
              </select>
            </div>
            <button type="submit" className="bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded-lg">
              Add Comp-Off
            </button>
          </form>

          <DataTable
            columns={[
              { key: 'employee_name', label: 'Employee' },
              { key: 'comp_off_date', label: 'Date' },
              { key: 'reason', label: 'Reason' },
              { key: 'status', label: 'Status', render: (r) => <StatusBadge status={r.status} /> },
              {
                key: 'actions',
                label: 'Actions',
                render: (r) => (
                  <div className="flex gap-1">
                    {r.status !== 'Approved' && (
                      <button onClick={() => handleCompOffStatus(r.id, 'Approved')} className="p-1.5 text-emerald-600 hover:bg-emerald-50 rounded"><Check className="w-4 h-4" /></button>
                    )}
                    {r.status !== 'Rejected' && (
                      <button onClick={() => handleCompOffStatus(r.id, 'Rejected')} className="p-1.5 text-red-600 hover:bg-red-50 rounded"><X className="w-4 h-4" /></button>
                    )}
                  </div>
                ),
              },
            ]}
            data={data.comp_offs}
          />
        </div>
      )}

      {/* PUBLIC HOLIDAYS */}
      {tab === 'holidays' && (
        <div className="space-y-4">
          <form onSubmit={submitHoliday} className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-5 gap-3 items-end">
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Holiday Name *</label>
              <input required value={holForm.name} onChange={(e) => setHolForm({ ...holForm, name: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Date *</label>
              <input type="date" required value={holForm.holiday_date} onChange={(e) => setHolForm({ ...holForm, holiday_date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Calendar</label>
              <input value={holForm.applicable_calendar} onChange={(e) => setHolForm({ ...holForm, applicable_calendar: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Description</label>
              <input value={holForm.description} onChange={(e) => setHolForm({ ...holForm, description: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <button type="submit" className="bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded-lg">
              Add Holiday
            </button>
          </form>

          <DataTable
            columns={[
              { key: 'holiday_date', label: 'Date', render: (r) => <span className="font-mono font-semibold">{r.holiday_date}</span> },
              { key: 'name', label: 'Holiday Name' },
              { key: 'applicable_calendar', label: 'Calendar' },
              { key: 'description', label: 'Description' },
              {
                key: 'actions',
                label: 'Remove',
                render: (r) => (
                  <button onClick={() => deleteHoliday(r.id)} className="p-1.5 text-slate-400 hover:text-red-600 rounded">
                    <Trash2 className="w-4 h-4" />
                  </button>
                ),
              },
            ]}
            data={data.public_holidays}
          />
        </div>
      )}

      {/* DATE-SPECIFIC AVAILABILITY OVERRIDES */}
      {tab === 'overrides' && (
        <div className="space-y-4">
          <form onSubmit={submitOverride} className="bg-white border border-slate-200 rounded-xl p-4 grid grid-cols-1 sm:grid-cols-5 gap-3 items-end">
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Employee *</label>
              <select required value={ovForm.employee_id} onChange={(e) => setOvForm({ ...ovForm, employee_id: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="">Select</option>
                {activeEmps.map((e) => <option key={e.id} value={e.id}>{e.name}</option>)}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Date *</label>
              <input type="date" required value={ovForm.date} onChange={(e) => setOvForm({ ...ovForm, date: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Availability</label>
              <select value={ovForm.is_available ? 'true' : 'false'} onChange={(e) => setOvForm({ ...ovForm, is_available: e.target.value === 'true' })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs bg-white">
                <option value="false">Unavailable</option>
                <option value="true">Available Override</option>
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-slate-600 mb-1">Reason</label>
              <input value={ovForm.reason} onChange={(e) => setOvForm({ ...ovForm, reason: e.target.value })} className="w-full border border-slate-300 rounded-lg px-2.5 py-2 text-xs" />
            </div>
            <button type="submit" className="bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded-lg">
              Save Override
            </button>
          </form>

          <DataTable
            columns={[
              { key: 'employee_name', label: 'Employee' },
              { key: 'date', label: 'Date' },
              { key: 'is_available', label: 'Override', render: (r) => <StatusBadge status={r.is_available ? 'Working' : 'Unavailable'} label={r.is_available ? 'Available' : 'Unavailable'} /> },
              { key: 'reason', label: 'Reason' },
              {
                key: 'actions',
                label: 'Remove',
                render: (r) => (
                  <button onClick={() => deleteOverride(r.id)} className="p-1.5 text-slate-400 hover:text-red-600 rounded">
                    <Trash2 className="w-4 h-4" />
                  </button>
                ),
              },
            ]}
            data={data.availability_overrides}
          />
        </div>
      )}
    </div>
  );
};

export default Availability;
