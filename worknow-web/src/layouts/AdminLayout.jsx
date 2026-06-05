import { Outlet } from 'react-router-dom';
import AdminSidebar from '@/components/AdminSidebar';
import AdminTopBar from '@/components/AdminTopBar';
import { AdminAuthProvider, useAdminAuth } from '@/admin/AdminAuthContext';
import AdminLoginGate from '@/components/AdminLoginGate';
import { AdminAccessDenied, AdminLoadingScreen } from '@/components/AdminAuthScreens';

function AdminShell() {
  const { user, isAdmin, loading } = useAdminAuth();

  if (loading) return <AdminLoadingScreen />;

  if (!user) return <AdminLoginGate />;

  if (!isAdmin) return <AdminAccessDenied />;

  return (
    <div className="flex bg-background font-body min-h-screen">
      <AdminSidebar />
      <div className="flex-1 flex flex-col min-w-0">
        <AdminTopBar />
        <div className="flex-1 px-8 py-7 flex flex-col gap-6 overflow-auto bg-background">
          <Outlet />
        </div>
      </div>
    </div>
  );
}

export default function AdminLayout() {
  return (
    <AdminAuthProvider>
      <AdminShell />
    </AdminAuthProvider>
  );
}
