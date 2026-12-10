import React, { createContext, useContext, useEffect, useState } from 'react';
import api from '../services/api';
import { neonAuthClient } from '../services/neonAuth';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(() => {
    try {
      const saved = localStorage.getItem('sr_auth_user');
      return saved ? JSON.parse(saved) : null;
    } catch {
      return null;
    }
  });
  const [token, setToken] = useState(() => localStorage.getItem('sr_auth_token'));
  const [loading, setLoading] = useState(Boolean(localStorage.getItem('sr_auth_token')));

  useEffect(() => {
    const verify = async () => {
      if (!token) {
        setLoading(false);
        return;
      }
      try {
        const res = await api.get('/auth/me');
        setUser(res.data.user);
        localStorage.setItem('sr_auth_user', JSON.stringify(res.data.user));
      } catch {
        localStorage.removeItem('sr_auth_token');
        localStorage.removeItem('sr_auth_user');
        setToken(null);
        setUser(null);
      } finally {
        setLoading(false);
      }
    };
    verify();
  }, [token]);

  const _storeAppSession = (newToken, loggedUser) => {
    localStorage.setItem('sr_auth_token', newToken);
    localStorage.setItem('sr_auth_user', JSON.stringify(loggedUser));
    setToken(newToken);
    setUser(loggedUser);
    return loggedUser;
  };

  const login = async (email, password) => {
    const res = await api.post('/auth/login', { email, password });
    return _storeAppSession(res.data.token, res.data.user);
  };

  const _syncNeonSessionToBackend = async () => {
    const sessionRes = await neonAuthClient.getSession();
    const neonUser = sessionRes?.data?.user;
    if (!neonUser) {
      throw new Error('Neon Auth session could not be verified.');
    }
    let neonJwt = sessionRes?.data?.session?.token || null;
    if (!neonJwt && typeof neonAuthClient.token === 'function') {
      const tokenRes = await neonAuthClient.token();
      neonJwt = tokenRes?.data?.token || tokenRes?.data?.session?.token || null;
    }
    if (!neonJwt) {
      throw new Error('Failed to retrieve Neon Auth JWT token.');
    }
    const res = await api.post('/auth/neon-session', { token: neonJwt });
    return _storeAppSession(res.data.token, res.data.user);
  };

  const signUpWithNeon = async (name, email, password) => {
    if (!neonAuthClient) {
      throw new Error('Neon Auth URL (VITE_NEON_AUTH_URL) is not configured.');
    }
    const { error } = await neonAuthClient.signUp.email({ email, password, name });
    if (error) {
      throw new Error(error.message || 'Neon Auth sign-up failed.');
    }
    return _syncNeonSessionToBackend();
  };

  const signInWithNeon = async (email, password) => {
    if (!neonAuthClient) {
      throw new Error('Neon Auth URL (VITE_NEON_AUTH_URL) is not configured.');
    }
    const { error } = await neonAuthClient.signIn.email({ email, password });
    if (error) {
      throw new Error(error.message || 'Invalid Neon Auth credentials.');
    }
    return _syncNeonSessionToBackend();
  };

  const logout = async () => {
    localStorage.removeItem('sr_auth_token');
    localStorage.removeItem('sr_auth_user');
    setToken(null);
    setUser(null);
    if (neonAuthClient) {
      try {
        await neonAuthClient.signOut();
      } catch {
        // Ignore signOut errors if session was local JWT only
      }
    }
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        token,
        loading,
        isAuthenticated: Boolean(token && user),
        login,
        signUpWithNeon,
        signInWithNeon,
        logout,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
