import { Navigate, Route, Routes } from 'react-router-dom';
import WorkNowLanding from '@/pages/WorkNowLanding';
import AdminLayout from '@/layouts/AdminLayout';
import AdminOverviewPage from '@/pages/admin/AdminOverviewPage';
import AdminUsersPage from '@/pages/admin/AdminUsersPage';
import AdminJobsPage from '@/pages/admin/AdminJobsPage';
import AdminMatchesPage from '@/pages/admin/AdminMatchesPage';
import AdminMessagesPage from '@/pages/admin/AdminMessagesPage';
import AdminReviewsPage from '@/pages/admin/AdminReviewsPage';
import AdminModerationPage from '@/pages/admin/AdminModerationPage';
import AdminPaymentsPage from '@/pages/admin/AdminPaymentsPage';
import AdminReportsPage from '@/pages/admin/AdminReportsPage';
import AdminSettingsPage from '@/pages/admin/AdminSettingsPage';

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<WorkNowLanding />} />
      <Route path="/admin" element={<AdminLayout />}>
        <Route index element={<AdminOverviewPage />} />
        <Route path="users" element={<AdminUsersPage />} />
        <Route path="jobs" element={<AdminJobsPage />} />
        <Route path="matches" element={<AdminMatchesPage />} />
        <Route path="messages" element={<AdminMessagesPage />} />
        <Route path="reviews" element={<AdminReviewsPage />} />
        <Route path="moderation" element={<AdminModerationPage />} />
        <Route path="payments" element={<AdminPaymentsPage />} />
        <Route path="reports" element={<AdminReportsPage />} />
        <Route path="settings" element={<AdminSettingsPage />} />
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
