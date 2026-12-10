import React, { useEffect, useState } from 'react';
import { KeyRound, Radio, CheckCircle2 } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useAuth } from '../context/AuthContext';
import { useSocketStatus } from '../context/SocketContext';
import ErrorMessage from '../components/ErrorMessage';

const Settings = () => {
  const { user } = useAuth();
  const { connected, lastEvent } = useSocketStatus();
  const [eventLog, setEventLog] = useState([]);

  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  useEffect(() => {
    if (lastEvent) {
      setEventLog((prev) => [lastEvent, ...prev].slice(0, 20));
    }
  }, [lastEvent]);

  const handlePasswordChange = async (e) => {
    e.preventDefault();
    setError('');
    setSuccess('');
    try {
      await api.post('/auth/change-password', {
        current_password: currentPassword,
        new_password: newPassword,
      });
      setSuccess('Password updated successfully.');
      setCurrentPassword('');
      setNewPassword('');
    } catch (err) {
      setError(extractError(err, 'Failed to change password.'));
    }
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <div className="bg-white border border-slate-200 rounded-xl p-6 space-y-5">
        <div>
          <h2 className="text-base font-semibold text-slate-900">Operations Manager Account</h2>
          <p className="text-xs text-slate-500 mt-0.5">Authenticated session connected to PostgreSQL.</p>
        </div>

        <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 text-sm space-y-1.5">
          <div><span className="text-slate-500">Name:</span> <strong>{user?.name}</strong></div>
          <div><span className="text-slate-500">Email:</span> <strong>{user?.email}</strong></div>
          <div><span className="text-slate-500">Role:</span> <span className="uppercase text-xs font-semibold text-blue-700">{user?.role}</span></div>
        </div>

        <form onSubmit={handlePasswordChange} className="space-y-4 pt-2 border-t border-slate-200">
          <h3 className="text-sm font-semibold text-slate-900 flex items-center gap-2">
            <KeyRound className="w-4 h-4 text-slate-600" />
            Change Password
          </h3>
          <ErrorMessage message={error} onDismiss={() => setError('')} />
          {success && (
            <div className="bg-emerald-50 border border-emerald-200 text-emerald-800 px-3 py-2 rounded-lg text-xs flex items-center gap-2">
              <CheckCircle2 className="w-4 h-4" />
              <span>{success}</span>
            </div>
          )}
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">Current Password</label>
            <input
              type="password"
              required
              value={currentPassword}
              onChange={(e) => setCurrentPassword(e.target.value)}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-slate-700 mb-1">New Password (min 6 characters)</label>
            <input
              type="password"
              required
              minLength={6}
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
            />
          </div>
          <button type="submit" className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-lg">
            Update Password
          </button>
        </form>
      </div>

      <div className="bg-white border border-slate-200 rounded-xl p-6 space-y-4">
        <div className="flex items-center justify-between">
          <div>
            <h2 className="text-base font-semibold text-slate-900">Real-Time Socket.IO Sync Monitor</h2>
            <p className="text-xs text-slate-500 mt-0.5">Live committed PostgreSQL events broadcast across active sessions.</p>
          </div>
          <span className={`px-2.5 py-1 rounded-full text-xs font-medium inline-flex items-center gap-1.5 ${
            connected ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'
          }`}>
            <Radio className="w-3.5 h-3.5" />
            {connected ? 'Connected' : 'Disconnected'}
          </span>
        </div>

        <div className="border border-slate-200 rounded-lg bg-slate-50 p-3 max-h-80 overflow-y-auto space-y-2 text-xs">
          {eventLog.length === 0 ? (
            <div className="text-slate-500 text-center py-8">
              Listening for live events... Perform any change in this or another browser tab to see real-time sync events appear here.
            </div>
          ) : (
            eventLog.map((evt, idx) => (
              <div key={idx} className="bg-white p-2.5 rounded border border-slate-200 flex justify-between items-center">
                <span className="font-mono font-semibold text-blue-700">{evt.name}</span>
                <span className="text-slate-400">{new Date(evt.timestamp).toLocaleTimeString()}</span>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  );
};

export default Settings;
