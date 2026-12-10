import React, { useState } from 'react';
import { BrowserRouter, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import { SocketProvider } from './context/SocketContext';
import Sidebar from './components/Sidebar';
import Navbar from './components/Navbar';
import Loading from './components/Loading';

import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import Employees from './pages/Employees';
import Pods from './pages/Pods';
import Brands from './pages/Brands';
import Processes from './pages/Processes';
import Assignments from './pages/Assignments';
import WorkingRules from './pages/WorkingRules';
import Availability from './pages/Availability';
import GenerateRoster from './pages/GenerateRoster';
import ManageRoster from './pages/ManageRoster';
import CompanyRoster from './pages/CompanyRoster';
import PodRoster from './pages/PodRoster';
import BrandRoster from './pages/BrandRoster';
import ProcessRoster from './pages/ProcessRoster';
import EmployeeRoster from './pages/EmployeeRoster';
import Conflicts from './pages/Conflicts';
import ChangeImpact from './pages/ChangeImpact';
import Settings from './pages/Settings';

const PAGE_TITLES = {
  '/': 'Operations Dashboard',
  '/employees': 'Employee Management',
  '/pods': 'Pod Management',
  '/brands': 'Brand Management',
  '/processes': 'Process Management',
  '/assignments': 'Resource Allocation',
  '/working-rules': 'Client-Specific Working Rules',
  '/availability': 'Employee Availability & Holidays',
  '/generate-roster': 'Generate Monthly Roster',
  '/manage-roster': 'Manage Roster & Five Views',
  '/rosters/company': 'Company-Wide Roster View',
  '/rosters/pod': 'Pod-Wise Roster View',
  '/rosters/brand': 'Brand-Wise Roster View',
  '/rosters/process': 'Process-Wise Roster View',
  '/rosters/employee': 'Employee-Wise Roster View',
  '/conflicts': 'Conflict Detection & Backup Resolution',
  '/change-impact': 'Change Impact Management',
  '/settings': 'System Settings & Live Sync',
};

const ProtectedShell = ({ children }) => {
  const { isAuthenticated, loading } = useAuth();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const location = useLocation();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-slate-50">
        <Loading message="Verifying session..." />
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  const title = PAGE_TITLES[location.pathname] || 'Smart Roster Management';

  return (
    <div className="min-h-screen bg-slate-50 flex">
      <Sidebar open={sidebarOpen} onClose={() => setSidebarOpen(false)} />
      <div className="flex-1 lg:pl-64 flex flex-col min-w-0">
        <Navbar onMenuClick={() => setSidebarOpen(true)} title={title} />
        <main className="flex-1 p-4 lg:p-6 max-w-[1600px] w-full mx-auto">{children}</main>
      </div>
    </div>
  );
};

const App = () => {
  return (
    <AuthProvider>
      <SocketProvider>
        <BrowserRouter>
          <Routes>
            <Route path="/login" element={<Login />} />
            <Route path="/" element={<ProtectedShell><Dashboard /></ProtectedShell>} />
            <Route path="/employees" element={<ProtectedShell><Employees /></ProtectedShell>} />
            <Route path="/pods" element={<ProtectedShell><Pods /></ProtectedShell>} />
            <Route path="/brands" element={<ProtectedShell><Brands /></ProtectedShell>} />
            <Route path="/processes" element={<ProtectedShell><Processes /></ProtectedShell>} />
            <Route path="/assignments" element={<ProtectedShell><Assignments /></ProtectedShell>} />
            <Route path="/working-rules" element={<ProtectedShell><WorkingRules /></ProtectedShell>} />
            <Route path="/availability" element={<ProtectedShell><Availability /></ProtectedShell>} />
            <Route path="/generate-roster" element={<ProtectedShell><GenerateRoster /></ProtectedShell>} />
            <Route path="/manage-roster" element={<ProtectedShell><ManageRoster /></ProtectedShell>} />
            <Route path="/rosters/company" element={<ProtectedShell><CompanyRoster /></ProtectedShell>} />
            <Route path="/rosters/pod" element={<ProtectedShell><PodRoster /></ProtectedShell>} />
            <Route path="/rosters/brand" element={<ProtectedShell><BrandRoster /></ProtectedShell>} />
            <Route path="/rosters/process" element={<ProtectedShell><ProcessRoster /></ProtectedShell>} />
            <Route path="/rosters/employee" element={<ProtectedShell><EmployeeRoster /></ProtectedShell>} />
            <Route path="/conflicts" element={<ProtectedShell><Conflicts /></ProtectedShell>} />
            <Route path="/change-impact" element={<ProtectedShell><ChangeImpact /></ProtectedShell>} />
            <Route path="/settings" element={<ProtectedShell><Settings /></ProtectedShell>} />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </BrowserRouter>
      </SocketProvider>
    </AuthProvider>
  );
};

export default App;
