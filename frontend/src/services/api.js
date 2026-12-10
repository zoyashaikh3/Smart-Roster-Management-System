import axios from 'axios';

const PROD_BACKEND_API = 'https://smart-roster-management-system-w6kc.onrender.com/api';
const rawApiUrl = import.meta.env.VITE_API_BASE_URL;
const API_BASE_URL =
  rawApiUrl && !rawApiUrl.includes('your-render-backend')
    ? rawApiUrl
    : import.meta.env.PROD
      ? PROD_BACKEND_API
      : 'http://localhost:5000/api';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('sr_auth_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response && error.response.status === 401) {
      const isLoginRequest = error.config?.url?.includes('/auth/login');
      if (!isLoginRequest) {
        localStorage.removeItem('sr_auth_token');
        localStorage.removeItem('sr_auth_user');
        if (window.location.pathname !== '/login') {
          window.location.href = '/login';
        }
      }
    }
    return Promise.reject(error);
  }
);

export const extractError = (err, fallback = 'An unexpected error occurred.') => {
  return err?.response?.data?.error || err?.message || fallback;
};

export default api;
