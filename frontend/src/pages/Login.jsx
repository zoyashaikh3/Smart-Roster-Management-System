import React, { useState } from 'react';
import { Navigate, useNavigate } from 'react-router-dom';
import { Lock, Mail, ShieldCheck, User, UserPlus } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { extractError } from '../services/api';
import ErrorMessage from '../components/ErrorMessage';

const Login = () => {
  const { isAuthenticated, login, signUpWithNeon, signInWithNeon } = useAuth();
  const navigate = useNavigate();
  const [mode, setMode] = useState('login'); // login | neon-signup | neon-signin
  const [name, setName] = useState('');
  const [email, setEmail] = useState('admin@datastraw.com');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  if (isAuthenticated) {
    return <Navigate to="/" replace />;
  }

  const switchMode = (nextMode) => {
    setMode(nextMode);
    setError('');
    if (nextMode === 'login') {
      setEmail('admin@datastraw.com');
    } else if (email === 'admin@datastraw.com') {
      setEmail('');
    }
    setPassword('');
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSubmitting(true);
    try {
      if (mode === 'neon-signup') {
        await signUpWithNeon(name, email, password);
      } else if (mode === 'neon-signin') {
        await signInWithNeon(email, password);
      } else {
        await login(email, password);
      }
      navigate('/', { replace: true });
    } catch (err) {
      setError(extractError(err, 'Authentication failed.'));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#0b1629] flex items-center justify-center p-4">
      <div className="w-full max-w-md bg-white rounded-2xl shadow-2xl border border-slate-200 overflow-hidden">
        <div className="bg-slate-900 px-8 py-6 text-white border-b border-slate-800">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center font-bold text-lg">
              DS
            </div>
            <div>
              <h1 className="text-lg font-bold">Smart Roster Management</h1>
              <p className="text-xs text-slate-400">DataStraw D2C Operations Platform</p>
            </div>
          </div>
        </div>

        <div className="px-8 pt-6">
          <div className="grid grid-cols-3 gap-1 bg-slate-100 p-1 rounded-lg text-xs font-medium">
            <button
              type="button"
              onClick={() => switchMode('login')}
              className={`py-2 rounded-md transition-colors ${
                mode === 'login' ? 'bg-white text-slate-900 shadow-xs' : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              Manager Login
            </button>
            <button
              type="button"
              onClick={() => switchMode('neon-signin')}
              className={`py-2 rounded-md transition-colors ${
                mode === 'neon-signin' ? 'bg-white text-slate-900 shadow-xs' : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              Neon Sign In
            </button>
            <button
              type="button"
              onClick={() => switchMode('neon-signup')}
              className={`py-2 rounded-md transition-colors ${
                mode === 'neon-signup' ? 'bg-white text-slate-900 shadow-xs' : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              Sign Up
            </button>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="p-8 pt-5 space-y-5">
          <div>
            <h2 className="text-xl font-semibold text-slate-900">
              {mode === 'neon-signup'
                ? 'Create Account (Neon Auth)'
                : mode === 'neon-signin'
                  ? 'Sign In with Neon Auth'
                  : 'Operations Manager Login'}
            </h2>
            <p className="text-sm text-slate-500 mt-1">
              {mode === 'neon-signup'
                ? 'Register with email and password via Neon Managed Better Auth.'
                : mode === 'neon-signin'
                  ? 'Sign in with your Neon Managed Better Auth account.'
                  : 'Sign in to manage workforce rosters and coverage.'}
            </p>
          </div>

          <ErrorMessage message={error} onDismiss={() => setError('')} />

          {mode === 'neon-signup' && (
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1.5">Full Name</label>
              <div className="relative">
                <User className="w-4 h-4 text-slate-400 absolute left-3 top-3" />
                <input
                  type="text"
                  required
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="w-full pl-10 pr-3 py-2.5 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none"
                  placeholder="Zoya Shaikh"
                />
              </div>
            </div>
          )}

          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1.5">Email Address</label>
            <div className="relative">
              <Mail className="w-4 h-4 text-slate-400 absolute left-3 top-3" />
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full pl-10 pr-3 py-2.5 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none"
                placeholder={mode === 'login' ? 'admin@datastraw.com' : 'you@example.com'}
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1.5">Password</label>
            <div className="relative">
              <Lock className="w-4 h-4 text-slate-400 absolute left-3 top-3" />
              <input
                type="password"
                required
                minLength={mode === 'neon-signup' ? 8 : undefined}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full pl-10 pr-3 py-2.5 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none"
                placeholder={mode === 'neon-signup' ? 'At least 8 characters' : 'Enter password'}
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="w-full bg-blue-600 hover:bg-blue-700 disabled:bg-blue-400 text-white font-semibold py-2.5 px-4 rounded-lg text-sm transition-colors flex items-center justify-center gap-2"
          >
            {mode === 'neon-signup' ? <UserPlus className="w-4 h-4" /> : <ShieldCheck className="w-4 h-4" />}
            <span>
              {submitting
                ? 'Please wait...'
                : mode === 'neon-signup'
                  ? 'Create Neon Auth Account'
                  : mode === 'neon-signin'
                    ? 'Sign In with Neon Auth'
                    : 'Sign In to Console'}
            </span>
          </button>

          {mode === 'login' && (
            <div className="bg-slate-50 border border-slate-200 rounded-lg p-3 text-xs text-slate-600">
              <div className="font-semibold text-slate-700 mb-0.5">Default Seeded Operations Manager:</div>
              <div>
                Email: <code className="text-slate-900">admin@datastraw.com</code> • Password:{' '}
                <code className="text-slate-900">Admin@123</code>
              </div>
            </div>
          )}
        </form>
      </div>
    </div>
  );
};

export default Login;
