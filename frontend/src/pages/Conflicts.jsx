import React, { useCallback, useEffect, useState } from 'react';
import { UserCheck, CheckCircle2, ShieldAlert } from 'lucide-react';
import api, { extractError } from '../services/api';
import { useSocketSync } from '../context/SocketContext';
import Modal from '../components/Modal';
import StatusBadge from '../components/StatusBadge';
import Loading from '../components/Loading';
import ErrorMessage from '../components/ErrorMessage';

const Conflicts = () => {
  const [rosters, setRosters] = useState([]);
  const [conflicts, setConflicts] = useState([]);
  const [rosterId, setRosterId] = useState('');
  const [severity, setSeverity] = useState('');
  const [statusFilter, setStatusFilter] = useState('Open');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [infoMsg, setInfoMsg] = useState('');

  const [backupModal, setBackupModal] = useState(null);
  const [backupConflict, setBackupConflict] = useState(null);

  const loadData = useCallback(async () => {
    try {
      const rRes = await api.get('/rosters');
      const rList = rRes.data.rosters || [];
      setRosters(rList);

      const activeRosterId = rosterId || (rList[0]?.id ? String(rList[0].id) : '');
      if (!rosterId && activeRosterId) setRosterId(activeRosterId);

      const cRes = await api.get('/conflicts', {
        params: {
          roster_id: activeRosterId || undefined,
          severity: severity || undefined,
          resolution_status: statusFilter || undefined,
        },
      });
      setConflicts(cRes.data.conflicts || []);
      setError('');
    } catch (err) {
      setError(extractError(err, 'Failed to load conflicts.'));
    } finally {
      setLoading(false);
    }
  }, [rosterId, severity, statusFilter]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  useSocketSync(['conflict_created', 'roster_validated', 'roster_updated', 'roster_generated'], loadData);

  const openBackupRecommender = async (conflict) => {
    if (!conflict.brand_process_id || !conflict.date) return;
    setError('');
    try {
      const res = await api.get(`/rosters/${conflict.roster_id}/backup-recommendations`, {
        params: { date: conflict.date, brand_process_id: conflict.brand_process_id },
      });
      setBackupConflict(conflict);
      setBackupModal(res.data);
    } catch (err) {
      setError(extractError(err, 'Failed to fetch backup recommendations.'));
    }
  };

  const handleAssignBackup = async (empId) => {
    if (!backupConflict) return;
    setError('');
    try {
      const res = await api.post(`/rosters/${backupConflict.roster_id}/apply-replacement`, {
        date: backupConflict.date,
        brand_process_id: backupConflict.brand_process_id,
        replacement_employee_id: empId,
        reason: `Resolved coverage gap conflict #${backupConflict.id}`,
      });
      if (res.data.revision_created) {
        setRosterId(String(res.data.roster_id));
      }
      setInfoMsg('Backup employee assigned and roster revalidated successfully.');
      setBackupModal(null);
      setBackupConflict(null);
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to assign backup employee.'));
    }
  };

  const handleAcknowledgeSoft = async (conflictId) => {
    try {
      await api.put(`/conflicts/${conflictId}`, { resolution_status: 'Acknowledged' });
      loadData();
    } catch (err) {
      setError(extractError(err, 'Failed to update conflict status.'));
    }
  };

  if (loading) return <Loading />;

  return (
    <div className="space-y-5">
      <ErrorMessage message={error} onDismiss={() => setError('')} />

      {infoMsg && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-800 px-4 py-3 rounded-lg flex items-center gap-2 text-sm">
          <CheckCircle2 className="w-5 h-5 text-emerald-600 shrink-0" />
          <span>{infoMsg}</span>
        </div>
      )}

      <div className="bg-white border border-slate-200 rounded-xl p-4 flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3">
          <select value={rosterId} onChange={(e) => setRosterId(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-xs bg-white font-medium">
            {rosters.map((r) => (
              <option key={r.id} value={r.id}>#{r.id} — {r.name} [{r.status}]</option>
            ))}
          </select>
          <select value={severity} onChange={(e) => setSeverity(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-xs bg-white">
            <option value="">All Severities</option>
            <option value="hard">Hard Conflicts Only</option>
            <option value="soft">Soft Warnings Only</option>
          </select>
          <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="border border-slate-300 rounded-lg px-3 py-2 text-xs bg-white">
            <option value="">All Statuses</option>
            <option value="Open">Open</option>
            <option value="Acknowledged">Acknowledged</option>
            <option value="Resolved">Resolved</option>
          </select>
        </div>
        <div className="text-xs font-semibold text-slate-600">
          Showing {conflicts.length} conflict(s)
        </div>
      </div>

      {conflicts.length === 0 ? (
        <div className="bg-white border border-slate-200 rounded-xl p-10 text-center text-slate-500 text-sm">
          <ShieldAlert className="w-8 h-8 text-emerald-500 mx-auto mb-2" />
          No conflicts match the selected filters.
        </div>
      ) : (
        <div className="space-y-3">
          {conflicts.map((c) => (
            <div key={c.id} className="bg-white border border-slate-200 rounded-xl p-4 shadow-xs flex flex-wrap items-center justify-between gap-4">
              <div className="space-y-1.5 flex-1">
                <div className="flex flex-wrap items-center gap-2 text-xs">
                  <StatusBadge status={c.severity} />
                  <span className="font-mono font-semibold text-slate-800">{c.conflict_type}</span>
                  {c.date && <span className="text-slate-500">• Date: <strong>{c.date}</strong></span>}
                  {c.brand_name && <span className="text-slate-500">• {c.brand_name} ({c.process_name})</span>}
                  {c.employee_name && <span className="text-slate-500">• {c.employee_name}</span>}
                </div>
                <p className="text-sm text-slate-800">{c.explanation}</p>
                {c.required_coverage > 0 && (
                  <div className="text-xs text-slate-500">
                    Required: <strong>{c.required_coverage}</strong> • Actual: <strong>{c.actual_coverage}</strong> • Missing: <strong className="text-red-600">{c.missing_coverage}</strong>
                  </div>
                )}
              </div>

              <div className="flex items-center gap-2">
                <StatusBadge status={c.resolution_status} />
                {c.brand_process_id && c.date && c.resolution_status === 'Open' && (
                  <button
                    onClick={() => openBackupRecommender(c)}
                    className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold rounded-lg"
                  >
                    <UserCheck className="w-3.5 h-3.5" /> Find Backup
                  </button>
                )}
                {c.severity === 'soft' && c.resolution_status === 'Open' && (
                  <button
                    onClick={() => handleAcknowledgeSoft(c.id)}
                    className="px-3 py-1.5 bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-medium rounded-lg"
                  >
                    Acknowledge
                  </button>
                )}
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Backup Recommender Modal */}
      <Modal
        isOpen={Boolean(backupModal)}
        onClose={() => setBackupModal(null)}
        title={backupModal ? `Backup Candidates: ${backupModal.brand_name} — ${backupModal.process_name}` : ''}
        subtitle={backupModal ? `Date: ${backupModal.date} • Only qualified process resources are evaluated.` : ''}
        maxWidth="max-w-2xl"
      >
        {backupModal && (
          <div className="space-y-5 text-xs">
            <div>
              <h4 className="font-semibold text-emerald-800 mb-2">
                Eligible Backups ({backupModal.eligible_backups.length})
              </h4>
              {backupModal.eligible_backups.length === 0 ? (
                <div className="p-3 rounded-lg bg-red-50 border border-red-200 text-red-700">
                  No eligible backup employees are available for this brand-process on {backupModal.date}.
                </div>
              ) : (
                <div className="space-y-2">
                  {backupModal.eligible_backups.map((b) => (
                    <div key={b.employee_id} className="p-3 border border-emerald-200 bg-emerald-50/50 rounded-lg flex items-center justify-between gap-3">
                      <div>
                        <div className="font-semibold text-slate-900 text-sm">
                          {b.employee_name} ({b.employee_code})
                        </div>
                        <div className="text-slate-600 mt-0.5">{b.reasons.join(' ')}</div>
                      </div>
                      <button
                        onClick={() => handleAssignBackup(b.employee_id)}
                        className="px-3 py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white font-semibold rounded-lg shrink-0"
                      >
                        Approve & Assign
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>

            {backupModal.ineligible_candidates.length > 0 && (
              <div>
                <h4 className="font-semibold text-slate-700 mb-2">
                  Ineligible Qualified Staff ({backupModal.ineligible_candidates.length})
                </h4>
                <div className="space-y-1.5 max-h-52 overflow-y-auto">
                  {backupModal.ineligible_candidates.map((b) => (
                    <div key={b.employee_id} className="p-2.5 border border-slate-200 bg-slate-50 rounded-lg">
                      <div className="font-semibold text-slate-800">
                        {b.employee_name} ({b.employee_code}) — <span className="text-slate-500">{b.qualification_tier}</span>
                      </div>
                      <div className="text-red-600 mt-0.5">{b.reasons.join(' | ')}</div>
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>
        )}
      </Modal>
    </div>
  );
};

export default Conflicts;
